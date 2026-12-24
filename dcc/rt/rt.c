/* rt.c - see rt.h.  Every argument that is not `val_param' is an address. */
#include "rt.h"
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

uint8_t *arena;
uint32_t arena_size;
int rt_severity;

double rd_double(addr a)
{
    uint64_t b = (uint64_t)rd32(a) << 32 | rd32(a + 4);
    double d;
    memcpy(&d, &b, 8);
    return d;
}

void wr_double(addr a, double d)
{
    uint64_t b;
    memcpy(&b, &d, 8);
    wr32(a, (uint32_t)(b >> 32));
    wr32(a + 4, (uint32_t)b);
}

/* ---- storage ---- */

/* The heap is heap.c's.  The rest, mapped files and the run time's own, is
 * above it and never freed.  A file is mapped at a segment's start, as on
 * the node: mrh_$alloc's pools step through one with a word's addition, so
 * a window of 32 KB must not cross a multiple of 64 KB. */
#define SEGMENT 32768u
static addr heap_next, heap_limit;

static addr fresh(uint32_t n, uint32_t align)
{
    addr p = (heap_next + align - 1) & ~(align - 1);
    if (n > heap_limit || p > heap_limit - n) rt_stop("the arena is full");
    heap_next = p + n;
    return p;
}

static uint32_t pas_new(const uint32_t *a) { wr32(a[0], pas_alloc(a[1])); return 0; }
static uint32_t pas_dispose(const uint32_t *a)
{
    addr p = rd32(a[0]);
    wr32(a[0], 0);
    pas_free(p, a[1]);
    return 0;
}
static uint32_t rws_alloc(const uint32_t *a) { return pool_alloc(rd32(a[0])); }
static uint32_t rws_release(const uint32_t *a) { pool_free(rd32(a[0])); wr32(a[1], 0); return 0; }
static uint32_t rws_alloc_pool(const uint32_t *a) { return pool_alloc(rd32(a[1])); }

static uint32_t ms_crtemp(const uint32_t *a)
{
    uint32_t n = (rd32(a[3]) + 1023) & ~1023u;
    addr p = fresh(n, SEGMENT);
    memset(arena + p, 0, n);
    wr32(a[5], 0);
    return p;
}

static uint32_t ms_addmap(const uint32_t *a)
{
    uint32_t n = (rd32(a[2]) + 1023) & ~1023u;
    addr p = fresh(n, SEGMENT);
    memset(arena + p, 0, n);
    wr32(a[3], n);
    wr32(a[4], 0);
    return p;
}

static uint32_t ms_unmap(const uint32_t *a) { wr32(a[2], 0); return 0; }
static uint32_t stack_size(const uint32_t *a) { (void)a; return 0x200000; }

static uint32_t data_move(const uint32_t *a)
{
    memmove(arena + rd32(a[1]), arena + rd32(a[0]), rd32(a[2]));
    return 0;
}
static uint32_t c_bcopy(const uint32_t *a) { memmove(arena + a[1], arena + a[0], a[2]); return 0; }

/* ---- streams ---- */

enum {
    IOS_NOT_OPEN = 0x01270001, IOS_NO_MORE = 0x01270007, IOS_EOF = 0x01270009, IOS_EXISTS = 0x0127000e,
    IOS_NAME_NOT_FOUND = 0x01270015, IOS_OBJECT_NOT_FOUND = 0x0127001c,
    IOS_NO_RIGHTS = 0x0127002c, IOS_DIR_NOT_FOUND = 0x01270036,
    IOS_FAILED = 0x0127002a, IOS_TOO_SMALL = 0x0127fffa
};
#define OPT_WRITE 2
#define GET_PREVIEW 2
#define GET_NO_BOUNDARY 8

static struct stream {
    int open, writing, dirty, is_dir, tty, temporary;
    char path[PATH_MAX];                    /* as it was given */
    uint8_t *data;
    size_t size, room, pos;
    int64_t mtime;
    addr loan;                              /* IOS_$LOCATE's copy */
    int object;                             /* index in objects, or -1 */
    uint32_t type;                          /* the first word of the type's UID */
} st[64];

/* Files known by UID.  A mapped file has one region of the arena, so that
 * every window on it sees the same bytes. */
#define UID_HIGH 0x64636300u
#define ROOM 0x800000u
enum { T_UASC = 0x311, T_DIR = 0x312, T_COFF = 0x322, T_UNSTRUCT = 0x321 };
static struct object {
    char path[PATH_MAX];
    dev_t dev; ino_t ino;
    addr base;
    uint32_t room, len;
    int writing;
} *objects;
static int nobjects;

static int object_of(const char *path)
{
    struct stat sb;
    if (stat(path, &sb) < 0) return -1;
    for (int i = 0; i < nobjects; i++)
        if (objects[i].dev == sb.st_dev && objects[i].ino == sb.st_ino && !strcmp(objects[i].path, path)) return i;
    objects = realloc(objects, sizeof *objects * (size_t)(nobjects + 1));
    struct object *o = &objects[nobjects];
    memset(o, 0, sizeof *o);
    snprintf(o->path, sizeof o->path, "%s", path);
    o->dev = sb.st_dev; o->ino = sb.st_ino;
    o->len = (uint32_t)sb.st_size;
    return nobjects++;
}

static struct stream *stream(addr id, addr status)
{
    unsigned i = rd16(id);
    if (i >= 64 || !st[i].open) { wr32(status, IOS_NOT_OPEN); return NULL; }
    wr32(status, 0);
    return &st[i];
}

static void path_of(char *out, addr s, int n)
{
    if (n < 0 || n >= PATH_MAX) n = PATH_MAX - 1;
    while (n > 0 && arena[s + n - 1] == ' ') n--;
    memcpy(out, arena + s, n);
    out[n] = 0;
    const char *as = getenv("DCC_DIR");         /* a name of full_path's */
    size_t k = as ? strlen(as) : 0;
    if (k && !strncmp(out, as, k) && out[k] == '/') memmove(out, out + k + 1, strlen(out + k));
}

