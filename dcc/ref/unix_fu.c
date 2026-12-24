





































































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
        ios_$rec_seek,      
        ios_$byte_seek      
} ios_$seek_type_t;

typedef short enum {
        ios_$relative,      
        ios_$absolute       
} ios_$abs_rel_t;

typedef short enum {
        ios_$current,       
        ios_$bof,           
        ios_$eof            
} ios_$pos_opt_t;

typedef short enum {
        ios_$v1,            
        ios_$f2,            
        ios_$undef,         

        ios_$explicit_f2,   

        ios_$f1                 
} ios_$rtype_t;

    

typedef short enum {
        ios_$get_ec_key,
        ios_$put_ec_key
} ios_$ec_key_t;

    











typedef short ios_$open_options_t;

    


typedef short enum {
        ios_$no_pre_exist_mode, 
        ios_$preserve_mode,     
        ios_$recreate_mode,     
        ios_$truncate_mode,     
        ios_$make_backup_mode,  
        ios_$loc_name_only_mode 
} ios_$create_mode_t;

    








typedef short ios_$put_get_opts_t;

    






typedef short enum {            
        ios_$mf_create,         
        ios_$mf_create_bak,     
        ios_$mf_imex,           
        ios_$mf_fork,           
        ios_$mf_force_write,    
        ios_$mf_write,          
        ios_$mf_seek_abs,       
        ios_$mf_seek_short,     
        ios_$mf_seek_full,      
        ios_$mf_seek_byte,      
        ios_$mf_seek_rec,       
        ios_$mf_seek_bof,       
        ios_$mf_rec_type,       
        ios_$mf_truncate,       
        ios_$mf_unregulated,    
        ios_$mf_sparse,         
        ios_$mf_read_intend_write,  
        ios_$mf_no_read,        
} ios_$mgr_flag_t;

typedef long ios_$mgr_flag_set;




















typedef short enum {            
        ios_$of_delete_on_close,
        ios_$of_sparse_ok,      
        ios_$of_ascii,          
        ios_$of_ftncc,          
        ios_$of_cond,           
        ios_$of_mand_lock,      
        ios_$of_async,          
} ios_$obj_flag_t;

typedef long ios_$obj_flag_set;









typedef short enum {            
        ios_$cf_tty,            
        ios_$cf_ipc,            
        ios_$cf_vt,             
        ios_$cf_write,          
        ios_$cf_append,         
        ios_$cf_unregulated,    
        ios_$cf_read_intend_write,  
        ios_$cf_sequential,     
        ios_$cf_no_read,        
} ios_$conn_flag_t;

typedef long ios_$conn_flag_set;











    

typedef short enum {
        ios_$leaf_name,
        ios_$wdir_name,
        ios_$ndir_name,
        ios_$node_name,
        ios_$root_name,
        ios_$node_data_flag,
        ios_$resid_name
} ios_$name_type_t;

    

typedef short enum {
        ios_$wdir,
        ios_$ndir
} ios_$dir_type_t;








  
std_$call ios_$id_t ios_$open();
std_$call void ios_$close();
std_$call void ios_$get_ec();
std_$call void ios_$delete();
std_$call void ios_$truncate();
std_$call long ios_$get();
std_$call long ios_$locate();
std_$call void ios_$put();
std_$call long ios_$putp();
std_$call long ios_$inq_rec_remainder();
std_$call ios_$mgr_flag_set ios_$inq_mgr_flags();
std_$call ios_$obj_flag_set ios_$inq_obj_flags();
std_$call void ios_$set_obj_flag();
std_$call ios_$conn_flag_set ios_$inq_conn_flags();
std_$call void ios_$set_conn_flag();
std_$call void ios_$seek();
std_$call void ios_$seek_full_key();
std_$call void ios_$seek_short_key();
std_$call void ios_$seek_to_bof();
std_$call void ios_$seek_to_eof();
std_$call long ios_$inq_short_key();
std_$call void ios_$inq_full_key();
std_$call long ios_$inq_rec_pos();
std_$call long ios_$inq_byte_pos();
std_$call long ios_$inq_cur_rec_len();
std_$call ios_$rtype_t ios_$inq_rec_type();
std_$call void ios_$set_rec_type();
std_$call void ios_$force_write_file();
std_$call void ios_$inq_file_attr();
std_$call void ios_$create();
std_$call void ios_$inq_path_name_lc();
std_$call void ios_$change_path_name();
std_$call void ios_$inq_type_uid();
std_$call char *ios_$get_handle(); 
std_$call void ios_$set_locate_buffer_size();
std_$call ios_$id_t ios_$switch();
std_$call ios_$id_t ios_$replicate();
std_$call ios_$id_t ios_$dup();
std_$call boolean ios_$equal();
std_$call void ios_$set_dir();
std_$call void ios_$get_dir_lc();



