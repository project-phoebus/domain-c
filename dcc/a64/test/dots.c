/* Calls under a heading that ends in `...'.  The routine may read the block, or
   be defined with plain arguments, as sys5.3's <fcntl.h> and clib have open: the
   registers have the arguments too (4.3).  The plain ones are under other names,
   as one file cannot have both headings. */
#ifndef HOST
extern int printf();
int plain3(char *, int, ...); double plain_d(int, ...); int plain12(int, ...); int plain_f(short, char, ...);
struct s3 { int a, b, c; }; struct s3 plain_s(int, ...); int plain_t(int, ...); struct one { int v; };
#else
#include <stdio.h>
#define plain3 plain3_
#define plain_d plain_d_
#define plain12 plain12_
#define plain_f plain_f_
#define plain_s plain_s_
#define plain_t plain_t_
struct s3 { int a, b, c; }; struct one { int v; };
#endif
int plain3_(p, a, b) char *p; int a, b; { return p[0] * 10000 + a * 100 + b; }
double plain_d_(n, x, m, y) int n, m; double x, y; { return n + x * 2 + m * 3 + y * 5; }
int plain12_(a, b, c, d, e, f, g, h, i, j, k, l) int a, b, c, d, e, f, g, h, i, j, k, l; { return a + 2*b + 3*c + 4*d + 5*e + 6*f + 7*g + 8*h + 9*i + 10*j + 11*k + 12*l; }
int plain_f_(short a, char b, int c) { return a * 100 + b * 10 + c; }
struct s3 plain_s_(a, b, c) int a, b, c; { struct s3 r; r.a = c; r.b = b; r.c = a; return r; }
int plain_t_(n, t, u, m) int n, m; struct s3 t; struct one u; { return n + t.a * 2 + t.b * 3 + t.c * 5 + u.v * 7 + m * 11; }
int two(x) int x; { return x * 2; }
int sum(int n, ...) { int *p = &n + 1, t = 0; 
#ifndef HOST
  while (n--) t = t * 3 + *p++;
#else
  __builtin_va_list l; __builtin_va_start(l, n); while (n--) t = t * 3 + __builtin_va_arg(l, int);
#endif
  return t; }
int test_main() { struct s3 t, r; struct one u; char *p = "k"; int i = 5; short s = -7; char c = 3; float f = 1.5; int (*q)(int, ...) = sum;
  t.a = 11; t.b = -12; t.c = 13; u.v = 17;
  printf("%d %d %d\n", plain3(p, 0, 0666), plain3(p, i, c), plain3("z", two(i), two(two(i))) - plain3(p, s, c));
  printf("%d %d\n", (int)(plain_d(i, 2.5, s, f) * 8), (int)(plain_d(two(1), f * 2, two(3), 0.25) * 8));
  printf("%d %d\n", plain12(1, i, s, c, 5, 6, two(7), 8, 9, 10, i * 11, two(12)), plain12(1, 2, 3, 4, 5, 6, 7, 8, 9, s, c, i));
  printf("%d %d\n", plain_f(s, c, i), plain_f(two(4), 5, two(6)));
  r = plain_s(1, i, s); printf("%d %d %d\n", r.a, r.b, r.c); printf("%d %d\n", plain_t(i, t, u, s), plain_t(two(i), t, u, two(9)));
  printf("%d %d %d\n", sum(3, i, s, c), sum(0), q(4, 1, two(2), 3, s)); return 0; }
