#ifndef HOST
extern int printf();
#endif
extern double sqrt(double);
struct s { short a; int b; char c[3]; unsigned f:3, g:5; };
struct big { int v[70]; char e; };
struct two { short x; };
struct four { char q[4]; };
int glob = 5; int un; static short st[4] = {1,2,3,4}; char *msg = "hi"; int *pg = &glob;
int tab[3][2] = { {1, 2}, {3, 4}, {5} };
double dt[2] = { 1.25, -3.5 }; float ft[2] = { 0.5, 7 };
char text[8] = "abc"; char *names[] = { "zero", "one", "two" };
struct s big; struct s init = { -2, 70000, "xy", 5, 17 };
volatile int vi = 10; static volatile short vs = 100; volatile unsigned char vc = 0xf5;
unsigned char uc = 200; signed char sc = -100; unsigned short us = 65000; short ss = -5;
unsigned int ui = 4000000000u;
float ff(float x) { return x * 2; }
double dd(a, b) double a; float b; { return a / b; }
float oldf(a) float a; { return a + 1; }
struct s sf(struct s v, char c) { v.a = c; v.b += v.a; v.f = v.g; return v; }
struct big bf(struct big b, int i) { b.v[i] = 99; b.e = 'e'; return b; }
struct two tw(int i) { struct two t; t.x = i; return t; }
struct four fo(struct four f) { f.q[1]++; return f; }
int va(int n, ...) { int *p = &n; return p[1] + p[n]; }
int old(a, c, s) char c; short s; { return a + c * s; }
int sw(int k, short m, unsigned char u) { switch (k) { case 1: return m; case 2: return u; case 3: case 4: return k++ && m; case 1000: return 9; default: break; } return k ? u : -m; }
int many(int a, short b, char c, unsigned d, int e, int f, int g, int h, int i, double x, short j, float y)
{ return a + 2*b + 3*c + 4*d + 5*e + 6*f + 7*g + 8*h + 9*i + 10*j + (int)(x * 100) + (int)(y * 1000); }
int mix(int a, struct s v, double d, struct four f, int b, struct big g, int c, int d2, int e, struct s w)
{ return a + v.b + (int)d + f.q[0] + b + g.v[3] + c + d2 + e + w.a; }
int fact(int n) { return n < 2 ? 1 : n * fact(n - 1); }
int twice(int (*f)(), int v) { return (*f)(v) * 2; }
int (*table[])() = { fact, 0 };
int calls(int (*fp)(), char *s) {
  register int i; unsigned u = 7; char buf[12];
  for (i = 0; i < 10; i++) un += st[i & 3];
  do { buf[i] = 0; } while (--i);
  printf("%d %f\n", un, 1.5); big = sf(big, 'x');
  return (*fp)(glob % 3 + 3) + u / 3 + (un > glob) + !un + (int)sqrt((double)un) + (un >> 2) + *s++; }
void vol(p) volatile unsigned char *p; { vi += 3; vs |= 4; *p &= 5; vi++; --vs; *p ^= 1; vi -= 4; vs = vs & 0x6f; }
int test_main()
{
  struct s l; struct big b; struct four f4; int i, j; char c; short h; unsigned char u; double d; float f;
  printf("%d %d %d %s %d\n", glob, st[3], *pg, msg, tab[2][0] + tab[1][1]);
  printf("%f %f %f %f\n", dt[0], dt[1], ft[0], ft[1]);
  printf("%s %s %s %d %d %d %d\n", text, names[1], names[2], init.a, init.b, init.f, init.g);
  printf("%f %f %f\n", ff(1.25), dd(7.0, 2.0), oldf(2.5));
  l = sf(init, 'A'); printf("%d %d %s %d %d\n", l.a, l.b, l.c, l.f, l.g);
  for (i = 0; i < 70; i++) b.v[i] = i; b = bf(b, 3); printf("%d %d %c\n", b.v[3], b.v[69], b.e);
  h = tw(-7).x; printf("%d\n", h);
  f4.q[0] = 1; f4.q[1] = 2; f4 = fo(f4); printf("%d %d\n", f4.q[0], f4.q[1]);
  printf("%d %d\n", old(1, 'b', -3), sw(1, -9, 3));
  printf("%d %d %d %d\n", sw(2, 1, 255), sw(4, 1, 1), sw(1000, 1, 1), sw(0, 5, 1));
  printf("%d\n", many(1, -2, -3, 4u, 5, 6, 7, 8, -9, 2.25, -10, 0.5));
  printf("%d\n", mix(1, init, 3.0, f4, 5, b, 7, 8, 9, l));
  printf("%d %d %d\n", fact(6), twice(fact, 5), (*table[0])(4));
  printf("%d\n", calls(fact, "Q"));
  vol(&vc); printf("%d %d %d\n", vi, vs, vc);
  printf("%d %d %d %d %u\n", uc, sc, us, ss, ui);
  printf("%d %d %d %d\n", uc + sc, us * ss, (char)uc, (unsigned char)sc);
  printf("%u %u %d %d\n", ui / 7, ui % 7, -17 / 5, -17 % 5);
  printf("%u %d %d %d\n", ui >> 4, ss >> 1, ss << 3, ss / 2);
  uc += 100; sc -= 100; us <<= 1; ss *= 3; ui /= 3; printf("%d %d %d %d %u\n", uc, sc, us, ss, ui);
  uc >>= 2; sc >>= 1; us %= 1000; ss ^= 0x55; ui &= 0xffff; printf("%d %d %d %d %u\n", uc, sc, us, ss, ui);
  i = 5; j = i++ + ++i; j -= --i * 2; printf("%d %d\n", i, j);
  c = 'z'; c++; u = ~c; h = -c; printf("%d %d %d %d\n", c, u, h, !h);
  d = 10; f = 3; d /= f; f *= d; d -= 1; printf("%f %f %d %d\n", d, f, (int)d, (int)-f);
  d = i; f = ss; d = -d; printf("%f %f %d %d %d\n", d, f, d < f, d == -6.0, d >= f);
  printf("%d %d %d %d\n", i > 3 && j < 0, i < 3 || j, ui > 5u, sc < uc);
  printf("%d %d\n", &tab[2][1] - &tab[0][0], names[1] < names[0]);
  l.f = 9; l.g = 3; l.f++; l.g += 30; printf("%d %d\n", l.f, l.g);
  { char *p = text; int n = 0; while (*p++) n++; printf("%d %c\n", n, i ? text[1] : 'n'); }
  for (i = 0, j = 0; ; i++) { if (i == 3) continue; if (i > 6) break; j = j * 10 + i; } printf("%d\n", j);
  goto out; printf("no\n");
out: printf("%x %x\n", 0x12345678 >> 8 | 0xf0000000, 07 ^ 0xff);
  return 0;
}
