/* What the shorter forms of the native code must get right: copies of every
   size at odd places, frames beyond an instruction's reach, constants as
   operands, calls among the arguments, values that a register still has. */
#ifndef HOST
extern int printf();
#endif
struct s1 { char c[1]; };
struct s2 { char c[2]; };
struct s3 { char c[3]; };
struct s4 { char c[4]; };
struct s5 { char c[5]; };
struct s6 { char c[6]; };
struct s7 { char c[7]; };
struct s8 { char c[8]; };
struct s9 { char c[9]; };
struct s11 { char c[11]; };
struct s12 { char c[12]; };
struct s15 { char c[15]; };
struct s16 { char c[16]; };
struct s17 { char c[17]; };
struct s20 { char c[20]; };
struct s23 { char c[23]; };
struct s24 { char c[24]; };
struct s31 { char c[31]; };
struct s32 { char c[32]; };
struct s33 { char c[33]; };
struct s40 { char c[40]; };
struct s47 { char c[47]; };
struct s64 { char c[64]; };
struct s79 { char c[79]; };
struct s96 { char c[96]; };
struct s97 { char c[97]; };
struct s103 { char c[103]; };
struct s104 { char c[104]; };
struct s111 { char c[111]; };
struct s120 { char c[120]; };
struct s200 { char c[200]; };
struct s511 { char c[511]; };
struct s520 { char c[520]; };
int sum(p, n) char *p; { int t = 0; while (n--) t = t * 31 + *p++; return t; }
int fill(p, n, k) char *p; { while (n--) *p++ = k = k * 13 + 7; return 0; }
struct s1 r1(a) struct s1 a; { a.c[0]++; return a; }
int t1(k) { struct { char x; struct s1 a; char y; struct s1 b, d[2]; char z; } v; struct s1 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 1, k); fill(v.b.c, 1, k + 5); fill(v.d[0].c, 1, k + 6); fill(v.d[1].c, 1, k + 7);
#define SHOW printf("1 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 1), v.y, sum(v.b.c, 1), sum(v.d[0].c, 1), sum(v.d[1].c, 1), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r1(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s2 r2(a) struct s2 a; { a.c[0]++; return a; }
int t2(k) { struct { char x; struct s2 a; char y; struct s2 b, d[2]; char z; } v; struct s2 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 2, k); fill(v.b.c, 2, k + 5); fill(v.d[0].c, 2, k + 6); fill(v.d[1].c, 2, k + 7);
#define SHOW printf("2 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 2), v.y, sum(v.b.c, 2), sum(v.d[0].c, 2), sum(v.d[1].c, 2), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r2(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s3 r3(a) struct s3 a; { a.c[0]++; return a; }
int t3(k) { struct { char x; struct s3 a; char y; struct s3 b, d[2]; char z; } v; struct s3 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 3, k); fill(v.b.c, 3, k + 5); fill(v.d[0].c, 3, k + 6); fill(v.d[1].c, 3, k + 7);
#define SHOW printf("3 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 3), v.y, sum(v.b.c, 3), sum(v.d[0].c, 3), sum(v.d[1].c, 3), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r3(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s4 r4(a) struct s4 a; { a.c[0]++; return a; }
int t4(k) { struct { char x; struct s4 a; char y; struct s4 b, d[2]; char z; } v; struct s4 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 4, k); fill(v.b.c, 4, k + 5); fill(v.d[0].c, 4, k + 6); fill(v.d[1].c, 4, k + 7);
#define SHOW printf("4 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 4), v.y, sum(v.b.c, 4), sum(v.d[0].c, 4), sum(v.d[1].c, 4), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r4(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s5 r5(a) struct s5 a; { a.c[0]++; return a; }
int t5(k) { struct { char x; struct s5 a; char y; struct s5 b, d[2]; char z; } v; struct s5 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 5, k); fill(v.b.c, 5, k + 5); fill(v.d[0].c, 5, k + 6); fill(v.d[1].c, 5, k + 7);
#define SHOW printf("5 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 5), v.y, sum(v.b.c, 5), sum(v.d[0].c, 5), sum(v.d[1].c, 5), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r5(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s6 r6(a) struct s6 a; { a.c[0]++; return a; }
int t6(k) { struct { char x; struct s6 a; char y; struct s6 b, d[2]; char z; } v; struct s6 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 6, k); fill(v.b.c, 6, k + 5); fill(v.d[0].c, 6, k + 6); fill(v.d[1].c, 6, k + 7);
#define SHOW printf("6 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 6), v.y, sum(v.b.c, 6), sum(v.d[0].c, 6), sum(v.d[1].c, 6), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r6(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s7 r7(a) struct s7 a; { a.c[0]++; return a; }
int t7(k) { struct { char x; struct s7 a; char y; struct s7 b, d[2]; char z; } v; struct s7 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 7, k); fill(v.b.c, 7, k + 5); fill(v.d[0].c, 7, k + 6); fill(v.d[1].c, 7, k + 7);
#define SHOW printf("7 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 7), v.y, sum(v.b.c, 7), sum(v.d[0].c, 7), sum(v.d[1].c, 7), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r7(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s8 r8(a) struct s8 a; { a.c[0]++; return a; }
int t8(k) { struct { char x; struct s8 a; char y; struct s8 b, d[2]; char z; } v; struct s8 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 8, k); fill(v.b.c, 8, k + 5); fill(v.d[0].c, 8, k + 6); fill(v.d[1].c, 8, k + 7);
#define SHOW printf("8 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 8), v.y, sum(v.b.c, 8), sum(v.d[0].c, 8), sum(v.d[1].c, 8), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r8(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s9 r9(a) struct s9 a; { a.c[0]++; return a; }
int t9(k) { struct { char x; struct s9 a; char y; struct s9 b, d[2]; char z; } v; struct s9 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 9, k); fill(v.b.c, 9, k + 5); fill(v.d[0].c, 9, k + 6); fill(v.d[1].c, 9, k + 7);
#define SHOW printf("9 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 9), v.y, sum(v.b.c, 9), sum(v.d[0].c, 9), sum(v.d[1].c, 9), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r9(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s11 r11(a) struct s11 a; { a.c[0]++; return a; }
int t11(k) { struct { char x; struct s11 a; char y; struct s11 b, d[2]; char z; } v; struct s11 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 11, k); fill(v.b.c, 11, k + 5); fill(v.d[0].c, 11, k + 6); fill(v.d[1].c, 11, k + 7);
#define SHOW printf("11 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 11), v.y, sum(v.b.c, 11), sum(v.d[0].c, 11), sum(v.d[1].c, 11), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r11(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s12 r12(a) struct s12 a; { a.c[0]++; return a; }
int t12(k) { struct { char x; struct s12 a; char y; struct s12 b, d[2]; char z; } v; struct s12 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 12, k); fill(v.b.c, 12, k + 5); fill(v.d[0].c, 12, k + 6); fill(v.d[1].c, 12, k + 7);
#define SHOW printf("12 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 12), v.y, sum(v.b.c, 12), sum(v.d[0].c, 12), sum(v.d[1].c, 12), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r12(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s15 r15(a) struct s15 a; { a.c[0]++; return a; }
int t15(k) { struct { char x; struct s15 a; char y; struct s15 b, d[2]; char z; } v; struct s15 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 15, k); fill(v.b.c, 15, k + 5); fill(v.d[0].c, 15, k + 6); fill(v.d[1].c, 15, k + 7);
#define SHOW printf("15 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 15), v.y, sum(v.b.c, 15), sum(v.d[0].c, 15), sum(v.d[1].c, 15), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r15(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s16 r16(a) struct s16 a; { a.c[0]++; return a; }
int t16(k) { struct { char x; struct s16 a; char y; struct s16 b, d[2]; char z; } v; struct s16 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 16, k); fill(v.b.c, 16, k + 5); fill(v.d[0].c, 16, k + 6); fill(v.d[1].c, 16, k + 7);
#define SHOW printf("16 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 16), v.y, sum(v.b.c, 16), sum(v.d[0].c, 16), sum(v.d[1].c, 16), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r16(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s17 r17(a) struct s17 a; { a.c[0]++; return a; }
int t17(k) { struct { char x; struct s17 a; char y; struct s17 b, d[2]; char z; } v; struct s17 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 17, k); fill(v.b.c, 17, k + 5); fill(v.d[0].c, 17, k + 6); fill(v.d[1].c, 17, k + 7);
#define SHOW printf("17 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 17), v.y, sum(v.b.c, 17), sum(v.d[0].c, 17), sum(v.d[1].c, 17), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r17(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s20 r20(a) struct s20 a; { a.c[0]++; return a; }
int t20(k) { struct { char x; struct s20 a; char y; struct s20 b, d[2]; char z; } v; struct s20 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 20, k); fill(v.b.c, 20, k + 5); fill(v.d[0].c, 20, k + 6); fill(v.d[1].c, 20, k + 7);
#define SHOW printf("20 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 20), v.y, sum(v.b.c, 20), sum(v.d[0].c, 20), sum(v.d[1].c, 20), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r20(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s23 r23(a) struct s23 a; { a.c[0]++; return a; }
int t23(k) { struct { char x; struct s23 a; char y; struct s23 b, d[2]; char z; } v; struct s23 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 23, k); fill(v.b.c, 23, k + 5); fill(v.d[0].c, 23, k + 6); fill(v.d[1].c, 23, k + 7);
#define SHOW printf("23 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 23), v.y, sum(v.b.c, 23), sum(v.d[0].c, 23), sum(v.d[1].c, 23), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r23(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s24 r24(a) struct s24 a; { a.c[0]++; return a; }
int t24(k) { struct { char x; struct s24 a; char y; struct s24 b, d[2]; char z; } v; struct s24 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 24, k); fill(v.b.c, 24, k + 5); fill(v.d[0].c, 24, k + 6); fill(v.d[1].c, 24, k + 7);
#define SHOW printf("24 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 24), v.y, sum(v.b.c, 24), sum(v.d[0].c, 24), sum(v.d[1].c, 24), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r24(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s31 r31(a) struct s31 a; { a.c[0]++; return a; }
int t31(k) { struct { char x; struct s31 a; char y; struct s31 b, d[2]; char z; } v; struct s31 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 31, k); fill(v.b.c, 31, k + 5); fill(v.d[0].c, 31, k + 6); fill(v.d[1].c, 31, k + 7);
#define SHOW printf("31 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 31), v.y, sum(v.b.c, 31), sum(v.d[0].c, 31), sum(v.d[1].c, 31), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r31(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s32 r32(a) struct s32 a; { a.c[0]++; return a; }
int t32(k) { struct { char x; struct s32 a; char y; struct s32 b, d[2]; char z; } v; struct s32 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 32, k); fill(v.b.c, 32, k + 5); fill(v.d[0].c, 32, k + 6); fill(v.d[1].c, 32, k + 7);
#define SHOW printf("32 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 32), v.y, sum(v.b.c, 32), sum(v.d[0].c, 32), sum(v.d[1].c, 32), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r32(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s33 r33(a) struct s33 a; { a.c[0]++; return a; }
int t33(k) { struct { char x; struct s33 a; char y; struct s33 b, d[2]; char z; } v; struct s33 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 33, k); fill(v.b.c, 33, k + 5); fill(v.d[0].c, 33, k + 6); fill(v.d[1].c, 33, k + 7);
#define SHOW printf("33 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 33), v.y, sum(v.b.c, 33), sum(v.d[0].c, 33), sum(v.d[1].c, 33), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r33(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s40 r40(a) struct s40 a; { a.c[0]++; return a; }
int t40(k) { struct { char x; struct s40 a; char y; struct s40 b, d[2]; char z; } v; struct s40 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 40, k); fill(v.b.c, 40, k + 5); fill(v.d[0].c, 40, k + 6); fill(v.d[1].c, 40, k + 7);
#define SHOW printf("40 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 40), v.y, sum(v.b.c, 40), sum(v.d[0].c, 40), sum(v.d[1].c, 40), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r40(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s47 r47(a) struct s47 a; { a.c[0]++; return a; }
int t47(k) { struct { char x; struct s47 a; char y; struct s47 b, d[2]; char z; } v; struct s47 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 47, k); fill(v.b.c, 47, k + 5); fill(v.d[0].c, 47, k + 6); fill(v.d[1].c, 47, k + 7);
#define SHOW printf("47 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 47), v.y, sum(v.b.c, 47), sum(v.d[0].c, 47), sum(v.d[1].c, 47), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r47(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s64 r64(a) struct s64 a; { a.c[0]++; return a; }
int t64(k) { struct { char x; struct s64 a; char y; struct s64 b, d[2]; char z; } v; struct s64 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 64, k); fill(v.b.c, 64, k + 5); fill(v.d[0].c, 64, k + 6); fill(v.d[1].c, 64, k + 7);
#define SHOW printf("64 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 64), v.y, sum(v.b.c, 64), sum(v.d[0].c, 64), sum(v.d[1].c, 64), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r64(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s79 r79(a) struct s79 a; { a.c[0]++; return a; }
int t79(k) { struct { char x; struct s79 a; char y; struct s79 b, d[2]; char z; } v; struct s79 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 79, k); fill(v.b.c, 79, k + 5); fill(v.d[0].c, 79, k + 6); fill(v.d[1].c, 79, k + 7);
#define SHOW printf("79 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 79), v.y, sum(v.b.c, 79), sum(v.d[0].c, 79), sum(v.d[1].c, 79), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r79(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s96 r96(a) struct s96 a; { a.c[0]++; return a; }
int t96(k) { struct { char x; struct s96 a; char y; struct s96 b, d[2]; char z; } v; struct s96 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 96, k); fill(v.b.c, 96, k + 5); fill(v.d[0].c, 96, k + 6); fill(v.d[1].c, 96, k + 7);
#define SHOW printf("96 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 96), v.y, sum(v.b.c, 96), sum(v.d[0].c, 96), sum(v.d[1].c, 96), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r96(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s97 r97(a) struct s97 a; { a.c[0]++; return a; }
int t97(k) { struct { char x; struct s97 a; char y; struct s97 b, d[2]; char z; } v; struct s97 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 97, k); fill(v.b.c, 97, k + 5); fill(v.d[0].c, 97, k + 6); fill(v.d[1].c, 97, k + 7);
#define SHOW printf("97 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 97), v.y, sum(v.b.c, 97), sum(v.d[0].c, 97), sum(v.d[1].c, 97), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r97(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s103 r103(a) struct s103 a; { a.c[0]++; return a; }
int t103(k) { struct { char x; struct s103 a; char y; struct s103 b, d[2]; char z; } v; struct s103 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 103, k); fill(v.b.c, 103, k + 5); fill(v.d[0].c, 103, k + 6); fill(v.d[1].c, 103, k + 7);
#define SHOW printf("103 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 103), v.y, sum(v.b.c, 103), sum(v.d[0].c, 103), sum(v.d[1].c, 103), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r103(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s104 r104(a) struct s104 a; { a.c[0]++; return a; }
int t104(k) { struct { char x; struct s104 a; char y; struct s104 b, d[2]; char z; } v; struct s104 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 104, k); fill(v.b.c, 104, k + 5); fill(v.d[0].c, 104, k + 6); fill(v.d[1].c, 104, k + 7);
#define SHOW printf("104 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 104), v.y, sum(v.b.c, 104), sum(v.d[0].c, 104), sum(v.d[1].c, 104), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r104(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s111 r111(a) struct s111 a; { a.c[0]++; return a; }
int t111(k) { struct { char x; struct s111 a; char y; struct s111 b, d[2]; char z; } v; struct s111 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 111, k); fill(v.b.c, 111, k + 5); fill(v.d[0].c, 111, k + 6); fill(v.d[1].c, 111, k + 7);
#define SHOW printf("111 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 111), v.y, sum(v.b.c, 111), sum(v.d[0].c, 111), sum(v.d[1].c, 111), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r111(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s120 r120(a) struct s120 a; { a.c[0]++; return a; }
int t120(k) { struct { char x; struct s120 a; char y; struct s120 b, d[2]; char z; } v; struct s120 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 120, k); fill(v.b.c, 120, k + 5); fill(v.d[0].c, 120, k + 6); fill(v.d[1].c, 120, k + 7);
#define SHOW printf("120 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 120), v.y, sum(v.b.c, 120), sum(v.d[0].c, 120), sum(v.d[1].c, 120), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r120(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s200 r200(a) struct s200 a; { a.c[0]++; return a; }
int t200(k) { struct { char x; struct s200 a; char y; struct s200 b, d[2]; char z; } v; struct s200 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 200, k); fill(v.b.c, 200, k + 5); fill(v.d[0].c, 200, k + 6); fill(v.d[1].c, 200, k + 7);
#define SHOW printf("200 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 200), v.y, sum(v.b.c, 200), sum(v.d[0].c, 200), sum(v.d[1].c, 200), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r200(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s511 r511(a) struct s511 a; { a.c[0]++; return a; }
int t511(k) { struct { char x; struct s511 a; char y; struct s511 b, d[2]; char z; } v; struct s511 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 511, k); fill(v.b.c, 511, k + 5); fill(v.d[0].c, 511, k + 6); fill(v.d[1].c, 511, k + 7);
#define SHOW printf("511 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 511), v.y, sum(v.b.c, 511), sum(v.d[0].c, 511), sum(v.d[1].c, 511), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r511(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
struct s520 r520(a) struct s520 a; { a.c[0]++; return a; }
int t520(k) { struct { char x; struct s520 a; char y; struct s520 b, d[2]; char z; } v; struct s520 *p = &v.b;
  v.x = k + 1; v.y = k + 2; v.z = k + 3; fill(v.a.c, 520, k); fill(v.b.c, 520, k + 5); fill(v.d[0].c, 520, k + 6); fill(v.d[1].c, 520, k + 7);
#define SHOW printf("520 %d %d %d %d %d %d %d\n", v.x, sum(v.a.c, 520), v.y, sum(v.b.c, 520), sum(v.d[0].c, 520), sum(v.d[1].c, 520), v.z)
  v.a = *p; SHOW; v.d[k & 1] = v.a; SHOW; *p = r520(v.d[1]); SHOW; v.d[1] = v.d[0] = *p; SHOW; return v.x; }
