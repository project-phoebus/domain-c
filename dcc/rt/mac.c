/* mac.c - the macOS build's frame for rt.c: start-up, clean-up handlers,
 * floating-point faults, and the few library routines that are assembly.
 *
 * The program is compiled with `dpc --target=arm64-apple-darwin
 * --m68k-data': a pointer of Pascal's is the lower half of the address,
 * and dpc's m68k_data.c has checked at the start that the code, the data
 * and the stack are between 4 and 6 GB.  So the arena begins at 4 GB. */
#include "rt.h"
#include <dlfcn.h>
#include <math.h>
#include <signal.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/ucontext.h>

#define ARENA 0x100000000ull
#define HINT 0x120000000ull
#define FILE_ROOM 0x08000000u           /* above the heap: 128 MB */

#define CLEANUP_SET 0x03040003u
#define FAULT_ZERO_DIVIDE 0x00120003u           /* fim.ins.pas */
#define FAULT_FP_DIV_ZERO 0x00120023u
#define FAULT_FP_OP_ERR 0x00120025u
#define FAULT_FP_OVRFLO 0x00120026u

void CC(void);
int dcc_main(int argc, char **argv);
extern uint8_t MR_DATE[], MR_TIME[];    /* c_lex_pp's __DATE__ and __TIME__ */

addr rt_symbol(const char *name)
{
    if (!strcmp(name, "MR_DATE")) return (addr)(uintptr_t)MR_DATE;
    if (!strcmp(name, "MR_TIME")) return (addr)(uintptr_t)MR_TIME;
    rt_stop("no symbol %s", name);
}

void rt_stop(const char *fmt, ...)
{
    va_list v;
    rt_flush();
    fprintf(stderr, "dcc: ");
    va_start(v, fmt); vfprintf(stderr, fmt, v); va_end(v);
    fprintf(stderr, "\n");
    exit(125);
}

static void finish(void)
{
    rt_flush();
    exit(rt_severity);
}

/* ---- clean-up handlers ----
 * PFM_$CLEANUP returns twice: at once with cleanup_set, and again with the
 * status when the handler is used.  Its record has 64 bytes, too few for
 * the registers a routine keeps, so they are here. */
struct handler { uint64_t x19_30[12], sp, d8_15[8]; addr rec; };
static struct handler hs[256];
static int nh;

struct handler *rt_new_handler(addr rec) __asm("_rt_new_handler");
struct handler *rt_new_handler(addr rec)
{
    if (nh == 256) rt_stop("too many clean-up handlers");
    hs[nh].rec = rec;
    return &hs[nh++];
}

__asm("\t.text\n\t.p2align 2\n"
      "\t.globl \"_PFM_$CLEANUP\"\n\"_PFM_$CLEANUP\":\n"
      "\tstp x29, x30, [sp, #-16]!\n"
      "\tbl _rt_new_handler\n"
      "\tldp x29, x30, [sp], #16\n"
      "\tstp x19, x20, [x0]\n\tstp x21, x22, [x0, #16]\n"
      "\tstp x23, x24, [x0, #32]\n\tstp x25, x26, [x0, #48]\n"
      "\tstp x27, x28, [x0, #64]\n\tstp x29, x30, [x0, #80]\n"
      "\tmov x1, sp\n\tstr x1, [x0, #96]\n"
      "\tstp d8, d9, [x0, #104]\n\tstp d10, d11, [x0, #120]\n"
      "\tstp d12, d13, [x0, #136]\n\tstp d14, d15, [x0, #152]\n"
      "\tmovz w0, #0x0003\n\tmovk w0, #0x0304, lsl #16\n\tret\n"
      "\t.globl _rt_resume\n_rt_resume:\n"        /* (handler, status) */
      "\tldp x19, x20, [x0]\n\tldp x21, x22, [x0, #16]\n"
      "\tldp x23, x24, [x0, #32]\n\tldp x25, x26, [x0, #48]\n"
      "\tldp x27, x28, [x0, #64]\n\tldp x29, x30, [x0, #80]\n"
      "\tldr x2, [x0, #96]\n\tmov sp, x2\n"
      "\tldp d8, d9, [x0, #104]\n\tldp d10, d11, [x0, #120]\n"
      "\tldp d12, d13, [x0, #136]\n\tldp d14, d15, [x0, #152]\n"
      "\tmov w0, w1\n\tret\n");
_Noreturn void rt_resume(struct handler *h, uint32_t status);

void rt_unwind(uint32_t status)
{
    if (nh == 0) finish();
    rt_resume(&hs[--nh], status);
}

void PFM_$RLS_CLEANUP(addr rec, addr status)
{
    while (nh > 0 && hs[nh - 1].rec != rec) nh--;
    if (nh == 0) rt_stop("PFM_$RLS_CLEANUP of an unknown record");
    nh--;
    wr32(status, 0);
}

/* ---- floating point ----
 * kfold and c_expr_sem rely on the faults of a division by zero, an
 * overflow and an invalid operation.  With FPCR bits 8 to 10 set arm64
 * traps, and macOS delivers that as SIGILL.  The C library is called with
 * the traps off. */
