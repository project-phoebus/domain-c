import os,struct,sys,collections
def syms(f):
    d=open(f,'rb').read(); mg,ns,_,sp,n,oh,fl=struct.unpack('>HHIIIHH',d[:20]); st=sp+n*18; i=0
    secs=[d[20+oh+k*40:20+oh+k*40+8].rstrip(b'\0').decode('latin-1') for k in range(ns)]
    while i<n:
        e=d[sp+18*i:sp+18*i+18]
        if e[:4]==b'\0\0\0\0':
            o=struct.unpack('>I',e[4:8])[0]; nm=d[st+o:].split(b'\0',1)[0]
        else: nm=e[:8].rstrip(b'\0')
        v,sc,ty,cl,na=struct.unpack('>IhHBB',e[8:18])
        yield nm.decode('latin-1'),v,sc,ty,cl,(secs[sc-1] if 0<sc<=ns else sc); i+=1+na

def sects(f):
    d=open(f,'rb').read(); _,ns,_,_,_,oh,_=struct.unpack('>HHIIIHH',d[:20])
    return [struct.unpack('>I',d[20+oh+k*40+16:20+oh+k*40+20])[0] for k in range(ns)]
def table(lib,conf):
    """name kind size: f a function, d data, s a section, of the libraries sys.conf loads and syslib."""
    T={}
    libs=['syslib']+[l.replace(',',' ').split()[1] for l in open(conf) if l.split()[:1] in (['lib'],['library'])]
    for b in libs:
        if not os.path.exists(lib+b): print('not there:',b,file=sys.stderr); continue
        if open(lib+b,'rb').read(2)!=b'\x01\x97': print('left out, not COFF:',b,file=sys.stderr); continue
        sz=sects(lib+b)
        for n,v,sc,ty,cl,_ in syms(lib+b):
            if cl==2 and sc>0: T.setdefault((n,'f' if ty&0x20 else 'd'),0)
            elif cl==3 and 0<sc<=len(sz) and ty==0 and n[:1]!='.' and n: T.setdefault((n,'s'),sz[sc-1])
    return sorted((n,k,z) for (n,k),z in T.items())
if __name__=='__main__':
    for r in table(sys.argv[1],sys.argv[2]): print(*r)
