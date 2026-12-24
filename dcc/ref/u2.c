










































extern	struct	_iobuf {
	unsigned char	*_ptr #attribute[aligned(1)];
	short	_cnt;
	unsigned char	*_base #attribute[aligned(1)];
	short	_flag;
	short	_file;
} _iob[];


















































extern struct _iobuf	_iob[];
extern unsigned char *_bufendtab[];







extern struct _iobuf	*fopen(char *filename, char *type);
extern struct _iobuf	*fdopen(int filedes, char *type);
extern struct _iobuf	*freopen(char *filename, char *type, struct _iobuf *stream);
extern struct _iobuf	*popen(char *command, char *type);
extern struct _iobuf	*tmpfile(void);
extern long	ftell(struct _iobuf *stream);
extern void	rewind(struct _iobuf *stream);
extern void	setbuf(struct _iobuf *stream, char *buf);
extern void	setbuffer(struct _iobuf *stream, char *buf, int size);
extern void	setlinebuf(struct _iobuf *stream);
extern void     perror(char *s);
extern char	*ctermid(char *s);
extern char	*cuserid(char *s);
extern char	*fgets(char *s, int n, struct _iobuf *stream);
extern char	*gets(char *s);
extern char	*tempnam(char *dir, char *pfx);
extern char	*tmpnam(char *s);
extern int	fclose(struct _iobuf *stream);
extern int	fflush(struct _iobuf *stream);
extern int	fread(void *ptr, unsigned size, unsigned nitems, struct _iobuf *stream);
extern int	fwrite(void *ptr, unsigned size, unsigned nitems, struct _iobuf *stream);
extern int	fseek(struct _iobuf *stream, long offset, int ptrname);
extern int	fgetc(struct _iobuf *stream);
extern int	getw(struct _iobuf *stream);
extern int	pclose(struct _iobuf *stream);
extern int	printf(char *format, ...);
extern int	fprintf(struct _iobuf *stream, char *format, ...);
extern int	vprintf(char *format, ...);
extern int	vfprintf(struct _iobuf *stream, char *format, ...);
extern int	vsprintf(char *s, char *format, ...);
extern int	fputc(int c, struct _iobuf *stream);
extern int	putw(int w, struct _iobuf *stream);
extern int	puts(char *s);
extern int	fputs(char *s, struct _iobuf *stream);
extern int	scanf(char *format, ...);
extern int	fscanf(struct _iobuf *stream, char *format, ...);
extern int	sscanf(char *s, char *format, ...);
extern int	setvbuf(struct _iobuf *stream, char *buf, int type, int size);
extern int	system(char *string);
extern int	ungetc(int c, struct _iobuf *stream);

extern char	*sprintf(char *s, char *format, ...);	

extern int	_filbuf(struct _iobuf *iop);
extern int	_flsbuf(unsigned c, struct _iobuf *iop);























extern	char	_ctype_[];



















































































	













	













	

































































extern int errno;






























typedef	unsigned char	u_char;
typedef	unsigned short	u_short;
typedef	unsigned int	u_int;
typedef	unsigned long	u_long;
typedef	unsigned short	ushort;		



typedef	struct	_quad { long val[2]; } quad;
typedef	long	daddr_t;
typedef	char *	caddr_t;
typedef	u_long	ino_t;
typedef	long	swblk_t;
typedef	long	size_t;
typedef	long	time_t;
typedef	long	dev_t;
typedef	long	off_t;
typedef ushort	uid_t;		
typedef ushort	gid_t;		
typedef ushort	oid_t;		












typedef long	fd_mask;





typedef	struct fd_set {
	fd_mask	fds_bits[	(((256)+(( (sizeof(fd_mask) * 8		)	)-1))/( (sizeof(fd_mask) * 8		)	))];
} fd_set;




















    struct stat

{
	dev_t	st_dev;
	ino_t	st_ino;
	unsigned short st_mode;
	short	st_nlink;
        short	st_rfu1;	
	uid_t	st_uid;
        short	st_rfu2;	
	gid_t	st_gid;
	long	st_rfu3;	
	dev_t	st_rdev;
	off_t	st_size;
	time_t	st_atime;
	int	st_spare1;
	time_t	st_mtime;
	int	st_spare2;
	time_t	st_ctime;
	int	st_spare3;
	long	st_blksize;
	long	st_blocks;
	long	st_rfu4[5];	
	long	st_spare4[11];	
};



















typedef int (*handler)(int, char *);
enum state { idle = 3, busy, done = 10 };
struct point { short x, y; };
struct rect { struct point a, b; };
extern int errno;
static int h1(int n, char *s) { return n + *s; }
static handler hs[3] = { h1, 0, h1 };
struct rect unit = { { 0, 0 }, { 1, 1 } };
struct point mid(struct rect r)
{
    struct point p;
    p.x = (r.a.x + r.b.x) / 2;
    p.y = (r.a.y + r.b.y) / 2;
    return p;
}
struct rect grow(struct rect r, int n) { r.b.x += n; r.b.y += n; return r; }
int state_name(enum state s, struct _iobuf *out)
{
    switch (s) {
    case idle: fprintf(out, "idle\n"); break;
    case busy: fputs("busy", out);
    case done: 	(--( out)->_cnt >= 0 ?	(int)(*(unsigned char *)( out)->_ptr++ = ('d')) :	(((( out)->_flag & (0100 | 02 | 020)) == (0100 | 02) ) &&        -( out)->_cnt < 	(	(_bufendtab[ (( out) >= &_iob[0] && ( out) < &_iob[128]) ? 				    ((struct _iobuf *)( out) - &_iob[0]) : 				    128 ] ) - ( out)->_base) ?		((*( out)->_ptr = ('d')) != '\n' ?			(int)(*(unsigned char *)( out)->_ptr++) :			_flsbuf(*(unsigned char *)( out)->_ptr,  out)) :		_flsbuf((unsigned char)('d'),  out))); return 1;
    }
    return hs[s == busy] ? (*hs[0])(s, "x") : 0;
}
int count(char *path)
{
    struct _iobuf *f;
    int c, lines = 0;
    struct stat st;
    if (stat(path, &st) < 0 && errno != 	2		 || st.st_size == 0) return -1;
    if ((f = fopen(path, "r")) == 0) return -errno;
    while ((c = 		(--(f)->_cnt < 0 ? _filbuf(f) : (int) *(f)->_ptr++)) != (-1)) if (c == '\n' && !	((_ctype_+1)[c]&010) || 	((_ctype_+1)[c]&01)) ++lines;
    fclose(f);
    unit = grow(unit, lines);
    return lines + mid(unit).x;
}
float half(float x) { return x / 2.0F; }
double poly(double x) { double r = 1.0; int i; for (i = 10; i-- > 0;) r = r * x + (double) i * 0.5; return r < 0 ? -r : r; }
