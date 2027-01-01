"""Packs the two programs that live inside the main one: the mothership and the title screen.

    pack.py boss 2304       packs build/boss.bin into build/boss.pck, at most 2304 bytes

The format is that of ZX0 by Einar Saukas, but for the way it ends, and the search for the best way
to write something is his method too (https://github.com/einar-saukas/ZX0). It is a string of
bits and bytes mixed: each bit that is wanted comes from the last byte fetched for bits.

    literals:         length, then that many bytes
    then one bit:     0 = copy (length) from as far back as last time
                      1 = copy from somewhere new: distance, length
    after a copy:     0 = literals, 1 = copy from somewhere new

Numbers are in "interlaced Elias gamma": a 0 bit, then a bit of the number, and so on till a 1.
unpack in swarmfall.asm turns it back."""
import sys
def bits(n): return 2*n.bit_length()-1
def pack(b,limit=2176*2):
    N=len(b); INF=1<<30
    # a step: (cost so far in bits, last byte it covers, distance or 0 for literals, the step before)
    lit=[None]*(limit+1); mat=[None]*(limit+1); run=[0]*(limit+1); best=[None]*N; bl=[0]*(N+2); bl[2]=2
    mat[1]=(-1,-1,1,None); G=[0]+[bits(n) for n in range(1,N+2)]
    for i in range(N):
        c=b[i]; size=2; opt=None; oc=INF; bi=[k for k in range(0)]
        for o in range(1,min(max(i,1),limit)+1):
            if i>=o and i and b[i-o]==c:
                l=lit[o]
                if l:
                    k=l[0]+1+G[i-l[1]]; mat[o]=s=(k,i,o,l)
                    if k<oc: opt=s; oc=k; best[i]=s
                run[o]+=1; r=run[o]
                if r>1:
                    if size<r:
                        k=best[i-bl[size]][0]+G[bl[size]-1]
                        while size<r:
                            size+=1; k2=(best[i-size][0] if i-size>=0 else INF)+G[size-1]
                            if k2<=k: bl[size]=size; k=k2
                            else: bl[size]=bl[size-1]
                    n=bl[r]
                    if i-n<0: continue
                    k=best[i-n][0]+8+G[(o-1)//128+1]+G[n-1]; m=mat[o]
                    if m is None or m[1]!=i or m[0]>k:
                        mat[o]=s=(k,i,o,best[i-n])
                        if k<oc: opt=s; oc=k; best[i]=s
            else:
                run[o]=0; m=mat[o]
                if m:
                    n=i-m[1]; k=m[0]+1+G[n]+n*8; lit[o]=s=(k,i,0,m)
                    if k<oc: opt=s; oc=k; best[i]=s
    steps=[]; s=best[N-1]
    while s and s[1]>=0: steps.append(s); s=s[3]
    steps.reverse()
    out=bytearray(); st=[0,0]                           # where the bits are going, how many are left
    def bit(v):
        if st[1]==0: st[0]=len(out); out.append(0); st[1]=8
        st[1]-=1; out[st[0]]|=v<<st[1]
    def num(n,first=None):
        k=n.bit_length()-2; f=first is not None
        while k>=0:
            if f: first(0); f=False
            else: bit(0)
            bit(n>>k&1); k-=1
        if f: first(1)
        else: bit(1)
    p=0; last=1; prev=1
    for k,s in enumerate(steps):
        n=s[1]+1-p
        if s[2]==0:
            if k: bit(0)
            num(n); out+=b[p:p+n]
        elif s[2]==last and prev==0: bit(0); num(n)
        else:
            bit(1); num((s[2]-1)//128+1); at=len(out); out.append(((s[2]-1)%128)<<1)
            def first(v): out[at]|=v
            num(n-1,first); last=s[2]
        prev=s[2]; p+=n
    bit(1); num(256)
    return bytes(out)
def unpack(z):
    p=0; buf=[0,0]; d=bytearray()
    def byte():
        nonlocal p; p+=1; return z[p-1]
    def bit():
        if buf[1]==0: buf[0]=byte(); buf[1]=8
        buf[1]-=1; return buf[0]>>buf[1]&1
    def num(first=None):
        n=1; f=bit() if first is None else first
        while not f: n=n*2+bit(); f=bit()
        return n
    o=1; new=0
    while 1:
        if not new:
            for _ in range(num()): d.append(byte())
            new=bit()
            if not new:
                for _ in range(num()): d.append(d[-o])
                new=bit()
                if not new: continue
        h=num()
        if h>255: return bytes(d)
        v=byte(); o=(h-1)*128+(v>>1)+1
        for _ in range(num(v&1)+1): d.append(d[-o])
        new=bit()
if __name__=='__main__':
    name,room=(sys.argv[1:]+['boss','2304'])[:2]; room=int(room)
    b=open('build/%s.bin'%name,'rb').read(); z=pack(b); assert unpack(z)==b
    open('build/%s.pck'%name,'wb').write(z); print(name,len(b),'packed',len(z),'of',room)
    if len(z)>room: sys.exit(name+': too long')