#undef SHOW
int consts(i) { int r = i; unsigned u = i; short h = i; unsigned char b = i; int t = 0;
  t = t * 7 + (r & 1) + (r ^ 1) - (r | 1) + (r + 1) * 3 - (r - (1)); r += 1; u ^= 1; h -= 1; b |= 1; u &= 1; h ^= 1; r -= 1;
  t += (r == 1) + 2 * (u < (unsigned)1) + 4 * (h > 1) + 8 * (r <= 1) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & -1) + (r ^ -1) - (r | -1) + (r + -1) * 3 - (r - (-1)); r += -1; u ^= -1; h -= -1; b |= -1; u &= -1; h ^= -1; r -= -1;
  t += (r == -1) + 2 * (u < (unsigned)-1) + 4 * (h > -1) + 8 * (r <= -1) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0) + (r ^ 0) - (r | 0) + (r + 0) * 3 - (r - (0)); r += 0; u ^= 0; h -= 0; b |= 0; u &= 0; h ^= 0; r -= 0;
  t += (r == 0) + 2 * (u < (unsigned)0) + 4 * (h > 0) + 8 * (r <= 0) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 255) + (r ^ 255) - (r | 255) + (r + 255) * 3 - (r - (255)); r += 255; u ^= 255; h -= 255; b |= 255; u &= 255; h ^= 255; r -= 255;
  t += (r == 255) + 2 * (u < (unsigned)255) + 4 * (h > 255) + 8 * (r <= 255) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0xff00) + (r ^ 0xff00) - (r | 0xff00) + (r + 0xff00) * 3 - (r - (0xff00)); r += 0xff00; u ^= 0xff00; h -= 0xff00; b |= 0xff00; u &= 0xff00; h ^= 0xff00; r -= 0xff00;
  t += (r == 0xff00) + 2 * (u < (unsigned)0xff00) + 4 * (h > 0xff00) + 8 * (r <= 0xff00) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0xffff) + (r ^ 0xffff) - (r | 0xffff) + (r + 0xffff) * 3 - (r - (0xffff)); r += 0xffff; u ^= 0xffff; h -= 0xffff; b |= 0xffff; u &= 0xffff; h ^= 0xffff; r -= 0xffff;
  t += (r == 0xffff) + 2 * (u < (unsigned)0xffff) + 4 * (h > 0xffff) + 8 * (r <= 0xffff) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x10000) + (r ^ 0x10000) - (r | 0x10000) + (r + 0x10000) * 3 - (r - (0x10000)); r += 0x10000; u ^= 0x10000; h -= 0x10000; b |= 0x10000; u &= 0x10000; h ^= 0x10000; r -= 0x10000;
  t += (r == 0x10000) + 2 * (u < (unsigned)0x10000) + 4 * (h > 0x10000) + 8 * (r <= 0x10000) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0xfffffffe) + (r ^ 0xfffffffe) - (r | 0xfffffffe) + (r + 0xfffffffe) * 3 - (r - (0xfffffffe)); r += 0xfffffffe; u ^= 0xfffffffe; h -= 0xfffffffe; b |= 0xfffffffe; u &= 0xfffffffe; h ^= 0xfffffffe; r -= 0xfffffffe;
  t += (r == 0xfffffffe) + 2 * (u < (unsigned)0xfffffffe) + 4 * (h > 0xfffffffe) + 8 * (r <= 0xfffffffe) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x80000000) + (r ^ 0x80000000) - (r | 0x80000000) + (r + 0x80000000) * 3 - (r - (0x80000000)); r += 0x80000000; u ^= 0x80000000; h -= 0x80000000; b |= 0x80000000; u &= 0x80000000; h ^= 0x80000000; r -= 0x80000000;
  t += (r == 0x80000000) + 2 * (u < (unsigned)0x80000000) + 4 * (h > 0x80000000) + 8 * (r <= 0x80000000) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x80000001) + (r ^ 0x80000001) - (r | 0x80000001) + (r + 0x80000001) * 3 - (r - (0x80000001)); r += 0x80000001; u ^= 0x80000001; h -= 0x80000001; b |= 0x80000001; u &= 0x80000001; h ^= 0x80000001; r -= 0x80000001;
  t += (r == 0x80000001) + 2 * (u < (unsigned)0x80000001) + 4 * (h > 0x80000001) + 8 * (r <= 0x80000001) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x55555555) + (r ^ 0x55555555) - (r | 0x55555555) + (r + 0x55555555) * 3 - (r - (0x55555555)); r += 0x55555555; u ^= 0x55555555; h -= 0x55555555; b |= 0x55555555; u &= 0x55555555; h ^= 0x55555555; r -= 0x55555555;
  t += (r == 0x55555555) + 2 * (u < (unsigned)0x55555555) + 4 * (h > 0x55555555) + 8 * (r <= 0x55555555) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x0f0f0f0f) + (r ^ 0x0f0f0f0f) - (r | 0x0f0f0f0f) + (r + 0x0f0f0f0f) * 3 - (r - (0x0f0f0f0f)); r += 0x0f0f0f0f; u ^= 0x0f0f0f0f; h -= 0x0f0f0f0f; b |= 0x0f0f0f0f; u &= 0x0f0f0f0f; h ^= 0x0f0f0f0f; r -= 0x0f0f0f0f;
  t += (r == 0x0f0f0f0f) + 2 * (u < (unsigned)0x0f0f0f0f) + 4 * (h > 0x0f0f0f0f) + 8 * (r <= 0x0f0f0f0f) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x00ff00ff) + (r ^ 0x00ff00ff) - (r | 0x00ff00ff) + (r + 0x00ff00ff) * 3 - (r - (0x00ff00ff)); r += 0x00ff00ff; u ^= 0x00ff00ff; h -= 0x00ff00ff; b |= 0x00ff00ff; u &= 0x00ff00ff; h ^= 0x00ff00ff; r -= 0x00ff00ff;
  t += (r == 0x00ff00ff) + 2 * (u < (unsigned)0x00ff00ff) + 4 * (h > 0x00ff00ff) + 8 * (r <= 0x00ff00ff) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x12345678) + (r ^ 0x12345678) - (r | 0x12345678) + (r + 0x12345678) * 3 - (r - (0x12345678)); r += 0x12345678; u ^= 0x12345678; h -= 0x12345678; b |= 0x12345678; u &= 0x12345678; h ^= 0x12345678; r -= 0x12345678;
  t += (r == 0x12345678) + 2 * (u < (unsigned)0x12345678) + 4 * (h > 0x12345678) + 8 * (r <= 0x12345678) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 4095) + (r ^ 4095) - (r | 4095) + (r + 4095) * 3 - (r - (4095)); r += 4095; u ^= 4095; h -= 4095; b |= 4095; u &= 4095; h ^= 4095; r -= 4095;
  t += (r == 4095) + 2 * (u < (unsigned)4095) + 4 * (h > 4095) + 8 * (r <= 4095) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 4096) + (r ^ 4096) - (r | 4096) + (r + 4096) * 3 - (r - (4096)); r += 4096; u ^= 4096; h -= 4096; b |= 4096; u &= 4096; h ^= 4096; r -= 4096;
  t += (r == 4096) + 2 * (u < (unsigned)4096) + 4 * (h > 4096) + 8 * (r <= 4096) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & -4095) + (r ^ -4095) - (r | -4095) + (r + -4095) * 3 - (r - (-4095)); r += -4095; u ^= -4095; h -= -4095; b |= -4095; u &= -4095; h ^= -4095; r -= -4095;
  t += (r == -4095) + 2 * (u < (unsigned)-4095) + 4 * (h > -4095) + 8 * (r <= -4095) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & -4096) + (r ^ -4096) - (r | -4096) + (r + -4096) * 3 - (r - (-4096)); r += -4096; u ^= -4096; h -= -4096; b |= -4096; u &= -4096; h ^= -4096; r -= -4096;
  t += (r == -4096) + 2 * (u < (unsigned)-4096) + 4 * (h > -4096) + 8 * (r <= -4096) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0x7ffffffe) + (r ^ 0x7ffffffe) - (r | 0x7ffffffe) + (r + 0x7ffffffe) * 3 - (r - (0x7ffffffe)); r += 0x7ffffffe; u ^= 0x7ffffffe; h -= 0x7ffffffe; b |= 0x7ffffffe; u &= 0x7ffffffe; h ^= 0x7ffffffe; r -= 0x7ffffffe;
  t += (r == 0x7ffffffe) + 2 * (u < (unsigned)0x7ffffffe) + 4 * (h > 0x7ffffffe) + 8 * (r <= 0x7ffffffe) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 0xe0000007) + (r ^ 0xe0000007) - (r | 0xe0000007) + (r + 0xe0000007) * 3 - (r - (0xe0000007)); r += 0xe0000007; u ^= 0xe0000007; h -= 0xe0000007; b |= 0xe0000007; u &= 0xe0000007; h ^= 0xe0000007; r -= 0xe0000007;
  t += (r == 0xe0000007) + 2 * (u < (unsigned)0xe0000007) + 4 * (h > 0xe0000007) + 8 * (r <= 0xe0000007) + b + h; u = r * 5; b = r; h = t;
  t = t * 7 + (r & 3) + (r ^ 3) - (r | 3) + (r + 3) * 3 - (r - (3)); r += 3; u ^= 3; h -= 3; b |= 3; u &= 3; h ^= 3; r -= 3;
  t += (r == 3) + 2 * (u < (unsigned)3) + 4 * (h > 3) + 8 * (r <= 3) + b + h; u = r * 5; b = r; h = t;
  return t; }
