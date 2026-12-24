/* Heap storage where SR10.2 puts it.  The compiler's work can depend on
 * its nodes' addresses (rt.h) and on what a freed block still holds, so this
 * is the system's own algorithm: NEW's heaps of 16288 bytes (ftnlib's
 * pas_$new), in the standard pool, whose area grows down (pmlib's rws_$),
 * and there first fit from a list of free blocks (pmlib's baf_$). */
#include "rt.h"
#include <stdlib.h>

static int fill = -1;                       /* DCC_FILL: the byte new storage holds */

/* ---- the standard pool ---- */

#define AREA_HDR 20
#define PAGE 16384u
#define SEGMENT 32768u
#define HEAP_HDR 34
#define LEAST 12                            /* the least piece a split leaves */
#define SIZE_MASK 0x3ffffffcu
#define KIND_MASK 0xc0000003u
#define FREE 0x40000002u
#define FREE_LAST 0x00000003u
#define USED 0xc0000000u
#define USED_LAST 0x80000001u
#define FREE_TO_USED 0x7ffffffeu
#define NEXT(b) ((b) + 4)
#define PREV(b) ((b) + 8)

static addr area_low, area_top;             /* the space the area may take */
static uint32_t committed;
static addr heap;                           /* the baf_$ heap's header */

void heap_init(addr low, addr top)
{
    const char *f = getenv("DCC_FILL");
    if (f) fill = (int)strtol(f, NULL, 0) & 255;
    area_low = low;
    area_top = top;
}

static void add_space(addr base, uint32_t size)
{
    if (size < LEAST) return;
    addr b = (base + 3) & ~3u;
    size = (size - (b - base)) & ~3u;
    wr32(b, size + FREE_LAST);
    addr last = rd32(PREV(heap));
    wr32(NEXT(b), heap);
    wr32(PREV(b), last);
    wr32(PREV(heap), b);
    wr32(NEXT(last), b);
}

static addr grow(uint32_t n)
{
    if (n > area_top - area_low - committed) rt_stop("the heap is full");
    committed += n;
    addr p = area_top - committed;
    if (fill >= 0) memset(arena + p, fill, n);
    return p;
}

static addr first_fit(uint32_t need)
{
    for (addr p = rd32(NEXT(heap)); p != heap; p = rd32(NEXT(p))) {
        uint32_t size = rd32(p) & SIZE_MASK;
        while (size < need && (rd32(p) & KIND_MASK) == FREE) {
            addr q = p + size;              /* join the free block after it */
            uint32_t kind = rd32(q) & KIND_MASK;
            if (kind != FREE && kind != FREE_LAST) {
                if (kind != USED && kind != USED_LAST) rt_stop("heap damaged at %#x", q);
                break;
            }
            wr32(NEXT(rd32(PREV(q))), rd32(NEXT(q)));
            wr32(PREV(rd32(NEXT(q))), rd32(PREV(q)));
            wr32(p, size + rd32(q));
            size = rd32(p) & SIZE_MASK;
        }
        if (size < need) continue;
        addr next = rd32(NEXT(p)), prev = rd32(PREV(p));
        if (size - need > LEAST) {
            addr q = p + need;
            wr32(q, rd32(p) - need);
            wr32(NEXT(q), next);
            wr32(PREV(q), prev);
            wr32(NEXT(prev), q);
            wr32(PREV(next), q);
            wr32(p, need + USED);
        } else {
            wr32(NEXT(prev), next);
            wr32(PREV(next), prev);
            wr32(p, rd32(p) + FREE_TO_USED);
        }
        return p + 4;
    }
    return 0;
}

addr pool_alloc(uint32_t bytes)
{
    if (bytes > SIZE_MASK - 4) rt_stop("%#x bytes of storage asked for", bytes);
    if (!heap) {
        uint32_t n = bytes + 44 > 2048 ? bytes + 44 : 2048;
        n = (n + PAGE + AREA_HDR - 1) & ~(PAGE - 1);
        heap = grow(n) + AREA_HDR;
        wr32(heap, 0xc0000022);
        wr32(NEXT(heap), heap);
        wr32(PREV(heap), heap);
        add_space(heap + HEAP_HDR, n - AREA_HDR - HEAP_HDR);
    }
    uint32_t need = bytes + 4 < LEAST ? LEAST : (bytes + 7) & ~3u;
    addr p = first_fit(need);
    if (!p) {
        uint32_t n = bytes + 16 > 2048 ? bytes + 16 : 2048;
        n = (n + PAGE - 1) & ~(PAGE - 1);
        add_space(grow(n), n);
        p = first_fit(need);
    }
    return p;
}

