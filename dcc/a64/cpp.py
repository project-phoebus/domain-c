#!/usr/bin/env python3
"""cpp.py INPUT OUTPUT options - the preprocessor for dcc64, called as
Apollo's: clang's, with /sys/ins from $DCC_ROOT.  Apollo's inserts have
`#eject', and some a 32-byte stream header, that clang does not take.

Nor does it take cc's own directives (OWN).  When it refuses one, the file
is read again from a copy in which they are pragmas, which clang passes on,
and they are put back in what it wrote.  So those in a part that #if leaves
out stay out.

SR10.2's /usr/lib/cpp puts a macro's argument inside quotes too: 'x', "x",
even the n of '\\n' for a parameter n.  The argument goes there as written,
with its blanks, without its comments and not expanded, also when a second
macro hands it on.  clang does not, so files that have such macros are read
again from copies (class Quotes), and the constants are put together here."""
import json, os, re, subprocess, sys, tempfile

OWN = re.compile(rb'(?m)^[ \t]*#[ \t]*(section|module|systype|list|nolist|debug|inhibit|backstop|apollo_bit|apollo)\b')

WORD = rb'[A-Za-z0-9_$]+'
LITERAL = rb'"(?:\\[^\n]|[^"\\\n])*"|\'(?:\\[^\n]|[^\'\\\n])*\''
COMMENT = rb'/\*(?:[^*]|\*(?!/))*(?:\*/|\Z)'
TOKEN = re.compile(rb'(' + COMMENT + rb')|(' + LITERAL + rb')|(' + WORD + rb')|([ \t]+)|(.)', re.S)
DEFINE = re.compile(rb'(?m)^([ \t]*#[ \t]*define[ \t]+)(\w+)\(([\w \t,]*)\)((?:\\\r?\n|[^\n])*)')


