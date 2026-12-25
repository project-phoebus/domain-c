#!/usr/bin/env python3
"""run.py [NAME...] [--random N [FIRST]] [--calls N [FIRST]] - runs test/NAME.c
(all, unless named), or N programs of random_c.py or random_call.py from seed FIRST, compiled by dcc for aarch64_be, on
QEMU's virt machine and compares what it prints with the same source
compiled by clang for this machine.

Environment: DCC, the dcc to test (build-mac/dcc); LLVM, clang and lld's
directory; DCC_ROOT, the tree with sys/ins; OUT, a directory for the files (dcc/build-a64)."""
import os, subprocess, sys
import random_c, random_call
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
E = os.environ.get
OUT = os.path.abspath(E('OUT', HERE + '/../../build-a64'))
DCC = os.path.abspath(E('DCC', HERE + '/../../build-mac/dcc'))
LLVM = E('LLVM', '/opt/homebrew/opt/llvm/bin')
LLD = E('LLD', '/opt/homebrew/opt/lld/bin/ld.lld')
ROOT = E('DCC_ROOT', os.path.expanduser('~/src/domainos-archeology/sr10.2-install/install/ri.apollo.os.v.10.2'))
A64 = [LLVM + '/clang', '--target=aarch64_be-none-elf', '-c']


def sh(*c, warns=False, **k):
    p = subprocess.run(c, capture_output=True, text=True, errors='replace', timeout=60, **k)
    if p.returncode and not warns:
        raise RuntimeError('%s\n%s%s' % (' '.join(c)[:200], p.stdout[-1500:], p.stderr[-1500:]))
    return p.stdout + (p.stderr if warns else '')


def test(n):
    n, bss = n
    o = OUT + '/' + n + bss.replace(' ', '')
    src = HERE + '/' + n + '.c'
    if n[0] == '#':
        o = OUT + '/random' + n[1:] + bss.replace(' ', '')
        src = o + '.c'
        open(src, 'w').write(random_c.main(int(n[1:])))
    if n[0] == '%':
        o = OUT + '/calls' + n[1:] + bss.replace(' ', '')
        src = o + '.c'
        open(src, 'w').write(random_call.main(int(n[1:])))
    for x in ('.s', '.elf', '.bin'):
        if os.path.exists(o + x):
            os.remove(o + x)
    try:
        said = sh(DCC, src, '-b', o, *bss.split(), cwd=OUT, warns=True,
                  env=dict(os.environ, DCC_TARGET='aarch64_be', DCC_S=o + '.s',
                           DCC_BLOCK='list_sum,last_list',
                           DCC_CPP=HERE + '/../cpp.py', DCC_ROOT=ROOT))
        if not os.path.exists(o + '.s'):
            return n + ' ' + bss, 'dcc: ' + said[-600:]
        sh(*A64, '-o', o + '.o', o + '.s')
        sh(LLD, '-T', HERE + '/link.ld', '-o', o + '.elf', OUT + '/start.o', OUT + '/rt.o', o + '.o')
        got = sh('qemu-system-aarch64', '-M', 'virt', '-cpu', 'cortex-a72', '-display', 'none',
                 '-monitor', 'none', '-serial', 'stdio', '-kernel', o + '.elf', stdin=subprocess.DEVNULL)
        sh('clang', '-w', '-std=gnu89', '-fsigned-char', '-fwrapv', '-fno-builtin', '-include', 'stdio.h', '-o', o + '.host', src,
           '-Dtest_main=main', '-DHOST')
        p = subprocess.run([o + '.host'], capture_output=True, text=True)
        want = p.stdout + 'END\n'
    except (RuntimeError, subprocess.TimeoutExpired) as e:
        return n + ' ' + bss, str(e)
    got = got.replace('\r', '')
    if got == want:
        return n + ' ' + bss, None
    for i, (x, y) in enumerate(zip(got.split('\n'), want.split('\n'))):
        if x != y:
            return n + ' ' + bss, 'line %d: %r, not %r' % (i + 1, x, y)
    return n + ' ' + bss, 'more or fewer lines'


def main():
    os.makedirs(OUT, exist_ok=True)
    sh(*A64, '-o', OUT + '/start.o', HERE + '/start.S')
    sh(*A64, '-O1', '-ffreestanding', '-fno-builtin', '-Wall', '-Wno-int-to-pointer-cast', '-o', OUT + '/rt.o', HERE + '/rt.c')
    a = sys.argv[1:]
    if '--random' in a:
        k = [int(x) for x in a[a.index('--random') + 1:]] + [1]
        a = ['#%d' % s for s in range(k[1], k[1] + k[0])]
    if '--calls' in a:
        k = [int(x) for x in a[a.index('--calls') + 1:]] + [1]
        a = ['%%%d' % s for s in range(k[1], k[1] + k[0])]
    names = a or sorted(f[:-2] for f in os.listdir(HERE) if f.endswith('.c') and f != 'rt.c')
    modes = ['-bss', '-nbss', '-nbss -pic'] if len(names) < 100 else ['-bss']
    with ThreadPoolExecutor(2) as ex:
        r = list(ex.map(test, [(n, m) for n in names for m in modes]))
    for n, e in r:
        print('%-14s %s' % (n, e or 'ok'))
    sys.exit(any(e for _, e in r))


main()