#define TRAPS (7ull << 8)
static uint64_t fpcr(void) { uint64_t v; __asm volatile("mrs %0, fpcr" : "=r"(v)); return v; }
static void set_fpcr(uint64_t v) { __asm volatile("msr fpcr, %0\n\tisb" : : "r"(v)); }

static void on_fault(int sig, siginfo_t *si, void *p)
{
    ucontext_t *u = p;
    uint32_t esr = u->uc_mcontext->__es.__esr, status;
    (void)sig; (void)si;
    if (esr >> 26 == 0x2c)                      /* a trapped floating-point operation */
        status = esr & 2 ? FAULT_FP_DIV_ZERO : esr & 4 ? FAULT_FP_OVRFLO : FAULT_FP_OP_ERR;
    else if (esr >> 26 == 0x3c)                 /* brk: dpc's test of a divisor */
        status = FAULT_ZERO_DIVIDE;
    else {
        /* A call to nil (the arena's first address) leaves the caller in lr. */
        uint64_t pc = __darwin_arm_thread_state64_get_pc(u->uc_mcontext->__ss);
        uint64_t at = (uint32_t)pc ? pc : __darwin_arm_thread_state64_get_lr(u->uc_mcontext->__ss);
        Dl_info d;
        const char *n = dladdr((void *)at, &d) && d.dli_sname ? d.dli_sname : "?";
        rt_stop("%s %s, esr %#x", (uint32_t)pc ? "fault in" : "call to nil from", n, esr);
    }
    u->uc_mcontext->__ss.__x[0] = status;       /* rt_unwind(status), after the handler */
    __darwin_arm_thread_state64_set_pc_fptr(u->uc_mcontext->__ss, (void *)rt_unwind);
}

static double quiet_pow(double x, double y)
{
    uint64_t c = fpcr();
    set_fpcr(c & ~TRAPS);
    double r = pow(x, y);
    set_fpcr(c);
    return r;
}

double FTN_$DLOG10(addr x)
{
    uint64_t c = fpcr();
    set_fpcr(c & ~TRAPS);
    double r = log10(rd_double(x));
    set_fpcr(c);
    return r;
}
double XDLOG10(addr x) { return FTN_$DLOG10(x); }
double CVFP_$E61(addr x, addr n) { return quiet_pow(rd_double(x), (int32_t)rd32(n)); }

/* ---- the clock: 48 bits, a longword and a word ---- */
static uint64_t rd_clock(addr a) { return (uint64_t)rd32(a) << 16 | rd16(a + 4); }
static void wr_clock(addr a, uint64_t v) { wr32(a, (uint32_t)(v >> 16)); wr16(a + 4, (uint32_t)v & 0xffff); }
void CAL_$ADD_CLOCK(addr a, addr b) { wr_clock(a, rd_clock(a) + rd_clock(b)); }
uint32_t CAL_$SUB_CLOCK(addr a, addr b)
{
    int64_t x = (int64_t)(rd_clock(a) << 16) >> 16, y = (int64_t)(rd_clock(b) << 16) >> 16;
    wr_clock(a, (uint64_t)(x - y));
    return x - y >= 0 ? 255 : 0;
}

uint32_t CAL_$CLOCK_TO_SEC(addr c) { return (uint32_t)(rd_clock(c) / 250000); }
/* words, by month from 1 */
uint8_t CAL_$DAYS_PER_MONTH[24] = { 0, 31, 0, 29, 0, 31, 0, 30, 0, 31, 0, 30,
                                    0, 31, 0, 31, 0, 30, 0, 31, 0, 30, 0, 31 };

/* Called by the names of rt.c that have no function here (glue.c). */
void rt_lacks(const char *name) { rt_stop("called %s, which the run time lacks", name); }

/* The entry point (-e): dpc writes a `main' of its own for a program. */
int dcc_main(int argc, char **argv)
{
    arena = (uint8_t *)ARENA;
    size_t room = RT_HEAP_ROOM + RT_HEAP_PERIOD + FILE_ROOM;
    uint8_t *h = mmap((void *)HINT, room, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
    if (h == MAP_FAILED || (uint64_t)h < ARENA || (uint64_t)h + room > ARENA + 0x80000000u)
        rt_stop("no heap between 4 and 6 GB");
    addr low = (addr)((uint64_t)h - ARENA);
    addr top = low + RT_HEAP_ROOM;
    top += (RT_HEAP - top) % RT_HEAP_PERIOD;
    arena_size = low + (uint32_t)room;
    argv[0] = "cc";                     /* the messages name the program */
    rt_init(low, top, arena_size, argc, argv);
    struct sigaction sa = { .sa_sigaction = on_fault, .sa_flags = SA_SIGINFO | SA_NODEFER };
    sigaction(SIGILL, &sa, NULL);
    sigaction(SIGTRAP, &sa, NULL);
    sigaction(SIGSEGV, &sa, NULL);
    sigaction(SIGBUS, &sa, NULL);
    set_fpcr(fpcr() | TRAPS);
    CC();
    rt_severity = 0;
    finish();
}
