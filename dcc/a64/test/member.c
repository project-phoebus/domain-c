/* Members as arguments of routines without a prototype: a first member lies at
   its structure's address, and must not be taken for the structure. */
#ifndef HOST
extern int printf();
#endif
typedef union { int all; struct { short hi, lo; } s; } status;
struct f1 { float x; }; struct f2 { float x, y; }; struct i2 { int a, b; };
struct value { int type; int num; };
struct sym { struct value *value; int count; status st; struct f1 f; struct f2 g; double d; };
struct lead { double d; int i; }; struct lf { struct f1 f; int i; }; struct lg { struct f2 f; int i; };
struct li { struct i2 s; double d; }; struct outer { struct sym *sym; struct sym in; }; struct ls { status st; int i; };
struct sym t[3]; struct value v = { 11, 12 };
int gi(i) int i; { return i; }
int gp(p) struct value *p; { return p->num; }
int gs(s) status s; { return s.s.hi * 3 + s.s.lo; }
int g1(a) struct f1 a; { return (int)(a.x * 2); }
int g2(a) struct f2 a; { return (int)(a.x * 2 + a.y * 3); }
int g3(a) struct i2 a; { return a.a * 5 + a.b; }
int gd(d) double d; { return (int)(d * 4); }
/* the same from the ninth argument on */
int hs(a, b, c, d, e, f, g, h, s, i, r) int a, b, c, d, e, f, g, h, i; status s; struct f1 r;
{ return a + h + s.s.hi * 3 + s.s.lo + i + (int)r.x; }
/* The two sides disagree: a longword for a structure of 4 bytes and the reverse,
   in a register and on the stack.  Only on Domain/OS are they alike. */
#ifdef HOST                 /* its halves lie the other way round */
#define CODE 0x00090007
#define LEAVE(s) gs(*(status *)&s)
#define ALL(u) gi((u).all)
#define HS(s, i) hs(1, 2, 3, 4, 5, 6, 7, 8, *(status *)&s, i, t[1].f)
#else
#define CODE 0x00070009
#define LEAVE(s) gs(s)
#define ALL(u) gi(u)
#define HS(s, i) hs(1, 2, 3, 4, 5, 6, 7, 8, s, i, t[1].f)
#endif
int test_main() {
  int code = CODE;
  struct sym *p = &t[1]; struct outer o, *q = &o; struct value *w = &v; struct ls l, *pl = &l;
  struct lead a, *pa = &a; struct lf b, *pb = &b; struct lg c, *pc = &c; struct li e, *pe = &e; int i = 1;
  p->value = &v; p->count = 77; p->st.s.hi = 5; p->st.s.lo = -6; p->f.x = 2.5; p->g.x = 3.5; p->g.y = 4.5; p->d = 6.25;
  o.sym = p; o.in = *p; l.st = p->st; l.i = 9; a.d = 7.75; a.i = 3; b.f.x = 8.5; b.i = 1; c.f.x = 1.5; c.f.y = 2.5; c.i = 4; e.s.a = 21; e.s.b = 22; e.d = 1;
  printf("%d %d %d %d\n", gp(p->value), gi(w->type), gi(p->count), gi(p->count + 1));
  printf("%d %d %d %d\n", gp(q->sym->value), gp(t[i].value), gi(*&p->count), gp(o.in.value));
  printf("%d %d %d %d %d %d\n", gs(pl->st), gs(p->st), gs(q->sym->st), gs(q->in.st), gs(t[i].st), gs(l.st));
  printf("%d %d %d %d %d\n", g1(pb->f), g1(p->f), g1(q->in.f), g1(t[i].f), g1(q->sym->f));
  printf("%d %d %d %d\n", g2(pc->f), g2(p->g), g2(q->in.g), g2(t[i].g));
  printf("%d %d\n", g3(pe->s), g3(*(struct i2 *)w));
  printf("%d %d %d %d\n", gd(pa->d), gd(p->d), gd(q->in.d), gd(t[i].d));
  printf("%d\n", hs(1, 2, 3, 4, 5, 6, 7, 8, q->in.st, w->num, t[i].f));
  printf("%d\n", hs(1, 2, 3, 4, 5, 6, 7, i ? 8 : gi(3), pl->st, p->value->type, pb->f));
  printf("%d %d %d\n", LEAVE(code), HS(code, 5), ALL(p->st) != 0);
#ifndef HOST
  printf("%d\n", gs(0x00070009) == gs(code) && gi(p->st) == p->st.all && hs(1, 2, 3, 4, 5, 6, 7, 8, 0x00070009, p->st, t[1].f) == 8 + 1 + 30 + p->st.all + 2);
#else
  printf("1\n");
#endif
  return 0;
}
