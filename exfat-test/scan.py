# SPDX-License-Identifier: MIT
# Compare what exFAT files hold with what RenkuOS's driver would read
import struct,sys,hashlib
f=open(sys.argv[1],'rb',buffering=0)
def rd(off,n):
    a=off//4096*4096; e=(off+n+4095)//4096*4096; f.seek(a); b=b''
    while len(b)<e-a:
        c=f.read(min(e-a-len(b),1<<20)); assert c; b+=c
    return b[off-a:off-a+n]
b=rd(0,512); fo,fl,ho,cc,root=struct.unpack_from('<5I',b,80); ss=1<<b[108]; cs=ss<<b[109]
fat=rd(fo*ss,(cc+2)*4)
nx=lambda c:struct.unpack_from('<I',fat,c*4)[0]
cl=lambda c:rd(ho*ss+(c-2)*cs,cs)
def chain(c,n,contig):
    r=[]
    while len(r)<n and 2<=c<cc+2: r.append(c); c=c+1 if contig else nx(c)
    return r
tot=split=bad=badgood=dirc=0; out=[]
def walk(first,size,contig,path):
    global tot,split,bad,dirc
    n=(size+cs-1)//cs if size else 10**6
    d=b''.join(cl(c) for c in chain(first,n,contig)); i=0
    while i<len(d) and d[i]!=0:
        if d[i]==0x85:
            k=d[i+1]; attr=struct.unpack_from('<H',d,i+4)[0]; s=d[i+32:i+64]; fl_=s[1]; nl=s[3]
            st,=struct.unpack_from('<I',s,20); sz,=struct.unpack_from('<Q',s,24)
            nm=b''.join(d[i+32*j+2:i+32*j+32] for j in range(2,k+1)).decode('utf-16le')[:nl]
            p=path+'/'+nm; nc=bool(fl_&2)
            if attr&0x10:
                if nc: dirc+=1
                walk(st,sz,nc,p)
            elif sz:
                tot+=1; n=(sz+cs-1)//cs; real=chain(st,n,nc); drv=chain(st,n,bool(fl_&3))
                if not nc: split+=1
                if real!=drv:
                    h=lambda ch:hashlib.sha256(b''.join(cl(c) for c in ch)[:sz]).hexdigest()
                    if h(real)!=h(drv): bad+=1; out.append(f'  MISREAD {p} flag={fl_:#x} clusters={n} wrong from byte {next((i for i,(x,y) in enumerate(zip(real,drv)) if x!=y),len(drv))*cs}')
            i+=32*(k+1)
        else: i+=32
walk(root,0,False,'')
print(f'cluster {cs//1024}K files {tot}, not flagged contiguous {split}, MISREAD by RenkuOS {bad}; dirs flagged contiguous {dirc}'); print('\n'.join(out))