static uint32_t status_of_errno(void)
{
    switch (errno) {
    case ENOENT: return IOS_NAME_NOT_FOUND;
    case ENOTDIR: return IOS_DIR_NOT_FOUND;
    case EACCES: case EPERM: return IOS_NO_RIGHTS;
    default: return IOS_FAILED;
    }
}

static int new_stream(void)
{
    for (int i = 4; i < 64; i++)
        if (!st[i].open) {
            free(st[i].data);
            addr loan = st[i].loan;
            memset(&st[i], 0, sizeof st[i]);
            st[i].loan = loan;
            return i;
        }
    return -1;
}

/* A file to read that this machine does not have is looked for under
 * $DCC_ROOT: Apollo's sources include "/sys/ins/base.ins.c". */
static void under_root(char *path)              /* PATH_MAX bytes */
{
    const char *root = getenv("DCC_ROOT");
    char p[PATH_MAX];
    if (path[0] != '/' || !root || access(path, F_OK) == 0) return;
    if (snprintf(p, sizeof p, "%s%s", root, path) < (int)sizeof p && access(p, F_OK) == 0) strcpy(path, p);
}

static uint32_t ios_open(const uint32_t *a)
{
    int i = new_stream();
    if (i < 0) { wr32(a[3], IOS_NO_MORE); return 0x7fff; }
    struct stream *s = &st[i];
    struct stat sb;
    path_of(s->path, a[0], (int16_t)rd16(a[1]));
    under_root(s->path);
    s->writing = (rd16(a[2]) & OPT_WRITE) != 0;
    if (stat(s->path, &sb) < 0) { wr32(a[3], status_of_errno()); return 0x7fff; }
    s->is_dir = S_ISDIR(sb.st_mode);
    s->object = -1;
    s->type = s->is_dir ? T_DIR : T_UASC;
    s->mtime = sb.st_mtime;
    if (!s->is_dir) {
        FILE *f = fopen(s->path, "rb");
        if (!f) { wr32(a[3], status_of_errno()); return 0x7fff; }
        s->room = (size_t)sb.st_size + 1;
        s->data = malloc(s->room);
        s->size = fread(s->data, 1, s->room - 1, f);
        fclose(f);
    }
    s->open = 1;
    wr32(a[3], 0);
    return (uint32_t)i;
}

static uint32_t ios_create(const uint32_t *a)
{
    int i = new_stream();
    if (i < 0) { wr32(a[6], IOS_NO_MORE); return 0; }
    struct stream *s = &st[i];
    int n = (int16_t)rd16(a[1]);
    path_of(s->path, a[0], n);
    s->writing = 1;
    s->object = -1;
    s->type = rd32(a[2]);
    s->mtime = time(NULL);
    if (n == 0) s->temporary = 1;
    else {
        int fd = open(s->path, O_WRONLY | O_CREAT | (rd16(a[3]) == 0 ? O_EXCL : 0), 0666);
        if (fd < 0 && errno == EEXIST) { wr32(a[6], IOS_EXISTS); return 0; }
        if (fd < 0) { wr32(a[6], status_of_errno()); return 0; }
        close(fd);
        s->dirty = 1;
    }
    s->open = 1;
    wr16(a[5], (uint32_t)i);
    wr32(a[6], 0);
    return 0;
}

static int write_out(struct stream *s)
{
    if (s->object >= 0 && objects[s->object].writing) {
        struct object *o = &objects[s->object];
        FILE *f = fopen(s->path, "wb");
        if (!f) return -1;
        size_t n = o->len ? fwrite(arena + o->base, 1, o->len, f) : 0;
        o->writing = 0;
        return fclose(f) != 0 || n != o->len ? -1 : 0;
    }
    if (!s->dirty || s->temporary) return 0;
    FILE *f = fopen(s->path, "wb");
    if (!f) return -1;
    size_t n = s->size ? fwrite(s->data, 1, s->size, f) : 0;
    if (fclose(f) != 0 || n != s->size) return -1;
    s->dirty = 0;
    return 0;
}

static uint32_t ios_close(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[1]);
    if (!s || s->tty) return 0;
    if (write_out(s) < 0) wr32(a[1], status_of_errno());
    s->open = 0;
    return 0;
}

static uint32_t ios_delete(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[1]);
    if (!s || s->tty) return 0;
    if (!s->temporary) unlink(s->path);
    s->open = 0;
    return 0;
}

/* The bytes of the next record: up to and with the new-line, at most max. */
static size_t next_record(struct stream *s, uint32_t opt, uint32_t max, addr status)
{
    size_t left = s->size - s->pos, n = left;
    if (left == 0) { wr32(status, IOS_EOF); return 0; }
    if (!(opt & GET_NO_BOUNDARY)) {
        uint8_t *e = memchr(s->data + s->pos, '\n', left);
        if (e) n = (size_t)(e - (s->data + s->pos)) + 1;
    }
    if (n > max) {
        n = max;
        if (!(opt & GET_NO_BOUNDARY)) wr32(status, IOS_TOO_SMALL);
    }
    return n;
}

static uint32_t ios_get(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[4]);
    if (!s) return 0;
    uint32_t opt = rd16(a[1]);
    size_t n = next_record(s, opt, rd32(a[3]), a[4]);
    if (n) memcpy(arena + a[2], s->data + s->pos, n);
    if (!(opt & GET_PREVIEW)) s->pos += n;
    return (uint32_t)n;
}

static uint32_t ios_locate(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[4]);
    if (!s) return 0;
    uint32_t opt = rd16(a[1]);
    size_t n = next_record(s, opt, rd32(a[3]), a[4]);
    if (n > 4096) rt_stop("IOS_$LOCATE of %zu bytes", n);
    if (!s->loan) s->loan = fresh(4096, 8);
    if (n) memcpy(arena + s->loan, s->data + s->pos, n);
    wr32(a[2], s->loan);
    if (!(opt & GET_PREVIEW)) s->pos += n;
    return (uint32_t)n;
}

