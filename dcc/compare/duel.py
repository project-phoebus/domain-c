#!/usr/bin/env python3
"""duel.py gen N FIRST | random N FIRST | files LIST - compiles C with two
builds of cc 6.9 at -opt 0 and 3 and compares the objects, byte for byte but
for the time, and what the compilers say.

gen     N programs of gen_c.py from seed FIRST (more of C, not to be run)
random  the same of ../a64/test/random_c.py
files   LIST names C files, relative to the source repository

Prints what is not equal, then the counts and the directory of the objects
that differ.  `both refuse': no object from either, with the same words.

Environment:
  DCC       the compiler to test   (dcc/build-mac/dcc)
  REF       the one to compare it with (dcc/build/apollo/dcc, see apollo.py)
  SOURCE    the source repository
  DCC_ROOT  an installed SR10.2
  OUT       the directory for the work (dcc/build/duel)
"""
import os,re,struct,subprocess,sys,collections
from concurrent.futures import ThreadPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); E=os.environ.get
sys.path.insert(0,HERE+'/../a64/test'); import gen_c, random_c
os.nice(15)
B=os.path.abspath(E('DCC',HERE+'/../build-mac/dcc')); REF=os.path.abspath(E('REF',HERE+'/../build/apollo/dcc'))
SRC=E('SOURCE',os.path.expanduser('~/src/domainos-archeology/source'))
INC=E('DCC_ROOT',os.path.expanduser('~/src/domainos-archeology/sr10.2-install/install/ri.apollo.os.v.10.2'))
D='%s/%d/'%(os.path.abspath(E('OUT',HERE+'/../build/duel')),os.getpid()); os.makedirs(D)
def norm(p):
    if not os.path.exists(p): return None
    b=bytearray(open(p,'rb').read())
    if len(b)<64: return None
    b[4:8]=b'\0'*4; n=struct.unpack('>H',b[2:4])[0]; oh=struct.unpack('>H',b[16:18])[0]; r={'head':bytes(b[20:20+oh])}
    for i in range(n):
        h=20+oh+40*i; nm=bytes(b[h:h+8]).rstrip(b'\0').decode('latin-1'); v=struct.unpack('>IIIIIIHHI',b[h+8:h+40])
        if nm=='.mir' : continue
        d=bytes(b[v[3]:v[3]+v[2]]) if v[3] else b''
        r[nm]=(v[0],v[2],v[6],v[8],d); 
        if v[6]: r[nm+' rel']=bytes(b[v[4]:v[4]+10*v[6]])
    sp,ns=struct.unpack('>II',b[8:16]); r['sym']=bytes(b[sp:]); return r
def run(b,src,cwd,opt,o,extra):
    env=dict(os.environ,SYSTYPE='bsd4.3',DCC_ROOT=INC,DCC_CPP=HERE+'/../a64/cpp.py')
    try: p=subprocess.run([b,src,'-b',o,'-opt',opt,'-bss','-umsg',*extra],cwd=cwd,env=env,capture_output=True,timeout=120)
    except subprocess.TimeoutExpired: return 'TIMEOUT',None
    s=(p.stdout+p.stderr).decode('latin-1').replace(', C compiler','  C compiler')
    return s,norm(o+'.bin') or norm(o)
def one(job):
    n,src,cwd,extra=job; res=[]
    for opt in '03':
        o=[run(b,src,cwd,opt,D+n+'.'+opt+'.'+t,extra) for b,t in ((REF,'ref'),(B,'our'))]
        (sa,a),(sb,b)=o
        if a is None and b is None: w='both refuse' if re.sub(r'0x\S+|[0-9A-F]{8}','',sa)==re.sub(r'0x\S+|[0-9A-F]{8}','',sb) else 'REFUSE differently: '+sb.strip()[-160:].replace('\n',' / ')+' || '+sa.strip()[-100:].replace('\n',' / ')
        elif a is None: w='only ours compiles: '+sa.strip()[-160:].replace('\n',' / ')
        elif b is None: w='OURS FAILS: '+sb.strip()[-260:].replace('\n',' / ')
        else:
            k=[x for x in dict(a,**b) if a.get(x)!=b.get(x)]
            w='equal' if not k else 'DIFFERS '+' '.join(k)
            if not k and sa!=sb: w='equal, TEXT differs'
        res.append((n,opt,w))
        if w in('equal','both refuse'):
            for t in ('ref','our'):
                for x in ('','.bin'):
                    if os.path.exists(D+n+'.'+opt+'.'+t+x): os.remove(D+n+'.'+opt+'.'+t+x)
    return res
T=[]
if sys.argv[1] in('random','gen'):
    main={'random':random_c.main,'gen':gen_c.main}[sys.argv[1]]
    for s in range(int(sys.argv[3]),int(sys.argv[3])+int(sys.argv[2])):
        open(D+'r%d.c'%s,'w').write(main(s)); T.append(('r%d'%s,'r%d.c'%s,D,[]))
else:
    F=open(sys.argv[2]).read().split()
    hd={}
    def heads(top):
        if top not in hd: hd[top]=sorted({os.path.relpath(d,SRC) for d,_,fs in os.walk(SRC+'/'+top) if any(x.endswith('.h') for x in fs)},key=lambda d:(d.count('/'),d))
        return hd[top]
    os.makedirs(D+'inc'); os.symlink(INC+'/usr/apollo/include',D+'inc/apollo'); os.symlink(INC+'/usr/X11/include',D+'inc/X11')
    for f in F:
        q=os.path.dirname(f).split('/'); top='/'.join(q[:4 if q[0]=='etc' and q[1]=='Xapollo' else 3]) if len(q)>2 else '/'.join(q)
        ds=[os.path.dirname(f)]
        for k in range(len(q)-1,1,-1): ds.append('/'.join(q[:k]))
        ds+=[d for d in heads(top) if d not in ds]
        if q[:2]==['lib','xtlib'] or q[:2]==['lib','xawlib']: ds+=['lib/xtlib/X11R3/lib','lib/xtlib/X11R3/lib/Xt']
        ds=[d for d in ds if os.path.isdir(SRC+'/'+d)][:14]
        x=[]
        for d in ds+['.',D+'inc',D+'inc/X11',INC+'/bsd4.3/usr/include',INC+'/sys5.3/usr/include']: x+=['-idir',d]
        T.append((f.replace('/','_')[:-2],f,SRC,x))
c=collections.Counter()
with ThreadPoolExecutor(2) as ex:
    for r in ex.map(one,T):
        for n,o,w in r:
            c[re.split('[ :]',w)[0]]+=1
            if w not in('equal','both refuse'): print(n,'-opt',o,w,flush=True)
print(dict(c),D)