int big60(k, f) double f; { char a[60]; int i = k, *q = &i; short h = k * 3; double d = f; struct s20 s; char z[60]; struct s20 e; char c = k;
  fill(a, 60, 3); fill(z, 60, 4); fill(&s, 20, 5); e = s; i += h; h += i; d += h; c -= i; a[60 - 1] = c; z[0] = h; *q += 2;
  printf("%d %d %d %d %d %d %d\n", i, h, (int)d, c, sum(a, 60), sum(z, 60), sum(&e, 20)); return i; }
int big250(k, f) double f; { char a[250]; int i = k, *q = &i; short h = k * 3; double d = f; struct s20 s; char z[250]; struct s20 e; char c = k;
  fill(a, 250, 3); fill(z, 250, 4); fill(&s, 20, 5); e = s; i += h; h += i; d += h; c -= i; a[250 - 1] = c; z[0] = h; *q += 2;
  printf("%d %d %d %d %d %d %d\n", i, h, (int)d, c, sum(a, 250), sum(z, 250), sum(&e, 20)); return i; }
int big1020(k, f) double f; { char a[1020]; int i = k, *q = &i; short h = k * 3; double d = f; struct s20 s; char z[1020]; struct s20 e; char c = k;
  fill(a, 1020, 3); fill(z, 1020, 4); fill(&s, 20, 5); e = s; i += h; h += i; d += h; c -= i; a[1020 - 1] = c; z[0] = h; *q += 2;
  printf("%d %d %d %d %d %d %d\n", i, h, (int)d, c, sum(a, 1020), sum(z, 1020), sum(&e, 20)); return i; }
