/* rt.h - dcc's run time: the Domain/OS names the C compiler calls, over an
 * arena.  An address is a 32-bit offset in the arena; the arena's data are
 * big-endian, as the compiler lays them out. */
#ifndef DCC_RT_H
#define DCC_RT_H
#include <stdint.h>
#include <stddef.h>
#include <string.h>

typedef uint32_t addr;
extern uint8_t *arena;
extern uint32_t arena_size;

/* The top of the heap, which grows down (heap.c).  It matters: add_node's
 * DISTRIBUTE reads a phase bit from a node before it looks at the node's
 * kind, and for a variable that is bit 21 of its type's address.  So how
 * `(a + 1)[i]' is arranged depends on the heap's place.
 * With this top the tree nodes begin where they do in cc 6.9 on an SR10.2
 * node, 3B218004.  A heap elsewhere must agree with it modulo
 * RT_HEAP_PERIOD. */
#define RT_HEAP 0x3b23c000u
#define RT_HEAP_PERIOD 0x400000u
#define RT_HEAP_ROOM 0x08000000u        /* the most the heap may grow: 128 MB */

static inline uint32_t rd8(addr a) { return arena[a]; }
static inline uint32_t rd16(addr a) { return arena[a] << 8 | arena[a + 1]; }
static inline uint32_t rd32(addr a) { return rd16(a) << 16 | rd16(a + 2); }
static inline void wr8(addr a, uint32_t v) { arena[a] = (uint8_t)v; }
static inline void wr16(addr a, uint32_t v) { arena[a] = (uint8_t)(v >> 8); arena[a + 1] = (uint8_t)v; }
static inline void wr32(addr a, uint32_t v) { wr16(a, v >> 16); wr16(a + 2, v); }
double rd_double(addr a);
void wr_double(addr a, double d);

/* A name's arguments as the adapter hands them over: one word per
 * argument, sizes from the signature: 'l' a longword or an address,
 * 'w' an integer, 'b' a byte (both sign-extended). */
struct rt_name {
    const char *name;
    const char *sig;
    uint32_t (*fn)(const uint32_t *a);
};
extern const struct rt_name rt_names[];

/* What the adapter supplies. */
addr rt_symbol(const char *name);           /* a variable of the program */
void rt_stop(const char *fmt, ...) __attribute__((noreturn, format(printf, 1, 2)));
void rt_unwind(uint32_t status);            /* go to the last clean-up handler */

/* What the run time gives the adapter. */
void rt_init(addr low, addr heap_top, addr end, int argc, char **argv);
void rt_flush(void);
extern int rt_severity;

/* heap.c */
void heap_init(addr low, addr top);
addr pool_alloc(uint32_t n);
void pool_free(addr p);
addr pas_alloc(uint32_t n);
void pas_free(addr p, uint32_t n);
#endif
