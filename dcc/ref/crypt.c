





































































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





static char IP[] = {
    58,50,42,34,26,18,10, 2,
    60,52,44,36,28,20,12, 4,
    62,54,46,38,30,22,14, 6,
    64,56,48,40,32,24,16, 8,
    57,49,41,33,25,17, 9, 1,
    59,51,43,35,27,19,11, 3,
    61,53,45,37,29,21,13, 5,
    63,55,47,39,31,23,15, 7,
};


static char FP[] = {
    40, 8,48,16,56,24,64,32,
    39, 7,47,15,55,23,63,31,
    38, 6,46,14,54,22,62,30,
    37, 5,45,13,53,21,61,29,
    36, 4,44,12,52,20,60,28,
    35, 3,43,11,51,19,59,27,
    34, 2,42,10,50,18,58,26,
    33, 1,41, 9,49,17,57,25,
};


static char PC1_C[] = {
    57,49,41,33,25,17, 9,
     1,58,50,42,34,26,18,
    10, 2,59,51,43,35,27,
    19,11, 3,60,52,44,36,
};

static char PC1_D[] = {
    63,55,47,39,31,23,15,
     7,62,54,46,38,30,22,
    14, 6,61,53,45,37,29,
    21,13, 5,28,20,12, 4,
};


static char shifts[] = {
     1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1,
};


static char PC2_C[] = {
    14,17,11,24, 1, 5,
     3,28,15, 6,21,10,
    23,19,12, 4,26, 8,
    16, 7,27,20,13, 2,
};

static char PC2_D[] = {
    41,52,31,37,47,55,
    30,40,51,45,33,48,
    44,49,39,56,34,53,
    46,42,50,36,29,32,
};


char *crypt_$C_p = 0;
char *crypt_$D_p = 0;
char (*crypt_$KS_p)[48] = 0;






char *crypt_$E_p = 0;



static char e2[] = {
    32, 1, 2, 3, 4, 5,
     4, 5, 6, 7, 8, 9,
     8, 9,10,11,12,13,
    12,13,14,15,16,17,
    16,17,18,19,20,21,
    20,21,22,23,24,25,
    24,25,26,27,28,29,
    28,29,30,31,32, 1,
};

setkey(key)
char *key;
{
    register i, j, k;
    int t;

    if ( crypt_$KS_p == 0)
         crypt_$KS_p = (char (*)[48])rws_$alloc_heap_pool(rws_$nmr_pool,
                                                (long)(16 * 48));

    if (  crypt_$C_p == 0)
          crypt_$C_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)28);

    if (  crypt_$D_p == 0)
          crypt_$D_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)28);

    
    for (i = 0; i < 28; i++) {
          crypt_$C_p[i] = key[PC1_C[i] - 1];
          crypt_$D_p[i] = key[PC1_D[i] - 1];
    }

    
    for (i = 0; i < 16; i++) {
        for (k = 0; k < shifts[i]; k++) {
            t =   crypt_$C_p[0];
            for (j = 0; j < 28 - 1; j++)
                  crypt_$C_p[j] =   crypt_$C_p[j + 1];
              crypt_$C_p[27] = t;
            t =   crypt_$D_p[0];
            for (j = 0; j < 28 - 1; j++)
                  crypt_$D_p[j] =   crypt_$D_p[j + 1];
              crypt_$D_p[27] = t;
        }

        for (j = 0; j < 24; j++) {
             crypt_$KS_p[i][j] =   crypt_$C_p[PC2_C[j] - 1];
             crypt_$KS_p[i][j + 24] =   crypt_$D_p[PC2_D[j] - 28 - 1];
        }
    }

    if (  crypt_$E_p == 0)
          crypt_$E_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)48);

    for (i = 0; i < 48; i++)
          crypt_$E_p[i] = e2[i];
}


