"""returns.py - for dcc64 -returns: the functions that are not void and can end
without a return value.

It reads the compiler's listing of its trees (-tree af -opt 0).  There a
function has one RETURN statement, and `return x' is an assignment to the
variable with the function's name.  A path from the start to RETURN that
passes no such assignment is what is looked for.  Conditions are not
evaluated.  A call of a routine that does not come back ends a path: those
of STOPS, and the file's own functions whose end cannot be reached."""
import re

STOPS = {'exit', '_exit', 'abort', 'longjmp', '_longjmp', 'siglongjmp', 'pgm_$exit', 'pfm_$signal'}


class Function:
    def __init__(self, name):
        self.name, self.line, self.file = name, 0, ''
        self.value = self.returns = False   # not void; has an assignment
        self.code = []      # ('label', L), ('go', L), ('if', L), ('value',), ('call', name), ('end',)


def read(text):
    """The functions, and {name: the lines that use its value}."""
    functions, uses, f, file, line = [], {}, None, '', 0
    # A line of an included file is in [ ], and its number is negative.
    for part in re.split(r'\n[ \t]*\n', text):
        part = part.replace('compiler_generated_stmt \n', '')
        for m in re.finditer(r'^ [(\[]\d+[)\]] #(?: *line)? *\d+ "([^"]*)"', part, re.M):
            file = m[1]
        part = re.sub(r'^ [(\[]\d+[)\]][^\n]*\n?', '', part, flags=re.M).strip('\n')
        rows = part.split('\n')
        m = re.match(r'(?:s\w+|(:\S+)\s*): (?:\[([^\]]*)\] ?)?(.*)', rows[0])
        if not m:
            continue
        n = re.search(r'ln=-?(\d+)', m[2] or '')
        if n:
            line = int(n[1])
        what = m[3]
        b = re.match(r'BLOCK_ENTRY (.*)\(func\)', what)
        if b:
            f = Function(b[1])
            f.file, f.line = file, int(re.search(r'line nr -?(\d+)', part)[1])
            f.value = any(re.match(r'\s+\d+ [0-9A-F]{8}  ' + re.escape(f.name) + r'(?:\s|\w+_vat\s)', r) for r in rows)
            functions.append(f)
            continue
        if f is None:
            continue
        if m[1]:
            f.code.append(('label', m[1]))
            continue
        # the calls: `cc' nodes name what FUNC_CALL nodes call
        tree = {}
        for r in rows[1:]:
            k = re.match(r'\s+(\w+): (.*)', r)
            if k:
                tree[k[1]] = k[2]
        top = re.match(r'EVAL (\w+)\s*$', what)
        for k, r in tree.items():
            c = re.match(r'\w*CALL .*?\] (cc\w+|[^\s,(]+\(func\))', r)
            if not c or r.startswith('CC_CALL'):
                continue
            to = tree.get(c[1], 'CC_CALL ' + c[1])
            to = re.match(r'CC_CALL (.*)\(func\)', to)
            if to:
                f.code.append(('call', to[1]))
                if not (top and top[1] == k and 'uc=' not in r):
                    uses.setdefault(to[1], set()).add(line)
        b = re.match(r'([TF]?)BRANCH (:\S+)', what)
        a = re.match(r'.*?ASSIGN (?:aux)?\[[^\]]*\] (.*?) :=', what)
        if b:
            f.code.append(('if' if b[1] else 'go', b[2]))
        elif a:
            to = a[1]
            if to in tree:
                to = tree[to]
            if to.split('] ')[-1].startswith(f.name + '(varn)'):
                f.code.append(('value',))
                f.returns = True
        elif re.match(r'RETURN\b', what):
            f.code.append(('end',))
        elif re.search(r':[A-Z]\$\d+', what):
            for l in re.findall(r':[A-Z]\$\d+', part):  # a table of labels
                f.code.append(('if', l))
    return functions, uses


def ends(f, stops, value_ends):
    """Can f's RETURN be reached (without a value, if value_ends)?"""
    at = {c[1]: i for i, c in enumerate(f.code) if c[0] == 'label'}
    todo, seen = [0], set()
    while todo:
        i = todo.pop()
        while i < len(f.code) and i not in seen:
            seen.add(i)
            c = f.code[i]
            if c[0] == 'end':
                return True
            if c[0] == 'go':
                i = at[c[1]]
                continue
            if c[0] == 'if':
                todo.append(at[c[1]])
            elif c[0] == 'value' and value_ends or c[0] == 'call' and c[1] in stops:
                break
            i += 1
    return False


def report(text, name):
    functions, uses = read(text)
    stops = set(STOPS)
    while True:
        more = {f.name for f in functions if f.name not in stops and not ends(f, stops, False)}
        if not more:
            break
        stops |= more
    out = []
    for f in functions:
        if f.value and ends(f, stops, True):
            u = sorted(uses.get(f.name, ()))
            out.append('%s:%d: %s: can end without a return value; %s; %s' % (
                f.file or name, f.line, f.name,
                'returns one elsewhere' if f.returns else 'never returns one',
                'its value is used at line ' + ', '.join(map(str, u)) if u else 'its value is not used in this file'))
    return out
