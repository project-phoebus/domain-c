#!/usr/bin/env python3
"""build.py [UNIT...] - builds dcc, the reconstructed cc 6.9, as an m68k
program run by an emulator: the test build (README.md).

Without units every unit of units.txt that is older than its source is
compiled; with units (`c_expr_sem', or a path when two units share a name)
only those.  An insert file changed: pass --all.

Environment:
  DPC      the compiler          (domain-pascal's stable build)
  SOURCE   the source repository (its library units, and dpc's --root)
  MUSASHI  the 68k emulator's directory: m68k.h and m68k*.c, m68kops made
  OUT      the build directory   (dcc/build, not kept in git)
  TREE     the domain-c tree to compile (this repository)
"""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

os.nice(10)
HERE = os.path.dirname(os.path.abspath(__file__))
E = os.environ.get
HOME = os.path.expanduser('~/src/domainos-archeology/')
DPC = E('DPC', HOME + 'domain-pascal/target/stable/bin/dpc')
SOURCE = E('SOURCE', HOME + 'source')
MUSASHI = E('MUSASHI', HERE + '/musashi')
TREE = os.path.abspath(E('TREE', os.path.dirname(HERE)))
OUT = os.path.abspath(E('OUT', HERE + '/build'))
ROOT = SOURCE + '/tmp/coff_compare/root'
JOBS = 2

# Units of Apollo's library that are linked in, from the source repository.
LIBRARY = '''lib/syslib/fpp.s lib/streams/vfmt lib/streams/vfmt_read
lib/streams/vfmt_streams lib/pmlib/strl lib/kslib/cal lib/syslib/lib_$cvfp_io
lib/ftnlib/strings lib/kslib/error lib/ftnlib/pasio lib/ftnlib/new_dispose
lib/pmlib/c lib/pmlib/uid_list.s lib/kslib/cal_asm.s
lib/ftnlib/lib_$data_move_68k.s lib/ftnlib/pas_static.s
lib/syslib/int$arith.s'''.split()

# Data cells of the library, four words each (the first given).
DATA = {'ERRNO': '0,0,0,0', 'PM_$UNIX_ENV': '0,0,0,0', 'PM_$ERROUT': '2,0,0,0',
        'PM_$LEVEL': '0,0,0,0', 'FPU_$TYPE': '0,0,0,0',
        'PFM_$ERROR_MASK': '0,3,0,0', 'FPP_$CONTROL': '0,0,0,0'}


def sh(*c, cwd=None):
    p = subprocess.run(c, cwd=cwd, capture_output=True, text=True)
    if p.returncode:
        sys.exit('%s\n%s%s' % (' '.join(c)[:300], p.stdout[-2500:], p.stderr[-4000:]))
    return p.stdout


def older(out, *src):
    return not os.path.exists(out) or \
        os.path.getmtime(out) < max(os.path.getmtime(s) for s in src)


def unit_name(f):
    return ('common_' if '/common/' in f else '') + os.path.basename(f)[:-4]


def rewrites():
    """The gate's rewrites, for what dpc does not take as the original has it."""
    r = {}
    for l in open(TREE + '/tools/cc_gap_rewrites.txt', encoding='latin-1'):
        x = l.rstrip('\n').split('\t')
        if len(x) > 1 and not l.startswith('#'):
            r.setdefault(x[0], []).append(x[1])
    return r


def compile_unit(f, rules):
    src = TREE + '/' + f
    if f in rules:
        src = OUT + '/src/' + os.path.basename(f)
        open(src, 'wb').write(open(TREE + '/' + f, 'rb').read())
        for r in rules[f]:
            sh('perl', '-pi', '-e', r, src)
    o = OUT + '/units/' + unit_name(f)
    sh(DPC, '--root', ROOT, '-I', TREE, '-o', o + '.s', src, cwd=TREE)
    sh('m68k-elf-as', '-m68020', '-o', o + '.o', o + '.s')


def upper(src, dst, weak):
    """dpc writes external names in capitals; the assembler units do not."""
    r = []
    for l in sh('m68k-elf-nm', src).splitlines():
        n = l.split()[-1]
        if n != n.upper() and l.split()[-2] in 'TDBCAURV':
            r += ['--redefine-sym', n + '=' + n.upper()]
    sh('m68k-elf-objcopy', *(['--weaken'] if weak else []), *r, src, dst)


def library_unit(u):
    b = OUT + '/lib/' + os.path.basename(u).replace('.s', '').replace('$', '_')
    src = SOURCE + '/' + u
    if not u.endswith('.s'):
        src = b + '.s'
        if older(src, SOURCE + '/' + u + '.pas'):
            sh(DPC, '--root', ROOT, '-I', SOURCE, '-I', SOURCE + '/lib/streams',
               '-I', SOURCE + '/domain_os', '-o', src, SOURCE + '/' + u + '.pas',
               cwd=SOURCE + '/' + os.path.dirname(u))
    if older(b + '.o', src):
        sh('m68k-elf-as', '-m68020', '-o', b + '.lc.o', src)
        upper(b + '.lc.o', b + '.o', True)
    return b + '.o'


