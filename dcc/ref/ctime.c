

























struct tm {
	int	tm_sec;
	int	tm_min;
	int	tm_hour;
	int	tm_mday;
	int	tm_mon;
	int	tm_year;
	int	tm_wday;
	int	tm_yday;
	int	tm_isdst;
};











extern	struct tm *gmtime(

    long *clock

);


extern	struct tm *localtime(

    long *clock

);


extern	char *asctime(

    struct tm *timep

);


extern char *ctime(

    long *clock

);










extern char *unix_$static[64];


struct ctime_static {
    long        start_dst;      
    long        end_dst;
    char        std_name[4];    
    char        dst_name[4];    
    char       *save_tzname[2]; 
    long        save_timezone;
    long        save_altzone;
    int         save_daylight;
    struct tm   tm;             
    char        cbuf[32];       
};

extern struct ctime_static *unix_ctime_$init();

static char *ct_numb();

char *
ctime(t)
register long *t;
{
    return (asctime(localtime(t)));
}

char *
asctime(t)
register struct tm *t;
{
    register char *cp, *ncp;
    register int *tp;
    register struct ctime_static *p;

    if ((p = (struct ctime_static *)unix_$static[10]) == 0)
        p = unix_ctime_$init();

    cp = p->cbuf;
    for (ncp = "Day Mon 00 00:00:00 1900\n"; *cp++ = *ncp++; )
        ;
    ncp = &"SunMonTueWedThuFriSat"[3 * t->tm_wday];
    cp = p->cbuf;
    *cp++ = *ncp++;
    *cp++ = *ncp++;
    *cp++ = *ncp++;
    cp++;
    tp = &t->tm_mon;
    ncp = &"JanFebMarAprMayJunJulAugSepOctNovDec"[(*tp) * 3];
    *cp++ = *ncp++;
    *cp++ = *ncp++;
    *cp++ = *ncp++;
    cp = ct_numb(cp, *--tp);
    cp = ct_numb(cp, *--tp + 100);
    cp = ct_numb(cp, *--tp + 100);
    cp = ct_numb(cp, *--tp + 100);
    if (t->tm_year >= 100) {
        cp[1] = '2';
        cp[2] = '0';
    }
    cp += 2;
    cp = ct_numb(cp, t->tm_year + 100);
    return (p->cbuf);
}

static char *
ct_numb(cp, n)
register char *cp;
register int n;
{
    cp++;
    if (n >= 10)
        *cp++ = (n / 10) % 10 + '0';
    else
        *cp++ = ' ';
    *cp++ = n % 10 + '0';
    return (cp);
}
