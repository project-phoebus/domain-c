















std_$call void sr9_$save_fp_regs();
std_$call void sr9_$restore_fp_regs();
extern int (*sr9_$convert_proc_ptr())();

char *
bsearch(key, base, nel, width, compar)
char *key;
char *base;
unsigned nel;
unsigned width;
int (*compar)();
{
    int two_width = width + width;
    char *last = base + width * (nel - 1);
    char *p;
    int res;
    long fpsave[2];
    int (*compar_p)();

    compar_p = sr9_$convert_proc_ptr(compar);
    if (compar_p != compar)
        sr9_$save_fp_regs(fpsave);

    while (last >= base) {
        p = base + width * ((last - base) / two_width);
        res = (*compar_p)(key, p);

        if (res == 0) {
            if (compar_p != compar)
                sr9_$restore_fp_regs(fpsave);
            return (p);
        }
        if (res < 0)
            last = p - width;
        else
            base = p + width;
    }
    if (compar_p != compar)
        sr9_$restore_fp_regs(fpsave);
    return ((char *)0);
}