static void put(struct stream *s, addr b, uint32_t n)
{
    if (s->tty) { fwrite(arena + b, 1, n, s == &st[1] ? stdout : stderr); return; }
    if (s->pos + n > s->room) {
        s->room = (s->pos + n) * 2 + 4096;
        s->data = realloc(s->data, s->room);
    }
    if (s->pos > s->size) memset(s->data + s->size, 0, s->pos - s->size);
    memcpy(s->data + s->pos, arena + b, n);
    s->pos += n;
    if (s->pos > s->size) s->size = s->pos;
    s->dirty = 1;
}

static uint32_t ios_put(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[4]);
    if (s) put(s, a[2], rd32(a[3]));
    return 0;
}

static uint32_t stream_put(const uint32_t *a)   /* STREAM_$PUT_REC, _CHR */
{
    struct stream *s = stream(a[0], a[4]);
    if (s) put(s, rd32(a[1]), rd32(a[2]));
    return 0;
}

static uint32_t position(struct stream *s, addr opt)
{
    switch (rd16(opt)) {
    case 1: return 0;
    case 2: return (uint32_t)s->size;
    default: return (uint32_t)s->pos;
    }
}

static uint32_t ios_inq_pos(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[2]);
    return s ? position(s, a[1]) : 0;
}

static uint32_t ios_seek_key(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[2]);
    if (s && !s->tty) s->pos = rd32(a[1]);
    return 0;
}

static uint32_t ios_truncate(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[1]);
    if (s && !s->tty) { s->size = s->pos; s->dirty = 1; }
    return 0;
}

static uint32_t ios_obj_flags(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[1]);
    return s && !s->is_dir ? 1u << 2 : 0;       /* ios_$of_ascii */
}

static uint32_t ios_set_flag(const uint32_t *a) { stream(a[0], a[3]); return 0; }

static void give(addr out, addr len, const char *s, int max)
{
    int n = (int)strlen(s);
    if (n > max) n = max;
    memcpy(arena + out, s, n);
    wr16(len, (uint32_t)n);
}

static uint32_t ios_inq_name(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[3]);
    if (s) give(a[1], a[2], s->path, 256);
    return 0;
}

/* The full path of `path'.  $DCC_DIR, if set, is what the listing and the object
 * call the working directory: a reference made elsewhere can then be equal. */
static int full_path(const char *path, char *full)
{
    const char *as = getenv("DCC_DIR");
    char cwd[PATH_MAX], p[PATH_MAX];
    if (!realpath(path, full)) return 0;
    size_t n = as && getcwd(cwd, sizeof cwd) ? strlen(cwd) : 0;
    if (n && !strncmp(full, cwd, n) && full[n] == '/' && snprintf(p, sizeof p, "%s%s", as, full + n) < (int)sizeof p)
        strcpy(full, p);
    return 1;
}

static void path_name(struct stream *s, unsigned kind, addr out, addr len, int max)
{
    char full[PATH_MAX];
    const char *r = s->path;
    switch (kind) {
    case 0: {                                   /* leaf */
        const char *e = strrchr(r, '/');
        give(out, len, e && e[1] ? e + 1 : r, max);
        break;
    }
    case 6: wr16(len, 0); break;                /* residue */
    default:
        if (!full_path(r, full)) snprintf(full, sizeof full, "%s", r);
        give(out, len, full, max);
    }
}

static uint32_t ios_path_lc(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[5]);
    if (s) path_name(s, rd16(a[1]), a[3], a[4], (int16_t)rd16(a[2]));
    return 0;
}

static uint32_t ios_path(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[4]);
    if (s) path_name(s, rd16(a[1]), a[2], a[3], 256);
    return 0;
}

static uint32_t ios_type_uid(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[2]);
    if (s) { wr32(a[1], s->type); wr32(a[1] + 4, 0); }
    return 0;
}

#define EPOCH 315532800                         /* 1980 January 1, UTC */

static uint32_t clockh(int64_t t) { return (uint32_t)(((t - EPOCH) * 250000) >> 16); }

static uint32_t ios_file_attr(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[5]);
    if (!s) return 0;
    for (int i = 1; i <= 3; i++) wr32(a[i], clockh(s->mtime));
    wr32(a[4], (uint32_t)((s->size + 1023) / 1024));
    return 0;
}

static uint32_t name_get_path(const uint32_t *a)    /* name, len, room, out, out len, status */
{
    char p[PATH_MAX], full[PATH_MAX];
    path_of(p, a[0], (int16_t)rd16(a[1]));
    under_root(p);
    if (!full_path(p, full)) { wr32(a[5], status_of_errno()); return 0; }
    give(a[3], a[4], full, (int16_t)rd16(a[2]));
    wr32(a[5], 0);
    return 0;
}

static uint32_t name_resolve(const uint32_t *a)
{
    char p[PATH_MAX];
    path_of(p, a[0], (int16_t)rd16(a[1]));
    int o = object_of(p);
    wr32(a[2], o < 0 ? 0 : UID_HIGH);
    wr32(a[2] + 4, o < 0 ? 0 : (uint32_t)o + 1);
    wr32(a[3], o < 0 ? 0x000e0007 : 0);
    return 0;
}

static uint32_t ios_obj_uid(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[2]);
    if (!s) return 0;
    if (s->object < 0) s->object = object_of(s->path);
    if (s->object < 0) { wr32(a[2], IOS_OBJECT_NOT_FOUND); return 0; }
    wr32(a[1], UID_HIGH);
    wr32(a[1] + 4, (uint32_t)s->object + 1);
    return 0;
}

/* A name of no characters takes the file's name away; the object is written
 * under the name it has when the stream is closed. */
static uint32_t ios_change_name(const uint32_t *a)
{
    struct stream *s = stream(a[0], a[3]);
    int n = (int16_t)rd16(a[2]);
    char p[PATH_MAX];
    if (!s) return 0;
    if (s->object < 0) s->object = object_of(s->path);
    if (n == 0) return 0;
    path_of(p, a[1], n);
    struct stat one, two;
    if (stat(p, &one) == 0 && stat(s->path, &two) == 0 && one.st_ino == two.st_ino && one.st_dev == two.st_dev) return 0;
    if (access(p, F_OK) == 0) { wr32(a[3], IOS_EXISTS); return 0; }
    if (rename(s->path, p) < 0) { wr32(a[3], status_of_errno()); return 0; }
    snprintf(s->path, sizeof s->path, "%s", p);
    return 0;
}