std_$call void ios_$inq_path_name();
std_$call void ios_$get_dir();








































typedef struct {
        int pad[16];
} pfm_$cleanup_rec;

typedef char pfm_$name[32];

typedef struct {



        short pattern ;
        status_$t status #attribute[aligned(1)];



} pfm_$fault_rec_t ;


typedef short pfm_$fh_opt_set_t;





typedef short enum {
        pfm_$continue_fault_handling,
        pfm_$return_to_faulting_code
} pfm_$fh_func_val_t ;

typedef char *pfm_$fh_handle_t ;

typedef pfm_$fh_func_val_t (*pfm_$fault_func_p_t) () ;





















std_$call status_$t pfm_$cleanup();









std_$call void pfm_$reset_cleanup();



 




std_$call void pfm_$rls_cleanup();



std_$call void pfm_$signal();



std_$call void pfm_$inhibit();



std_$call void pfm_$enable();





std_$call void   pfm_$inhibit_faults (); 






std_$call void   pfm_$enable_faults (); 




std_$call void pfm_$error_trap();



std_$call pfm_$fh_handle_t pfm_$establish_fault_handler () ;



std_$call void pfm_$release_fault_handler () ;




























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




















extern uid_$t
        case_hm_$uid,
        cmpexe_$uid,        
        coff_$uid,
        d3m_area_$uid,
        d3m_sch_$uid,
        directory_$uid,
        dm_edit_$uid,
        hdr_undef_$uid,
        input_pad_$uid,
        mbx_$uid,
        mt_$uid,
        nulldev_$uid,
        object_file_$uid,
        pad_$uid,
        pty_$slave_uid,
        pty_$uid,
        records_$uid,
        sio_$uid,
        osio_$uid,
        tcp_$uid,
        uasc_$uid,
        unstruct_$uid;







typedef struct {
    uid_$t          owner;              
    uid_$t          group;              
    uid_$t          org;                
    unsigned char   owner_rights;       
    unsigned char   group_rights;       
    unsigned char   org_rights;         
    unsigned char   world_rights;       
    unsigned char   subsys_rights;      
    unsigned char   reserved_1d;        
    unsigned char   reserved_1e;        
    unsigned char   reserved_1f;        
    long            owner_ext[3];       
} acl_$prot_data_t;


typedef struct {
    long            l[8];
} file_$obj_loc_t;


typedef struct {
    unsigned char   acl_form;           
    unsigned char   obj_type;           
    unsigned char   unused_02;          
    unsigned char   flags;              
    char            unused_04[68];      
    acl_$prot_data_t prot;              
    char            unused_74[20];      
    uid_$t          acl_uid;            
} file_$attributes_t;


