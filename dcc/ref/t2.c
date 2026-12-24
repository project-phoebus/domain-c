struct node { struct node *next; short kind; unsigned flag : 3; char name[8]; };
extern struct node *head;
static int count = 5;

struct node *find(kind)
short kind;
{
    register struct node *p;

    for (p = head; p != 0; p = p->next)
        if (p->kind == kind && p->flag)
            return p;
    return 0;
}

int sum(v, n)
int *v;
{
    int i, s = 0;

    for (i = 0; i < n; i++)
        s += v[i] ? v[i] : count++;
    return s;
}
