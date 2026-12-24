#!/usr/bin/env python3
"""apollo.py - Apollo's own cc 6.9 (ctape's cc.m68k) as a program for dcc's
emulator: OUT/dcc runs it.

build.py must have run first: the library units and the run time's stubs are
its, linked above the image at 0x3d0000.  A routine of the image that rt.c
serves (the file calls and so on) jumps to its stub.

Environment:
  OUT    the directory to make    (dcc/build/apollo)
  BUILD  build.py's directory     (dcc/build)
  DPC    the compiler, whose m68k arithmetic library is linked
  IMAGE  cc.m68k
"""
import os,struct,subprocess,sys
HERE=os.path.dirname(os.path.abspath(__file__)); E=os.environ.get
B=os.path.abspath(E('BUILD',HERE+'/../build')); O=os.path.abspath(E('OUT',B+'/apollo'))+'/'
DPC=E('DPC',os.path.expanduser('~/src/domainos-archeology/domain-pascal/target/stable/bin/dpc'))
ARITH=os.path.join(os.path.dirname(DPC),'../runtime/m68k/libm_arith.a')
IMAGE=E('IMAGE',HERE+'/../../ctape/install/ri.apollo.cc.v.6.9.m/cc.m68k')
sys.path.insert(0,HERE+'/../../tools'); import cc_data
os.makedirs(O,exist_ok=True)
def sh(*a):
    p=subprocess.run(a,capture_output=True,text=True)
    if p.returncode: sys.exit(' '.join(a)[:200]+'\n'+p.stderr[-3000:])
    return p.stdout
# the image: S its sections, Y its symbols by number
b=open(IMAGE,'rb').read(); m,n,ts,sp,ns,oh,fl=struct.unpack('>HHIIIHH',b[:20])
S=[]
for i in range(n):
    h=b[20+oh+40*i:60+oh+40*i]; S.append((h[:8].rstrip(b'\0').decode('latin-1'),)+struct.unpack('>IIIIIIHHI',h[8:]))
st=b[sp+18*ns:]; Y={}; i=0
while i<ns:
    e=b[sp+18*i:sp+18*i+18]; nm=e[:8]
    if nm[:4]==b'\0'*4: o=struct.unpack('>I',nm[4:])[0]; nm=st[o:st.index(b'\0',o)]
    v,sec,ty,cl,na=struct.unpack('>IhHBB',e[8:]); Y[i]=(nm.rstrip(b'\0').decode('latin-1'),v,sec,ty,cl); i+=1+na
BASE=0x10000; LIB=0x3d0000
und=[v[0] for v in Y.values() if v[2]==0]; U=[n.upper() for n in und]
libs=[B+'/lib/'+f for f in os.listdir(B+'/lib') if f.endswith('.o') and not f.endswith('.lc.o')]
have=set()
for f in libs+[ARITH,B+'/stubs.o']:
    for l in sh('m68k-elf-nm',f).splitlines():
        p=l.split()
        if len(p)>=2 and p[-2] not in 'Uwt': have.add(p[-1])
more=[n for n in U if n not in have]; print('given as zero cells:',*more)
with open(O+'x.s','w') as f:
    f.write('\t.text\n'); 
    for n in U: f.write('\t.long "%s"\n'%n)
    f.write('\t.data\n'); 
    for n in more: f.write('\t.globl "%s"\n"%s":\t.long 0,0\n'%(n,n))
sh('m68k-elf-as','-m68020','-o',O+'x.o',O+'x.s')
sh('m68k-elf-as','-m68020','-o',O+'eslv.o',HERE+'/eslv.s')
open(O+'x.ld','w').write(open(HERE+'/../rt/m68k.ld').read().replace('. = 0x10000;','. = %#x;'%LIB))
sh('m68k-elf-ld','-T',O+'x.ld','-o',O+'lib.elf',B+'/stubs.o',O+'x.o',O+'eslv.o',*libs,ARITH)
sh('m68k-elf-objcopy','-O','binary',O+'lib.elf',O+'lib.bin')
sym=[l.split() for l in sh('m68k-elf-nm','-n',O+'lib.elf').splitlines()]
A={x[2]:int(x[0],16) for x in sym if len(x)==3}
lib=open(O+'lib.bin','rb').read(); m=bytearray(LIB-BASE+len(lib)); m[LIB-BASE:]=lib
def put(a,b): m[a-BASE:a-BASE+len(b)]=b
for s in S:
    if s[4] and s[1] and s[0] not in ('.rwdi','.lines','.blocks'): put(s[1],b[s[4]:s[4]+s[3]])
rw=next(s for s in S if s[0]=='.rwdi')
rel={}
for s in S:
    for j in range(s[7]):
        a,y,t=struct.unpack('>IIH',b[s[5]+10*j:s[5]+10*j+10]); v=A[Y[y][0].upper().replace('FPP_$ESLV','ESLV_881')]
        if s[0]=='.aptv': put(a,struct.pack('>I',v))
        else: rel[a]=v
r=bytearray(b[rw[4]:rw[4]+rw[3]])
for a,v in rel.items(): o=a-rw[1]; r[o:o+4]=struct.pack('>I',v+struct.unpack('>I',r[o:o+4])[0])
f=bytearray(b); f[rw[4]:rw[4]+rw[3]]=r; open(O+'cc.reloc','wb').write(f)
C=cc_data.cc.Coff
co=C(O+'cc.reloc'); last=None
def rec(co):
    last=None
    for kind,va,addr,data in co.rwdi():
        if kind in (0,2):
            last=(addr,data,kind==0)
            if kind==0: yield addr,data
        elif kind==1 and last:
            o=rw[4]+va-rw[1]; n=int.from_bytes(f[o+2:o+6],'big'); a0,d0,cp=last
            if cp:
                for k in range(1,n): yield a0+len(d0)*k,d0
            last=(a0+len(d0)*(n-1),d0,cp)
nr=0
for a,d in rec(co): put(a,bytes(d)); nr+=1
print(nr,'data records')
names={}
for u in co.units():
    for n,_,v,_ in u['blocks']: names.setdefault(n.upper(),v)
print(len(names),'routines, CC at',hex(names['CC']))
st=A['__stubs'],A['__stubs_end']; rt=set(sh(B+'/emu/emu','--names').split())-{'AS_INFO_$STACK_SIZE'}; hook=[n for n in names if st[0]<=A.get(n,0)<st[1] and n in rt]
for n in hook: put(names[n],b'\x4e\xf9'+struct.pack('>I',A[n]))
print('hooked:',hook)
with open(O+'cc.sym','w') as g:
    g.write('00000000 T _etext\n%08x D MR_DATE\n%08x D MR_TIME\n'%(1349252,1349244))
    for n,v in names.items():
        if n not in hook: g.write('%08x T %s\n'%(v,n))
    for n,v in A.items():
        if n!='_etext' and n not in names or n in hook: g.write('%08x T %s\n'%(v,n))
open(O+'cc.bin','wb').write(m)
open(O+'dcc','w').write('#!/bin/sh\n: "${DCC_KGT:=%s/../kgt.txt}"\nexport DCC_KGT\nexec "%s/emu/emu" "%scc.bin" "%scc.sym" 0x%x cc "$@"\n'%(HERE,B,O,O,A['_end']))
os.chmod(O+'dcc',0o755)
