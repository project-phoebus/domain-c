/* A macro's argument inside quotes, as SR10.2's /usr/lib/cpp puts it there
   (cpp.py). What the HOST part expects is what Apollo's cc 6.9 compiled. */
#ifndef HOST
extern int printf();
#define S(x) "<x>"
#define TWO(a,b) "[a-b]"
#define N(x) S(x)
#define V 42
#define W(ab) "ab abc a_ab ab1 cab ab.ab %ab 1ab"
#define A3(x) "x\x\\x %x"
#define NL(n) "n=%d\n"
#define CM(x) "x /* x */ y" /* "x" */
#define CH(x) 'x'
#define CE(n) '\n'
#define SQ(x) "it's x"
#define DQ(x) '"' + "x"[0]
#define EMP(x) "[x]"
#define CON(x) "x " "x"
#define SPC( p , q ) "p.q"
#define MA(x) "a\"x\"b"
#define JOIN(x) "one x \
two x"
#define IOR(x,y,t) ((sizeof(t)<<16)|('x'<<8)|y)
#define GETP IOR(t, 8, int)
#define CTRL(c) ('c'&037)
#define ASSERT(EX) if (EX) ; else fail("EX", __LINE__)
char *s[] = {
  S(a),
  S( a ),
  S(a  ==   b),
  S(a /* note */ == b),
  S(a/**/b),
  S(V),
  N(V),
  N(a  +  V),
  TWO( p , q r ),
  TWO(p,q),
  W(zz),
  S(f(a, b)),
  S('c'),
  S(),
  S(	tab	x	),
  A3(q),
  NL(5),
  CM(k),
  SQ(k),
  CON(k),
  SPC(1, 2),
  MA(q),
  S(a->b[3]),
  S(a\
 b),
  N( z ),
  TWO(N(1),V),
  S((a,b)),
  "S(x)",
  S (q),
  S(x),
  TWO(b,a),
  S(1.5e3),
  S(a&&!b),
  JOIN(9), "S(x) x" };
int c[] = {
  CH(i),
  CH( i),
  CH(ab),
  CH(1),
  CE(5),
  CH(V),
  GETP, CTRL(c), IOR(V, 1, char) };
#else
#include <stdio.h>
#define ASSERT(EX) if (EX) ; else fail(#EX, __LINE__)
char *s[] = {
  "<a>",
  "< a >",
  "<a  ==   b>",
  "<a  == b>",
  "<ab>",
  "<V>",
  "<V>",
  "<a  +  V>",
  "[ p - q r ]",
  "[p-q]",
  "zz abc a_ab ab1 cab zz.zz %zz 1ab",
  "<f(a, b)>",
  "<'c'>",
  "<>",
  "<\011tab\011x\011>",
  "qq\134q %q",
  "5=%d\005",
  "k /* k */ y",
  "it's k",
  "k k",
  "1. 2",
  "a\042q\042b",
  "<a->b[3]>",
  "<a b>",
  "< z >",
  "[N(1)-V]",
  "<(a,b)>",
  "S(x)",
  "<q>",
  "<x>",
  "[b-a]",
  "<1.5e3>",
  "<a&&!b>",
  "one 9 two 9", "S(x) x" };
int c[] = {
  105,
  8297,
  24930,
  49,
  5,
  86,
  (4<<16)|('t'<<8)|8, 3, (1<<16)|('V'<<8)|1 };
#endif
int fail(char *t, int l) { printf("%d: %s\n", l, t); return 0; }
int test_main() { int i, a = 1, b = 2; for (i = 0; i < sizeof s / sizeof *s; i++) printf("%d %s\n", i, s[i]);
  for (i = 0; i < sizeof c / sizeof *c; i++) printf("%d %x\n", i, c[i]);
#line 100
  ASSERT(a == b);
  ASSERT(a != b); ASSERT(f(a, b)
    && a);
  ASSERT(b < a); return 0; }
int f(int a, int b) { return a - a; }