typedef struct {
    dev_t           st_dev;             
    ino_t           st_ino;             
    unsigned short  st_mode;            
    short           st_nlink;           
    short           st_rfu1;            
    uid_t           st_uid;             
    short           st_rfu2;            
    gid_t           st_gid;             
    short           st_rfu3;            
    short           st_oid;             
    dev_t           st_rdev;            
    off_t           st_size;            
    time_t          st_atime;           
    int             st_spare1;          
    time_t          st_mtime;           
    int             st_spare2;          
    time_t          st_ctime;           
    int             st_spare3;          
    long            st_blksize;         
    long            st_blocks;          
    uid_$t          st_type_uid;        
    long            st_rights;          
    uid_$t          st_acl_uid;         
    long            st_spare4[11];      
} unix_fio_$stat_t;


typedef struct {
    acl_$prot_data_t prot;
    uid_$t          acl_uid;
} unix_fu_$acl_t;


typedef struct {
    long            image[512];
    short           len;
    short           unused_802;
} unix_fu_$image_t;


typedef struct {
    uid_$t          magic;              
    short           version;            
    short           size;               
    unix_fio_$stat_t stat;              
    uid_$t          type_uid;           
    ios_$obj_flag_set obj_flags;        
    ios_$rtype_t    rec_type;           
    char            link[1024];         
    short           unused_49a;         
    unix_fu_$acl_t  acl[3];             
    unix_fu_$image_t img[3];            
    char            spare[700];         
} unix_fu_$infob_t;


typedef struct unix_fu_$newacl {
    uid_$t          acl_uid;            
    uid_$t          new_uid;            
    struct unix_fu_$newacl *next;
} unix_fu_$newacl_t;


std_$call void acl_$get_prot();
std_$call void acl_$set_prot();
std_$call void acl_$image();
std_$call void acl_$create();
std_$call void acl_$convert_unix_acl();
std_$call void file_$get_attributes();
std_$call void name_$resolve();
std_$call void name_$resolve_afayc_lc();
std_$call void name_$create_dir_no_acl();
std_$call void ios_$create_p();
std_$call void unix_fio_$set_mand_lock();

extern uid_$t unix_fu_$uid;
extern uid_$t acl_$dirin_acl, acl_$filein_acl, acl_$file_acl, acl_$dir_acl;
extern status_$t errno_$status;
extern long unix_fio_$mode_to_rts_vec();        
extern void unix_fio_$cvt_stat();               
extern int _bky_lstat(), _bky_stat(), _bky_fstat();
extern int readlink(), symlink(), unlink(), mkdir(), strlen();

long unix_fu_$set_acl(), unix_fu_$get_acl(), unix_fu_$get_len();
unix_fu_$newacl_t *unix_fu_$create_init();
uid_$t unix_fu_$search_acl();