class Quotes:
    """The macros with a parameter inside a constant (names), and those that
    hand a parameter to one of them.  In the copies

        #define F(x, y) g("a x", y)     is  g(__dcc_q22__(__dcc_p_6120__ #x), y)
        #define G(z) F(z, 1)            is  G(z, ...) F(z##__VA_ARGS__, 1)

    the second as only a parameter beside ## is not expanded first; what is
    behind it is empty.  Blanks that # would lose are the empty macros
    __dcc_b_HEX__ in the arguments."""

    def __init__(self):
        self.names, self.blanks = set(), set()

    def find(self, texts):
        """Adds the names from all files."""
        defines = [(m[2], self.params(m), re.sub(rb'\\\r?\n', b'', m[4])) for d in texts for m in DEFINE.finditer(d)]
        while True:
            n = len(self.names)
            for name, params, body in defines:
                if name in self.names or not params:
                    continue
                if any(t[2] and set(re.findall(WORD, t[2])) & params for t in TOKEN.finditer(body)) or \
                   any(set(re.findall(WORD, body[a:b])) & params for a, b in self.calls(body)):
                    self.names.add(name)
            if n == len(self.names):
                return

    @staticmethod
    def params(m):
        return set(re.findall(WORD, m[3]))

    def calls(self, d):
        """The extents between the parentheses of calls of the names."""
        t = [m for m in TOKEN.finditer(d)]
        k = 0
        while k < len(t):
            if t[k][3] in self.names:
                i = k + 1
                while i < len(t) and (t[i][4] or t[i][1] or t[i][0] in (b'\n', b'\r', b'\\')):
                    i += 1
                if i < len(t) and t[i][0] == b'(':
                    depth, j = 0, i
                    while j < len(t):
                        if t[j][0] == b'(':
                            depth += 1
                        elif t[j][0] == b')':
                            depth -= 1
                            if depth == 0:
                                break
                        elif t[j][0] == b'#' and re.search(rb'\n[ \t]*\Z', d[:t[j].start()][-80:]):
                            j = len(t)          # a directive: not a call
                        j += 1
                    if j < len(t):
                        yield t[i].end(), t[j].start()
                        k = j
            k += 1

    def keep_blanks(self, a):
        """Arguments a with their blanks as # leaves them."""
        t = [[m[0], 'blank' if m[1] or m[4] else 'x'] for m in TOKEN.finditer(a)]
        r, k, depth, first = [], 0, 0, True
        while k < len(t):
            if t[k][1] == 'x':
                x = t[k][0]
                r.append(x)
                depth += (x == b'(') - (x == b')')
                first = x == b',' and depth == 0
                k += 1
                continue
            i, run, has = k, b'', False
            while i < len(t) and t[i][1] == 'blank':
                if t[i][0][:2] == b'/*':
                    has = True
                    if b'\n' in t[i][0]:
                        break
                else:
                    run += t[i][0]
                i += 1
            if i < len(t) and t[i][1] == 'blank':      # a comment of more lines stays
                r.append(run + t[i][0])
                k = i + 1
                continue
            last = i == len(t) or t[i][0] == b',' and depth == 0
            if i < len(t) and t[i][0] in b'\r\n' or r and r[-1] in (b'\n', b'\\'):
                r.append(run)
            elif run == b' ' and not has and not first and not last:
                r.append(run)
            else:
                b = b'__dcc_b_' + run.hex().encode() + b'__'
                self.blanks.add(b)
                r.append(b' ' + b + b' ')
            k = i
        return b''.join(r)

    def body(self, m):
        name, params, body = m[2], self.params(m), re.sub(rb'\\\r?\n', b'', m[4])
        more, ends = False, [0]
        out = b''
        for a, b in self.calls(body):
            inside = b''
            t = [x for x in TOKEN.finditer(body[a:b])]
            for i, x in enumerate(t):
                inside += x[0]
                near = b''.join(y[0] for y in t[max(0, i - 3):i])[-3:].strip() + b' ' + \
                    b''.join(y[0] for y in t[i + 1:i + 4])[:3].strip()
                if x[3] in params and b'#' not in near:
                    inside += b'##__VA_ARGS__'
                    more = True
            out += self.constants(body[ends[-1]:a], params) + self.constants(self.keep_blanks(inside), params)
            ends.append(b)
        out += self.constants(body[ends[-1]:], params)
        p = b', '.join(re.findall(WORD, m[3])) + (b', ...' if more else b'')
        return m[1] + name + b'(' + p + b')' + out + b'\n' * m[4].count(b'\n')

    @staticmethod
    def constants(d, params):
        def one(m):
            if not m[2] or not set(re.findall(WORD, m[2])) & params:
                return m[0]
            r = []
            for w in re.findall(WORD + rb'|[^A-Za-z0-9_$]+', m[2][1:-1]):
                r.append(b'#' + w if w in params else b'__dcc_p_' + w.hex().encode() + b'__')
            return b' __dcc_q%x__(' % m[2][0] + b' '.join(r) + b') '
        return TOKEN.sub(one, d)

    def copy(self, d):
        """Text d of a file with the macros and their calls rewritten."""
        out, at = b'', 0
        for m in [*DEFINE.finditer(d), None]:
            part = d[at:m.start() if m else len(d)]
            k = 0
            for a, b in self.calls(part):
                out += part[k:a] + self.keep_blanks(part[a:b])
                k = b
            out += part[k:]
            if m:
                out += self.body(m) if m[2] in self.names else m[0]
                at = m.end()
        return out

    @staticmethod
    def finish(d):
        """What clang wrote, with the constants put together."""
        def blanks(s):
            return re.sub(rb' ?__dcc_b_([0-9a-f]*)__ ?', lambda m: bytes.fromhex(m[1].decode()), s)

        def one(m):
            q = bytes([int(m[1], 16)])
            r = b''
            for p, s in re.findall(rb'__dcc_p_([0-9a-f]*)__|"((?:\\.|[^"\\])*)"', m[2]):
                if p:
                    r += bytes.fromhex(p.decode())
                else:
                    s, raw = blanks(s), re.sub(rb'\\(["\\])', rb'\1', blanks(s))
                    r += s if q in raw and q == b'"' else raw
            return q + r + q
        d = re.sub(rb'__dcc_q(2[27])__\(((?:\s*(?:__dcc_p_[0-9a-f]*__|"(?:\\.|[^"\\])*"))*)\s*\)', one, d)
        return blanks(d)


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
    texts, own, copies, place, quotes = {}, set(), {}, {}, Quotes()
    while True:
        json.dump({'version': 0, 'roots': roots}, open(t + '/overlay', 'w'))
        p = subprocess.run(['/usr/bin/clang', '-E', '-undef', '-nostdinc', '-w', '-x', 'c', '-std=c89', '-ferror-limit=0',
                            '-ivfsoverlay', t + '/overlay', *['-D%s=' % b.decode() for b in sorted(quotes.blanks)],
                            *opts, src], capture_output=True)
        refused = {os.path.abspath(os.fsdecode(f)) for f, d in
                   re.findall(rb'(?m)^(.+?):\d+:\d+: error: invalid preprocessing directive.*\n.*\|(.*)', p.stderr)
                   if OWN.match(d.lstrip())} - own
        own |= refused
        for f in {src, *(os.fsdecode(f) for f in re.findall(rb'(?m)^# \d+ "([^"<][^"]*)"', p.stdout))}:
            f = os.path.abspath(f)
            if f not in texts and os.path.isfile(f):
                texts[f] = open(f, 'rb').read()
        quotes.find(texts.values())
        again = False
        for f in sorted(texts):
            d = quotes.copy(texts[f]) if quotes.names else texts[f]
            if f in own:
                d = OWN.sub(rb'#pragma dcc_\1', d)
            if d == copies.get(f, texts[f]):
                copies[f] = d
                continue
            again = True
            copies[f] = d
            if os.path.dirname(f) == os.path.abspath(t):
                open(f, 'wb').write(d)
                continue
            if f not in place:
                place[f] = '%s/copy.%d' % (t, len(place))
                roots.append({'type': 'file', 'name': f, 'external-contents': place[f], 'use-external-name': False})
            open(place[f], 'wb').write(d)
        if not again:
            break
sys.stderr.buffer.write(p.stderr)
text = quotes.finish(p.stdout)
if b'__dcc_' in text:
    sys.exit('cpp.py: a macro with an argument inside quotes is used in a way that is not known here')
started = False
with open(out, 'wb') as o:
    for l in text.split(b'\n')[:-1]:
        m = re.match(rb'# (\d+) "([^"]*)"(.*)', l)
        if m:           # the markers without flags, and nothing before the source
            started = started or m[2] == src.encode() and m[3].endswith(b'2')
            l = b'# %s "%s"' % (m[1], m[2])
        l = re.sub(rb'^#pragma dcc_', b'#', l)
        if started:
            o.write(l + b'\n')
sys.exit(p.returncode)
