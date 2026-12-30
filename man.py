"""The man. Every part is a simple shape; each is stamped with a black border first,
which gives outlines between limbs as well as round the outside.
Each picture becomes TWO sprites: multicolour fill + hires black line work on top.
Fill letters: o own colour, s $D025 (trousers blue), k $D026 (skin), X black line."""
import math
def cap(x0,y0,x1,y1,r,r1=None):
    r1=r if r1 is None else r1
    def f(x,y):
        dx,dy=x1-x0,y1-y0; d=dx*dx+dy*dy or 1
        t=max(0,min(1,((x-x0)*dx+(y-y0)*dy)/d))
        return math.hypot(x-x0-t*dx,y-y0-t*dy)<=r+(r1-r)*t
    return f
ell=lambda cx,cy,rx,ry:lambda x,y:((x-cx)/rx)**2+((y-cy)/ry)**2<=1
def poly(*p):
    def f(x,y):
        c=False
        for (x0,y0),(x1,y1) in zip(p,p[1:]+p[:1]):
            if (y0>y)!=(y1>y) and x<(x1-x0)*(y-y0)/(y1-y0)+x0: c=not c
        return c
    return f
both=lambda a,b:lambda x,y:a(x,y) and b(x,y)
class Pic:
    def __init__(s,w,h): s.w,s.h=w,h; s.g=[['.']*w for _ in range(h)]
    def mask(s,f): return {(x,y) for y in range(s.h) for x in range(s.w) if f(x+.5,y+.5)}
    def part(s,f,c,edge=True):
        m=s.mask(f)
        if edge:
            for x,y in m:
                for a,b in((1,0),(-1,0),(0,1),(0,-1)):
                    if 0<=x+a<s.w and 0<=y+b<s.h: s.g[y+b][x+a]='X' if (x+a,y+b) not in m else s.g[y+b][x+a]
        for x,y in m: s.g[y][x]=c
    def ink(s,*pts):
        for x,y in pts:
            if 0<=x<s.w and 0<=y<s.h and s.g[y][x]!='.': s.g[y][x]='X'
    def flip(s):
        p=Pic(s.w,s.h); p.g=[r[::-1] for r in s.g]; return p
    def split(s,top=0):
        """-> (line sprite, fill sprite), 63 bytes each"""
        line=[];fill=[]
        for y in range(top,top+21):
            v=w=0
            for x in range(24): v=v<<1|(s.g[y][x]=='X')
            for x in range(0,24,2):
                p=[c for c in s.g[y][x:x+2] if c in 'osk']
                w=w<<2|({'s':1,'o':2,'k':3}[p[0]] if p else 0)
            line+=[v>>16,v>>8&255,v&255]; fill+=[w>>16,w>>8&255,w&255]
        return line,fill

def head(p,x,y):
    p.part(ell(x-.3,y+1.5,3.6,3.9),'k')                                # face
    p.part(both(ell(x-.6,y,4.9,4.6),lambda a,b:b<y+.6 or a<x-1.4),'o') # helmet
    p.part(poly((x-1,y+.2),(x+5.2,y+.2),(x+5.2,y+1.2),(x-1,y+1.2)),'X',False)
    p.ink((int(x+2),int(y+2)))                                         # eye

def leg(p,hx,hy,th,kn):
    kx,ky=hx+8*math.sin(th),hy+8*math.cos(th)
    ax,ay=kx+8*math.sin(th-kn),ky+8*math.cos(th-kn)
    a=(th-kn)*.75
    bx,by=ax+3.6*math.cos(a),ay-3.6*math.sin(a)
    p.part(cap(ax,ay+.4,bx,by+.6,1.7),'o')                              # boot
    p.part(lambda x,y:cap(hx,hy,kx,ky,2.9,2.3)(x,y) or cap(kx,ky,ax,ay,2.2,1.7)(x,y),'s')

def man(phase=None,bob=0):
    p=Pic(24,42)
    hy=21.5+bob
    if phase is None: leg(p,10.5,hy,math.radians(-9),.12); leg(p,12.5,hy,math.radians(13),.2)
    else:
        for q in (phase+math.pi,phase):
            th=math.radians(4+34*math.sin(q)); kn=math.radians(12+66*max(0,math.cos(q))**1.3)
            leg(p,11.5,hy,th,kn)
    y=bob
    p.part(poly((6.2,10.5+y),(8.5,9.2+y),(14.5,9.2+y),(17,10.8+y),(16.4,16+y),(15.6,22),(7.6,22),(6.6,16+y)),'o')
    p.ink(*[(8+i,10+i+y) for i in range(8)],*[(9+i,10+i+y) for i in range(7)])   # strap
    p.ink(*[(x,19) for x in range(24)],*[(x,20) for x in range(24)])             # belt
    p.part(cap(11.3,9+y,11.6,10+y,1.6),'k',False)
    head(p,12,5+y)
    return p