int
unix_fu_$info(path, infob, len, flags, status, acl_len)
char *path;
char *infob;
long len;
long flags;
status_$t *status;
long *acl_len;
{
    pfm_$cleanup_rec crec;
    ios_$id_t strm = -1;
    status_$t st;
    long has_acl;
    long acl_err;
    unix_fu_$infob_t *ib;
    short other_type;

    ib = (unix_fu_$infob_t *)infob;
    if (len != 8192) {
        status->all =  0x090B0001  ;
        return (-1);
    }

    *status = pfm_$cleanup(crec);
    if (status->all !=            (           0x03040000 + 3)) {
        if (strm >= 0)
            ios_$close(strm, st);
        pfm_$signal(*status);
    }

    unix_fu_$infob_init(ib);

    if (flags & 1) {
        
        if (_bky_lstat(path, &ib->stat) < 0) {
            *status = errno_$status;
            pfm_$rls_cleanup(crec, st);
            return (-1);
        }
        if ((ib->stat.st_mode & 0170000		) == 0120000	) {
            int n;

            n = readlink(path, ib->link, 1024);
            if (n < 0) {
                *status = errno_$status;
                pfm_$rls_cleanup(crec, st);
                return (-1);
            }
            if (n < 1024)
                ib->link[n] = '\0';

            ib->type_uid = ib->stat.st_type_uid;
            ib->rec_type = ios_$undef;
            ib->obj_flags =          ((ios_$obj_flag_set) 0x2) |              ((ios_$obj_flag_set) 0x4);
            other_type = (ib->type_uid.high != unstruct_$uid.high
                          || ib->type_uid.low != unstruct_$uid.low);
            acl_err = 0;
            if (unix_fu_$get_acl(path, ib, &acl_err) < 0) {
                *status = errno_$status;
                pfm_$rls_cleanup(crec, st);
                return (-1);
            }
            *acl_len = unix_fu_$get_len(ib, &has_acl);
            status->all =  0L              ;
            pfm_$rls_cleanup(crec, st);
            return (has_acl ? 1 : other_type ? 4 : acl_err ? 3 : 2);
        }
    }

    strm = ios_$open(*path, (short)strlen(path),
                     (short)(   ((ios_$open_options_t) 0x10) |     ((ios_$open_options_t) 0x04) |   ((ios_$open_options_t) 0x01)),
                     *status);
    if (status->all !=  0L              ) {
        
        if (_bky_stat(path, &ib->stat) < 0) {
            *status = errno_$status;
            pfm_$rls_cleanup(crec, st);
            return (-1);
        }
        ib->type_uid = ib->stat.st_type_uid;
        ib->rec_type = ios_$undef;
        ib->obj_flags =          ((ios_$obj_flag_set) 0x2) |              ((ios_$obj_flag_set) 0x4);
        other_type = (ib->type_uid.high != unstruct_$uid.high
                      || ib->type_uid.low != unstruct_$uid.low);
        acl_err = 0;
        if (unix_fu_$get_acl(path, ib, &acl_err) < 0) {
            *status = errno_$status;
            pfm_$rls_cleanup(crec, st);
            return (-1);
        }
        *acl_len = unix_fu_$get_len(ib, &has_acl);
        status->all =  0L              ;
        pfm_$rls_cleanup(crec, st);
        return (has_acl ? 1 : other_type ? 4 : acl_err ? 3 : 2);
    }

    if (_bky_fstat((long)strm, &ib->stat) < 0) {
        ios_$close(strm, st);
        *status = errno_$status;
        pfm_$rls_cleanup(crec, st);
        return (-1);
    }
    ib->type_uid = ib->stat.st_type_uid;
    ib->rec_type = ios_$inq_rec_type(strm, st);
    if (st.all !=  0L              )
        ib->rec_type = ios_$undef;
    ib->obj_flags = ios_$inq_obj_flags(strm, st);
    if (st.all !=  0L              )
        ib->obj_flags =          ((ios_$obj_flag_set) 0x2) |              ((ios_$obj_flag_set) 0x4);
    ios_$close(strm, *status);
    strm = -1;
    if (status->all !=  0L              ) {
        pfm_$rls_cleanup(crec, st);
        return (-1);
    }

    other_type = (ib->type_uid.high != unstruct_$uid.high
                  || ib->type_uid.low != unstruct_$uid.low);
    acl_err = 0;
    if (unix_fu_$get_acl(path, ib, &acl_err) < 0) {
        *status = errno_$status;
        pfm_$rls_cleanup(crec, st);
        return (-1);
    }
    *acl_len = unix_fu_$get_len(ib, &has_acl);
    pfm_$rls_cleanup(crec, st);
    return (has_acl ? 1 : other_type ? 4 : acl_err ? 3 : 2);
}

int
unix_fu_$extract_stat(infob, len, statbuf, status)
char *infob;
long len;
char *statbuf;
status_$t *status;
{
    unix_fu_$infob_t *ib;

    ib = (unix_fu_$infob_t *)infob;
    if (len != 8192
        || ib->magic.high != unix_fu_$uid.high || ib->magic.low != unix_fu_$uid.low
        || ib->version != 2 || ib->size != 8192) {
        status->all =  0x090B0001  ;
        return (-1);
    }
    unix_fio_$cvt_stat(&ib->stat, statbuf);
    status->all =  0L              ;
    return (0);
}

