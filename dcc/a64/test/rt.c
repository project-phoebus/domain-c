/* rt.c - printf and the end, for start.S. */
#include <stdint.h>

void stop(void) __attribute__((noreturn));
extern uint32_t test_main[];        /* a descriptor */

static void put(char c) { *(volatile uint32_t *)0x09000000 = __builtin_bswap32((uint8_t)c); }
static void puts_(const char *s) { while (*s) put(*s++); }

static void number(uint64_t v, unsigned base, int width, char pad)
{
    char b[24];
    int n = 0;
    do { b[n++] = "0123456789abcdef"[v % base]; v /= base; } while (v);
    while (n < width--) put(pad);
    while (n) put(b[--n]);
}

void fault(uint64_t esr, uint64_t elr, uint64_t far)
{
    puts_("\nFAULT esr "); number(esr, 16, 8, '0');
    puts_(" elr "); number(elr, 16, 8, '0');
    puts_(" far "); number(far, 16, 8, '0');
    put('\n');
    stop();
}

/* The arguments as the 68k's stack has them.  %f has six places. */
int c_printf(const uint8_t *a)
{
    struct __attribute__((packed)) u { uint32_t l; double d; };
#define LONG (a += 4, ((const struct __attribute__((packed)) { uint32_t v; } *)(a - 4))->v)
    const char *f = (const char *)(uint64_t)LONG;
    for (; *f; f++) {
        if (*f != '%') { put(*f); continue; }
        int w = 0; char pad = ' ';
        f++;
        if (*f == '0') pad = '0';
        while (*f >= '0' && *f <= '9') w = 10 * w + *f++ - '0';
        if (*f == 'd') {
            int32_t v = (int32_t)LONG;
            if (v < 0) put('-');
            number(v < 0 ? -(uint64_t)(int64_t)v : (uint64_t)v, 10, w, pad);
        } else if (*f == 'u') number(LONG, 10, w, pad);
        else if (*f == 'x') number(LONG, 16, w, pad);
        else if (*f == 'c') put((char)LONG);
        else if (*f == 's') puts_((const char *)(uint64_t)LONG);
        else if (*f == 'f') {
            double d = ((const struct __attribute__((packed)) { double v; } *)a)->v;
            a += 8;
            if (d < 0) { put('-'); d = -d; }
            uint64_t v = (uint64_t)(d * 1e6 + 0.5);
            number(v / 1000000, 10, 1, ' '); put('.'); number(v % 1000000, 10, 6, '0');
        } else put('?');
    }
    return 0;
}

void c_start(void)
{
    ((void (*)(void))(uint64_t)test_main[1])();
    puts_("END\n");
    stop();
}
