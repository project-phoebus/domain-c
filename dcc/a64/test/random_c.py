#!/usr/bin/env python3
"""random_c.py SEED - a C program of random expressions and assignments
without undefined results, for run.py (`run.py --random N')."""
import random, sys

VARS = ['c', 'uc', 's', 'us', 'i', 'j', 'u', 'gc', 'gus', 'gi', 'gu', 'st', 'a[%s & 7]', 'b[%s & 3]',
        'p->x', 'p->y', 'r.z', 'r.f', 'r.g', '*q', 'd', 'e']
HEAD = """#ifndef HOST
extern int printf();
#endif
struct r { short x; int y; unsigned char z; unsigned f:5, g:7; unsigned h:6; };
char gc = 3; unsigned short gus = 60000; int gi = -7; unsigned gu = 4000000000u; static short st = 12;
int fi(a, b) { return a - b; }
short fs(x, y) short x; char y; { return x ^ y; }
"""


def main(seed):
    R = random.Random(seed)

    def var(n):
        """A value.  Apollo's C makes `unsigned' of a short unsigned operand,
        clang `int': `int' is said here.  (Unsigned it would also meet a
        fault of cc 6.9: (7 - uc) * (3 - uc) is one `mulu.w' of the low
        halves, and dcc's trees say so for every machine.)"""
        v = R.choice(VARS)
        if v in ('uc', 'us', 'gus', 'r.z', 'r.f', 'r.g'):
            return '((int)%s)' % v
        return v % expr(n - 1) if '%' in v else v

    def expr(n):
        if n <= 0 or R.random() < .15:
            return R.choice([var(0), var(0), str(R.randint(0, 9)), str(R.randint(-40000, 40000)), '0x%x' % R.getrandbits(31)])
        k = R.randrange(17)
        x = lambda: expr(n - 1)
        if k < 5: return '(%s %s %s)' % (x(), R.choice('+-*&|^'), x())
        if k == 5: return '(%s %s (int)(%s & 15))' % (x(), R.choice(['<<', '>>']), x())
        if k == 6: return '(%s %s ((%s & 1023) + 1))' % (x(), R.choice('/%'), x())
        if k < 9: return '(%s %s %s)' % (x(), R.choice(['<', '>', '<=', '>=', '==', '!=']), x())
        if k == 9: return '(%s %s %s)' % (x(), R.choice(['&&', '||']), x())
        if k == 10: return '(%s ? %s : %s)' % (x(), x(), x())
        if k == 11: return '(%s%s)' % (R.choice('~!') if R.random() < .7 else '- ', x())
        if k == 12:     # not (unsigned short): cc 6.9 can extend that with the sign
            return R.choice(['((char)%s)', '(%s & 0xff)', '((short)%s)', '(%s & 0xffff)', '((int)%s)', '((unsigned)%s)']) % x()
        if k == 13: return '%s(%s, %s)' % (R.choice(['fi', 'fs']), x(), x())
        if k == 14: return '((int)((%s & 0xffff) * 0.5) + (%s < 1.5))' % (x(), x())
        return var(n)
    out = [HEAD]
    for f in range(6):
        out.append('int f%d(i, j) { char c = i; unsigned char uc = j; short s = i * 3; unsigned short us = j * 5;\n'
                   '  unsigned u = i ^ j; int a[8], b[4], k; struct r r, *p = &r; int *q = &a[2]; char d = 7; int e = 1;\n'
                   '  for (k = 0; k < 8; k++) a[k] = k * i; for (k = 0; k < 4; k++) b[k] = j - k;\n'
                   '  r.x = i; r.y = j; r.z = 200; r.f = 21; r.g = 99; r.h = 61;' % f)
        for _ in range(12):
            k = R.randrange(10)
            v = R.choice([w for w in VARS if '%' not in w])
            # Through an int: cc 6.9 makes the target the temporary of !, && and ?:,
            # and reads it at the wrong width if it is not one (dcc/README.md).
            if k < 4: out.append('  { int t = %s; %s = t; }' % (expr(3), v))
            elif k < 7: out.append('  %s %s= %s;' % (v, R.choice('+-*&|^'), expr(2)))
            elif k == 7: out.append('  { int t; if (%s) t = %s; else t = %s; %s = t; }' % (expr(3), expr(2), expr(1), v))
            elif k == 8: out.append('  %s %s= (int)(%s & 7);' % (v, R.choice(['<<', '>>']), expr(1)))
            else: out.append('  { int t%d = %s%s; %s = t%d + e; }' % (_, v, R.choice(['++', '--']), v, _))
        out.append('  printf("%d %d %d %d %d %d %u %d %d\\n", c, uc, s, us, i, j, u, d, e);\n'
                   '  printf("%d %d %d %u %d\\n", gc, gus, gi, gu, st);\n'
                   '  printf("%d %d %d %d %d %d\\n", r.x, r.y, r.z, r.f, r.g, r.h);\n'
                   '  for (k = 0; k < 8; k++) printf("%d ", a[k] + b[k & 3]); printf("\\n"); return i; }')
    out.append('int test_main() { int k; for (k = -2; k < 3; k++) { ' +
               ' '.join('f%d(k * %d, %d - k);' % (f, R.randint(1, 99999), R.randint(-99, 70000)) for f in range(6)) + ' } return 0; }')
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print(main(int(sys.argv[1])), end='')
