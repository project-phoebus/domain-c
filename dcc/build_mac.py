#!/usr/bin/env python3
"""build_mac.py [UNIT...] - builds dcc as a macOS arm64 program.

The units, their choice and the environment are build.py's (MUSASHI is not
needed); DPC must have --m68k-data.  OUT is dcc/build-mac unless given."""
import os, re, struct, subprocess, sys
os.environ.setdefault('OUT', os.path.dirname(os.path.abspath(__file__)) + '/build-mac')
import build as b
from concurrent.futures import ThreadPoolExecutor

DPC = [b.DPC, '--target=arm64-apple-darwin', '--m68k-data', '--root', b.ROOT]
ASSEMBLY = ['lib/pmlib/uid_list.s', 'lib/ftnlib/pas_static.s']      # data only
A64 = ['dcc/a64/a64_gen.pas', 'dcc/a64/a64_c.pas']      # the aarch64_be back end
BY_HAND = {'FTN_$DLOG10', 'XDLOG10', 'CVFP_$E61'}       # results in d0: mac.c


def assemble(s):
    b.sh('clang', '-c', '-o', s[:-2] + '.o', s)


def compile_unit(f, rules):
    src = b.TREE + '/' + f
    if f in rules:
        src = b.OUT + '/src/' + os.path.basename(f)
        open(src, 'wb').write(open(b.TREE + '/' + f, 'rb').read())
        for r in rules[f]:
            b.sh('perl', '-pi', '-e', r, src)
    s = b.OUT + '/units/' + b.unit_name(f) + '.s'
    b.sh(*DPC, '-I', b.TREE, '-o', s, src, cwd=b.TREE)
    if b.unit_name(f) == 'runbackend':          # a64_gen.pas's comes before it
        x = open(s).read()
        assert x.count('"_RUN_BACKEND"') == 2
        open(s, 'w').write(x.replace('"_RUN_BACKEND"', '"_RUN_BACKEND_M68K"'))
    assemble(s)


def table():
    """The names rt.c has."""
    return re.findall(r'^    \{ "([^"]+)", "', open(b.HERE + '/rt/rt.c').read(), re.M)


def library_unit(u):
    s = b.OUT + '/lib/' + os.path.basename(u).replace('$', '_') + '.s'
    src = b.SOURCE + '/' + u + '.pas'
    if b.older(s[:-2] + '.o', src):
        b.sh(*DPC, '-I', b.SOURCE, '-I', b.SOURCE + '/lib/streams', '-I', b.SOURCE + '/domain_os',
             '-o', s, src, cwd=os.path.dirname(src))
        # rt.c's own routine takes the place of the library's.
        x = open(s).read()
        for n in table():
            x = x.replace('\t.globl\t"_%s"\n' % n, '')
        open(s, 'w').write(x)
        assemble(s)
    return s[:-2] + '.o'


def data_unit(src, name):
    """An m68k assembler unit of data without addresses: its bytes."""
    o = b.OUT + '/lib/' + name + '.m68k.o'
    b.sh('m68k-elf-as', '-m68020', '-o', o, src)
    d = open(o, 'rb').read()
    shoff, = struct.unpack('>I', d[32:36])
    n, strndx = struct.unpack('>HH', d[48:52])
    sec = [struct.unpack('>10I', d[shoff + 40 * i:shoff + 40 * i + 40]) for i in range(n)]
    if any(s[1] in (4, 9) and s[5] for s in sec):
        sys.exit(src + ': has relocations')
    at = {}
    for s in sec:
        if s[1] == 2:                                   # the symbols
            st = sec[s[6]][4]
            for i in range(s[4], s[4] + s[5], 16):
                nm, v, _, info, _, shn = struct.unpack('>IIIBBH', d[i:i + 16])
                if info >> 4 and 0 < shn < 0xff00:
                    q = d[st + nm:].split(b'\0', 1)[0].decode('latin-1').upper()
                    at.setdefault(shn, {}).setdefault(v, []).append(q)
    out = ['\t.data']
    for i, syms in at.items():
        body = d[sec[i][4]:sec[i][4] + sec[i][5]] if sec[i][1] == 1 else bytes(sec[i][5])
        cut = sorted({0, len(body), *syms})
        out.append('\t.p2align 3')
        for x, y in zip(cut, cut[1:] + [len(body)]):
            for q in syms.get(x, []):
                out += ['\t.globl "_%s"' % q, '"_%s":' % q]
            out += ['\t.byte ' + ','.join(map(str, body[k:min(k + 24, y)])) for k in range(x, y, 24)]
    s = b.OUT + '/lib/' + name + '.s'
    open(s, 'w').write('\n'.join(out) + '\n')
    assemble(s)
    return s[:-2] + '.o'


def symbols(files):
    d, u = set(), set()
    for l in b.sh('nm', '-g', *files).splitlines():
        p = l.split()
        if len(p) >= 2 and p[-1].startswith('_'):
            (u if p[-2] == 'U' else d).add(p[-1][1:])
    return d, u