static struct object *object(addr uid, addr status)
{
    uint32_t i = rd32(uid + 4);
    if (rd32(uid) != UID_HIGH || i == 0 || i > (uint32_t)nobjects) { wr32(status, 0x000f0001); return NULL; }
    wr32(status, 0);
    return &objects[i - 1];
}

static uint32_t mapl_uid(const uint32_t *a)
{
    struct object *o = object(a[0], a[7]);
    uint32_t start = rd32(a[1]), n = rd32(a[2]);
    if (!o) return 0;
    int write = rd16(a[4]) == 2 || rd16(a[4]) == 3;
    if (!o->base) {
        o->room = write ? ROOM : (o->len + 1024) & ~1023u;
        o->base = fresh(o->room, SEGMENT);
        memset(arena + o->base, 0, o->room);
        if (!write && o->len) {
            FILE *f = fopen(o->path, "rb");
            if (!f || fread(arena + o->base, 1, o->len, f) != o->len) { wr32(a[7], 0x00060007); if (f) fclose(f); return 0; }
            fclose(f);
        }
    }
    if (write) o->writing = 1;
    if (start >= o->room) rt_stop("map of %#x bytes at %#x of %s", n, start, o->path);
    if (n > o->room - start) n = o->room - start;
    if (!write && !o->writing && n > o->len - start) n = o->len - start;
    wr32(a[6], n);
    return o->base + start;
}

static uint32_t set_len(const uint32_t *a)
{
    struct object *o = object(a[0], a[2]);
    if (o) o->len = rd32(a[1]);
    return 0;
}

static uint32_t attributes(const uint32_t *a)
{
    struct object *o = object(a[0], a[2]);
    if (!o) return 0;
    memset(arena + a[1], 0, 64);
    memcpy(arena + a[1] + 4, arena + a[0], 8);
    wr32(a[1] + 12, T_UNSTRUCT);
    wr32(a[1] + 28, o->len);
    return 0;
}

static uint32_t read_lock(const uint32_t *a) { wr32(a[2], 0x000f0005); return 0; }

/* The program's own object, for its version: a COFF header whose version
 * stamp is the compiler's edit number. */
#define EDIT 691
#define MAGIC 0x197                             /* coff_$magic */
#define DATED 0                                 /* as cc 6.9 writes it into .mir */
static uint32_t my_uid(const uint32_t *a)
{
    static int mine = -1;
    if (mine < 0) {
        objects = realloc(objects, sizeof *objects * (size_t)(nobjects + 1));
        struct object *o = &objects[mine = nobjects++];
        memset(o, 0, sizeof *o);
        o->len = 1024;
        o->room = 1024;
        o->base = fresh(1024, SEGMENT);
        memset(arena + o->base, 0, 1024);
        wr16(o->base, MAGIC);
        wr32(o->base + 4, DATED);
        wr16(o->base + 22, EDIT);
    }
    wr32(a[1], UID_HIGH);
    wr32(a[1] + 4, (uint32_t)mine + 1);
    wr32(a[2], 0);
    wr32(a[3], 0);
    return 0;
}

static uint32_t mixcase(const uint32_t *a) { (void)a; return 0xff; }

/* NAME_$STRIP_LEAF_LC: a path's directory length, its leaf and the leaf's
 * length (without the DOWNCASE rules). */
static uint32_t strip_leaf(const uint32_t *a)
{
    const uint8_t *p = arena + a[0] - 1;        /* p[1] is the first character */
    int n = (int16_t)rd16(a[1]), max = (int16_t)rd16(a[2]), start = 1, leaf, dir, i;
    wr32(a[6], 0);
    if (n > 1024) { wr32(a[6], 0x000e0004); return 0; }
    while (n > 2 && p[n] == '/') n--;
    if (n == 2 && p[1] != '/' && p[2] == '/') n = 1;
    if (n <= 0) leaf = dir = 0;
    else if (n == 1 && p[1] == '~') { leaf = 0; dir = 1; }
    else if (n == 1 && p[1] == '.') { leaf = 1; dir = 0; }
    else {
        if (n == 2 && p[1] == '.' && p[2] == '.') i = 0;
        else for (i = n; i > 0 && p[i] != '/'; i--) ;
        leaf = n - i;
        if (leaf > 255) { wr32(a[6], 0x000e000b); return 0; }
        dir = i;
        start = i + 1;
        if (dir > 1 && p[dir] == '/' && (dir != 2 || p[1] != '/')) dir--;
    }
    if (leaf > max) { leaf = max; wr32(a[6], 0x000e002d); }
    if (leaf > 0) memmove(arena + a[4], p + start, leaf);
    wr16(a[3], (uint32_t)dir);
    wr16(a[5], (uint32_t)leaf);
    return 0;
}

/* ---- times ---- */

static void wr_clock(addr p, int64_t us)        /* 4-microsecond units, 48 bits */
{
    int64_t c = us / 4;
    wr32(p, (uint32_t)(c >> 16));
    wr16(p + 4, (uint32_t)c);
}

static int64_t now_us(void)
{
    struct timeval t;
    gettimeofday(&t, NULL);
    return ((int64_t)t.tv_sec - EPOCH) * 1000000 + t.tv_usec;
}

static long zone(void) { time_t t = time(NULL); return localtime(&t)->tm_gmtoff; }

static uint32_t time_clock(const uint32_t *a) { wr_clock(a[0], now_us()); return 0; }
static uint32_t local_time(const uint32_t *a) { wr_clock(a[0], now_us() + zone() * 1000000LL); return 0; }
static uint32_t local_offset(const uint32_t *a)
{
    int64_t c = (int64_t)rd32(a[0]) << 16 | rd16(a[0] + 4);
    wr_clock(a[0], c * 4 + zone() * 1000000LL);
    return 0;
}

static uint32_t cal_info(const uint32_t *a)
{
    time_t t = time(NULL);
    struct tm *l = localtime(&t);
    char n[5];
    snprintf(n, sizeof n, "%-4.4s", l->tm_zone);
    wr16(a[0], (uint32_t)(l->tm_gmtoff / 60));
    memcpy(arena + a[0] + 2, n, 4);
    memset(arena + a[0] + 6, 0, 6);
    return 0;
}