int
unix_fu_$need_rec_bndry(infob)
char *infob;
{
    unix_fu_$infob_t *ib;

    ib = (unix_fu_$infob_t *)infob;
    return (ib->rec_type != ios_$undef);
}

int
unix_fu_$create_like(path, infob, len, flags, status, cache)
char *path;
char *infob;
long len;
long flags;
status_$t *status;
unix_fu_$newacl_t **cache;
{
    pfm_$cleanup_rec crec;
    ios_$id_t strm = -1;
    ios_$create_mode_t cmode;
    uid_$t type_uid;
    uid_$t new_uid;
    ios_$rtype_t rtype;
    ios_$obj_flag_set oflags;
    short i;
    status_$t st;
    long classes;
    long rights[32];
    unix_fu_$infob_t *ib;
    long rc;

    ib = (unix_fu_$infob_t *)infob;
    if (len != 8192
        || ib->magic.high != unix_fu_$uid.high || ib->magic.low != unix_fu_$uid.low
        || ib->version != 2 || ib->size != 8192) {
        status->all =  0x090B0001  ;
        return (-1);
    }

    type_uid = ib->type_uid;
    rtype = ib->rec_type;
    oflags = ib->obj_flags;

    switch (ib->stat.st_mode & 0170000		) {
    case 0120000	:
        (void) unlink(path);
        if (symlink(ib->link, path) < 0) {
            *status = errno_$status;
            return (-1);
        }
        status->all =       0x090B0003  ;
        return (0);

    case 0040000	:
        if (flags & 0x10) {
            if ((ib->acl[0].acl_uid.high != uid_$nil.high
                 || ib->acl[0].acl_uid.low != uid_$nil.low)
                || (ib->acl[1].acl_uid.high != uid_$nil.high
                    || ib->acl[1].acl_uid.low != uid_$nil.low)
                || (ib->acl[2].acl_uid.high != uid_$nil.high
                    || ib->acl[2].acl_uid.low != uid_$nil.low)) {
                
                short nlen;
                uid_$t uid;
                uid_$t dir_uid;
                char resid[1024];
                short resid_len;
                char leaf[256];
                short leaf_len;
                short info;

                nlen = strlen(path);
                name_$create_dir_no_acl(*path, nlen, new_uid, *status);
                if (status->all !=  0L              ) {
                    pfm_$rls_cleanup(crec, st);
                    return (-1);
                }
                name_$resolve_afayc_lc(*path, nlen, dir_uid, uid, (short)256,
                                       (short)1024, resid, resid_len, leaf,
                                       leaf_len, info, *status);

                if ((rc = unix_fu_$set_acl(new_uid, dir_uid, acl_$dirin_acl,
                                           ib->acl[0].prot, ib->acl[0].acl_uid,
                                           ib->img[0].image, (long)ib->img[0].len,
                                           cache)) != 0) {
                    pfm_$rls_cleanup(crec, st);
                    status->all = rc;
                    return (-1);
                }

                if ((rc = unix_fu_$set_acl(new_uid, dir_uid, acl_$file_acl,
                                           ib->acl[1].prot, ib->acl[1].acl_uid,
                                           ib->img[1].image, (long)ib->img[1].len,
                                           cache)) != 0) {
                    pfm_$rls_cleanup(crec, st);
                    status->all = rc;
                    return (-1);
                }

                if ((rc = unix_fu_$set_acl(new_uid, dir_uid, acl_$dir_acl,
                                           ib->acl[2].prot, ib->acl[2].acl_uid,
                                           ib->img[2].image, (long)ib->img[2].len,
                                           cache)) != 0) {
                    pfm_$rls_cleanup(crec, st);
                    status->all = rc;
                    return (-1);
                }
            }
            else {
                if (mkdir(path, ib->stat.st_mode) < 0) {
                    *status = errno_$status;
                    return (-1);
                }
            }
        }
        else {
            if (mkdir(path, ib->stat.st_mode) < 0) {
                *status = errno_$status;
                return (-1);
            }
        }
        status->all =        0x090B0002  ;
        return (0);

    case 0020000	:
    case 0060000	:
    case  0010000 :
        if (!(flags & 2)) {
            
            type_uid = unstruct_$uid;
            rtype = ios_$undef;
            oflags =          ((ios_$obj_flag_set) 0x2) |              ((ios_$obj_flag_set) 0x4);
        }
        break;
    }

    *status = pfm_$cleanup(crec);
    if (status->all !=            (           0x03040000 + 3)) {
        if (strm != -1)
            ios_$close(strm, st);
        pfm_$signal(*status);
    }

    if (flags & 4)
        cmode = ios_$no_pre_exist_mode;
    else if (flags & 8)
        cmode = ios_$truncate_mode;
    else
        cmode = ios_$recreate_mode;
    classes = unix_fio_$mode_to_rts_vec((long)ib->stat.st_mode, rights);

    ios_$create_p(*path, (short)strlen(path), type_uid, cmode,
                  (short)(          ((ios_$open_options_t) 0x02) |     ((ios_$open_options_t) 0x04)), rights, classes,
                  strm, *status);
    if (status->all ==          (0x01270000 + 68) 
        || status->all ==         (0x01270000 + 6)  
        || status->all ==         (0x01270000 + 64) ) {
        
        if (cmode == ios_$truncate_mode && status->all ==         (0x01270000 + 64) )
            type_uid = uid_$nil;
        else if (rtype == ios_$undef)
            type_uid = unstruct_$uid;
        else
            type_uid = records_$uid;
        ios_$create_p(*path, (short)strlen(path), type_uid, cmode,
                      (short)(          ((ios_$open_options_t) 0x02) |     ((ios_$open_options_t) 0x04)), rights,
                      classes, strm, *status);
    }
    if (status->all !=  0L              ) {
        pfm_$rls_cleanup(crec, st);
        return (-1);
    }

    ios_$set_rec_type(strm, rtype, (long)-1, st);
    if (rtype == ios_$f1) {
        rtype = ios_$inq_rec_type(strm, st);
        if (st.all ==  0L               && rtype != ios_$f1)
            ios_$set_rec_type(strm, (ios_$rtype_t)ios_$explicit_f2, (long)-1, st);
    }

    for (i = 1; i <= 3; i++)
        ios_$set_obj_flag(strm, i, (boolean)((oflags & (1 << i)) ?            ((unsigned char) 0xff) :           ((unsigned char) 00)), st);

    unix_fio_$set_mand_lock(strm, st);

    if (flags & 0x10) {
        
        short nlen;
        uid_$t uid;
        uid_$t dir_uid;
        char resid[1024];
        short resid_len;
        char leaf[256];
        short leaf_len;
        short info;

        nlen = strlen(path);
        name_$resolve_afayc_lc(*path, nlen, dir_uid, uid, (short)256,
                               (short)1024, resid, resid_len, leaf, leaf_len,
                               info, *status);
        if (status->all !=  0L              ) {
            pfm_$rls_cleanup(crec, st);
            return (-1);
        }

        if ((rc = unix_fu_$set_acl(uid, dir_uid, acl_$filein_acl,
                                   ib->acl[0].prot, ib->acl[0].acl_uid,
                                   ib->img[0].image, (long)ib->img[0].len,
                                   cache)) != 0) {
            pfm_$rls_cleanup(crec, st);
            status->all = rc;
            return (-1);
        }
    }

    status->all =  0L              ;
    pfm_$rls_cleanup(crec, *status);
    return (strm);
}