def main():
    for x in ('', '/units', '/src', '/lib'):
        os.makedirs(b.OUT + x, exist_ok=True)
    units = open(b.HERE + '/units.txt').read().split() + A64
    args = [a for a in sys.argv[1:] if a != '--all']
    if args:
        todo = [f for f in units if b.unit_name(f) in args or f in args]
        if len(todo) != len(args):
            sys.exit('not one unit each: ' + ' '.join(args))
    else:
        todo = [f for f in units if '--all' in sys.argv or
                b.older(b.OUT + '/units/' + b.unit_name(f) + '.o', b.TREE + '/' + f)]
    rules = b.rewrites()

    def attempt(g, x):
        try:
            return g(x), None
        except SystemExit as e:
            return None, (x, str(e))
    with ThreadPoolExecutor(b.JOBS) as ex:
        r = list(ex.map(lambda f: attempt(lambda x: compile_unit(x, rules), f), todo))
        lib = list(ex.map(lambda u: attempt(library_unit, u),
                          [u for u in b.LIBRARY if not u.endswith('.s')]))
    bad = [e for _, e in r + lib if e]
    for f, e in bad:
        print('%s: %s' % (f, ' | '.join([l for l in e.split('\n') if 'error' in l][:3]) or e[:400]))
    if bad:
        sys.exit('%d units refused' % len(bad))
    objs = [b.OUT + '/units/' + b.unit_name(f) + '.o' for f in units]
    objs.append(data_unit(b.TREE + '/lang/c_compiler/source/c_data.asm', 'c_data'))
    libs = [o for o, _ in lib] + [data_unit(b.SOURCE + '/' + u, os.path.basename(u)[:-2]) for u in ASSEMBLY]

    # rt.c's names, and a stop for those it lacks
    names = table()
    d, u = symbols(objs + libs)
    units_define, _ = symbols(objs)         # rt.c goes before the library
    cc = ['clang', '-O2', '-Wall', '-Wextra', '-Wno-dollar-in-identifier-extension', '-I', b.HERE + '/rt', '-c', '-o']
    own = []
    for f in ('mac', 'rt'):
        b.sh(*cc, b.OUT + '/' + f + '.o', b.HERE + '/rt/' + f + '.c')
        own.append(b.OUT + '/' + f + '.o')
    start = os.path.join(os.path.dirname(b.DPC), '../runtime/aarch64/m68k_data.o')  # dpc's start-up code
    d2, _ = symbols(own)
    data = {'ERRNO': 0, 'PM_$UNIX_ENV': 0, 'PM_$ERROUT': 2, 'PM_$LEVEL': 0, 'FPU_$TYPE': 0,
            'PFM_$ERROR_MASK': 3, 'FPP_$CONTROL': 0}
    glue = ['#include "rt.h"', 'void rt_lacks(const char *);']
    P = ', '.join('uint32_t a%d' % i for i in range(8))
    lacks = []
    for i, n in enumerate(names):
        if n not in BY_HAND and n not in units_define and n not in d2:
            glue.append('uint32_t g%d(%s) __asm("_%s");\nuint32_t g%d(%s)\n{ uint32_t a[] = { a0, a1, a2, a3, '
                        'a4, a5, a6, a7 }; return rt_names[%d].fn(a); }' % (i, P, n, i, P, i))
    for k, n in enumerate(sorted(x for x in u - d - d2 - set(names) if x == x.upper() and '$DI' not in x)):
        if n in data:
            v = [0, data[n]] if n == 'PFM_$ERROR_MASK' else [data[n], 0]
            glue.append('uint8_t d%d[8] __asm("_%s") = { 0, %d, 0, %d };' % (k, n, v[0], v[1]))
        else:
            lacks.append(n)
            glue.append('void m%d(void) __asm("_%s");\nvoid m%d(void) { rt_lacks("%s"); }' % (k, n, k, n))
    open(b.OUT + '/glue.c', 'w').write('\n'.join(glue) + '\n')
    b.sh(*cc, b.OUT + '/glue.o', b.OUT + '/glue.c')
    print('%d units compiled; without a function: %s' % (len(todo), ' '.join(lacks)))
    # Apollo's library units in an archive: a unit's own routine wins.
    a = b.OUT + '/lib/library.a'
    if os.path.exists(a):
        os.remove(a)
    b.sh('ar', 'rcs', a, *libs)
    b.sh('clang', '-Wl,-e,_dcc_main', '-o', b.OUT + '/dcc.bin', *own, b.OUT + '/glue.o', *objs, a, start)
    with open(b.OUT + '/dcc', 'w') as f:
        f.write('#!/bin/sh\n: "${DCC_KGT:=%s/kgt.txt}"\nexport DCC_KGT\nexec "%s/dcc.bin" "$@"\n' % (b.HERE, b.OUT))
    os.chmod(b.OUT + '/dcc', 0o755)


main()
