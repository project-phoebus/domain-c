/* Shifts by any count: the 68020 takes it modulo 64, and from 32 on nothing (or
   only the sign) is left. C does not define them, but the libraries use them. */
#ifndef HOST
extern int printf();
#define SL(x, n) ((x) << (n))
#define SR(x, n) ((x) >> (n))
#define AL(x, n) x <<= (n)
#define AR(x, n) x >>= (n)
#else
#define SL(x, n) ((int)((unsigned long)(x) << ((n) & 63)))
#define SR(x, n) ((__typeof__((x) + 0))((long)(x) >> ((n) & 63)))
#define AL(x, n) x = SL(x, n)
#define AR(x, n) x = SR(x, n)
#endif
struct { int f : 5; unsigned g : 7; unsigned h : 20; } b; int g = 0x40000001; int one(x) { return x; }
int counts[] = { 0, 1, 7, 8, 15, 16, 17, 31, 32, 33, 40, 47, 48, 62, 63, 64, 65, 100, -1, -32, -33, 1000 };
int all(v, n) { int i = v, *p = &i; unsigned u = v; short s = v; unsigned short us = v; char c = v; unsigned char uc = v; short sn = n; char cn = n;
  printf("%d: %08x %08x %08x %08x %08x", n, SL(i, n), SR(i, n), SR(u, n), SL(one(v), one(n)), SR(one(v), one(n)));
  printf(" %d %d %d %d", SR(s, n), SR((int)us, n), SR(c, n), SR((int)uc, n)); printf(" %08x %08x", SL(i, sn), SR(u, cn));
  AL(s, n); AL(us, n); AL(c, n); AL(uc, n); AL(*p, n); printf(" %d %d %d %d %08x", s, us, c, uc, i);
  i = u = s = us = c = uc = v; AR(s, n); AR(us, n); AR(c, n); AR(uc, n); AR(*p, n); AR(u, one(n)); printf(" %d %d %d %d %08x %08x", s, us, c, uc, i, u);
  b.g = v; b.h = v; AR(b.g, n); AL(b.h, n); printf(" %d %d %08x\n", b.g, b.h, SL(b.h + 1, n)); return 0; }
int consts(v) { int i; unsigned u = v; short s = v; unsigned char uc = v;
  printf("%08x %08x %08x %d %d", SL(v, 0), SR(v, 0), SR(u, 0), SR(s, 0), SR((int)uc, 0)); i = v; AL(i, 0); printf(" %08x", i); i = v; AR(i, 0); u = v; AR(u, 0); s = v; AR(s, 0); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 1), SR(v, 1), SR(u, 1), SR(s, 1), SR((int)uc, 1)); i = v; AL(i, 1); printf(" %08x", i); i = v; AR(i, 1); u = v; AR(u, 1); s = v; AR(s, 1); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 16), SR(v, 16), SR(u, 16), SR(s, 16), SR((int)uc, 16)); i = v; AL(i, 16); printf(" %08x", i); i = v; AR(i, 16); u = v; AR(u, 16); s = v; AR(s, 16); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 31), SR(v, 31), SR(u, 31), SR(s, 31), SR((int)uc, 31)); i = v; AL(i, 31); printf(" %08x", i); i = v; AR(i, 31); u = v; AR(u, 31); s = v; AR(s, 31); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 32), SR(v, 32), SR(u, 32), SR(s, 32), SR((int)uc, 32)); i = v; AL(i, 32); printf(" %08x", i); i = v; AR(i, 32); u = v; AR(u, 32); s = v; AR(s, 32); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 33), SR(v, 33), SR(u, 33), SR(s, 33), SR((int)uc, 33)); i = v; AL(i, 33); printf(" %08x", i); i = v; AR(i, 33); u = v; AR(u, 33); s = v; AR(s, 33); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 40), SR(v, 40), SR(u, 40), SR(s, 40), SR((int)uc, 40)); i = v; AL(i, 40); printf(" %08x", i); i = v; AR(i, 40); u = v; AR(u, 40); s = v; AR(s, 40); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 63), SR(v, 63), SR(u, 63), SR(s, 63), SR((int)uc, 63)); i = v; AL(i, 63); printf(" %08x", i); i = v; AR(i, 63); u = v; AR(u, 63); s = v; AR(s, 63); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 64), SR(v, 64), SR(u, 64), SR(s, 64), SR((int)uc, 64)); i = v; AL(i, 64); printf(" %08x", i); i = v; AR(i, 64); u = v; AR(u, 64); s = v; AR(s, 64); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 65), SR(v, 65), SR(u, 65), SR(s, 65), SR((int)uc, 65)); i = v; AL(i, 65); printf(" %08x", i); i = v; AR(i, 65); u = v; AR(u, 65); s = v; AR(s, 65); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 100), SR(v, 100), SR(u, 100), SR(s, 100), SR((int)uc, 100)); i = v; AL(i, 100); printf(" %08x", i); i = v; AR(i, 100); u = v; AR(u, 100); s = v; AR(s, 100); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  printf("%08x %08x %08x %d %d", SL(v, 256), SR(v, 256), SR(u, 256), SR(s, 256), SR((int)uc, 256)); i = v; AL(i, 256); printf(" %08x", i); i = v; AR(i, 256); u = v; AR(u, 256); s = v; AR(s, 256); printf(" %08x %08x %d\n", i, u, s); s = v; u = v;
  return 0; }
int test_main() { int k; for (k = 0; k < sizeof counts / 4; k++) { all(0x40000001, counts[k]); all(0x80000001, counts[k]); all(-1, counts[k]); all(0x1234a5c7, counts[k]); }
  consts(0x40000001); consts(0x80000001); consts(0x1234a5c7); consts(-2); return 0; }
