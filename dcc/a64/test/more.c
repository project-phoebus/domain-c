/* Structures compared, nested indexing, calls through std_$call variables. */
#ifndef HOST
extern int printf();
#define STD std_$call
#define AD(x) x
#else
#define STD
#define AD(x) &x
#endif
typedef struct { long hi, lo; } uid; uid a, b; struct odd { char c[7]; } o1, o2;
static int m2[4][5]; int m3[3][4][5]; static struct { int k; short v[6]; } sv[4];
int same(void) { return (a.hi == b.hi) + 10 * (a.lo == b.lo); }
#ifndef HOST
int eq(void) { return a == b; } int oddne(struct odd *p) { if (*p != o2) return 1; return 0; }
#else
int memcmp(); int eq(void) { return !memcmp(&a, &b, sizeof a); } int oddne(struct odd *p) { return memcmp(p, &o2, 7) != 0; }
#endif
#ifndef HOST
int locals(int n, ...) { int x[4][3], i, j, t = 0; int *p = &n;
#else
int locals(int n, int v) { int x[4][3], i, j, t = 0; int p[2] = { n, v };
#endif
 
  for (i = 0; i < 4; i++) for (j = 0; j < 3; j++) x[i][j] = p[1] * i + j; for (i = 0; i < 4; i++) t = t * 7 + x[i][(i + n) % 3]; return t; }
int byref(int *x, short *y, char *z) { return *x + *y * *z; }
STD int (*sp)() = (int (*)())byref;
int deep(int (*f)(int), int n) { return n ? f(deep(f, n - 1)) + n : 1; } int inc(int i) { return i * 2 + 1; }
int test_main() {
  int i, j, k, s = 0; int l = 1000; short h = 7; char c = 9;
  printf("%d %d %d\n", eq(), oddne(&o1), same()); b.lo = 1; o1.c[6] = 3; printf("%d %d %d\n", eq(), oddne(&o1), same());
  for (i = 0; i < 4; i++) for (j = 0; j < 5; j++) { m2[i][j] = i * j; for (k = 0; k < 3; k++) m3[k][i][j] = m2[i][4 - j] + k; }
  for (i = 0; i < 3; i++) for (j = 0; j < 4; j++) for (k = 0; k < 5; k++) s = s * 3 + m3[i][j][k] * m2[j][k] - m3[2 - i][3 - j][4 - k];
  printf("%d\n", s); for (i = 0; i < 4; i++) { sv[i].k = i; for (j = 0; j < 6; j++) sv[i].v[j] = i - j; }
  for (i = s = 0; i < 4; i++) for (j = 0; j < 6; j++) s = s * 5 + sv[(i + j) & 3].v[(i * j) % 6] + sv[3 - i].k; printf("%d\n", s);
  printf("%d %d\n", locals(4, 11), locals(5, -3)); printf("%d\n", (*sp)(AD(l), AD(h), AD(c))); printf("%d\n", deep(inc, 9));
  return 0; }
