

union mix { long l; short s[2]; char c[4]; float f; };
struct bits { int a : 5; unsigned b : 11; unsigned c : 17; int : 0; short d; };
struct tree { struct tree *left, *right; union mix v; struct bits b; char *name; };
static char buf[100];
char msg[] = "hello, world";
unsigned short us = 40000;
unsigned char uc = 200;
long table[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
extern char *malloc();
extern double sqrt();

struct tree *insert(root, name, l)
register struct tree *root;
char *name;
long l;
{
    register int c;

    if (!root) {
        root = (struct tree *) malloc(sizeof(*root));
        root->left = root->right = 0;
        root->v.l = l;
        root->b.a = -3;
        root->b.b = l & 0x7ff;
        root->b.c += 5;
        root->name = name;
        return root;
    }
    c = strcmp(name, root->name);
    if (c < 0)
        root->left = insert(root->left, name, l);
    else if (c > 0)
        root->right = insert(root->right, name, l);
    return root;
}

int walk(t, fn)
struct tree *t;
int (*fn)();
{
    int n = 0;
    do {
        if (t->left) n += walk(t->left, fn);
        if ((*fn)(t)) { n++; continue; }
        goto out;
    } while ((t = t->right) != 0);
out:
    return n;
}

unsigned mixed(a, b, d, f)
unsigned a;
short b;
double d;
float f;
{
    unsigned r = a << 3 | a >> 29;
    r ^= b;
    r %= 7;
    r += us * uc;
    a = b / 3 + b % 5;
    d = sqrt(d) * f + a;
    f = d;
    r -= (unsigned) f;
    buf[r & 63] = msg[a % 13];
    buf[0]++;
    --us;
    uc <<= 1;
    return  ((r) > ( ~a) ? (r) : ( ~a)) + table[1][b & 1] - -b;
}