static uint32_t cput(const uint32_t *a)
{
    struct rusage r;
    getrusage(RUSAGE_SELF, &r);
    wr_clock(a[0], r.ru_utime.tv_sec * 1000000LL + r.ru_utime.tv_usec);
    return 0;
}

static uint32_t c_time(const uint32_t *a)
{
    uint32_t t = (uint32_t)time(NULL);
    if (a[0]) wr32(a[0], t);
    return t;
}

static uint32_t initdate(const uint32_t *a)
{
    (void)a;
    time_t t = time(NULL);
    char *s = asctime(localtime(&t));
    addr d = rt_symbol("MR_DATE"), h = rt_symbol("MR_TIME");
    memcpy(arena + d, s + 4, 7);
    memcpy(arena + d + 7, s + 20, 4);
    memcpy(arena + h, s + 11, 8);
    return 0;
}

static uint32_t who_am_i(const uint32_t *a) { wr32(a[0], 1); wr32(a[0] + 4, (uint32_t)getpid()); return 0; }
static uint32_t proc_info(const uint32_t *a)
{
    memset(arena + a[1], 0, (size_t)(int16_t)rd16(a[2]));
    wr32(a[3], 0);
    return 0;
}

/* ---- the program ---- */

static addr args;
static int nargs;

static uint32_t get_args(const uint32_t *a) { wr16(a[0], (uint32_t)nargs); wr32(a[1], args); return 0; }

static uint32_t set_severity(const uint32_t *a)
{
    int s = (int16_t)rd16(a[0]);
    rt_severity = s < 0 || s > 15 ? 15 : s;
    return 0;
}

static uint32_t pgm_exit(const uint32_t *a) { (void)a; rt_unwind((uint32_t)rt_severity); return 0; }
static uint32_t pfm_signal(const uint32_t *a) { rt_unwind(rd32(a[0])); return 0; }
static uint32_t static_cleanup(const uint32_t *a) { wr32(a[1], 0); return 0; }
static uint32_t nothing(const uint32_t *a) { (void)a; return 0; }

/* ---- the aarch64 back end's text (a64/a64_gen.pas) ---- */

/* It is kept until its end: a failed compilation leaves no file. */
static char *asm_text;
static size_t asm_len, asm_room;

static uint32_t asm_line(const uint32_t *a)     /* text, len */
{
    size_t n = (size_t)(uint16_t)a[1];
    if (asm_len + n + 1 > asm_room) {
        asm_room = 2 * asm_room + n + 65536;
        asm_text = realloc(asm_text, asm_room);
        if (!asm_text) rt_stop("no memory for the assembler text");
    }
    memcpy(asm_text + asm_len, arena + a[0], n);
    asm_len += n;
    asm_text[asm_len++] = '\n';
    return 0;
}

/* $DCC_S, or the source's name with .s for .c in the working directory. */
static uint32_t asm_close(const uint32_t *a)    /* keep */
{
    char p[PATH_MAX] = "";
    const char *out = getenv("DCC_S");
    if (out) snprintf(p, sizeof p, "%s", out);
    for (int i = 1; !out && i < nargs; i++) {
        addr r = rd32(args + 4 * (uint32_t)i);
        int n = (int)rd16(r);
        const char *s = (char *)arena + r + 2;
        if (n > 2 && s[0] != '-' && s[n - 2] == '.' && s[n - 1] == 'c') {
            int leaf = n;
            while (leaf > 0 && s[leaf - 1] != '/') leaf--;
            snprintf(p, sizeof p, "%.*ss", n - 1 - leaf, s + leaf);
            break;
        }
    }
    if (!p[0]) rt_stop("no name for the assembler text: set DCC_S");
    if (a[0] & 0xff) {
        FILE *f = fopen(p, "w");
        if (!f || fwrite(asm_text, 1, asm_len, f) != asm_len || fclose(f)) rt_stop("cannot write %s", p);
    } else
        unlink(p);                              /* not an older one's */
    asm_len = 0;
    return 0;
}

static uint32_t get_var(const uint32_t *a)
{
    char n[256];
    int k = (int16_t)rd16(a[1]);
    if (k > 255) k = 255;
    memcpy(n, arena + a[0], k);
    n[k] = 0;
    const char *v = getenv(n);
    if (!v) { wr32(a[2], 0); wr16(a[3], 0); return 0; }
    int l = (int)strlen(v);
    addr p = fresh((uint32_t)l + 1, 8);
    memcpy(arena + p, v, l + 1);
    wr32(a[2], p);
    wr16(a[3], (uint32_t)l);
    return 0xff;
}

static uint32_t set_var(const uint32_t *a)
{
    char n[256], v[1025];
    int k = (int16_t)rd16(a[1]), l = (int16_t)rd16(a[3]);
    if (k > 255) k = 255;
    if (l > 1024) l = 1024;
    memcpy(n, arena + a[0], k); n[k] = 0;
    memcpy(v, arena + a[2], l); v[l] = 0;
    return setenv(n, v, 1) == 0 ? 0xff : 0;
}

/* ERROR_$FIND_TEXT: the texts of the statuses this run time makes. */
static uint32_t find_text(const uint32_t *a)
{
    static const struct { uint32_t s; const char *sub, *mod, *text; } T[] = {
        { IOS_NOT_OPEN, "stream manager", "IOS", "operation attempted on unopened stream" },
        { IOS_NAME_NOT_FOUND, "stream manager", "IOS", "name not found" },
        { IOS_DIR_NOT_FOUND, "stream manager", "IOS", "couldn't find directory in pathname" },
        { IOS_NO_RIGHTS, "stream manager", "IOS", "no rights to access object" },
        { IOS_FAILED, "stream manager", "IOS", "operation failed" },
        { IOS_EOF, "stream manager", "IOS", "end of file" },
    };
    static addr buf;
    uint32_t s = rd32(a[0]);
    const char *t[3] = { "", "", "" };
    for (size_t i = 0; i < sizeof T / sizeof *T; i++)
        if (T[i].s == s) { t[0] = T[i].sub; t[1] = T[i].mod; t[2] = T[i].text; }
    if (!buf) buf = fresh(384, 8);
    for (int i = 0; i < 3; i++) {
        size_t n = strlen(t[i]);
        memcpy(arena + buf + 128 * i, t[i], n);
        wr32(a[1 + 2 * i], buf + 128 * (uint32_t)i);
        wr16(a[2 + 2 * i], (uint32_t)n);
    }
    return 0;
}

