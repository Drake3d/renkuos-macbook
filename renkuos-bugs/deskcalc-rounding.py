# line-by-line model of ExpressionTextView::SetValue(), one byte separator, width = characters
def run(v,W,sep='.',fixed=False):
    v=list(v); s=lambda:''.join(v)
    at=lambda o: (s()[o:o+1] if fixed else s()[o:])==sep
    if not(len(v)>3 and len(v)>W): return s()
    fd=1 if v[0]=='-' else 0; ex=0; o=s().find(sep)
    if o<0: ex=len(v)-1-fd; v.insert(fd+1,sep)
    elif o==fd+1:
        if not(v[fd]!='0' or v[fd+2]!='0' or v[fd+3]!='0'):
            del v[o]
            while v[fd]=='0': del v[fd]; ex-=1
            v.insert(fd+1,sep)
    elif not o+2<W: del v[o]; v.insert(fd+1,sep); ex=o-(fd+1)
    if ex: v=v[:40]; o=len(v)-1; v+=list('E%d'%ex)
    else: o=len(v)-1
    last='0'
    while o>fd and len(v)>W:
        if not at(o): last=v[o]
        del v[o]; o-=1
    if at(o): del v[o]; o-=1
    d=ord(last)-48
    if d>=5:
        while o>=fd:
            if at(o): o-=1; continue
            d=ord(v[o])-48+1
            if d!=10: break
            v[o]='0'; o-=1
        if d==10:
            if at(fd+1): v[fd+1]='0'; del v[fd]; v.insert(fd,sep)
            v.insert(fd,'1')
            o=s().find('E')
            if o<0:o=len(v)
            o-=1; v=v[:o]; o-=1; ex+=1; v+=list('E%d'%ex)
        else:
            v[o]=chr(d+48); o=s().find('E')
            if o<0:o=len(v)
            o-=1
    if sep in v:
        while v[o]=='0': del v[o]; o-=1
        if at(o): del v[o]
    return s()
n='9'*30
for x in ['1.'+n,'9.'+n,'99.'+n,'129.'+n,'-1.'+n,'1.2'+n,'0.'+n,'0.0001'+n,'1'+n+n,'2.'+'6'*30]:
    print(f"{x[:12]+'...':18} now {run(x,15):18} comma {run(x.replace('.',','),15,','):18} suggested fix {run(x,15,fixed=True)}")
