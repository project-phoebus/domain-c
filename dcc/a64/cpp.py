#!/usr/bin/env python3
"""cpp.py INPUT OUTPUT options - the preprocessor for dcc64, called as
Apollo's: clang's, with /sys/ins from $DCC_ROOT.  Apollo's inserts have
`#eject', and some a 32-byte stream header, that clang does not take."""
import json, os, re, subprocess, sys, tempfile

src, out, opts = sys.argv[1], sys.argv[2], sys.argv[3:]
ins = os.environ['DCC_ROOT'] + '/sys/ins'
with tempfile.TemporaryDirectory(prefix='dcccpp') as t:
    for f in os.listdir(ins):
        if f.endswith('.c'):
            d = open(ins + '/' + f, 'rb').read()
            if b'\0' in d[:32]:
                d = d[32:]
            d = re.sub(rb'(?m)^#eject.*$', b'', d.rstrip(b'\0'))
            open(t + '/' + f, 'wb').write(d)
    json.dump({'version': 0, 'roots': [{'type': 'directory-remap', 'name': '/sys/ins', 'external-contents': t}]},
              open(t + '/overlay', 'w'))
    p = subprocess.run(['/usr/bin/clang', '-E', '-undef', '-nostdinc', '-w', '-x', 'c', '-std=c89',
                        '-ivfsoverlay', t + '/overlay', *opts, src], capture_output=True)
sys.stderr.buffer.write(p.stderr)
started = False
with open(out, 'wb') as o:
    for l in p.stdout.split(b'\n')[:-1]:
        m = re.match(rb'# (\d+) "([^"]*)"(.*)', l)
        if m:           # the markers without flags, and nothing before the source
            started = started or m[2] == src.encode() and m[3].endswith(b'2')
            l = b'# %s "%s"' % (m[1], m[2])
        if started:
            o.write(l + b'\n')
sys.exit(p.returncode)