static uint32_t dlog10(const uint32_t *a) { wr_double(a[0], log10(rd_double(a[1]))); return 0; }
static uint32_t dpow(const uint32_t *a) { wr_double(a[0], pow(rd_double(a[1]), rd_double(a[2]))); return 0; }
static uint32_t dpowi(const uint32_t *a) { wr_double(a[0], pow(rd_double(a[1]), (int32_t)rd32(a[2]))); return 0; }

/* LIB_$CV_FP_IN: decimal digits to a double, step by step as syslib.881's
 * lib_$cvfp_io.pas does it in the 68881's registers, whose fractions have 64
 * bits.  The last digit of a constant depends on it (cc 6.9's 1e289 is not the
 * nearest double), and arm64 has no such arithmetic.
 * Here a number is m * 2**e, m with its top bit set, or 0. */
struct x { uint64_t m; int e; };

static struct x x_round(unsigned __int128 v, int e, int sticky, int bits)
{
    struct x r = { 0, 0 };
    if (!v) return r;
    int n = (uint64_t)(v >> 64) ? 128 - __builtin_clzll((uint64_t)(v >> 64)) : 64 - __builtin_clzll((uint64_t)v);
    int s = n - bits;
    if (s > 0) {
        unsigned __int128 low = v & (((unsigned __int128)1 << s) - 1), half = (unsigned __int128)1 << (s - 1);
        v >>= s;
        if (low > half || (low == half && (sticky || (v & 1)))) v++;
        if (v >> bits) { v >>= 1; s++; }
    } else v <<= -s;
    r.m = (uint64_t)v << (64 - bits);
    r.e = e + s - (64 - bits);
    return r;
}
static struct x x_mul(struct x a, struct x b) { return x_round((unsigned __int128)a.m * b.m, a.e + b.e, 0, 64); }
static struct x x_div(struct x a, struct x b)
{
    if (!a.m) return a;
    unsigned __int128 n = (unsigned __int128)a.m << 63, q = n / b.m, r = n % b.m;   /* 63 or 64 bits */
    q = q << 64 | (r << 64) / b.m;
    r = (r << 64) % b.m;
    return x_round(q, a.e - b.e - 127, r != 0, 64);
}
static struct x x_double(struct x a) { return x_round(a.m, a.e, 0, 53); }
static struct x x_of(double d)
{
    int e;
    d = frexp(d, &e);
    return x_round((uint64_t)ldexp(d, 53), e - 53, 0, 64);
}

static uint32_t cv_fp_in(const uint32_t *a)     /* s, len, exp, neg, dbl, result, overflow */
{
    const uint8_t *s = arena + a[0];
    int len = (int16_t)a[1], e = (int16_t)a[2], neg = (a[3] & 0x80) != 0, dbl = (a[4] & 0x80) != 0;
    int i = 0, nd = 0;
    struct x v = { 0, 0 };
    arena[a[6]] = 0;
    while (i < len && (s[i] == '0' || s[i] == ' ')) i++;
    for (; i < len; i++) {
        if (nd == 18) { e++; continue; }
        /* 18 digits are less than 2**64: exact. */
        uint64_t whole = v.m ? v.m >> -v.e : 0;
        v = x_round((unsigned __int128)whole * 10 + (s[i] == ' ' ? 0 : s[i] - '0'), 0, 0, 64);
        nd++;
    }
    if (e < -327) v.m = 0;
    int n = e < 0 ? -e : e;
    uint32_t hi = 0, lo = 0;
    int x = 0;                                  /* the result's exponent as a double's field */
    if (v.m && e) {
        if (n > 327) { arena[a[6]] = 0xff; return 0; }
        if (n > 307) { n -= 20; v = x_mul(v, x_of(e > 0 ? 1e20 : 1e-20)); }
        int k = n & ~31;
        static const double tens[] = {
            1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10, 1e11, 1e12, 1e13, 1e14, 1e15, 1e16,
            1e17, 1e18, 1e19, 1e20, 1e21, 1e22, 1e23, 1e24, 1e25, 1e26, 1e27, 1e28, 1e29, 1e30, 1e31, 1e32 };
        struct x f = x_of(tens[n - k]);
        if (k) {
            struct x p = x_of(tens[32]), q = p;
            for (int j = k / 32; j > 1; j--) q = x_mul(q, p);
            q = x_double(q);
            if (n > 290) q = x_mul(q, x_of(0.9999999999999996));
            f = x_mul(q, f);
        }
        f = x_double(f);
        v = e > 0 ? x_mul(v, f) : x_div(v, f);
    }
    if (v.m) { v = x_double(v); x = v.e + 63 + 1023; }
    if (dbl) {
        if (x > 2047) { arena[a[6]] = 0xff; return 0; }
        if (x == 2047) { hi = 0x7fefffff; lo = 0xffffffff; }
        else if (v.m && x > 0) {
            uint64_t d = (uint64_t)x << 52 | (v.m >> 11 & 0xfffffffffffffull);
            hi = (uint32_t)(d >> 32);
            lo = (uint32_t)d;
        }
        wr32(a[5], neg && (hi | lo) ? hi | 0x80000000 : hi);
        wr32(a[5] + 4, lo);
        return 0;
    }
    if (x > 1151) { arena[a[6]] = 0xff; return 0; }
    if (x == 1151) hi = 0x7f7fffff;
    else if (v.m && x >= 897) {
        struct x f = x_round(v.m, v.e, 0, 24);
        hi = (uint32_t)(f.e + 63 + 127) << 23 | (uint32_t)(f.m >> 40 & 0x7fffff);
    }
    wr32(a[5], neg && hi ? hi | 0x80000000 : hi);
    return 0;
}