int big4090(k, f) double f; { char a[4090]; int i = k, *q = &i; short h = k * 3; double d = f; struct s20 s; char z[4090]; struct s20 e; char c = k;
  fill(a, 4090, 3); fill(z, 4090, 4); fill(&s, 20, 5); e = s; i += h; h += i; d += h; c -= i; a[4090 - 1] = c; z[0] = h; *q += 2;
  printf("%d %d %d %d %d %d %d\n", i, h, (int)d, c, sum(a, 4090), sum(z, 4090), sum(&e, 20)); return i; }
int big8200(k, f) double f; { char a[8200]; int i = k, *q = &i; short h = k * 3; double d = f; struct s20 s; char z[8200]; struct s20 e; char c = k;
  fill(a, 8200, 3); fill(z, 8200, 4); fill(&s, 20, 5); e = s; i += h; h += i; d += h; c -= i; a[8200 - 1] = c; z[0] = h; *q += 2;
  printf("%d %d %d %d %d %d %d\n", i, h, (int)d, c, sum(a, 8200), sum(z, 8200), sum(&e, 20)); return i; }
int big33000(k, f) double f; { char a[33000]; int i = k, *q = &i; short h = k * 3; double d = f; struct s20 s; char z[33000]; struct s20 e; char c = k;
  fill(a, 33000, 3); fill(z, 33000, 4); fill(&s, 20, 5); e = s; i += h; h += i; d += h; c -= i; a[33000 - 1] = c; z[0] = h; *q += 2;
  printf("%d %d %d %d %d %d %d\n", i, h, (int)d, c, sum(a, 33000), sum(z, 33000), sum(&e, 20)); return i; }
