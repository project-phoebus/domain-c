/* emu.c - runs dcc's m68k build: the test adapter for rt.c.
 *   emu IMAGE.bin SYMBOLS END program-arguments...
 * SYMBOLS is `m68k-elf-nm -n'.  A name of the run time is an `rts' between
 * __stubs and __stubs_end; reaching it runs the C function first. */
#include "rt.h"
#include "m68k.h"
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>

#define BASE 0x10000u
#define SIZE 0x4c000000u
#define STACK 0x200000u
#define VECTORS 0x1000u
#define DONE 0x2000u

static struct sym { addr a; char *name; } *syms;
static int nsyms, tracing;
static addr stubs, stubs_end;
static const struct rt_name **at_stub;
static uint32_t text_end, image_end, stack_low;     /* a trampoline is code on the stack */

static uint32_t reg(m68k_register_t r) { return m68k_get_reg(NULL, r); }
static void setreg(m68k_register_t r, uint32_t v) { m68k_set_reg(r, v); }

addr rt_symbol(const char *name)
{
    for (int i = 0; i < nsyms; i++)
        if (!strcmp(syms[i].name, name)) return syms[i].a;
    rt_stop("no symbol %s", name);
}

static void where(addr a)
{
    int b = 0;
    for (int i = 0; i < nsyms && syms[i].a <= a; i++)
        if (syms[i].name[0] != '.' && syms[i].name[0] != 'L') b = i;
    fprintf(stderr, "    %06x %s+%#x\n", a, syms[b].name, a - syms[b].a);
}

void rt_stop(const char *fmt, ...)
{
    va_list v;
    fflush(stdout);
    fprintf(stderr, "emu: ");
    va_start(v, fmt); vfprintf(stderr, fmt, v); va_end(v);
    fprintf(stderr, "\n");
    if (syms) {
        where(reg(M68K_REG_PC));
        where(reg(M68K_REG_PPC));
        addr f = reg(M68K_REG_A6);
        addr sp = reg(M68K_REG_A7);
        if (sp > BASE && sp < SIZE - 4 && rd32(sp) < SIZE) where(rd32(sp));
        for (int i = 0; i < 24 && f > BASE && f < SIZE - 8 && !(f & 1); i++, f = rd32(f)) where(rd32(f + 4));
    }
    rt_flush();
    exit(99);
}

static void bad(const char *k, addr a) { rt_stop("%s at %#x", k, a); }
#define CHECK(k, n) if (a < BASE || a > SIZE - (n)) bad(k, a)
#define CHECKW(k, n) if (a < text_end || a > SIZE - (n)) bad(k, a)
unsigned int m68k_read_memory_8(unsigned int a) { CHECK("read.b", 1); return rd8(a); }
/* The instructions run in long slices.  Fetched from a stub, the end's address or
 * where fpp.s has its trap #14, one is a `nop' that ends the slice for main. */
static addr stop_at, done_at;                      /* done_at: this stub was called, its `rts' runs */
unsigned int m68k_read_memory_16(unsigned int a)
{
    unsigned int v = 0;
    if ((a - stubs < stubs_end - stubs && a != done_at) || a == DONE) goto stop;
    CHECK("read.w", 2);
    v = rd16(a);
    if (v != 0x4e4e || a >= image_end) return v;
stop:
    if (reg(M68K_REG_PPC) != a) return v;        /* not an instruction's first word */
    stop_at = a;
    m68k_end_timeslice();
    return 0x4e71;
}
unsigned int m68k_read_memory_32(unsigned int a)
{
    if (a < 1024) rt_stop("exception %u", a / 4);
    CHECK("read.l", 4);
    return rd32(a);
}
void m68k_write_memory_8(unsigned int a, unsigned int v) { CHECKW("write.b", 1); wr8(a, v); }
void m68k_write_memory_16(unsigned int a, unsigned int v) { CHECKW("write.w", 2); wr16(a, v); }
void m68k_write_memory_32(unsigned int a, unsigned int v) { CHECKW("write.l", 4); wr32(a, v); }
unsigned int m68k_read_disassembler_8(unsigned int a) { return rd8(a); }
unsigned int m68k_read_disassembler_16(unsigned int a) { return rd16(a); }
unsigned int m68k_read_disassembler_32(unsigned int a) { return rd32(a); }

/* Clean-up handlers: PFM_$CLEANUP returns again when the handler runs. */
static struct handler { addr rec, pc, sp; uint32_t r[16]; } hs[256];
static int nh;
static int unwound;