long
unix_fu_$set_acl(uid, dir_uid, acl_type, prot, acl_uid, image, len, list)
uid_$t uid, dir_uid, acl_type;
acl_$prot_data_t prot;
uid_$t acl_uid;
long *image;
long len;
unix_fu_$newacl_t **list;
{
    uid_$t newacl;
    status_$t st;

    newacl = uid_$nil;
    if (!(acl_uid.high == uid_$nil.high && acl_uid.low == uid_$nil.low)) {
        if (*list == 0) {
            if ((*list = unix_fu_$create_init()) == 0)
                return (         0x03070007);
        }
        newacl = unix_fu_$search_acl(*list, acl_uid);
        if (newacl.high == uid_$nil.high && newacl.low == uid_$nil.low) {
            acl_$create(*image, (short)len, dir_uid, prot, newacl, st);
            if (st.all !=  0L              )
                return (st.all);
            unix_fu_$put_newacl(*list, acl_uid, newacl);
        }
    }

    acl_$set_prot(uid, prot, newacl, acl_type, (short)4, st);
    if (st.all !=  0L              )
        return (st.all);

    return (0);
}







long
unix_fu_$get_acl(path, ib, acl_err)
char *path;
unix_fu_$infob_t *ib;
long *acl_err;
{
    short attr_len = 144;
    file_$obj_loc_t loc;
    file_$attributes_t attr;
    uid_$t uid;
    uid_$t aclt;
    status_$t st;
    acl_$prot_data_t prot;
    boolean img_flag;
    long cvt[2];
    short is_dir, unix_acl;

    img_flag =            ((unsigned char) 0xff);
    name_$resolve(*path, (short)strlen(path), uid, st);
    if (st.all !=  0L              ) {
        *acl_err = 1;
        ib->acl[0].acl_uid = uid_$nil;
        return (1);
    }

    if ((ib->stat.st_mode & 0170000		) == 0040000	) {
        is_dir = 1;
        aclt = acl_$dirin_acl;
    }
    else {
        is_dir = 0;
        aclt = acl_$filein_acl;
    }

    file_$get_attributes(uid, (short)0x104, attr_len, loc, attr, st);
    if (st.all !=  0L              )
        return (-1);

    ib->acl[0].prot = attr.prot;
    ib->acl[0].acl_uid = attr.acl_uid;
    if (attr.flags & 1) {
        unix_acl = 1;
        img_flag =           ((unsigned char) 00);
    }
    else
        unix_acl = 0;

    if (!(ib->acl[0].acl_uid.high == uid_$nil.high
          && ib->acl[0].acl_uid.low == uid_$nil.low)) {
        if (unix_acl) {
            acl_$image(ib->acl[0].acl_uid, (short)0x800, img_flag,
                       ib->img[0].image, ib->img[0].len, ib->acl[0].prot, st);
            acl_$convert_unix_acl(ib->img[0].image, ib->img[0].len,
                                  ib->acl[0].prot, cvt);
        }
        else
            acl_$image(ib->acl[0].acl_uid, (short)0x800, img_flag,
                       ib->img[0].image, ib->img[0].len, prot, st);
        if (st.all !=  0L              ) {
            *acl_err = 1;
            ib->acl[0].acl_uid = uid_$nil;
        }
    }

    if (is_dir) {
        acl_$get_prot(uid, acl_$file_acl, ib->acl[1].prot, ib->acl[1].acl_uid, st);
        if (st.all !=  0L              )
            return (-1);
        if (!(ib->acl[1].acl_uid.high == uid_$nil.high
              && ib->acl[1].acl_uid.low == uid_$nil.low)) {
            if (unix_acl) {
                acl_$image(ib->acl[1].acl_uid, (short)0x800, img_flag,
                           ib->img[1].image, ib->img[1].len, ib->acl[1].prot, st);
                acl_$convert_unix_acl(ib->img[1].image, ib->img[1].len,
                                      ib->acl[1].prot, cvt);
            }
            else
                acl_$image(ib->acl[1].acl_uid, (short)0x800, img_flag,
                           ib->img[1].image, ib->img[1].len, prot, st);
            if (st.all !=  0L              ) {
                *acl_err = 1;
                ib->acl[1].acl_uid = uid_$nil;
            }
        }

        acl_$get_prot(uid, acl_$dir_acl, ib->acl[2].prot, ib->acl[2].acl_uid, st);
        if (st.all !=  0L              )
            return (-1);
        if (!(ib->acl[2].acl_uid.high == uid_$nil.high
              && ib->acl[2].acl_uid.low == uid_$nil.low)) {
            if (unix_acl) {
                acl_$image(ib->acl[2].acl_uid, (short)0x800, img_flag,
                           ib->img[2].image, ib->img[2].len, ib->acl[2].prot, st);
                acl_$convert_unix_acl(ib->img[2].image, ib->img[2].len,
                                      ib->acl[2].prot, cvt);
            }
            else
                acl_$image(ib->acl[2].acl_uid, (short)0x800, img_flag,
                           ib->img[2].image, ib->img[2].len, prot, st);
            if (st.all !=  0L              ) {
                *acl_err = 1;
                ib->acl[2].acl_uid = uid_$nil;
            }
        }
    }

    return (1);
}

