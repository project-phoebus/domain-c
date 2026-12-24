





































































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
























































typedef unsigned char boolean;



















extern short pm_$errout;                












typedef unsigned short binteger;       
typedef unsigned short pinteger;       
typedef unsigned int linteger;         





typedef union {
    struct {
        unsigned fail : 1,          
                 subsys : 7,        
                 modc : 8;          
        short    code;              
    } s;
    long all;                       
} status_$t;






typedef unsigned int time_$clockh_t;    

typedef union {
    struct {

        time_$clockh_t high #attribute[aligned(1)];


        pinteger       low;
    } c1;
    struct {
        pinteger high16;

       unsigned int low32 #attribute[aligned(1)];


    } c2;
} time_$clock_t;



typedef struct {
    long sec;
    long usec;
} time_$timeval_t;















typedef char name_$long_name_t[255      +1];
typedef char name_$long_pname_t[1023     +1];
typedef char name_$pname_t[256           ];          
typedef char name_$name_t[ 32           ];           







typedef short ios_$id_t;            
typedef struct {
        linteger rec_adr;
        linteger byte_adr;
} ios_$seek_key_t;

typedef short stream_$id_t;         
typedef union {
    long int offset;
    struct {
        linteger rec_adr;
        linteger byte_adr;
        linteger flags;
    } key;
} stream_$sk_t;                     

typedef struct {
        long high;
        long low;
} uid_$t;                           

typedef struct {
        long rfu1;
        long rfu2;
        uid_$t uid;
} xoid_$t;






typedef struct {
        long value #attribute[aligned(1)]; 
        pinteger awaiters;                 
} ec2_$eventcount_t #attribute[volatile];




typedef ec2_$eventcount_t *ec2_$ptr_t;

extern uid_$t uid_$nil;



std_$call void lib_$init_set();             
std_$call void lib_$add_to_set();           
std_$call void lib_$clr_from_set();         
std_$call boolean lib_$member_of_set();     

#eject






























typedef short enum {
    rws_$std_pool, 
    rws_$stream_tm_pool, 
    rws_$global_pool, 
    rws_$nmr_pool
    } rws_$pool_t;



std_$call char *rws_$alloc_rw();   



std_$call char *rws_$alloc_rw_pool() ;




std_$call void rws_$alloc ();



std_$call char *rws_$alloc_heap();



std_$call void rws_$release_heap();




std_$call char *rws_$alloc_heap_pool() ;



std_$call void rws_$release_heap_pool();











extern char *unix_$static[64];
extern int strcmp(), strlen(), write();
extern char *strchr();


struct getopt_static {
    int     opterr;
    int     optind;
    int     optopt;
    char   *optarg;
    int     sp;
};

int     opterr;
int     optind;
int     optopt;
char   *optarg;
int     unix_getopt_$sp;

static char error1[] = ": option requires an argument -- ";
static char error2[] = ": illegal option -- ";

#section (exit_code, exit_pure_data$)

void
unix_getopt_$mrk_rls(mark, level, st, exec)
boolean *mark;
short *level;
status_$t *st;
boolean *exec;
{
    register struct getopt_static *p;

    st->all =  0L              ;
    if (*mark) {

        if (*level > 1) {

            p = (struct getopt_static *)rws_$alloc_heap_pool(rws_$std_pool,
                                        (long)sizeof(struct getopt_static));
            if (p == (struct getopt_static *)0) {
                st->all =          0x03070007;
                return;
            }
            unix_$static[11] = (char *)p;

            p->opterr = opterr;
            p->optind = optind;
            p->optopt = optopt;
            p->optarg = optarg;
            p->sp = unix_getopt_$sp;
        }

        opterr = 1;
        optind = 1;
        optopt = 0;
        optarg = 0;
        unix_getopt_$sp = 1;
    } else {

        if ((p = (struct getopt_static *)unix_$static[11]) != 0) {

            opterr = p->opterr;
            optind = p->optind;
            optopt = p->optopt;
            optarg = p->optarg;
            unix_getopt_$sp = p->sp;
        }
    }
}

int
getopt(argc, argv, opts)
int argc;
char **argv, *opts;
{
    register int c;
    register char *cp;

    if (unix_getopt_$sp == 1)
        if (optind >= argc ||
            argv[optind][0] != '-' || argv[optind][1] == '\0')
            return ((-1));
        else if (strcmp(argv[optind], "--") == 0) {
            optind++;
            return ((-1));
        }

    optopt = c = argv[optind][unix_getopt_$sp];
    if (c == ':' || (cp = strchr(opts, c)) == 0) {
           if (opterr) {        char errbuf[2];        errbuf[0] =  c; errbuf[1] = '\n';        (void) write(2, argv[0], (unsigned)strlen(argv[0]));        (void) write(2, error2, (unsigned)strlen(error2));        (void) write(2, errbuf, 2); };
        if (argv[optind][++unix_getopt_$sp] == '\0') {
            optind++;
            unix_getopt_$sp = 1;
        }
        return ('?');
    }

    if (*++cp == ':') {
        if (argv[optind][unix_getopt_$sp + 1] != '\0')
            optarg = &argv[optind++][unix_getopt_$sp + 1];
        else if (++optind >= argc) {
               if (opterr) {        char errbuf[2];        errbuf[0] =  c; errbuf[1] = '\n';        (void) write(2, argv[0], (unsigned)strlen(argv[0]));        (void) write(2, error1, (unsigned)strlen(error1));        (void) write(2, errbuf, 2); };
            unix_getopt_$sp = 1;
            return ('?');
        } else
            optarg = argv[optind++];
        unix_getopt_$sp = 1;
    } else {
        if (argv[optind][++unix_getopt_$sp] == '\0') {
            unix_getopt_$sp = 1;
            optind++;
        }
        optarg = 0;
    }
    return (c);
}
