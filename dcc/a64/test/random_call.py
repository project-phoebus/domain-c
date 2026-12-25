"""random_call.py SEED - a C program with random calls, for run.py --calls.

Each argument list goes to four callees: with a prototype; without one to a
function that has its arguments in registers; without one to a function that
ends in `...', which has them in the block; and to that one with its heading
known. All print what they got."""
import random, sys

HEAD = '''#ifndef HOST
extern int printf();
typedef char *va_list;
#define va_start(v, last) (v = (char *)(&last + 1))
#define va_arg(v, t) (*(t *)((v += sizeof(t)) - sizeof(t)))
#define va_end(v)
#else
#include <stdarg.h>
#endif
'''
SIZES = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 15, 16, 17, 20, 24, 40, 256, 300]


def main(seed):
    R = random.Random(seed)
    o = [HEAD]
    types = {'int': 'int', 'dbl': 'double', 'ptr': 'char *', 'lng': 'unsigned'}
    for n in SIZES:
        o.append('typedef struct { char c[%d]; } c%d;' % (n, n))
        types['c%d' % n] = 'c%d' % n
    more = {'st': 'struct { int all; }', 'un': 'union { int i; short s[2]; char c[4]; }', 'ss': 'struct { short a, b; }',
            'uid': 'struct { int hi, lo; }', 'f1': 'struct { float x; }', 'f2': 'struct { float x, y; }',
            'f4': 'struct { float x[4]; }', 'd1': 'struct { double x; }', 'd3': 'struct { double x[3]; }',
            'mx': 'struct { int i; double d; }', 'bf': 'struct { unsigned a : 5, b : 11, c : 16; }'}
    for k, v in more.items():
        o.append('typedef %s %s;' % (v, k))
        types[k] = k
    small = ['int', 'ptr', 'lng', 'st', 'un', 'ss', 'c4', 'dbl', 'bf']

    def show(t, x):
        if t in ('int', 'lng'):
            return 'printf(" %%d", (int)%s);' % x
        if t == 'dbl':
            return 'printf(" d%%d", (int)(%s * 4));' % x
        if t == 'ptr':
            return 'printf(" %%c", *%s);' % x
        if t[0] == 'c' and t[1:].isdigit():
            n = int(t[1:])
            return '{ int q, h = 0; for (q = 0; q < %d; q++) h = h * 31 + %s.c[q]; printf(" c%%d", h); }' % (n, x)
        f = {'st': ['all'], 'un': ['i'], 'ss': ['a', 'b'], 'uid': ['hi', 'lo'], 'f1': ['x'], 'f2': ['x', 'y'],
             'f4': ['x[0]', 'x[3]'], 'd1': ['x'], 'd3': ['x[0]', 'x[1]', 'x[2]'], 'mx': ['i', 'd'],
             'bf': ['a', 'b', 'c']}[t]
        return ''.join('printf(" %%d", (int)(%s.%s * 2));' % (x, y) for y in f)

    def fill(t, x, k):
        if t in ('int', 'lng'):
            return '%s = %d;' % (x, k * 7919 - 30000)
        if t == 'dbl':
            return '%s = %d.25;' % (x, k)
        if t == 'ptr':
            return '%s = "%c";' % (x, 97 + k % 26)
        if t[0] == 'c' and t[1:].isdigit():
            return '{ int q; for (q = 0; q < %s; q++) %s.c[q] = q * 5 + %d; }' % (t[1:], x, k % 100)
        f = {'st': ['all = %d'], 'un': ['i = %d'], 'ss': ['a = %d', 'b = -%d'], 'uid': ['hi = %d', 'lo = -%d'],
             'f1': ['x = %d'], 'f2': ['x = %d', 'y = -%d'], 'f4': ['x[0] = %d', 'x[1] = 1 + %d', 'x[2] = 2 + %d', 'x[3] = -%d'],
             'd1': ['x = %d'], 'd3': ['x[0] = %d', 'x[1] = -%d', 'x[2] = 3 + %d'], 'mx': ['i = %d', 'd = -%d'],
             'bf': ['a = %d & 31', 'b = %d', 'c = 9 * %d']}[t]
        return ' '.join('%s.%s;' % (x, y % (k % 1000)) for y in f)

    for t in types:                             # each type as a result, and by a pointer
        o.append('%s g_%s[3]; %s v_%s(k) { return g_%s[k]; } %s *p_%s = g_%s;' % (
            types[t], t, types[t], t, t, types[t], t, t))
    calls = []
    for f in range(12):
        n = R.randint(1, R.choice([3, 6, 9, 13]))
        a = [R.choice(small if R.random() < .6 else list(types)) for _ in range(n)]
        P = ', '.join('%s a%d' % (types[t], i) for i, t in enumerate(a))
        body = ' '.join(show(t, 'a%d' % i) for i, t in enumerate(a)) + ' printf("\\n"); return k + 1; }'
        o.append('int n%d(int k, %s) { printf("n%d %%d", k); %s' % (f, P, f, body))
        o.append('#ifdef HOST\nint o%d(int k, %s)\n#else\nint o%d(k, %s) int k; %s;\n#endif\n{ printf("o%d %%d", k); %s' % (
            f, P, f, ', '.join('a%d' % i for i in range(n)), '; '.join('%s a%d' % (types[t], i) for i, t in enumerate(a)), f, body))
        o.append('int l%d(int k, ...) { va_list v; va_start(v, k); printf("l%d %%d", k); %s va_end(v); printf("\\n"); return k + 1; }' % (
            f, f, ' '.join('{ %s x; x = va_arg(v, %s); %s }' % (types[t], types[t], show(t, 'x')) for t in a)))
        o.append('#ifdef HOST\ntypedef int (*to%d)(int, %s); typedef int (*tl%d)(int, ...);\n#else\n'
                 'typedef int (*to%d)(); typedef int (*tl%d)();\n#endif' % (f, P, f, f, f))
        calls.append(a)
    for f, a in enumerate(calls):
        o.append('int t%d(z) { %s int k = %d; to%d fo = (to%d)o%d; tl%d fl = (tl%d)l%d;' % (
            f, ' '.join('%s x%d;' % (types[t], i) for i, t in enumerate(a)), f, f, f, f, f, f, f))
        o.append('  ' + ' '.join(fill(t, 'x%d' % i, i * 3 + f + 1) for i, t in enumerate(a)))
        for _ in range(3):
            x = [R.choice(['x%d' % i, 'x%d' % i, 'g_%s[%d]' % (t, R.randrange(3)), 'v_%s(%d)' % (t, R.randrange(3)),
                           'p_%s[z]' % t, '*p_%s' % t] + ({'int': ['77', 'k * 3', '-1'], 'dbl': ['2.5', 'x%d * 2' % i],
                           'ptr': ['"t"']}.get(t, []))) for i, t in enumerate(a)]
            k = R.choice(['k', '5', 'n%d(k, %s)' % (f, ', '.join(x))])
            for c in ('n%d' % f, '(*fo)', '(*fl)', 'l%d' % f):
                o.append('  k += %s(%s, %s);' % (c, k, ', '.join(x)))
        o.append('  return k; }')
    o.append('int test_main() { int k;')
    k = 0
    for t in types:
        for i in range(3):
            k += 1
            o.append('  ' + fill(t, 'g_%s[%d]' % (t, i), k))
    o.append(' '.join('printf("%%d\\n", t%d(%d));' % (f, f % 3) for f in range(len(calls))) + ' return 0; }')
    return '\n'.join(o) + '\n'


if __name__ == '__main__':
    print(main(int(sys.argv[1])))