unix_fu_$newacl_t *
unix_fu_$create_init()
{
    char *x;
    unix_fu_$newacl_t *p;

    if ((x = rws_$alloc_heap_pool(rws_$std_pool, (long)sizeof(unix_fu_$newacl_t))) == 0)
        return (0);
    p = (unix_fu_$newacl_t *)x;
    p->acl_uid = uid_$nil;
    p->new_uid = uid_$nil;
    p->next = 0;
    return (p);
}


unix_fu_$put_newacl(list, acl_uid, new_uid)
unix_fu_$newacl_t *list;
uid_$t acl_uid, new_uid;
{
    unix_fu_$newacl_t *p;

    p = list;
    if (p->acl_uid.high == uid_$nil.high && p->acl_uid.low == uid_$nil.low
        && p->new_uid.high == uid_$nil.high && p->new_uid.low == uid_$nil.low) {
        p->acl_uid = acl_uid;
        p->new_uid = new_uid;
        p->next = 0;
    }
    else {
        while (p->next != 0)
            p = p->next;
        if ((p->next = (unix_fu_$newacl_t *)rws_$alloc_heap_pool(rws_$std_pool,
                                    (long)sizeof(unix_fu_$newacl_t))) != 0) {
            p = p->next;
            p->acl_uid = acl_uid;
            p->new_uid = new_uid;
            p->next = 0;
        }
    }
}