int g; int up(n) { return g += n; } int ten(a, b, c, d, e, f, h, i, j, k) char a; short b; double d; float f; struct s7 h; struct s20 j;
  { return a + 2 * b + 3 * c + 4 * (int)d + 5 * e + 6 * (int)f + 7 * h.c[6] + 8 * i + 9 * j.c[19] + 10 * k; }
int args(n) { struct s7 a; struct s20 b; int l = n; fill(&a, 7, 1); fill(&b, 20, 2); g = n;
  printf("%d\n", ten(l, 5, up(1), 2.5, l + 1, 1.5, a, l, b, 9)); printf("%d\n", ten(up(1), l++, l, (double)l, up(2), (double)n, a, up(3), b, l));
  printf("%d\n", ten(1, 2, 3, (double)up(1), 5, 6.0, a, 8, b, ten(l, 1, 2, 3.0, 4, 5.0, a, 6, b, 7))); return l; }
int known(p, n) int *p; { int x, y; int *q = &x; volatile int v = n; v += 2; v *= 3; x = n; *q = 5; y = x; x = p[y]; *q += y; if (x) y = x; else y = 3;
  x = y; x++; y = x; if (x > 3) x = y - 1; do { y = x; x -= 2; } while (y > 0); return x * 100 + y * 10 + v; }