/* ---- the preprocessor ----
 * Apollo's is a program of its own (/usr/apollo/lib/cpp INPUT OUTPUT
 * options).  Here: $DCC_CPP, called the same way, or clang's. */
static char cpp_output[64];

static uint32_t cpp_present(const uint32_t *a)      /* (found, path) */
{
    const char *p = getenv("DCC_CPP");
    wr32(rd32(a[0]), p && access(p, X_OK) != 0 ? 0xffffffff : 0);
    return 0;
}

static uint32_t cpp_delete(const uint32_t *a) { unlink((char *)arena + rd32(a[0])); return 0; }

/* clang's output without the markers' flags and what precedes the source. */
static int copy_markers(FILE *in, const char *source, const char *out)
{
    FILE *o = fopen(out, "w");
    char line[8192], name[4096];
    int started = 0, n;
    if (!o) return -1;
    while (fgets(line, sizeof line, in)) {
        if (sscanf(line, "# %d \"%4095[^\"]\"", &n, name) == 2) {
            if (!started) {
                size_t l = strlen(line);
                if (strcmp(name, source) || l < 3 || line[l - 2] != '2') continue;
                started = 1;
            }
            fprintf(o, "# %d \"%s\"\n", n, name);
        } else if (started) fputs(line, o);
    }
    return fclose(o);
}

static uint32_t run_cpp(const uint32_t *a)          /* argv, a pointer to the status by address */
{
    char *v[1024];
    int n = 0, status = 0, fd[2];
    addr argv = a[0];
    const char *own = getenv("DCC_CPP");
    if (rd8(rd32(argv + 8)) != '-') {
        snprintf(cpp_output, sizeof cpp_output, "/tmp/cppaXXXXXX");
        int t = mkstemp(cpp_output);
        if (t < 0) { wr32(rd32(a[1]), 1); return 1; }
        close(t);
        addr p = fresh((uint32_t)strlen(cpp_output) + 1, 8);
        strcpy((char *)arena + p, cpp_output);
        wr32(argv + 8, p);
    }
    const char *source = (char *)arena + rd32(argv + 4), *out = (char *)arena + rd32(argv + 8);
    if (own) { v[n++] = (char *)own; v[n++] = (char *)source; v[n++] = (char *)out; }
    else {
        static const char *c[] = { "/usr/bin/clang", "-E", "-undef", "-nostdinc", "-w", "-x", "c", "-std=c89" };
        for (size_t i = 0; i < sizeof c / sizeof *c; i++) v[n++] = (char *)c[i];
    }
    for (int i = 3; rd32(argv + 4 * (uint32_t)i) && n < 1000; i++) v[n++] = (char *)arena + rd32(argv + 4 * (uint32_t)i);
    if (!own) v[n++] = (char *)source;
    v[n] = NULL;
    fflush(NULL);
    if (pipe(fd) < 0) return 1;
    pid_t child = fork();
    if (child == 0) {
        if (!own) dup2(fd[1], 1);
        close(fd[0]); close(fd[1]);
        execv(v[0], v);
        _exit(127);
    }
    close(fd[1]);
    FILE *in = fdopen(fd[0], "r");
    if (!own) copy_markers(in, source, out);
    fclose(in);
    waitpid(child, &status, 0);
    wr32(rd32(a[1]), (uint32_t)status);
    return (uint32_t)status;
}

/* LOADER_$KG_LOOKUP: the known global table, from the file $DCC_KGT
 * (lines "name kind size": f a function, d data, s a section).  Without
 * the file nothing is known. */
static struct kgt { char *name; char kind; uint32_t size; } *kgt;
static int kgt_n = -1;

static void kgt_read(void)
{
    const char *p = getenv("DCC_KGT");
    FILE *f = p ? fopen(p, "r") : NULL;
    char n[1024], k;
    unsigned z;
    kgt_n = 0;
    if (!f) return;
    while (fscanf(f, "%1023s %c %u", n, &k, &z) == 3) {
        if (kgt_n % 1024 == 0) kgt = realloc(kgt, (size_t)(kgt_n + 1024) * sizeof *kgt);
        kgt[kgt_n++] = (struct kgt){ strdup(n), k, z };
    }
    fclose(f);
}

/* KG_$LOOKUP: a routine's address by its name, 32 characters.  unix_objmod.pas
 * asks only whether these two are there, then calls them by name. */
static uint32_t kg_address(const uint32_t *a)
{
    const char *name = (char *)arena + a[0];
    return !memcmp(name, "EV_$GET_VAR ", 12) || !memcmp(name, "C_$DECODE_VERSION ", 18) ? 4 : 0;
}

static uint32_t kg_lookup(const uint32_t *a)        /* name, len, section size, options, address */
{
    enum { KNOWN = 1 << 1, FUNCTION = 1 << 3, DATA = 1 << 4, SECTION = 1 << 5, F_ONLY = 1 << 2, D_ONLY = 1 << 3 };
    const char *name = (char *)arena + a[0];
    uint32_t len = rd16(a[1]), size = rd32(a[2]), opts = rd16(a[3]);
    if (kgt_n < 0) kgt_read();
    wr32(a[4], 0);
    /* Looked up to be called (seg_size.pas); there is no such code here. */
    if (len == 8 && !memcmp(name, "seg_size", 8)) return 0;
    for (int i = 0; i < kgt_n; i++) {
        const struct kgt *g = &kgt[i];
        if (strlen(g->name) != len || memcmp(g->name, name, len)) continue;
        if (size == 0xffffffff) {
            if (g->kind == 'f' && !(opts & D_ONLY)) return KNOWN | FUNCTION;
            if (g->kind == 'd' && !(opts & F_ONLY)) return KNOWN | DATA;
        } else if (g->kind == 's' && size <= g->size) return KNOWN | SECTION;
    }
    return 0;
}

