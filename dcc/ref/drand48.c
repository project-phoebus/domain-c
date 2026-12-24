










































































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































struct drand48_static {
    unsigned       x[3];
    unsigned       a[3];
    unsigned       c;
    unsigned short lastx[3];
};

static unsigned x_init[3] = {      0x330E,      0xABCD,      0x1234 }, a_init[3] = {      0xE66D,      0xDEEC,      0x5 };

static void next();

static struct drand48_static *
init_static()
{
    register struct drand48_static *sp;

    sp = (struct drand48_static *)rws_$alloc_heap_pool(rws_$std_pool,
                                    (long)sizeof(struct drand48_static));
    unix_$static[35] = (char *)sp;

    bcopy((char *)x_init, (char *)sp->x, sizeof(x_init));
    bcopy((char *)a_init, (char *)sp->a, sizeof(a_init));
    sp->c =       0xB;

    return sp;
}

double
drand48()
{
    static double two16m = 1.0 / (1L <<       16);
    register struct drand48_static *sp;

    if ((sp = (struct drand48_static *)unix_$static[35]) ==
        (struct drand48_static *)0)
        sp = init_static();

    next(sp);
    return (two16m * (two16m * (two16m * sp->x[0] + sp->x[1]) + sp->x[2]));
}

        double  erand48(xsubi) register unsigned short *xsubi; {         register struct drand48_static *sp; register int i; register double v;         unsigned temp[3];         if ((sp = (struct drand48_static *)unix_$static[35]) ==             (struct drand48_static *)0) sp = init_static();         for (i = 0; i < 3; i++) { temp[i] = sp->x[i]; sp->x[i] =   ((unsigned)(xsubi[i]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); }         v =  drand48();  for (i = 0; i < 3; i++) { xsubi[i] = sp->x[i];                 sp->x[i] = temp[i]; } return (v);; }

long
lrand48()
{
    register struct drand48_static *sp;

    if ((sp = (struct drand48_static *)unix_$static[35]) ==
        (struct drand48_static *)0)
        sp = init_static();

    next(sp);
    return (((long)sp->x[2] << (      16 - 1)) + (sp->x[1] >> 1));
}

long
mrand48()
{
    register struct drand48_static *sp;
    register long l;

    if ((sp = (struct drand48_static *)unix_$static[35]) ==
        (struct drand48_static *)0)
        sp = init_static();

    next(sp);

    return ((l = ((long)sp->x[2] <<       16) + sp->x[1]) &  (1L << (2 *       16 - 1)) ? l | - (1L << (2 *       16 - 1)) : l);
}

static void
next(sp)
register struct drand48_static *sp;
{
    unsigned p[2], q[2], r[2], carry0, carry1;

        { long l = (long)(sp->a[0]) * (long)( sp->x[0]);                 ( p)[0] =   ((unsigned)(l) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); ( p)[1] =    ((unsigned)((l) >>       16) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); };
     ( carry0 =      ((long)(p[0]) + (long)( ( sp->c)) >    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)), p[0] =   ((unsigned)(p[0] + ( sp->c)) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)));
     ( carry1 =      ((long)(p[1]) + (long)( ( carry0)) >    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)), p[1] =   ((unsigned)(p[1] + ( carry0)) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)));
        { long l = (long)(sp->a[0]) * (long)( sp->x[1]);                 ( q)[0] =   ((unsigned)(l) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); ( q)[1] =    ((unsigned)((l) >>       16) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); };
     ( carry0 =      ((long)(p[1]) + (long)( ( q[0])) >    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)), p[1] =   ((unsigned)(p[1] + ( q[0])) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)));
        { long l = (long)(sp->a[1]) * (long)( sp->x[0]);                 ( r)[0] =   ((unsigned)(l) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); ( r)[1] =    ((unsigned)((l) >>       16) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); };

    sp->x[2] =   ((unsigned)(carry0 + carry1 +      ((long)(p[1]) + (long)( r[0]) >    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)) + q[1] + r[1] +
                   sp->a[0] * sp->x[2] + sp->a[1] * sp->x[1] +
                   sp->a[2] * sp->x[0]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1));
    sp->x[1] =   ((unsigned)(p[1] + r[0]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1));
    sp->x[0] =   ((unsigned)(p[0]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1));
}

