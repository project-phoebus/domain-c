#!/usr/bin/env python3
"""gen_c.py SEED - a random C program for comparing two compilers' objects; it
need not be sensible to run."""
import random,sys
HEAD='''struct s { int a; short b; char c; unsigned char d; struct s *n; int v[4]; double x; float y; unsigned f:3, g:7, h:12; };
typedef struct s S; union u { long l; short w[2]; char b[4]; };
extern int ext(); extern double dext(); extern char *sext(); extern S *pext();
int gi, ga[10]; short gs; unsigned short gus; char gc, gb[20]; unsigned gu; double gd; float gf; S gr, *gp, gt[5]; union u gn; char *gcp; int (*gfn)();
static int si = 3; static char ss[] = "static"; static S sr;
'''
class G:
    def __init__(s,seed): s.R=random.Random(seed); s.nl=0
    def c(s,*a): return s.R.choice(a)
    def iv(s): # an integer lvalue
        R=s.R; r=R.random()
        if r<.45: return s.c(*s.L)
        if r<.6: return s.c('gi','gs','gus','gc','gu','si')
        if r<.7: return s.c('ga[%s]','gb[%s]','l[%s]','gt[%s].b','gt[%s].a','p->v[%s]','gr.v[%s]','q[%s]')%s.ix()
        if r<.9: return s.c('p->a','p->b','p->c','p->d','gr.a','gr.b','gr.d','p->n->a','gp->b','sr.a','lr.a','lr.c','*q','*w','*q','p->f','p->g','p->h','gr.f','gr.g','lr.h')
        return s.c('gn.l','gn.w[1]','gn.b[2]','*cp','cp[%s]'%s.ix(),'(*gp).a')
    def ix(s): return s.c('0','1','2','3','i','j','i & 3','j + 1','i - 1',s.c(*s.L)+' & 3')
    def dv(s): return s.c('gd','gf','x','y','p->x','p->y','gr.x','gr.y')
    def k(s): return s.c('0','1','2','3','4','7','8','10','16','31','100','127','128','255','256','1000','4096','32767','65535','-1','-2','-5','-128','0x7fffffff','0x80000000','40000','123456',"'a'","'\\n'")
    def e(s,n):
        R=s.R
        if n<=0 or R.random()<.12: return s.iv() if R.random()<.65 else s.k()
        k=R.randrange(24); e=lambda:s.e(n-1)
        if k<7: return '(%s %s %s)'%(e(),s.c('+','-','+','-','&','|','^','*'),e())
        if k==7: return '(%s %s %s)'%(e(),s.c('<<','>>'),s.c('1','2','3','8','16','(j & 7)',e()))
        if k==8: return '(%s %s %s)'%(e(),s.c('/','%'),s.c('2','4','3','10','7','16','j','i','gus',e()))
        if k==9: return '(%s * %s)'%(e(),s.c('2','3','5','8','10','12','100','sizeof(S)'))
        if k<12: return '(%s %s %s)'%(e(),s.c('<','>','<=','>=','==','!='),e())
        if k==12: return '(%s %s %s)'%(e(),s.c('&&','||'),e())
        if k==13: return '(%s ? %s : %s)'%(e(),e(),e())
        if k==14: return '(%s%s)'%(s.c('!','~','- '),e())
        if k==15: return '((%s)%s)'%(s.c('char','short','unsigned char','unsigned short','unsigned','int','long'),e())
        if k==16: return 'ext(%s)'%', '.join(s.arg(n-1) for _ in range(R.randrange(4)))
        if k==17: return '%s%s'%(s.iv0(),s.c('++','--'))
        if k==18: return '%s%s'%(s.c('++','--'),s.iv0())
        if k==19: return '(%s %s %s)'%(s.iv(),s.c('=','+=','-=','|=','&='),e())
        if k==20: return '(%s %s %s)'%(s.d(n-1),s.c('<','>','==','<='),s.d(n-1))
        if k==21: return '((int)%s)'%s.d(n-1)
        if k==22: return '(%s %s %s)'%(s.c('p','p->n','gp'),s.c('==','!='),s.c('0','gp','&gt[1]','p->n'))
        return s.c('(*gfn)(%s)','ext(%s)','strlen(%s ? cp : gcp)','abs(%s)')%e()
    def iv0(s): return s.c('i','j','gi','gs','p->a','gc','p->b','(*q)','k')
    def d(s,n):
        if n<=0 or s.R.random()<.3: return s.c(s.dv(),s.dv(),'1.0','0.0','2.5','0.1')
        k=s.R.randrange(6)
        if k<4: return '(%s %s %s)'%(s.d(n-1),s.c('+','-','*','/'),s.d(n-1))
        if k==4: return s.c('- %s','dext(%s)')%s.d(n-1)
        return '((double)%s)'%s.e(n-1)
    def arg(s,n): return s.c(s.e(n),s.e(n),s.e(n),'&'+s.c('gi','lr','gr','l[1]','lr.b'),'"str%d"'%s.R.randrange(9),s.d(n),'cp','p','gr','l')
    def pa(s): return s.c('p = p->n','p = &gt[%s]'%s.ix(),'q = &l[%s]'%s.ix(),'q++','*q++ = %s'%s.e(1),'cp = gb + %s'%s.ix(),'*cp++ = %s'%s.e(1),'gc = *cp++','while (*cp) cp++','gr = *p','lr = gr','*p = lr','gp = p + %s'%s.ix(),'w = &gs','gt[%s] = lr'%s.ix(),'p++','i = p - gt','cp = sext(%s)'%s.e(1),'p = pext(p, %s)'%s.e(1),'strcpy(gb, cp)','lr = fs(p, i)','cp = (char *)p','q = (int *)cp')
    def st(s,n):
        R=s.R; k=R.randrange(20); I='  '
        if n<=0 or k<6: return s.c('%s = %s;','%s = %s;','%s = %s;','%s += %s;','%s -= %s;','%s |= %s;','%s &= %s;','%s ^= %s;','%s *= %s;','%s /= %s;','%s %%= %s;','%s <<= %s;','%s >>= %s;')%(s.iv(),s.e(3))
        b=lambda:s.st(n-1)
        if k==6: return s.dv()+s.c(' = ',' += ',' *= ',' -= ')+s.d(3)+';'
        if k<9: return s.pa()+';'
        if k<11: return 'if (%s) %s'%(s.e(2),b())
        if k<13: return 'if (%s) { %s %s } else { %s }'%(s.e(2),b(),b(),b())
        if k==13: return 'for (i = 0; i < %s; i++) { %s %s }'%(s.c('10','j','ga[1]','p->a'),b(),b())
        if k==14: return 'while (%s) { %s %s }'%(s.e(2),b(),s.c('j--;','if (%s) break;'%s.e(1),'if (%s) continue;'%s.e(1)))
        if k==15: return 'do { %s } while (%s);'%(b(),s.e(2))
        if k==16:
            v=R.sample(range(-2,12),4) if R.random()<.6 else R.sample(range(-900,900),5)
            return 'switch (%s) { %s default: %s }'%(s.e(1),' '.join('case %d: %s%s'%(x,b(),s.c(' break;',' break;','')) for x in v),b())
        if k==17: return 'ext(%s);'%', '.join(s.arg(2) for _ in range(R.randrange(5)))
        if k==18: return 'if (%s) return %s;'%(s.e(2),s.e(1))
        return s.c('goto out;','{ register int t = %s; ga[2] = t * t; %s }'%(s.e(2),b()))
    def fn(s,i):
        R=s.R; s.L=['i','j','k','u','h','c','m']; P=s.c(('i, p, x','int i; S *p; double x;'),('p, i, c','S *p; short i; char c;'),('p, u, y, i','register S *p; unsigned u; float y; int i;'),('p','S *p;'))
        have=P[0].split(', '); D=[]
        for n,d in (('i','int i;'),('x','double x;'),('y','float y;'),('c','char c;'),('u','unsigned u;'),('p','S *p;')):
            if n not in have: D.append(s.c('','register ','')+d)
        D+=['int j, l[6];',s.c('register ','')+'int k;','short h, *w; unsigned char m; int *q; char *cp; S lr;']
        return 'int f%d(%s) %s { %s\n%s\n  p = gp; q = l; cp = gb; w = &h; i = j = k = 1;\n%s\nout: return %s; }'%(i,P[0],P[1],' '.join(D),'','\n'.join('  '+s.st(2) for _ in range(R.randint(3,9))),s.e(2))
def main(seed):
    g=G(seed); return HEAD+'S fs(p, i) S *p; { S r; r = *p; r.a = i; return r; }\n'+'\n'.join(g.fn(i) for i in range(g.R.randint(1,2)))+'\n'
if __name__=='__main__': print(main(int(sys.argv[1])),end='')
