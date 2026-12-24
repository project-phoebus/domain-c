/* Structures, real numbers and small types as arguments, in every way. */
#ifndef HOST
extern int printf();
#endif
struct f2 { float x, y; }; struct d3 { double a[3]; }; struct f1 { float x; };
union u { float f; float g[2]; }; struct mixd { double d; int i; }; struct c3 { char c[3]; };
struct s1 { char c; }; struct s2 { short s; }; struct s16 { int i[4]; }; struct s18 { int i[4]; short e; };
double af(struct f2 a, int i, struct d3 b, float c, struct f1 d, union u e) { return a.x + 10*a.y + i + b.a[0] + b.a[2] + c + d.x + e.g[1]; }
double ag(struct d3 a, struct d3 b, struct d3 c, float d, struct f2 e, double f)
{ return a.a[0] + 2*b.a[1] + 3*c.a[2] + 4*d + 5*e.y + 6*f; }
int ah(struct c3 a, struct s1 b, struct s2 c, struct s16 d, struct s18 e, struct mixd f, struct s16 g, struct c3 h, char i)
{ return a.c[2] + 2*b.c + 3*c.s + 4*d.i[3] + 5*e.e + 6*f.i + (int)f.d + 7*g.i[1] + 8*h.c[1] + i; }
struct c3 r3(int i) { struct c3 r; r.c[0] = i; r.c[1] = i + 1; r.c[2] = i + 2; return r; }
struct s1 r1(int i) { struct s1 r; r.c = i; return r; }
struct s2 r2(int i) { struct s2 r; r.s = i; return r; }
struct f2 rf(float a) { struct f2 r; r.x = a; r.y = -a; return r; }
struct f1 rg(float a) { struct f1 r; r.x = a; return r; }
struct d3 rd(double a) { struct d3 r; r.a[0] = a; r.a[1] = 2*a; r.a[2] = 3*a; return r; }
char rc(int i) { return i; } unsigned char ruc(int i) { return i; } short rs(int i) { return i; } unsigned short rus(int i) { return i; }
double old(a, b, c, d) float a; char b; double c; short d; { a += b; return a + c * d; }
struct s2 olds(a, b) struct s2 a; struct s1 b; { a.s += b.c; return a; }
int vs(int n, struct f2 a, ...) { char *p = (char *)(&a + 1); return n + (int)a.y + *(int *)p; }
float fsum(float a, float b, float c, float d, float e, float f, float g, float h, float i, int j, float k)
{ return a - b + c - d + e - f + g - h + i * 100 + j + k * 1000; }
int test_main() {
  struct f2 f2; struct d3 d3; struct f1 f1; union u u; struct mixd m; struct c3 c; struct s1 s1; struct s2 s2, *ps2 = &s2; struct s16 s16; struct s18 s18;
  int i; float x; double (*fp)() = old; struct s2 (*fs)() = olds;
  f2.x = 1.5; f2.y = 2.5; f1.x = 100; u.g[0] = 3; u.g[1] = 1000; m.d = 7; m.i = -4; c.c[0] = 1; c.c[1] = 2; c.c[2] = 3; s1.c = -9; s2.s = 300;
  for (i = 0; i < 4; i++) s18.i[i] = s16.i[i] = i * 11; s18.e = 77; for (i = 0; i < 3; i++) d3.a[i] = i + .25;
  printf("%f\n", af(f2, 7, d3, 0.5, f1, u));
  printf("%f\n", ag(d3, d3, d3, 9.0, f2, 1.0));
  printf("%d\n", ah(c, s1, *ps2, s16, s18, m, s16, c, -1));
  c = r3(5); s1 = r1(-3); s2 = r2(-300); printf("%d %d %d %d %d\n", c.c[0], c.c[1], c.c[2], s1.c, s2.s);
  f2 = rf(4.5); f1 = rg(-2); d3 = rd(1.5); printf("%f %f %f %f %f\n", f2.x, f2.y, f1.x, d3.a[1], d3.a[2]);
  printf("%d %d %d %d\n", rc(200), ruc(200), rs(70000), rus(-1));
  printf("%f %f\n", old(1.5, 'A', 2.0, -3), (*fp)(1.5, 'A', 2.0, -3));
  s2.s = 5; s1.c = 6; printf("%d %d\n", olds(s2, s1).s, (*fs)(*ps2, s1).s);
  printf("%d\n", ah(r3(1), r1(2), r2(3), s16, s18, m, s16, r3(9), 'c'));
  x = fsum(1., 2., 3., 4., 5., 6., 7., 8., 9., 10, 11.); printf("%f\n", x);
  return 0;
}
