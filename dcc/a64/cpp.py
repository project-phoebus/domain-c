#!/usr/bin/env python3
"""cpp.py INPUT OUTPUT options - the preprocessor for dcc64, called as
Apollo's: clang's, with /sys/ins from $DCC_ROOT.  Apollo's inserts have
`#eject', and some a 32-byte stream header, that clang does not take.

Nor does it take cc's own directives (OWN).  When it refuses one, the file
is read again from a copy in which they are pragmas, which clang passes on,
and they are put back in what it wrote.  So those in a part that #if leaves
out stay out."""
import json, os, re, subprocess, sys, tempfile

OWN = re.compile(rb'(?m)^[ \t]*#[ \t]*(section|module|systype|list|nolist|debug|inhibit|backstop|apollo_bit|apollo)\b')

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
    roots = [{'type': 'directory-remap', 'name': '/sys/ins', 'external-contents': t}]
    copied = set()
    while True:
        json.dump({'version': 0, 'roots': roots}, open(t + '/overlay', 'w'))
        p = subprocess.run(['/usr/bin/clang', '-E', '-undef', '-nostdinc', '-w', '-x', 'c', '-std=c89', '-ferror-limit=0',
                            '-ivfsoverlay', t + '/overlay', *opts, src], capture_output=True)
        refused = {os.path.abspath(os.fsdecode(f)) for f, d in
                   re.findall(rb'(?m)^(.+?):\d+:\d+: error: invalid preprocessing directive.*\n.*\|(.*)', p.stderr)
                   if OWN.match(d.lstrip())} - copied
        if not refused:
            break
        for f in sorted(refused):
            copied.add(f)
            d = OWN.sub(rb'#pragma dcc_\1', open(f, 'rb').read())
            if os.path.dirname(f) == os.path.abspath(t):
                open(f, 'wb').write(d)
                continue
            c = '%s/copy.%d' % (t, len(copied))
            open(c, 'wb').write(d)
            roots.append({'type': 'file', 'name': f, 'external-contents': c, 'use-external-name': False})
sys.stderr.buffer.write(p.stderr)
started = False
with open(out, 'wb') as o:
    for l in p.stdout.split(b'\n')[:-1]:
        m = re.match(rb'# (\d+) "([^"]*)"(.*)', l)
        if m:           # the markers without flags, and nothing before the source
            started = started or m[2] == src.encode() and m[3].endswith(b'2')
            l = b'# %s "%s"' % (m[1], m[2])
        l = re.sub(rb'^#pragma dcc_', b'#', l)
        if started:
            o.write(l + b'\n')
sys.exit(p.returncode)