uid_$t
unix_fu_$search_acl(list, acl_uid)
unix_fu_$newacl_t *list;
uid_$t acl_uid;
{
    unix_fu_$newacl_t *p;

    p = list;
    if (p->acl_uid.high == acl_uid.high && p->acl_uid.low == acl_uid.low)
        return (p->new_uid);
    while ((p = p->next) != 0) {
        if (p->acl_uid.high == acl_uid.high && p->acl_uid.low == acl_uid.low)
            return (p->new_uid);
    }
    return (uid_$nil);
}

unix_fu_$infob_init(ib)
unix_fu_$infob_t *ib;
{
    int i;
    long *lp;

    i = 0; lp = (long *)ib;
    while (i < 2048) {
        *lp++ = 0;
        i++;
    }
    ib->magic = unix_fu_$uid;
    ib->version = 2;
    ib->size = 8192;
}


long
unix_fu_$get_len(ib, has_acl)
unix_fu_$infob_t *ib;
long *has_acl;
{
    *has_acl = 0;
    if (!(ib->acl[2].acl_uid.high == uid_$nil.high
          && ib->acl[2].acl_uid.low == uid_$nil.low)) {
        *has_acl = 1;
        return (8192);
    }
    if (!(ib->acl[1].acl_uid.high == uid_$nil.high
          && ib->acl[1].acl_uid.low == uid_$nil.low)) {
        *has_acl = 1;
        return (5440);
    }
    if (!(ib->acl[0].acl_uid.high == uid_$nil.high
          && ib->acl[0].acl_uid.low == uid_$nil.low)) {
        *has_acl = 1;
        return (3388);
    }
    return (1336);
}