void
srand48(seedval)
long seedval;
{
    register struct drand48_static *sp;

    if ((sp = (struct drand48_static *)unix_$static[35]) ==
        (struct drand48_static *)0)
        sp = init_static();

     (     ((sp->x)[0] = (      0x330E), (sp->x)[1] = (    ((unsigned)(seedval) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->x)[2] = (     ((unsigned)((seedval) >>       16) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)))),      ((sp->a)[0] = (      0xE66D), (sp->a)[1] = (      0xDEEC), (sp->a)[2] = (      0x5)),                 sp->c =       0xB);
}

unsigned short *
seed48(seed16v)
unsigned short seed16v[3];
{
    register struct drand48_static *sp;

    if ((sp = (struct drand48_static *)unix_$static[35]) ==
        (struct drand48_static *)0)
        sp = init_static();

          ((sp->lastx)[0] = (   ((unsigned)(( sp->x)[ 0]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->lastx)[1] = (   ((unsigned)(( sp->x)[( 0)+1]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->lastx)[2] = (   ((unsigned)(( sp->x)[( 0)+2]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))));
     (     ((sp->x)[0] = (   ((unsigned)(seed16v[0]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->x)[1] = (    ((unsigned)(seed16v[1]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->x)[2] = (    ((unsigned)(seed16v[2]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)))),      ((sp->a)[0] = (      0xE66D), (sp->a)[1] = (      0xDEEC), (sp->a)[2] = (      0x5)),                 sp->c =       0xB);
    return (sp->lastx);
}

void
lcong48(param)
unsigned short param[7];
{
    register struct drand48_static *sp;

    if ((sp = (struct drand48_static *)unix_$static[35]) ==
        (struct drand48_static *)0)
        sp = init_static();

          ((sp->x)[0] = (   ((unsigned)(( param)[ 0]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->x)[1] = (   ((unsigned)(( param)[( 0)+1]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->x)[2] = (   ((unsigned)(( param)[( 0)+2]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))));
          ((sp->a)[0] = (   ((unsigned)(( param)[ 3]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->a)[1] = (   ((unsigned)(( param)[( 3)+1]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))), (sp->a)[2] = (   ((unsigned)(( param)[( 3)+2]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1))));
    sp->c =   ((unsigned)(param[6]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1));
}

        long  nrand48(xsubi) register unsigned short *xsubi; {         register struct drand48_static *sp; register int i; register long v;         unsigned temp[3];         if ((sp = (struct drand48_static *)unix_$static[35]) ==             (struct drand48_static *)0) sp = init_static();         for (i = 0; i < 3; i++) { temp[i] = sp->x[i]; sp->x[i] =   ((unsigned)(xsubi[i]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); }         v =  lrand48();  for (i = 0; i < 3; i++) { xsubi[i] = sp->x[i];                 sp->x[i] = temp[i]; } return (v);; }

        long  jrand48(xsubi) register unsigned short *xsubi; {         register struct drand48_static *sp; register int i; register long v;         unsigned temp[3];         if ((sp = (struct drand48_static *)unix_$static[35]) ==             (struct drand48_static *)0) sp = init_static();         for (i = 0; i < 3; i++) { temp[i] = sp->x[i]; sp->x[i] =   ((unsigned)(xsubi[i]) &    ((unsigned)(1 << (      16 - 1)) + (1 << (      16 - 1)) - 1)); }         v =  mrand48();  for (i = 0; i < 3; i++) { xsubi[i] = sp->x[i];                 sp->x[i] = temp[i]; } return (v);; }