void pool_free(addr p)
{
    addr b = p - 4;
    uint32_t kind = p >= area_top - committed && p < area_top ? rd32(b) & KIND_MASK : 0;
    if (kind != USED && kind != USED_LAST) rt_stop("release of %#x, not a heap block", p);
    wr32(b, rd32(b) - FREE_TO_USED);
    addr first = rd32(NEXT(heap));
    wr32(NEXT(b), first);
    wr32(PREV(b), heap);
    wr32(NEXT(heap), b);
    wr32(PREV(first), b);
}

/* ---- NEW and DISPOSE ---- */

/* A heap's header is at its end: the next heap, the first and last addresses
 * of its blocks, and its free list: the first free block and that block's
 * size.  Each free block holds the same two words for the one after it. */
#define HEAP_SIZE 16288u
#define HEAP_SPACE 16264u
static addr level;                          /* the level's record: +4 its heaps */

addr pas_alloc(uint32_t size)
{
    if (!level) {
        level = pool_alloc(10);
        memset(arena + level, 0, 10);
    }
    size = size < 8 ? 8 : (size + 7) & ~7u;
    if (size > HEAP_SPACE) return pool_alloc(size);
    for (addr h = rd32(level + 4); h; h = rd32(h))
        for (addr prev = h + 12; rd32(prev); prev = rd32(prev)) {
            uint32_t n = rd32(prev + 4);
            if (size != n && size + 8 > n) continue;
            addr b = rd32(prev);
            uint32_t next = rd32(b), next_size = rd32(b + 4);
            if (size == n) {
                wr32(prev, next);
                wr32(prev + 4, next_size);
            } else {
                wr32(prev, b + size);
                wr32(prev + 4, n - size);
                wr32(b + size, next);
                wr32(b + size + 4, next_size);
            }
            return b;
        }
    addr base = pool_alloc(HEAP_SIZE), h = base + HEAP_SPACE;
    wr32(h, rd32(level + 4));
    wr32(level + 4, h);
    wr32(h + 4, base);
    wr32(h + 8, h - 1);
    wr32(h + 12, size < HEAP_SPACE ? base + size : 0);
    wr32(h + 16, HEAP_SPACE - size);
    if (size < HEAP_SPACE) {
        wr32(base + size, 0);
        wr32(base + size + 4, 0);
    }
    return base;
}

void pas_free(addr a, uint32_t size)
{
    if (!a) rt_stop("DISPOSE of nil");
    size = size < 8 ? 8 : (size + 7) & ~7u;
    if (size > HEAP_SPACE) { pool_free(a); return; }
    addr h = level ? rd32(level + 4) : 0;
    while (h && (a < rd32(h + 4) || a > rd32(h + 8))) h = rd32(h);
    if (!h) rt_stop("DISPOSE of %#x, not from NEW", a);
    /* q holds the link to r, the last free block before a (or the header
     * itself), and r the link to n, the first after a. */
    addr r = h + 12, q = 0, n = rd32(r);
    while (n && n < a) { q = r; r = n; n = rd32(n); }
    if ((q && r + rd32(q + 4) > a) || (n && a + size > n)) rt_stop("DISPOSE of %#x, which is free", a);
    if (q && r + rd32(q + 4) == a) {
        wr32(q + 4, rd32(q + 4) + size);
        if (n && r + rd32(q + 4) == n) {
            wr32(q + 4, rd32(q + 4) + rd32(r + 4));
            uint32_t next = rd32(n), next_size = rd32(n + 4);
            wr32(r, next);
            wr32(r + 4, next_size);
        }
    } else if (n && a + size == n) {
        uint32_t next = rd32(n), next_size = rd32(n + 4);
        wr32(a, next);
        wr32(a + 4, next_size);
        wr32(r, a);
        wr32(r + 4, rd32(r + 4) + size);
    } else {
        uint32_t next = rd32(r), next_size = rd32(r + 4);
        wr32(a, next);
        wr32(a + 4, next_size);
        wr32(r, a);
        wr32(r + 4, size);
    }
}