static char S[8][64] = {
    {
        14, 4,13, 1, 2,15,11, 8, 3,10, 6,12, 5, 9, 0, 7,
         0,15, 7, 4,14, 2,13, 1,10, 6,12,11, 9, 5, 3, 8,
         4, 1,14, 8,13, 6, 2,11,15,12, 9, 7, 3,10, 5, 0,
        15,12, 8, 2, 4, 9, 1, 7, 5,11, 3,14,10, 0, 6,13,
    },
    {
        15, 1, 8,14, 6,11, 3, 4, 9, 7, 2,13,12, 0, 5,10,
         3,13, 4, 7,15, 2, 8,14,12, 0, 1,10, 6, 9,11, 5,
         0,14, 7,11,10, 4,13, 1, 5, 8,12, 6, 9, 3, 2,15,
        13, 8,10, 1, 3,15, 4, 2,11, 6, 7,12, 0, 5,14, 9,
    },
    {
        10, 0, 9,14, 6, 3,15, 5, 1,13,12, 7,11, 4, 2, 8,
        13, 7, 0, 9, 3, 4, 6,10, 2, 8, 5,14,12,11,15, 1,
        13, 6, 4, 9, 8,15, 3, 0,11, 1, 2,12, 5,10,14, 7,
         1,10,13, 0, 6, 9, 8, 7, 4,15,14, 3,11, 5, 2,12,
    },
    {
         7,13,14, 3, 0, 6, 9,10, 1, 2, 8, 5,11,12, 4,15,
        13, 8,11, 5, 6,15, 0, 3, 4, 7, 2,12, 1,10,14, 9,
        10, 6, 9, 0,12,11, 7,13,15, 1, 3,14, 5, 2, 8, 4,
         3,15, 0, 6,10, 1,13, 8, 9, 4, 5,11,12, 7, 2,14,
    },
    {
         2,12, 4, 1, 7,10,11, 6, 8, 5, 3,15,13, 0,14, 9,
        14,11, 2,12, 4, 7,13, 1, 5, 0,15,10, 3, 9, 8, 6,
         4, 2, 1,11,10,13, 7, 8,15, 9,12, 5, 6, 3, 0,14,
        11, 8,12, 7, 1,14, 2,13, 6,15, 0, 9,10, 4, 5, 3,
    },
    {
        12, 1,10,15, 9, 2, 6, 8, 0,13, 3, 4,14, 7, 5,11,
        10,15, 4, 2, 7,12, 9, 5, 6, 1,13,14, 0,11, 3, 8,
         9,14,15, 5, 2, 8,12, 3, 7, 0, 4,10, 1,13,11, 6,
         4, 3, 2,12, 9, 5,15,10,11,14, 1, 7, 6, 0, 8,13,
    },
    {
         4,11, 2,14,15, 0, 8,13, 3,12, 9, 7, 5,10, 6, 1,
        13, 0,11, 7, 4, 9, 1,10,14, 3, 5,12, 2,15, 8, 6,
         1, 4,11,13,12, 3, 7,14,10,15, 6, 8, 0, 5, 9, 2,
         6,11,13, 8, 1, 4,10, 7, 9, 5, 0,15,14, 2, 3,12,
    },
    {
        13, 2, 8, 4, 6,15,11, 1,10, 9, 3,14, 5, 0,12, 7,
         1,15,13, 8,10, 3, 7, 4,12, 5, 6,11, 0,14, 9, 2,
         7,11, 4, 1, 9,12,14, 2, 0, 6,10,13,15, 3, 5, 8,
         2, 1,14, 7, 4,10, 8,13,15,12, 9, 0, 3, 5, 6,11,
    },
};


static char P[] = {
    16, 7,20,21,
    29,12,28,17,
     1,15,23,26,
     5,18,31,10,
     2, 8,24,14,
    32,27, 3, 9,
    19,13,30, 6,
    22,11, 4,25,
};


char *crypt_$L_p = 0;
char *crypt_$R_p = 0;
char *crypt_$tempL_p = 0;
char *crypt_$f_p = 0;
char *crypt_$preS_p = 0;