int half(p) char *p; { char *q; if (*p) { q = p + 1; return *q + sum(q, 1); } return p[2]; }
int test_main() { int k; char s[4]; int w[8]; for (k = 0; k < 8; k++) w[k] = k * 11 % 17;
  for (k = 0; k < 3; k++) {
    t1(k);
    t2(k);
    t3(k);
    t4(k);
    t5(k);
    t6(k);
    t7(k);
    t8(k);
    t9(k);
    t11(k);
    t12(k);
    t15(k);
    t16(k);
    t17(k);
    t20(k);
    t23(k);
    t24(k);
    t31(k);
    t32(k);
    t33(k);
    t40(k);
    t47(k);
    t64(k);
    t79(k);
    t96(k);
    t97(k);
    t103(k);
    t104(k);
    t111(k);
    t120(k);
    t200(k);
    t511(k);
    t520(k);
    big60(k * 700, k * 1.5);
    big250(k * 700, k * 1.5);
    big1020(k * 700, k * 1.5);
    big4090(k * 700, k * 1.5);
    big8200(k * 700, k * 1.5);
    big33000(k * 700, k * 1.5);
    printf("%d %d %d %d\n", args(k + 4), known(w, k), consts(k * 40503), consts(-k * 7)); s[0] = k; s[1] = 5; s[2] = 9; printf("%d\n", half(s)); }
  return 0; }
