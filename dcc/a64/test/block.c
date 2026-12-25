/* Functions that take the address of their last parameter for a list, though
   the heading does not say so (4.3): known by name, or by -block, as list_sum
   and last_list are here (run.py). */
#ifndef HOST
extern int printf();
#endif
#define NULL 0
#ifdef HOST
#include <stdarg.h>
/* The list's longwords, as the block has them. */
static long *take(va_list v, int first) { static long a[16]; int i = 0; a[0] = first; while (a[i++]) a[i] = va_arg(v, int); a[i] = va_arg(v, int); return a; }
#define ARGS(a) va_list v; long *a; va_start(v, arg0); a = take(v, arg0)
int execl(int path, int arg0, ...) { ARGS(p); return path * 100 + p[0] * 10 + p[1]; }
int execle(int path, int arg0, ...) { ARGS(p); int n = 0; while (*p) n += *p++; return path * n + p[1]; }
int invokele(int path, int mode, int fds, int arg0, ...) { ARGS(p); while (*p++) ; return path + mode * 2 + fds * 3 + *p; }
int regcmp(int arg0, ...) { ARGS(p); int n = 0; while (*p) n = n * 10 + *p++; return n; }
int list_sum(int arg0, ...) { ARGS(p); int n = 0; while (*p) n += *p++; return n; }
int last_list(short s, int c, int arg0, ...) { ARGS(p); int n = s + c; while (*p) n += *p++; return n; }
int list_su(int a, int b) { return a - b; }
typedef int (*list_t)(int, ...);
#else
typedef int (*list_t)();
int execl(path, arg0) int path, arg0; { int *p = &arg0; return path * 100 + p[0] * 10 + p[1]; }
int execle(path, arg0) int path, arg0; { register int *p; int n = 0; for (p = &arg0; *p; p++) n += *p; return path * n + p[1]; }
int invokele(path, mode, fds, arg0) int path, mode, fds, arg0; { register int *p; for (p = &arg0; *p++; ) ; return path + mode * 2 + fds * 3 + *p; }
int regcmp(cs1) int cs1; { int n = 0, *p = &cs1; while (*p) n = n * 10 + *p++; return n; }
int list_sum(a) int a; { int n = 0, *p = &a; while (*p) n += *p++; return n; }
int last_list(s, c, a) short s; char c; int a; { int n = s + c, *p = &a; while (*p) n += *p++; return n; }
int list_su(a, b) int a, b; { return a - b; }       /* not a name of the list */
#endif
int test_main() {
  list_t f = list_sum, g = regcmp; int (*h)() = list_su;
  printf("%d %d\n", execl(3, 4, 5, 0), execl(3, 4, 0, 0));
  printf("%d %d\n", execle(3, 4, 5, 6, 0, 77), execle(2, 0, 78));
  printf("%d\n", invokele(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 0, 79));
  printf("%d %d\n", regcmp(1, 2, 3, 4, 5, 0, 0), regcmp(9, 0, 0));
  printf("%d %d\n", list_sum(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 0, 0), last_list(-5, 'a', 6, 7, 0, 0));
  printf("%d %d %d\n", f(1, 2, 3, 0, 0), g(1, 2, 3, 0, 0), h(9, 4));
  printf("%d\n", list_su(9, 5));
  return 0;
}
