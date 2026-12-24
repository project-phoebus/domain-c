#module v2
typedef long status_t;
extern void sys_$put(char *&p, short &len, status_t &st);
std_$call int old_$call();
typedef short *#attribute[aligned(1)] sp;
int g(int &x) { x += 2; return x; }
enum e { A, B = 5, C } en;
short nested(a, b, c)
char a; short b; float c;
{
    int k = 3;
    status_t st;
    short len = 4;
    char *p = "abcd";
    sys_$put(p, len, st);
    g(k);
    old_$call(p, 7, st);
    switch (a) {
    case 1: case 2: b++;
    case 3: b--; break;
    case 100:
        switch (b) { case -1: return a; default: c = 2; }
        break;
    case -5: while (k--) if (k == b) continue; else break;
    }
    return (a ? b : c) > k ? a && b || !k : ~(a | b) ^ (en == C);
}