def gun(i):
    """25 angles, 0 = right, 12 = up, 24 = left -> Pic, offset x, offset y"""
    a=math.radians(i*7.5); ca,sa=math.cos(a),-math.sin(a); side=1 if i<=12 else -1
    P=lambda u,v:(24+u*ca-v*side*sa*1, 24+u*sa+v*side*ca)
    p=Pic(48,48)
    def box(u0,u1,v0,v1): return poly(P(u0,v0),P(u1,v0),P(u1,v1),P(u0,v1))
    ex,ey=24+side*(-1.2),24+3.4
    h1,h2=P(3.2,2.0),P(9.3,1.6)
    p.part(cap(24+side,24.5,*h2,1.6,1.4),'k')                       # far arm
    p.part(box(-2.2,8.6,-1.9,1.5),'o')                              # body
    p.part(box(8,15.2,-1.2,.9),'o')                                 # barrel
    p.part(box(5,7.2,1.2,4.2),'o')                                  # magazine
    p.part(cap(*h2,*h2,1.5),'k')
    p.part(lambda x,y:cap(24-side*.8,24.2,ex,ey,2,1.7)(x,y) or cap(ex,ey,*h1,1.7,1.5)(x,y),'k')  # near arm
    pts=[(x,y) for y in range(48) for x in range(48) if p.g[y][x]!='.']
    x0,x1=min(q[0] for q in pts),max(q[0] for q in pts); y0,y1=min(q[1] for q in pts),max(q[1] for q in pts)
    if y1-y0>20: y1=y0+20
    if x1-x0>23: x0,x1=(x0,x0+23) if side>0 else (x1-23,x1)
    r=Pic(24,21)
    for y in range(21):
        for x in range(24):
            if x0+x<48 and y0+y<48: r.g[y][x]=p.g[y0+y][x0+x]
    return r,x0-24,y0-24

def ball(th):
    p=Pic(24,21); c,s=math.cos(th),math.sin(th)
    R=lambda x,y:(11.7+x*c-y*s,11.6+x*s+y*c)
    p.part(ell(*R(-1.2,-.6),7.4,7.4),'o')
    p.part(cap(*R(1.5,7),*R(4.6,6.6),1.7),'X')
    p.part(lambda x,y:cap(*R(-3.4,4.6),*R(5.2,-.2),2.9,2.4)(x,y) or cap(*R(5.2,-.2),*R(1.6,6),2.2,1.8)(x,y),'s')
    p.part(ell(*R(3.4,-5),3.9,3.9),'o')
    p.part(cap(*R(5.6,-3.4),*R(4.6,-2.4),1.2),'k')
    return p