const struct rt_name rt_names[] = {
    { "PAS_$NEW", "ll", pas_new },
    { "PAS_$DISPOSE", "ll", pas_dispose },
    { "RWS_$ALLOC_HEAP", "l", rws_alloc },
    { "RWS_$ALLOC_RW", "l", rws_alloc },
    { "RWS_$RELEASE_HEAP", "ll", rws_release },
    { "RWS_$ALLOC_HEAP_POOL", "ll", rws_alloc_pool },
    { "RWS_$ALLOC_RW_POOL", "ll", rws_alloc_pool },
    { "MS_$CRTEMP", "llllll", ms_crtemp },
    { "MS_$ADDMAP", "lllll", ms_addmap },
    { "MS_$UNMAP", "lll", ms_unmap },
    { "AS_INFO_$STACK_SIZE", "", stack_size },
    { "LIB_$DATA_MOVE", "lll", data_move },
    { "BCOPY", "lll", c_bcopy },
    { "IOS_$OPEN", "llll", ios_open },
    { "IOS_$CREATE", "lllllll", ios_create },
    { "IOS_$CLOSE", "ll", ios_close },
    { "IOS_$DELETE", "ll", ios_delete },
    { "IOS_$GET", "lllll", ios_get },
    { "IOS_$LOCATE", "lllll", ios_locate },
    { "IOS_$PUT", "lllll", ios_put },
    { "STREAM_$PUT_REC", "lllll", stream_put },
    { "STREAM_$PUT_CHR", "lllll", stream_put },
    { "IOS_$INQ_BYTE_POS", "lll", ios_inq_pos },
    { "IOS_$INQ_SHORT_KEY", "lll", ios_inq_pos },
    { "IOS_$SEEK_SHORT_KEY", "lll", ios_seek_key },
    { "IOS_$TRUNCATE", "ll", ios_truncate },
    { "IOS_$INQ_OBJ_FLAGS", "ll", ios_obj_flags },
    { "IOS_$SET_OBJ_FLAG", "llll", ios_set_flag },
    { "IOS_$SET_CONN_FLAG", "llll", ios_set_flag },
    { "IOS_$INQ_NAME", "llll", ios_inq_name },
    { "IOS_$INQ_PATH_NAME", "lllll", ios_path },
    { "IOS_$INQ_PATH_NAME_LC", "llllll", ios_path_lc },
    { "IOS_$INQ_TYPE_UID", "lll", ios_type_uid },
    { "IOS_$INQ_FILE_ATTR", "llllll", ios_file_attr },
    { "NAME_$GET_PATH_LC", "llllll", name_get_path },
    { "NAME_$RESOLVE", "llll", name_resolve },
    { "NAME_$RESOLVE_STOP_SHORT", "llll", name_resolve },
    { "NAME_$STRIP_LEAF_LC", "lllllll", strip_leaf },
    { "TIME_$CLOCK", "l", time_clock },
    { "CAL_$GET_LOCAL_TIME", "l", local_time },
    { "CAL_$APPLY_LOCAL_OFFSET", "l", local_offset },
    { "CAL_$GET_INFO", "l", cal_info },
    { "PROC1_$GET_CPUT", "l", cput },
    { "PROC2_$WHO_AM_I", "l", who_am_i },
    { "PROC2_$GET_INFO", "llll", proc_info },
    { "TIME", "l", c_time },
    { "INITDATE", "", initdate },
    { "PGM_$GET_ARGS", "ll", get_args },
    { "PGM_$SET_SEVERITY", "l", set_severity },
    { "PGM_$EXIT", "", pgm_exit },
    { "PFM_$SIGNAL", "l", pfm_signal },
    { "PFM_$ERROR_TRAP", "l", pfm_signal },
    { "CACHE_$CLEAR", "", nothing },             /* after a trampoline is made on the stack */
    { "PFM_$ENABLE", "", nothing },
    { "PFM_$INHIBIT", "", nothing },
    { "PFM_$STATIC_CLEANUP", "ll", static_cleanup },
    { "EV_$GET_VAR", "llll", get_var },
    { "EV_$SET_VAR", "llll", set_var },
    { "ERROR_$FIND_TEXT", "lllllll", find_text },
    { "FTN_$DLOG10", "ll", dlog10 },
    { "XDLOG10", "ll", dlog10 },
    { "R8_EXPON", "lll", dpow },
    { "R8I4_EXPON", "lll", dpowi },
    { "CVFP_$E61", "lll", dpowi },
    { "LIB_$CV_FP_IN", "lwwbbll", cv_fp_in },
    { "COMPILER_$WRITE_REPORT", "lllllll", nothing },
    { "C_CPP_PRESENT", "ll", cpp_present },
    { "C_DELETE_TEMP", "l", cpp_delete },
    { "C_RUN_ACPP", "ll", run_cpp },
    { "LOADER_$KG_LOOKUP", "lllll", kg_lookup },
    { "KG_$LOOKUP", "l", kg_address },
    { "MST_$GET_UID", "llll", my_uid },
    { "MS_$MAPL_UID", "llllllll", mapl_uid },
    { "FILE_$SET_LEN", "lll", set_len },
    { "FILE_$ATTRIBUTES", "lll", attributes },
    { "FILE_$READ_LOCK_ENTRYU", "lll", read_lock },
    { "IOS_$INQ_OBJ_UID", "lll", ios_obj_uid },
    { "IOS_$CHANGE_PATH_NAME", "llll", ios_change_name },
    { "NAME_$FORCE_MIXCASE", "l", mixcase },
    { "A64_$LINE", "lw", asm_line },
    { "A64_$CLOSE", "b", asm_close },
    { NULL, NULL, NULL }
};

void rt_init(addr low, addr heap_top, addr end, int argc, char **argv)
{
    heap_init(low, heap_top);
    heap_next = heap_top;
    heap_limit = end;
    unsetenv("DCC_FILL");
    for (int i = 0; i < 4; i++) st[i].open = st[i].tty = 1;
    nargs = argc;
    args = fresh(4 * ((uint32_t)argc + 1), 8);
    memset(arena + args, 0, 4 * ((size_t)argc + 1));
    for (int i = 0; i < argc; i++) {
        uint32_t n = (uint32_t)strlen(argv[i]);
        addr p = fresh(n + 3, 2);
        wr16(p, n);
        memcpy(arena + p + 2, argv[i], n + 1);
        wr32(args + 4 * (uint32_t)i, p);
    }
}

void rt_flush(void)
{
    fflush(stdout);
    fflush(stderr);
}
