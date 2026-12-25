/* #section: later routines go to the named code section, their static
   variables and strings to the named data section; variables of the file stay
   in the unit's own.  timer_data is not pure and is reached through a cell. */
#ifndef HOST
extern int printf();
#endif
int count = 5; static int hidden = 6; int zero; static int later[4];
int *where = &zero;
static int own() { static int n = 100; return n++; }
#ifndef HOST
#section (init_code, init_pure_data$)
#endif
char *first() { static int n = 10; static char *s = "in first"; n += own(); count++; return n == 110 ? s : "again"; }
static int *cell_of() { static struct { int a, b[3]; } x = { 1, { 2, 3, 4 } }; static int *p = &x.b[1]; hidden++; return p; }
#ifndef HOST
#section (timer_code, timer_data)
#endif
int timer(i) int i; {
  static int ticks; static short t[4] = { 1, 2, 3, 4 }; static short *q = &t[2]; static char *names[] = { "zero", "one", "two" };
  static double d = 1.5; extern int count;
  ticks += t[i] + *q; q = &t[i]; d *= 2; count += ticks; *where = ticks;
  printf("%s %d %d %d\n", names[i % 3], ticks, (int)(d * 10), *q);
  { static int inner = 7; inner += i; later[i] += inner; return inner; }
}
int (*take())() { static int (*f)() = timer; return f; }
#ifndef HOST
#section (, data$)
#endif
int plain() { static int big[9000]; static int after = 3; big[8999] += after++; return big[8999] + *cell_of(); }
#ifndef HOST
#section (procedure$, init_pure_data$)
#endif
int test_main() {
  int i;
  for (i = 0; i < 3; i++) printf("%s %d %d\n", first(), timer(i), (*take())(3 - i));
  printf("%d %d %d %d\n", plain(), plain(), count, hidden);
  printf("%d %d %d %d %d\n", zero, later[0], later[1], later[2], later[3]);
  return 0;
}
