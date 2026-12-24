/* setjmp, more than one page of frame, and many arguments on the stack. */
#ifndef HOST
extern int printf(); int setjmp(); void longjmp();
#else
#include <setjmp.h>
#endif
int buf[100]; int depth;
int big(int n) { int a[3000]; int i, s = 0; for (i = 0; i < 3000; i++) a[i] = i * n; for (i = 0; i < 3000; i += 7) s += a[i]; return n ? s + big(n - 1) : s; }
void down(int n) { char pad[5000]; pad[n] = n; if (n == 0) longjmp(buf, 42); depth++; down(n - 1); depth += pad[n]; }
int try(int n) { int r, keep = n * 3; double d = n + .5; r = setjmp(buf); if (r) { printf("back %d %d %f %d\n", r, keep, d, depth); return keep; } printf("first\n"); down(n); return 0; }
int sum12(int a, int b, int c, int d, int e, int f, int g, int h, int i, short j, char k, int l) { return a - b + c - d + e - f + g - h + i * j - k * l; }
int test_main() { int i, t = 0; printf("%d\n", big(4)); for (i = 1; i < 4; i++) t += try(i) + sum12(1, 2, 3, 4, 5, 6, 7, 8, i, -10, 11, big(1)); printf("%d\n", t); return 0; }
