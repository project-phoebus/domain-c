#!/usr/bin/env python3
"""check.py [FILE...] - runs dcc (build.py) on the C files of ref/ and
compares the trees with those of Apollo's cc 6.9 (ref/*.lst; README.md).
Node addresses are numbered in order of first appearance.  Ends with 1 if
a listing differs.  DCC_FILL, the value of fresh memory, is 0xe5: a routine
that reads what it has not set gives another tree."""
import difflib, os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.abspath(os.environ.get('OUT', HERE + '/build'))
OPTIONS = '-tree af -l -opt 0 -bss -umsg'.split()


def norm(t):
    n = {}

    def number(m):
        return m[1] + n.setdefault(m[2], '@%d' % (len(n) + 1))
    r = []
    for l in t.split('\n'):
        if 'Compiler Performance Summary' in l:      # times
            r.append('<end of tree>')
            break
        r.append(re.sub(r'(\b(?:cc|pf|[a-z]{1,2})?|->)([0-9A-F]{8})\b(?!  *Bytes)',
                        number, l).rstrip())
    return r


W = OUT + '/check'
os.makedirs(W, exist_ok=True)
with open(W + '/cat.sh', 'w') as f:      # the files are preprocessed already
    f.write('#!/bin/sh\n{ echo "# 1 \\"$1\\""; cat "$1"; } > "$2"\n')
os.chmod(W + '/cat.sh', 0o755)
bad = 0
for u in sys.argv[1:] or sorted(f[:-2] for f in os.listdir(HERE + '/ref') if f.endswith('.c')):
    open(W + '/' + u + '.c', 'wb').write(open(HERE + '/ref/' + u + '.c', 'rb').read())
    for x in ('.bin', '.bin.bak', '.lst'):
        if os.path.exists(W + '/' + u + x):
            os.remove(W + '/' + u + x)
    env = {'PATH': '/usr/bin:/bin', 'DCC_FILL': os.environ.get('DCC_FILL', '0xe5')}
    if not re.match(r't\d$', u):
        env['DCC_CPP'] = W + '/cat.sh'
    p = subprocess.run([OUT + '/dcc', u + '.c'] + OPTIONS, cwd=W, env=env,
                       capture_output=True, text=True)
    a = norm(open(HERE + '/ref/' + u + '.lst', 'rb').read()[32:].decode('latin-1'))  # 32: the UASC header
    try:
        b = norm(open(W + '/' + u + '.lst', 'rb').read().decode('latin-1'))
    except FileNotFoundError:
        b = (p.stdout + p.stderr).split('\n')
    d = list(difflib.unified_diff(a, b, 'apollo', 'dcc', n=0, lineterm=''))
    print('%-10s %5d lines, status %d: %s' % (u, len(a), p.returncode, 'differs' if d else 'equal'))
    print('\n'.join(d[:30]), end='\n' if d else '')
    bad |= bool(d)
sys.exit(bad)
