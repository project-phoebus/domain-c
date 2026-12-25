/* Short arguments under a heading, a pointer's too: each comes in the
   parameter's register, extended by the parameter's sign (2.2). */
#ifndef HOST
extern int printf(); int same_ss(short); int same_us(unsigned short); int same_sc(signed char); int same_uc(unsigned char);
#else
#include <stdio.h>
int same_ss(short a) { return a; } int same_us(unsigned short a) { return a; } int same_sc(signed char a) { return a; } int same_uc(unsigned char a) { return a; }
#endif
typedef int (*ss_t)(short); typedef int (*us_t)(unsigned short); typedef int (*sc_t)(signed char); typedef int (*uc_t)(unsigned char);
struct m { ss_t ss; us_t us; sc_t sc; uc_t uc; } m; struct two { char a, b; }; struct n { short v; };
int h(short s, unsigned char c, unsigned short u, signed char d) { return s * 1000 + c * 10 + u + d; }
int mixed(char a, struct two t, short b, double d, struct n n, unsigned char c, int i, float f) { return a + 2 * t.a + 3 * t.b + 5 * b + (int)(d * 4) + 7 * n.v + 11 * c + 13 * i + (int)(f * 8); }
int many(short a, short b, char c, int d, unsigned char e, short f, short g, char h, short i, unsigned short j, char k) { return a - b + c * 3 - d + e * 5 - f + g * 7 - h + i * 11 - j + k * 13; }
int one(short s, unsigned short u, signed char c, unsigned char b, int l) { struct m *p = &m; ss_t ss = same_ss;
  printf("%d %d %d %d %d", same_ss(s), same_ss(u), same_ss(c), same_ss(b), same_ss(l)); printf(" %d %d %d %d %d", same_us(s), same_us(u), same_us(c), same_us(b), same_us(l));
  printf(" %d %d %d %d %d", same_sc(s), same_sc(u), same_sc(c), same_sc(b), same_sc(l)); printf(" %d %d %d %d %d\n", same_uc(s), same_uc(u), same_uc(c), same_uc(b), same_uc(l));
  printf("%d %d %d %d %d", ss(s), (*ss)(u), p->ss(c), (*p->ss)(b), ss(l + 1)); printf(" %d %d %d %d %d", p->us(s), p->us(u), p->us(c), p->us(b), p->us(l - 1));
  printf(" %d %d %d %d %d", p->sc(s), p->sc(u), p->sc(c), p->sc(b), p->sc(same_ss(l))); printf(" %d %d %d %d %d\n", p->uc(s), p->uc(u), p->uc(c), p->uc(b), p->uc(l * 3)); return 0; }
int test_main() { int (*p)(short, unsigned char, unsigned short, signed char) = h; int l = -3; short s = 7; unsigned char c = 9; struct two t; struct n n;
  int (*q)(char, struct two, short, double, struct n, unsigned char, int, float) = mixed; int (*r)(short, short, char, int, unsigned char, short, short, char, short, unsigned short, char) = many;
  m.ss = same_ss; m.us = same_us; m.sc = same_sc; m.uc = same_uc; t.a = 4; t.b = -5; n.v = -600;
  printf("%d %d %d %d\n", h(l, 300, s, c), (*p)(l, 300, s, c), p(s, c, l, -1), p(s + 1, c, 5, s)); printf("%d %d\n", mixed(l, t, l, 2.5, n, 200, 7, 1.5), q(l, t, l, 2.5, n, 200, 7, 1.5));
  printf("%d %d\n", many(1, l, 3, 4, 250, s, l, c, -9, l, l), r(1, l, 3, 4, 250, s, l, c, -9, l, l)); printf("%d %d %d %d\n", same_ss(65535), same_us(-1), same_sc(200), m.uc(-2));
  one(-2, 65534, -3, 253, 0x1ff80); one(5, 6, 7, 8, -40000); return 0; }
