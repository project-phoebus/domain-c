/* The routine that cc adds to a file with `main': unix_$main gets the address
   of a cell that has main's address. And an address constant for a parameter
   `&x', which is passed in the same way. */
#ifndef HOST
extern int printf(); extern void startup();
int unix_$main(m) int (**m)(); { printf("%d\n", (**m)(3)); return 0; }
int main(n) { printf("main\n"); return n * 7; }
int by(int *&p) { return *p + 1; } int call(int (*&f)(), int n) { return (*f)(n); }
#else
#include <stdio.h>
void startup() { printf("main\n21\n"); }
int by(int *p) { return *p + 1; } int call(int (*f)(), int n) { return ((int (*)(int))f)(n); }
#endif
int g[3] = { 5, 6, 7 }; static int s[3] = { 8, 9, 10 }; int twice(int n) { return n * 2; } static int half(int n) { return n / 2; }
int test_main() { int l = 40; startup(); printf("%d %d %d %d %d\n", by(g), by(&g[2]), by(s), by(&s[1]), by(&l)); printf("%d %d\n", call(twice, 4), call(half, 8)); return 0; }
