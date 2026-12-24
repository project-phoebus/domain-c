/* Address constants as arguments by reference (std_$call): the callee gets the
   address of a copy, which has to hold all four bytes. */
#ifndef HOST
extern int printf();
#endif
short gs; char gc; double gd; struct { int a[5]; } gg; static short ls; int ga[4];
int routine(int x) { return x + 1; }
#ifdef HOST
#define EQ(e, v) 1
#else
int eq(int *a, int *b) { return *a == *b; }
typedef std_$call int (*eq_t)();
#define EQ(e, v) (*(eq_t)eq)(e, v)
#endif
int test_main() {
  int (*fp)() = routine; short *ps = &gs; char *pc = &gc; double *pd = &gd; int *pi = &gg.a[3], *pa = &ga[2]; short *pl = &ls;
  printf("%d %d %d\n", EQ(routine, fp), EQ(&routine, fp), EQ((long)routine, fp));
  printf("%d %d %d %d %d %d\n", EQ(&gs, ps), EQ(&gc, pc), EQ(&gd, pd), EQ(&gg.a[3], pi), EQ(&ga[2], pa), EQ(&ls, pl));
  printf("%d\n", EQ((long)&gs + 4, (long)ps + 4));
  return 0;
}