static void finish(void)
{
    rt_flush();
    exit(rt_severity);
}

void rt_unwind(uint32_t status)
{
    if (nh == 0) finish();
    struct handler *h = &hs[--nh];
    for (int i = 0; i < 16; i++) setreg(M68K_REG_D0 + i, h->r[i]);
    setreg(M68K_REG_A7, h->sp + 4);
    setreg(M68K_REG_PC, h->pc);
    setreg(M68K_REG_D0, status);
    unwound = 1;
}

static void call_stub(addr pc)
{
    unsigned k = (pc - stubs) / 4;
    const struct rt_name *n = at_stub[k];
    addr sp = reg(M68K_REG_A7), p = sp + 4;
    uint32_t a[16];
    int i = 0;
    if (tracing) { fprintf(stderr, "call"); where(pc); }
    const char *s = n->name;
    if (!strcmp(s, "PFM_$CLEANUP")) {
        if (nh == 256) rt_stop("too many clean-up handlers");
        struct handler *h = &hs[nh++];
        h->rec = rd32(p); h->pc = rd32(sp); h->sp = sp;
        for (i = 0; i < 16; i++) h->r[i] = reg(M68K_REG_D0 + i);
        setreg(M68K_REG_D0, 0x03040003);
        return;
    }
    if (!strcmp(s, "PFM_$RLS_CLEANUP")) {
        while (nh > 0 && hs[nh - 1].rec != rd32(p)) nh--;
        if (nh == 0) rt_stop("PFM_$RLS_CLEANUP of an unknown record");
        nh--;
        wr32(rd32(p + 4), 0);
        return;
    }
    for (const char *g = n->sig; *g; g++, i++)
        switch (*g) {
        case 'l': a[i] = rd32(p); p += 4; break;
        case 'w': a[i] = (uint32_t)(int16_t)rd16(p); p += 2; break;
        case 'b': a[i] = (uint32_t)(int8_t)rd8(p); p += 2; break;
        }
    unwound = 0;
    uint32_t r = n->fn(a);
    if (unwound) return;
    setreg(M68K_REG_D0, r);
    setreg(M68K_REG_A0, r);
    /* what a call may destroy */
    setreg(M68K_REG_D1, 0xdeadd1d1);
    setreg(M68K_REG_A1, 0xdeada1a1);
}

static const struct rt_name control[] = {
    { "PFM_$CLEANUP", "l", NULL }, { "PFM_$RLS_CLEANUP", "ll", NULL }
};

static int by_addr(const void *x, const void *y)
{
    const struct sym *a = x, *b = y;
    return a->a < b->a ? -1 : a->a > b->a;
}

/* DCC_CALLS=NAME: each routine entered from the first call of NAME on. */
static const char *calls;
static uint8_t *entry;
static void trace_call(addr pc)
{
    static int on, depth;
    static addr sps[1000];
    if (!entry) {
        entry = calloc(1, SIZE);
        for (int i = 0; i < nsyms; i++) entry[syms[i].a] = 1;
    }
    if (!entry[pc]) return;
    int k = 0;
    while (k < nsyms - 1 && syms[k].a < pc) k++;
    if (!strcmp(syms[k].name, calls)) on = 1;
    if (!on) return;
    addr sp = reg(M68K_REG_A7);
    while (depth > 0 && sps[depth - 1] <= sp) depth--;
    if (depth < 1000) sps[depth++] = sp;
    fprintf(stderr, "%*s%s", depth * 2, "", syms[k].name);
    for (int i = 0; i < 5; i++) fprintf(stderr, " %x", rd32(sp + 4 + 4 * i));
    fprintf(stderr, "\n");
}

/* DCC_AT=HEX,HEX...: the registers each time one of these addresses is reached;
 * DCC_MEM=HEX,LENGTH: and this memory. */
static addr at[32];
static int nat;
static void show_at(addr pc)
{
    for (int i = 0; i < nat; i++)
        if (at[i] == pc) {
            fprintf(stderr, "at %x d:", pc);
            for (int j = 0; j < 16; j++) fprintf(stderr, "%s%x", j == 8 ? " a:" : " ", reg(M68K_REG_D0 + j));
            fprintf(stderr, " ccr:%x\n", reg(M68K_REG_SR) & 31);
            const char *m = getenv("DCC_MEM");
            unsigned b, n;
            if (m && sscanf(m, "%x,%u", &b, &n) == 2 && b > BASE && n < SIZE - b) {
                for (unsigned j = 0; j < n; j += 2) fprintf(stderr, "%s%04x", j % 32 ? " " : "\n    ", rd16(b + j));
                fprintf(stderr, "\n");
            }
        }
}