def roll(n):
    if 2<=n<=5: return ball(math.radians([75,160,245,325][n-2]))
    p=Pic(24,21)
    if n==0:                                                         # leaning into it
        leg2=lambda *a:p.part(cap(*a),'s')
        p.part(cap(2,17.5,4,18.6,1.6),'X'); p.part(cap(9,11,3.4,16.6,2.7,1.9),'s')
        p.part(cap(12,18.8,15,18.9,1.5),'X'); p.part(lambda x,y:cap(9,11,14,13.6,2.9,2.4)(x,y) or cap(14,13.6,12.4,17.6,2.2,1.8)(x,y),'s')
        p.part(cap(9.4,9.6,14.4,6.4,4.2,4),'o')
        p.part(cap(15,8,20.4,12.4,1.7),'k'); head(p,17,4.8)
    elif n==1:                                                       # diving, hands down
        p.part(cap(2,4,2.2,7,1.6),'X'); p.part(cap(9,9,3,6,2.7,1.9),'s'); 
        p.part(cap(3,11,3.4,14,1.6),'X'); p.part(cap(9,10,4.4,12.6,2.8,2),'s')
        p.part(cap(10,10,15,12.6,4.2,4),'o')
        p.part(cap(15,14,20,18.4,1.7),'k'); p.part(ell(18.4,12.6,4.2,4.3),'o'); p.part(cap(20.4,15,19.6,16,1),'k',False)
    elif n==6:                                                       # landing in a crouch
        p.part(cap(6,18.8,9,18.9,1.5),'X'); p.part(lambda x,y:cap(8,14.5,12.6,14.5,2.9,2.4)(x,y) or cap(12.6,14.5,7.4,17.6,2.2,1.8)(x,y),'s')
        p.part(cap(15,18.8,18,18.9,1.5),'X'); p.part(lambda x,y:cap(8.6,14,16.4,12.8,2.9,2.3)(x,y) or cap(16.4,12.8,15.4,17.6,2.2,1.8)(x,y),'s')
        p.part(cap(8.6,12.4,11.6,8.8,4,4),'o'); p.part(cap(12,9.4,17,12,1.6),'k'); head(p,14,5)
    else:                                                            # coming up
        p.part(cap(3,18.6,6,18.9,1.5),'X'); p.part(lambda x,y:cap(9,12.5,9,16,2.8,2.3)(x,y) or cap(9,16,4.4,17.6,2.2,1.8)(x,y),'s')
        p.part(cap(14.4,18.8,17.6,18.9,1.5),'X'); p.part(lambda x,y:cap(9.4,12.6,15.6,12.4,2.9,2.3)(x,y) or cap(15.6,12.4,14.8,17.6,2.2,1.8)(x,y),'s')
        p.part(cap(9.6,11.4,11.4,7.6,4,4),'o'); p.part(cap(11.4,8.6,16.4,10.6,1.6),'k'); head(p,13,4.8)
    return p
RUN=12
def bobof(i): return [0,1,1,0,0,0][i%6]

# ---- shield and splat: drawn double size around him (sprite 6, expanded), 2x2 pixels a dot
def shield(n):
    """0,1 = shimmer while protected; 2-6 = the flare when a shield goes"""
    import random; rnd=random.Random(n+5)
    p=Pic(24,21)
    r0,r1,keep=[(.80,.92,.5),(.80,.92,.5),(.62,1.0,1),(.74,1.02,.9),(.84,1.1,.75),(.95,1.25,.5),(1.05,1.4,.3)][n]
    for y in range(21):
        for x in range(24):
            d=math.hypot((x-11.5)/10.6,(y-10)/10.3); a=math.atan2(y-10,x-11.5)
            if r0<=d<r1 and (keep==1 or (int((a+math.pi)*5+n*1.5)%3<2 if n<2 else rnd.random()<keep)): p.g[y][x]='X'
    return p.split(0)[0]                                             # line work only
def splat(n):
    import random; rnd=random.Random(12)
    g=[['.']*12 for _ in range(21)]
    t=[1,2.2,3.6,5.2,7,30][n]
    for i in range(46):
        a=rnd.uniform(-math.pi,.25); v=rnd.uniform(.4,2.0); c=rnd.choice('oooooooksk')
        x=5.8+math.cos(a)*v*t*.75; y=11+math.sin(a)*v*t*1.2+.22*t*t
        big=rnd.random()<.4 and n<4
        if n==5: x=5.8+math.cos(a)*v*2.9; y=20 if i%3 else 19; c='o' if y==20 or i%2 else '.'
        if y>20: y=20; c='o'
        for dx in range(1+big):
            for dy in range(1+big):
                X,Y=int(x)+dx,int(y)+dy
                if 0<=X<12 and 0<=Y<21 and c!='.': g[Y][X]=c
    if n==0:
        for y in range(4,17):
            for x in range(3,9):
                if math.hypot((x-5.5)/3,(y-10)/6.5)<1: g[y][x]=rnd.choice('ooook')
    out=[]
    for r in g:
        v=0
        for c in r: v=v<<2|{'.':0,'s':1,'o':2,'k':3}[c]
        out+=[v>>16,v>>8&255,v&255]
    return out
def remains():
    p=Pic(24,21)
    for x in (5,11): p.part(cap(x,18.6,x+3,18.9,1.5),'s'); p.part(cap(x,13.6,x,18.2,1.8),'s')
    for x in (5,11): p.g[14][x]=p.g[15][x]='k'
    p.part(both(ell(18.6,19.6,4.4,4.6),lambda a,b:b<19.6),'o')
    return p