encrypt(block, edflag)
char *block;
{
    int ii;
    register t, j, k;

    if (      crypt_$L_p == 0)
              crypt_$L_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)32);

    if (      crypt_$R_p == 0)
              crypt_$R_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)32);

    
    for (j = 0; j < 32; j++)
              crypt_$L_p[j] = block[IP[j] - 1];
    for (j = 0; j < 32; j++)
              crypt_$R_p[j] = block[IP[j + 32] - 1];

    if (  crypt_$tempL_p == 0)
          crypt_$tempL_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)32);
    if (      crypt_$f_p == 0)
              crypt_$f_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)32);
    if (   crypt_$preS_p == 0)
           crypt_$preS_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)48);
    if ( crypt_$KS_p == 0)
         crypt_$KS_p = (char (*)[48])rws_$alloc_heap_pool(rws_$nmr_pool,
                                                (long)(16 * 48));
    if (  crypt_$E_p == 0)
          crypt_$E_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)48);

    
    for (ii = 0; ii < 16; ii++) {
        for (j = 0; j < 32; j++)
              crypt_$tempL_p[j] =       crypt_$R_p[j];
        for (j = 0; j < 48; j++)
               crypt_$preS_p[j] =       crypt_$R_p[  crypt_$E_p[j] - 1] ^  crypt_$KS_p[ii][j];
        for (j = 0; j < 8; j++) {
            t = 6 * j;
            k = S[j][(   crypt_$preS_p[t + 0] << 5) +
                     (   crypt_$preS_p[t + 1] << 3) +
                     (   crypt_$preS_p[t + 2] << 2) +
                     (   crypt_$preS_p[t + 3] << 1) +
                     (   crypt_$preS_p[t + 4] << 0) +
                     (   crypt_$preS_p[t + 5] << 4)];
            t = 4 * j;
                  crypt_$f_p[t + 0] = (k >> 3) & 01;
                  crypt_$f_p[t + 1] = (k >> 2) & 01;
                  crypt_$f_p[t + 2] = (k >> 1) & 01;
                  crypt_$f_p[t + 3] = (k >> 0) & 01;
        }
        for (j = 0; j < 32; j++)
                  crypt_$R_p[j] =       crypt_$L_p[j] ^       crypt_$f_p[P[j] - 1];
        for (j = 0; j < 32; j++)
                  crypt_$L_p[j] =   crypt_$tempL_p[j];
    }

    
    for (j = 0; j < 32; j++) {
        t =       crypt_$L_p[j];
              crypt_$L_p[j] =       crypt_$R_p[j];
              crypt_$R_p[j] = t;
    }

    
    for (j = 0; j < 64; j++) {
        k = FP[j] - 1;
        if (k < 32) block[j] =       crypt_$L_p[k];
        else block[j] =       crypt_$R_p[k - 32];
    }
}


char *crypt_$block_p = 0;
char *crypt_$iobuf_p = 0;




char *
crypt(pw, salt)
register char *pw;
register char *salt;
{
    register i, j, c;
    int temp;

    if (  crypt_$block_p == 0)
          crypt_$block_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)66);
    for (i = 0; i < 66; i++)
          crypt_$block_p[i] = 0;
    for (i = 0; (c = *pw) && i < 64; pw++) {
        for (j = 0; j < 7; j++, i++)
              crypt_$block_p[i] = (c >> (6 - j)) & 01;
        i++;
    }

    setkey(  crypt_$block_p);

    for (i = 0; i < 66; i++)
          crypt_$block_p[i] = 0;

    if (  crypt_$iobuf_p == 0)
          crypt_$iobuf_p = rws_$alloc_heap_pool(rws_$nmr_pool, (long)16);

    
    for (i = 0; i < 2; i++) {
        c = *salt++;
          crypt_$iobuf_p[i] = c;
        if (c > 'Z')
            c -= 6;
        if (c > '9')
            c -= 7;
        c -= '.';
        for (j = 0; j < 6; j++) {
            if ((c >> j) & 01) {
                temp =   crypt_$E_p[6 * i + j];
                  crypt_$E_p[6 * i + j] =   crypt_$E_p[6 * i + j + 24];
                  crypt_$E_p[6 * i + j + 24] = temp;
            }
        }
    }

    for (i = 0; i < 25; i++)
        encrypt(  crypt_$block_p, 0);

    
    for (i = 0; i < 11; i++) {
        c = 0;
        for (j = 0; j < 6; j++) {
            c <<= 1;
            c |=   crypt_$block_p[6 * i + j];
        }
        c += '.';
        if (c > '9')
            c += 7;
        if (c > 'Z')
            c += 6;
          crypt_$iobuf_p[i + 2] = c;
    }
      crypt_$iobuf_p[i + 2] = 0;
    if (  crypt_$iobuf_p[1] == 0)
          crypt_$iobuf_p[1] =   crypt_$iobuf_p[0];
    return (  crypt_$iobuf_p);
}
