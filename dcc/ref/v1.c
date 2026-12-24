extern int printf(char *, ...);
extern double atof(), fabs(double);
typedef unsigned long ulong;
typedef struct { char tag; union { long i; double d; char *s; } u; } value;
typedef struct list { struct list *next; value v; } list;
volatile int flag;
const char digits[] = "0123456789" "abcdef";
static value zero;
value vals[] = { { 'i', 10 }, { 's' }, { 'd' } };
static short tab[3][4] = { { 1, 2 }, { 0, 0, 3 }, 4, 5 };
char *names[] = { "one", "two", 0 };
int (*ops[2])(value *, value *);
struct { unsigned hi : 4, lo : 4; signed mid : 9; unsigned : 3; unsigned last : 1; } pack = { 1, 2, -3, 1 };

static int less(value *a, value *b)
{
    if (a->tag != b->tag) return a->tag < b->tag;
    switch (a->tag) {
    case 'i': return a->u.i < b->u.i;
    case 'd': return a->u.d < b->u.d;
    case 's': {
        register char *p = a->u.s, *q = b->u.s;
        while (*p && *p == *q) p++, q++;
        return *p < *q;
    }
    default: break;
    }
    return 0;
}

list *merge(list *a, list *b)
{
    list head, *t = &head;
    while (a && b)
        if (less(&a->v, &b->v)) { t->next = a; t = a; a = a->next; }
        else { t = t->next = b; b = b->next; }
    t->next = a ? a : b;
    return head.next;
}

value make(int k, double d)
{
    value r;
    r = zero;
    if (k & 1) { r.tag = 'd'; r.u.d = d * 3 + k; }
    else if (!(k & 6)) r.tag = 'i', r.u.i = (long) d;
    else r = vals[k % (sizeof vals / sizeof vals[0])];
    return r;
}

ulong bits(ulong x, int n)
{
    ulong m = (1UL << n) - 1;
    pack.mid += x >> 3;
    pack.hi = pack.lo ^ 5;
    pack.last = x == m;
    x = (x & 0x55555555) + ((x >> 1) & 0x55555555);
    x |= m; x &= ~(m << 4); x -= x / 10 * 10; x <<= n & 7;
    return -x + (pack.mid < 0 ? pack.hi : pack.lo);
}

double conv(char c, unsigned char u, short s, unsigned short w, int i, unsigned n, float f, double d)
{
    d += c; d -= u; d *= s; d /= w; f = i; f += n; f++; --d;
    c = d; u = f; s = d; w = f; i = f; n = d;
    c += u; s *= 3; w >>= 2; i %= 9; n /= w ? w : 1;
    if (d > f || d <= 0.5 && f != 1.0) d = -d;
    return c + s + w + i + n + f + d + 1.5 * 2.0 - 0x10 + 'a' + 1e3;
}

int loops(int n)
{
    int i, j, s = 0;
    static int calls = 0;
    calls++;
    for (i = 0; i < 3; i++) for (j = 3; j >= 0; --j) { if (tab[i][j] == n) goto found; s += tab[i][j] * i; }
    for (;;) { if (flag) break; if (++s > 100) return s; }
    do s -= names[s & 1] ? *names[s & 1] : 0; while (s > 0);
found:
    printf("%d %s %c\n", s, digits + (i << 1), "xyz"[j & 1]);
    return ops[n != 0] ? ops[0](&vals[0], vals + 1) : calls, s;
}