int main(int argc, char **argv)
{
    if (argc == 2 && !strcmp(argv[1], "--names")) {
        for (const struct rt_name *n = rt_names; n->name; n++) puts(n->name);
        puts("PFM_$CLEANUP"); puts("PFM_$RLS_CLEANUP");
        return 0;
    }
    if (argc < 5) return 2;
    arena_size = SIZE;
    arena = calloc(1, SIZE);
    FILE *f = fopen(argv[1], "rb");
    if (!f) { perror(argv[1]); return 2; }
    addr bin_end = BASE + (uint32_t)fread(arena + BASE, 1, SIZE - BASE, f);
    fclose(f);
    f = fopen(argv[2], "r");
    if (!f) { perror(argv[2]); return 2; }
    char line[600], nm[512], t;
    unsigned a;
    syms = malloc(sizeof *syms * 200000);
    while (fgets(line, sizeof line, f))
        if (sscanf(line, "%x %c %511s", &a, &t, nm) == 3) {
            if (!strcmp(nm, "_etext")) text_end = a;
            syms[nsyms].a = a; syms[nsyms++].name = strdup(nm);
        }
    fclose(f);
    qsort(syms, nsyms, sizeof *syms, by_addr);
    addr end = (uint32_t)strtoul(argv[3], NULL, 0);
    if (end < bin_end) end = bin_end;
    image_end = end;
    stubs = rt_symbol("__stubs"); stubs_end = rt_symbol("__stubs_end");
    at_stub = calloc((stubs_end - stubs) / 4 + 1, sizeof *at_stub);
    for (int i = 0; i < nsyms; i++)
        if (syms[i].a >= stubs && syms[i].a < stubs_end) {
            unsigned k = (syms[i].a - stubs) / 4;
            for (const struct rt_name *n = rt_names; n->name; n++)
                if (!strcmp(n->name, syms[i].name)) at_stub[k] = n;
            for (int j = 0; j < 2; j++)
                if (!strcmp(control[j].name, syms[i].name)) at_stub[k] = &control[j];
        }
    calls = getenv("DCC_CALLS");
    tracing = getenv("DCC_TRACE") != NULL;
    for (char *s = getenv("DCC_AT"), *e; s && *s && nat < 32; s = *e ? e + 1 : e) at[nat++] = (addr)strtoul(s, &e, 16);
    const char *fl = getenv("DCC_FILL");
    addr top = SIZE - 0x1000;
    if (fl) memset(arena + top - STACK, (int)strtol(fl, NULL, 0), STACK);
    stack_low = top - STACK;
    rt_init(RT_HEAP - RT_HEAP_ROOM, RT_HEAP, top - STACK, argc - 4, argv + 4);

    m68k_init();
    m68k_set_cpu_type(M68K_CPU_TYPE_68020);
    wr32(0, top); wr32(4, rt_symbol("CC"));
    uint32_t keep = text_end;
    setreg(M68K_REG_SR, 0x2700);
    setreg(M68K_REG_A7, top - 4);
    wr32(top - 4, DONE);
    setreg(M68K_REG_A6, 0);
    setreg(M68K_REG_PC, rt_symbol("CC"));
    text_end = keep;
    for (;;) {
        addr pc = reg(M68K_REG_PC);
        if (pc == DONE) break;
        if (nat) show_at(pc);
        if (calls) trace_call(pc);
        if (pc - stubs < stubs_end - stubs) {
            if (!at_stub[(pc - stubs) / 4]) rt_stop("called a name the run time lacks");
            call_stub(pc);
            done_at = pc;
        } else if ((pc < BASE || pc >= image_end) && (pc < stack_low || pc >= stack_low + STACK)) rt_stop("jump to %#x", pc);
        else if (rd16(pc) == 0x4e4e) {          /* trap #14: fpp.s signals the status in d0 */
            rt_unwind(reg(M68K_REG_D0));
            unwound = 0;
            continue;
        }
        m68k_execute(done_at || nat || calls ? 1 : 1000000);
        if (stop_at) setreg(M68K_REG_PC, stop_at);
        stop_at = done_at = 0;
    }
    rt_severity = 0;
    finish();
}