def symbols(files):
    d, u = set(), set()
    for f in files:
        for l in sh('m68k-elf-nm', f).splitlines():
            p = l.split()
            if p[-2] in 'Uw':
                u.add(p[-1])
            elif p[-2] != 't':
                d.add(p[-1])
    return d, u


def main():
    for d in ('', '/units', '/src', '/lib', '/emu'):
        os.makedirs(OUT + d, exist_ok=True)
    units = open(HERE + '/units.txt').read().split()
    args = [a for a in sys.argv[1:] if a != '--all']
    if args:
        todo = [f for f in units if unit_name(f) in args or f in args]
        if len(todo) != len(args):
            sys.exit('not one unit each: ' + ' '.join(args))
    else:
        todo = [f for f in units if '--all' in sys.argv or
                older(OUT + '/units/' + unit_name(f) + '.o', TREE + '/' + f)]
    rules = rewrites()
    with ThreadPoolExecutor(JOBS) as ex:
        list(ex.map(lambda f: compile_unit(f, rules), todo))
        lib = list(ex.map(library_unit, LIBRARY))

    cpu = []
    for f in 'm68kcpu m68kops m68kopac m68kopdm m68kopnz m68kdasm'.split():
        o = OUT + '/emu/' + f + '.o'
        if older(o, MUSASHI + '/' + f + '.c'):
            sh('clang', '-O2', '-flto', '-w', '-I', MUSASHI, '-c', '-o', o, MUSASHI + '/' + f + '.c')
        cpu.append(o)
    sh('clang', '-O2', '-flto', '-Wall', '-Wextra', '-I', MUSASHI, '-o', OUT + '/emu/emu',
       HERE + '/rt/emu.c', HERE + '/rt/rt.c', HERE + '/rt/heap.c', *cpu)
    names = sh(OUT + '/emu/emu', '--names').split()

    sh('m68k-elf-as', '-m68020', '-o', OUT + '/c_data.lc.o',
       TREE + '/lang/c_compiler/source/c_data.asm')
    upper(OUT + '/c_data.lc.o', OUT + '/c_data.o', False)
    objs = [OUT + '/units/' + unit_name(f) + '.o' for f in units]
    d, u = symbols(objs + lib + [OUT + '/c_data.o'])
    need = sorted({n for n in u if n not in d and n not in DATA and '$DI' not in n}
                  | {n for n in names if n in u})
    stub = [n for n in need if not n.startswith('M$')]     # M$...: libm_arith.a
    with open(OUT + '/stubs.s', 'w') as f:
        f.write('\t.text\n\t.balign 4\n\t.globl __stubs,__stubs_end\n__stubs:\n')
        for n in stub:
            f.write('\t.globl %s\n%s:\trts\n\tnop\n' % (n, n))
        f.write('__stubs_end:\n\t.data\n')
        for n, v in DATA.items():
            if n in u and n not in d:
                f.write('\t.globl %s\n%s:\t.short %s\n' % (n, n, v))
    sh('m68k-elf-as', '-m68020', '-o', OUT + '/stubs.o', OUT + '/stubs.s')
    arith = os.path.join(os.path.dirname(DPC), '../runtime/m68k/libm_arith.a')
    sh('m68k-elf-ld', '-T', HERE + '/rt/m68k.ld', '-o', OUT + '/cc.elf',
       OUT + '/stubs.o', *objs, OUT + '/c_data.o', *lib, arith)
    sh('m68k-elf-objcopy', '-O', 'binary', OUT + '/cc.elf', OUT + '/cc.bin')
    sy = sh('m68k-elf-nm', '-n', OUT + '/cc.elf')
    open(OUT + '/cc.sym', 'w').write(sy)
    end = re.search(r'^(\w+) \w _end$', sy, re.M)[1]
    with open(OUT + '/dcc', 'w') as f:
        f.write('#!/bin/sh\n: "${DCC_KGT:=%s/kgt.txt}"\nexport DCC_KGT\n'
                'exec "%s/emu/emu" "%s/cc.bin" "%s/cc.sym" 0x%s cc "$@"\n'
                % (HERE, OUT, OUT, OUT, end))
    os.chmod(OUT + '/dcc', 0o755)
    print('%d units compiled, %d outside names, without a function: %s' % (
        len(todo), len(stub), ' '.join(n for n in stub if n not in names)))


if __name__ == '__main__':
    main()
