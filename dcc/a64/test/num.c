/* Conversions between whole and real numbers, comparisons, and constants. */
#ifndef HOST
extern int printf();
#endif
double f1(u) unsigned u; { return u; }
unsigned f3(d) double d; { return d; }
int f4(us, u) unsigned short us; unsigned u; { return us < 1.5 && u > 1.5; }
double f5(uc) unsigned char uc; { return uc; }
unsigned short f6(d) double d; { return d; }
unsigned f7(f) float f; { float g; g = f; return g; }
char f8(d) double d; { char c; c = d; return c; }
int f9(d) double d; { return d; }
short sx; float fx; double dx; unsigned char ux;
int test_main() {
  double big = 3e9, nan0 = 0.0, neg0 = -2.75; float third = 1.0f / 3;
  printf("%f %f %f\n", f1(4000000000u), f1(7u), f5(250));
  printf("%u %u %d %u %d %d\n", f3(big), f3(12.9), f6(300.7), f7(77.5), f8(-5.5), f9(neg0));
  printf("%d %d\n", f4(1, 2u), f4(2, 4000000000u));
  sx = neg0; fx = sx; dx = fx; ux = 65.9; fx += ux; dx -= sx; printf("%d %f %f %d\n", sx, fx, dx, ux);
  sx += 2.75; ux *= 1.5; fx /= 4; dx *= fx; printf("%d %f %f %d\n", sx, fx, dx, ux);
  fx++; --dx; fx = -fx; printf("%f %f %f\n", fx, dx, third);
  nan0 = nan0 / nan0;
  printf("%d %d %d %d %d %d\n", nan0 < 1, nan0 > 1, nan0 <= 1, nan0 >= 1, nan0 == nan0, nan0 != nan0);
  printf("%d %d %d\n", !(nan0 < 1), !(nan0 >= 1), nan0 ? 1 : 0);
  if (nan0 < 1) printf("a"); else printf("b"); if (!(nan0 > 1)) printf("c"); while (nan0 >= 1) printf("d"); printf("\n");
  printf("%d %d %d %d\n", dx < 1, dx > 1, dx <= dx, dx == fx);
  printf("%f %f %f\n", 1e10, 123456.789, 1 / 3.0);
  printf("%d %d\n", (int)third, (int)(third * 10));
  return 0;
}
