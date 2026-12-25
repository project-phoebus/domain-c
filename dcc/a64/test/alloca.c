/* alloca: room in the caller's frame until it returns, in a loop, in the
   arguments of another call, with setjmp, in a list function, in a far frame. */
#ifndef HOST
extern int printf(); int setjmp(); void longjmp(); extern char *alloca();
#define Z(n) alloca(n)
typedef char *va_list;
#define va_start(v, last) (v = (char *)(&last + 1))
#define va_arg(v, t) (*(t *)((v += sizeof(t)) - sizeof(t)))
#else
#include <setjmp.h>
#include <stdarg.h>
#define alloca __builtin_alloca
#define Z(n) ((n) ? alloca(n) : 0)
#endif
int buf[100]; struct s { int a[9]; }; struct s4 { int all; }; int calls;
int other(int n) { int a[40], i, t = 0; for (i = 0; i < 40; i++) a[i] = n + i; for (i = 0; i < 40; i++) t += a[i]; return t; }
int f(n) int n; { register char *p = alloca(n); register int i; for (i = 0; i < n; i++) p[i] = i; other(n); for (i = 0; i < n; i++) if (p[i] != (char)i) return 0; return 1; }
int loop(int n) { char *p[20]; int i, j, t = 0, x = 7; double d = 1.5;
  for (i = 0; i < n; i++) { p[i] = alloca(i * 3 + 1); if ((long)p[i] & 15) return -1; for (j = 0; j <= i * 3; j++) p[i][j] = i + j; d += x; }
  for (i = 0; i < n; i++) { other(i); for (j = 0; j <= i * 3; j++) t = t * 3 + p[i][j]; } return t + (int)d * x; }
int many(int a, int b, int c, int d, int e, int f, int g, int h, int i, char *p, double x, struct s s, int k, char *q) {
  calls++; return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h + 9 * i + 10 * p[0] + (int)(x * 4) + s.a[8] + 11 * k + 12 * q[2]; }
char *set(char *p, int v) { p[0] = v; p[1] = v + 1; p[2] = v + 2; return p; }
int nested(int n) { struct s s; int i; char *p; for (i = 0; i < 9; i++) s.a[i] = i * n;
  i = many(1, n, other(n), 4, other(2), 6, 7, n + 8, 9, set(alloca(n + 3), 11), n * 1.25, s, other(1), set(alloca(40), 20));
  p = set(alloca(5), 3); return i * 2 + many(n, 2, 3, 4, 5, 6, 7, 8, 9, p, 2.5, s, 13, set(alloca(1000), 30)) + p[1] + s.a[4]; }
int (*get(int n))() { calls += n; return (int (*)())other; }
int far(int n, struct s s) { int a[3000]; char z[5000]; struct s u; int i, t = 0; char *p; int (*fp)() = (int (*)())f; for (i = 0; i < 3000; i++) a[i] = i ^ n;
  p = alloca(n * 7); for (i = 0; i < n * 7; i++) p[i] = i; z[n] = n; u = s; t = other(n) + (*get(n))(other(2)) + (*fp)(other(1) & 31); for (i = 0; i < 3000; i++) t += a[i];
  for (i = 0; i < n * 7; i++) t = t * 5 + p[i]; return t + z[n] + u.a[8] + s.a[1]; }
void down(int n) { char *p = alloca(100 * n + 4); p[0] = n; if (n == 0) longjmp(buf, 42); down(n - 1); calls += p[0]; }
int jump(int n) { char *p = alloca(50), *q; int r, i, keep = n * 3; double d = n + .5; for (i = 0; i < 50; i++) p[i] = i * n;
  r = setjmp(buf); if (r) { q = alloca(64); for (i = 0; i < 64; i++) q[i] = 99; other(1); for (i = r = 0; i < 50; i++) r = r * 3 + p[i]; printf("back %d %d %d\n", r, keep, (int)(d * 2)); return keep; }
  q = alloca(200); q[0] = 1; down(n); return 0; }
int list(int n, ...) { va_list v; int *p = (int *)alloca(n * 4), i, t = 0; va_start(v, n); for (i = 0; i < n; i++) p[i] = va_arg(v, int); other(n); while (i--) t = t * 10 + p[i]; return t; }
int expr(int n) { int a[4]; char *p; short h = 9; a[0] = 5; a[1] = n; a[other(0) & 1] += (int)(*set(alloca(n), 6)) + a[1] * 2; p = alloca(h); p[8] = 1; if (alloca(3) != 0) a[2] = p[8]; return a[0] * 100 + a[1] * 10 + a[2]; }
int main1(int argc, struct s4 st, double d) { char **v = (char **)alloca((argc + 1) * sizeof(char *)); int i; for (i = 0; i < argc; i++) v[i] = "arg" + (i & 1); v[argc] = 0;
  for (i = 0; v[i]; i++) printf("%s ", v[i]); printf("%d %d\n", st.all, (int)d); return i; }
int test_main() { struct s s; struct s4 t; int i; for (i = 0; i < 9; i++) s.a[i] = 100 - i; t.all = 0x120010;
  printf("%d %d %d %d\n", f(0), f(1), f(100), f(5000)); printf("%d %d\n", loop(1), loop(20)); printf("%d %d %d\n", nested(1), nested(50), calls);
  printf("%d %d\n", far(3, s), far(1000, s)); for (i = 1; i < 4; i++) printf("%d\n", jump(i)); printf("%d\n", list(5, 1, 2, 3, 4, 5));
  printf("%d %d %d\n", expr(4), Z(0) == 0, Z(8) != 0); printf("%d\n", main1(5, t, 2.5)); return 0; }
