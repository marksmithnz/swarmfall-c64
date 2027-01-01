#!/usr/bin/env python3
"""Generates every graphic in the game (sprites, characters, background map).
Edit the ASCII art below and re-run build to change how things look.
Multicolour art:  . clear   s shared shade ($D025)   o sprite's own colour   k shared highlight ($D026)"""
import math, random, os
from man import man,gun,roll,bobof,RUN,shield,remains     # the man himself is drawn in man.py
os.makedirs('build', exist_ok=True)
random.seed(64)
sprites=[]; names={}
CODE={'.':0,'s':1,'o':2,'k':3}
def add(name,data):
    names.setdefault(name,len(sprites)); sprites.append(bytes(data)+b'\0')
def mc(rows):
    rows=(rows+['.'*12]*21)[:21]; out=[]
    for r in rows:
        assert len(r)==12,r
        v=0
        for c in r: v=v<<2|CODE[c]
        out+=[v>>16,v>>8&255,v&255]
    return out
def hires(px):
    out=[]
    for y in range(21):
        v=0
        for x in range(24): v=v<<1|(1 if (x,y) in px else 0)
        out+=[v>>16,v>>8&255,v&255]
    return out
flip=lambda rows:[r[::-1] for r in rows]
mirror=lambda rows,top:['.'*12]*top+[r+r[::-1] for r in rows]

# ---- gun sight
def ring(r1,r2,arms):
    s=set()
    for y in range(21):
        for x in range(24):
            d=math.hypot(x-12,y-10)
            if r1<=d<r2: s.add((x,y))
            if arms and ((x==12 and 4<=abs(y-10)<=9) or (y==10 and 4<=abs(x-12)<=9)): s.add((x,y))
    s.add((12,10)); return s
add('SPR_SIGHT',hires(ring(6.5,7.6,True)))
add('SPR_SIGHT',hires(ring(4.5,5.6,True)))

# ---- man: pairs of sprites, line work then fill
add('SPR_BLANK',bytes(63))
def pair(name,pic,top=0):
    for d in pic.split(top): add(name,d)
runs=[man()]+[man(i*2*math.pi/RUN,bobof(i)) for i in range(RUN)]
bobs=[0]+[bobof(i) for i in range(RUN)]
F=lambda p,left:p.flip() if left else p
for left in (0,1):
    for b in (0,1): pair('SPR_TOP',F(man(None,b),left))
for left in (0,1):
    for r in runs: pair('SPR_LEGS',F(r,left),21)
for left in (0,1):
    for n in range(8): pair('SPR_ROLL',F(roll(n),left))
# ---- gun and arms: 25 angles, 0=right 12=straight up 24=left
gun_ox=[];gun_oy=[];muz_x=[];muz_y=[]
for i in range(25):
    a=math.radians(i*7.5); ca,sa=math.cos(a),-math.sin(a)
    g,ox,oy=gun(i); pair('SPR_GUN',g); gun_ox.append(ox);gun_oy.append(oy)
    muz_x.append(round(16*ca)); muz_y.append(round(16*sa))
# ---- the kamikaze: a dart with a grin
KA=["o.....","oo...s","ooo.ss",".oooso",".ooooo",".skkoo",".skkso",".ooooo","..oook","..skks","..sksk","...ooo","...soo","....oo","....so",".....o",".....s"]
add('SPR_KAMIK',mc(mirror(KA,2)))
for t in range(4): add('SPR_TRACER',bytes(63))    # drawn as the game runs: 0-1 the laser, 2-3 rubble
# ---- scuttler: falling, opening up, and two of running
SC=["....ss","...soo","..sook","..sook","..sooo","..kkkk","..sooo","..sooo","...soo","....ss",".....k",".....k"]
add('SPR_SCUT',mc(mirror(SC,9)))
SB=["...soo","..sook",".sookk",".soooo",".kkkkk",".ssooo"]
for legs in (["..s.ss",".s....","kk...."],["s.s..s",".s.s..","k...k."],[".ss.s.",".s...s",".k...k"]):
    add('SPR_SCUT',mc(mirror(SB+legs,12)))
# ---- the bomber: two pictures, and one with its doors open
BO=["....oo","...okk","..ookk","o.oooo","oooooo","okooks","oooook","ssoooo",".s.sss"]
BOM=[BO+["...oss","....ss",".....s"],BO[:5]+["ooooks","okoook"]+BO[7:]+["...oss","....ss",".....s"],BO[:6]+["oookkk","ssokkk",".s.o.s","...o..","..oo.."]]
# ---- the panel in the bottom border: eight sprites with the labels in their top rows. The program draws
#      the figures below those
LAB={'S':["111","100","111","001","111"],'C':["111","100","100","100","111"],'O':["111","101","101","101","111"],'R':["110","101","110","101","101"],
'E':["111","100","110","100","111"],'H':["101","101","111","101","101"],'I':["1","1","1","1","1"],'B':["110","101","110","101","110"],'M':["10001","11011","10101","10001","10001"],
'W':["10001","10001","10101","11011","10001"],'A':["111","101","111","101","101"],'V':["101","101","101","101","010"],'L':["100","100","100","100","111"],'D':["110","101","101","101","110"]}
def label(t):
    rows=['0'.join(LAB[c][y] for c in t).ljust(48,'0') for y in range(5)]
    return [b''.join(int(r[p:p+24],2).to_bytes(3,'big') for r in rows)+bytes(48) for p in (0,24)]
PAN=label('SCORE')+label('HI')+label('BOMB')[:1]+label('WAVE')[:1]+label('SHIELDS')
for n in range(2): add('SPR_BOMBER',mc(mirror(BOM[n],4)))
for d in PAN: add('SPR_PANEL',d)
add('SPR_BOMBER3',mc(mirror(BOM[2],4)))
for t in range(5): add('SPR_FREE',bytes(63))      # part of the packed title is here

# ---- aliens, 4 frames each
for f in range(4):
    r=mirror(["....kk","...kkk","...ksk","..ooss",".ooooo","oooooo"],3)
    r+=[''.join('k' if (x+f)%4==0 else 's' if (x+f)%4!=2 else 'o' for x in range(12))]
    r+=mirror(["oooooo",".sssss","..ssss",("....oo","....kk")[f&1]],0)
    add('SPR_ALIEN',mc(r))
A=["o.....","oo....","ooo..o",".ooo.o",".sooko","..sook","...ooo","...soo","....so",".....k"]
B=["......","......","....oo",".ooooo","ooooko","ooosok","oss.oo","os..oo","s...so",".....k"]
C=["......","......","....oo","..oooo",".ooook","ooosok","oos.oo","os..oo","o...so","o....k"]
for p in (A,B,C,B): add('SPR_ALIEN',mc(mirror(p,4)))
H=["...ooo","..oooo",".oooko",".ookkk","oookks","oookks","soookk",".soooo","..ssss"]
for t in (["ss.oss",".s.o.s",".s.o.s","s..o.s","s.o..s"],["s..oss","s..o.s",".s.o.s",".s..os",".s..o."],
          [".s.oss",".s..os","s...os","s..o.s",".s.o.s"],["s..oss","s..o.s",".s.o.s",".s..os",".s..o."]):
    add('SPR_ALIEN',mc(mirror(H+t,2)))
# ---- explosion, 6 frames
for f in range(6):
    g=[]
    R=[4,7,9.5,10.5,11,11][f]; hole=[0,0,2.5,5.5,8,9.3][f]; keep=[1,1,.95,.8,.5,.22][f]
    for y in range(21):
        s=''
        for x in range(12):
            d=math.hypot(x*2-11,y-10)+random.uniform(-1.8,1.8)
            s+='.' if d>R or d<hole or random.random()>keep else ('k' if d<R*.45 else 'o' if d<R*.8 else 's')
        g.append(s)
    add('SPR_BOOM',mc(g))
assert len(sprites)<=208
# red ship charging its gun: the glow grows
for orb in (["....ok","....kk",".....o"],["....kk","...okk","....kk",".....o"],["...okk","...kkk","...kkk","...okk","....ok"]):
    add('SPR_CHARGE',mc(mirror(A[:8]+orb,4)))
for n in ('SPR_BEAMA','SPR_BEAMB'): add(n,bytes(63))         # drawn by the game itself
pair('SPR_REMAINS',remains())
for n in range(7): add('SPR_SHIELD',shield(n))
names['SPR_LAST']=len(sprites)                     # after the last picture comes rubble.asm
assert len(sprites)<=208
# ---- the cargo plane (three sprites wide, both ways) and the shield it drops. They go in places
#      where two pictures were the same; the program uses the other one of the pair.
def plane():
    g=[['.']*36 for _ in range(21)]
    def put(x,y,c):
        if 0<=x<36 and 0<=y<21: g[y][x]=c
    for x in range(1,36):                                   # body
        top=8 if x<30 else 8+(x-29)//2+(x>33); bot=15 if x>9 else 15-(10-x)//2
        for y in range(top,bot+1): put(x,y,'k' if y==top else 's' if y>=bot-1 else 'o')
    for i in range(9):                                      # tail fin and tailplane
        for x in range(1+i//2,6+i): put(x,i,'k' if x==1+i//2 else 'o')
    for x in range(0,8): put(x,8,'s')
    for x in range(29,33): put(x,10,'.')                    # cockpit glass
    put(28,10,'k')
    for x in range(9,27,2): put(x,11,'k')                   # windows
    for i in range(7):                                      # wing, sweeping back towards us
        for x in range(15-i,24-i): put(x,13+i,'k' if i==0 else 's' if x<17-i else 'o')
    for x in range(16,23): put(x,16,'s'); put(x,17,'s')     # engines
    for x in range(11,18): put(x,19,'s'); put(x,20,'s')
    put(23,16,'k'); put(18,19,'k')
    return [''.join(r) for r in g]
_r=plane(); _l=[r[::-1] for r in _r]
_drop=["....kkkk....","..kkookkoo..",".kkooookkoo.",".kkooookkoo.","kkoookkoookk","k..k.kk.k..k",".s........s.","..s......s..","..s......s..","...s....s...",
 "...oooooo...","..okkkkkko..","..okooooko..","..okooooko..","..okokkoko..","..okokkoko..","..okooooko..","...okooko...","....okko....",".....oo....."]
HOLES=[32,34,58,60,169,177,181]
for h,a in ((32,20),(34,22),(58,46),(60,48),(169,146),(177,175),(181,179)): assert sprites[h]==sprites[a],h
for h,pic in zip(HOLES,[mc([r[i:i+12] for r in w]) for w in (_r,_l) for i in (0,12,24)]+[mc(_drop)]): sprites[h]=bytes(pic)+b'\0'
open('build/sprites.bin','wb').write(b''.join(sprites))
_bomb=["............","............","....ss......","..s.oos.s...","..sooooss...","...ooooo....","..kooooos...",".kkooooooss.",".koooooooss.",".koooooooss.",".ooooooosss.",".ooooooosss.","..ooooosss..","..ooosssss..","...osssss...","....osss....",".....ss....."]
_chute=_drop[:10]+[_c.replace('x','.') for _c in ("...s.oo.s...","...soooos...","....oooo....","...kooooo...","..kkooooos..","..kooooooss.","..ooooooss..","..oooooss...","...ooosss...","....osss....",".....ss.....")]
_i=[0b00001100,0b00010010,0b00111000,0b01011100,0b01111100,0b01111100,0b00111000,0]
open('build/extra.bin','wb').write(bytes(mc(_bomb))[:63]+b'\0'+bytes(mc(_chute))[:63]+b'\0'+bytes(_i))

# ---- background in four depths. Screen rows 0-16 are sky, 17-23 the city, 24 the road
#      (which is row 23 of the map: the map leaves out row 16, as it is empty).
#   road and near buildings  move with the camera
#   middle buildings         half speed
#   far skyline              quarter speed
#   moon and stars           still
# The city rows scroll with the near buildings, and the slower layers behind are drawn
# shifted: a table says which character each of the 7 x 39 city cells needs at each of 65 camera
# positions. The skylines are in cities.py, and the C64 works the table out from those.
MOON=33
def canvas(cols,rows): return [[0]*(cols*4) for _ in range(rows*8)]
def rect(g,x,y,w,h,c):
    for j in range(max(0,y),min(len(g),y+h)):
        for i in range(max(0,x),min(len(g[0]),x+w)): g[j][i]=c
sky=canvas(64,24); stars=[]
while len(stars)<38:
    cx,cy=random.randrange(39),random.choice([0,1,2,3,4,5,6,7,12,13,14,15])  # 8-10 stripes, 11 messages
    if (cy,cx) in stars or (cy<8 and MOON-2<=cx<=MOON+6): continue
    sx,sy=random.choice([(0,2),(2,5),(3,1),(1,6)])
    rect(sky,cx*4+sx,cy*8+sy,1,1,3); stars.append((cy,cx))
stars.sort()
for y in range(40):
    for x in range(20):
        dx,dy=(x-9.5)*2,y-19.5; d=math.hypot(dx,dy)
        if d<17:
            crater=any(math.hypot(dx-a,dy-b)<r for a,b,r in((-6,-5,4),(5,3,5),(-4,8,3),(6,-9,2.5)))
            dark=math.hypot(dx+7,dy+4)>17.5
            sky[12+y-4][MOON*4+x]=2 if crater or dark else 3
for y in (66,74): rect(sky,0,y,256,4,3)
rect(sky,0,80,256,8,3)
rect(sky,0,184,256,8,2); rect(sky,0,184,256,2,3)
for cx in range(64):
    if cx%3==0: rect(sky,cx*4+1,188,2,1,1)
chars=[bytes(8)]                                             # character 128 is always blank
def ch(g,cx,cy):
    b=bytes(sum(g[cy*8+r][cx*4+p]<<(6-2*p) for p in range(4)) for r in range(8))
    if b not in chars: chars.append(b)
    return 128+chars.index(b)
mp=[ch(sky,cx,cy) for cy in range(24) for cx in range(64)]
SHIFTS={}                                                    # (needed below: shapes)
# ---- falling things: 8 blank + 16 rows + 8 blank, multicolour chars. 1=yellow 2=dark grey 3=cell colour
def shape(rows): 
    rows=(rows+['....']*16)[:16]
    return bytes(8)+bytes(sum(int(c.replace('.','0'))<<(6-2*i) for i,c in enumerate(r)) for r in rows)+bytes(8)
sh=shape(["1..1",".11.",".22.","1111","1112","1112","1112","1122",".12."])
sh+=shape([".11.",".11.",".22.","1111","2111","2111","2111","2211",".21."])
sh+=shape([".33.",".33."]+[".11."]*12+[".33.",".33."])
sh+=shape(["....","1..1",".11.","1111","1111",".11.","1..1"])
sh+=shape(["1..1","....","1..1",".22.",".22.","1..1","....","1..1"])
open('build/shapes.bin','wb').write(sh)
# Over empty sky nothing needs merging, so every position a bomb or laser can have inside its
# character cells is drawn in advance. Index: laser*32 + (row in cell)*4 + cell -> character
sbch=[]
SH=[sh[i:i+32] for i in range(0,160,32)]
def sky_char(b):
    if b not in chars: chars.append(b)
    return 128+chars.index(b)
for kind in (0,1):
    for p in range(8):
        q=p&~1 if kind else p                                # lasers move in even steps
        d=SH[2 if kind else p>>2][8-q:8-q+24]
        for k in range(3): sbch.append(sky_char(d[k*8:k*8+8]))
        sbch.append(128)
import cities,boss_art
boss_art.write('build/bossdata.inc')
CITYCH=128+len(chars); print(256-CITYCH,'characters left for a city')
with open('build/cities.inc','w') as f:
    f.write('CITYCH = %d\nNCITY = %d\n'%(CITYCH,len(cities.CITIES)))
    for n,(name,sky_,hor,midc,st,mwin,haze,far,mid,near) in enumerate(cities.CITIES):
        ch,_t,full=cities.build(cities.CITIES[n],CITYCH,maxc=256); assert not full,name
        out=[sky_,hor,midc,st*8,mwin,haze]
        for txt,lim,m in((far,46,0),(mid,48,1),(near,56,0)):
            for g,w,t,a,x in cities.parse(txt,lim):
                assert g<(4 if m else 8) and 2<=w<=5
                out.append(g<<5|(w-2)<<3|t|(128 if a else 0))
            out.append(255)
        f.write('city%d   !byte '%n+','.join(map(str,out))+'     ; '+name+'\n')
    k=range(len(cities.CITIES))
    f.write('citylo  !byte '+','.join('<city%d'%n for n in k)+'\ncityhi  !byte '+','.join('>city%d'%n for n in k)+'\n')
    pat=cities.NEARPAT[:6]+cities.NEARPAT[7:]
    f.write('nearu   !byte '+','.join(str(u) for u,d in pat)+'\nneard   !byte '+','.join(str(d) for u,d in pat)+'\n')
    f.write('nearid  !byte 0,1,2,3,4,5,5,6\nstyles  !byte '+','.join(str(v) for t in cities.STYLE for v in t)+'\n')
print(len(sprites),'sprites',len(chars),'bg chars',len(stars),'stars')
open('build/bgchars.bin','wb').write(b''.join(chars).ljust(1024,b'\0'))
open('build/world.bin','wb').write(bytes(mp))
open('build/logochars.bin','wb').write(b''.join(bytes([(0xf0*(n&1)|0x0f*(n>>1&1))]*4+[(0xf0*(n>>2&1)|0x0f*(n>>3&1))]*4) for n in range(16)))
# ---- logo, 5x7 letters on a 2x2-blocks-per-character grid
F={'S':["11111","10000","10000","11111","00001","00001","11111"],'W':["10001","10001","10001","10101","10101","11011","10001"],
'A':["01110","10001","10001","11111","10001","10001","10001"],'R':["11110","10001","10001","11110","10100","10010","10001"],
'M':["10001","11011","10101","10101","10001","10001","10001"],'F':["11111","10000","10000","11110","10000","10000","10000"],
'L':["10000","10000","10000","10000","10000","10000","11111"]}
bl=[[0]*80 for _ in range(10)]
word="SWARMFALL"; off=(80-len(word)*7+1)//2
for i,c in enumerate(word):
    for y,r in enumerate(F[c]):
        for x_,b in enumerate(r):
            if b=='1':
                xx=off+i*7+x_
                bl[y][xx]=1; bl[y][xx+1]=1   # heavy strokes
logo=[]
for cy in range(4):
    for cx in range(40): logo.append(64+bl[cy*2][cx*2]+2*bl[cy*2][cx*2+1]+4*bl[cy*2+1][cx*2]+8*bl[cy*2+1][cx*2+1])
open('build/logo.bin','wb').write(bytes((a-64)|(b-64)<<4 for a,b in zip(logo[::2],logo[1::2])))
by=lambda n,v:n+' !byte '+','.join(str(i&255) for i in v)+'\n'
with open('build/gfx.inc','w') as f:
    for n,i in names.items(): f.write(f'{n} = SPRBASE+{i}\n')
    f.write('SPR_SMART = 4\nSPR_CHUTE = 5\n')
    f.write(f'NUM_STARS = {len(stars)}\n')
with open('build/tables.inc','w') as f:
    f.write(by('sbch',sbch)+by('run_bob',bobs)+by('walk_frame',[1+i//3 for i in range(3*RUN)])+by('gun_ox',gun_ox)+by('gun_oy',gun_oy)+by('muz_x',muz_x)+by('muz_y',muz_y))
    f.write(by('gun_oxh',[-1 if v<0 else 0 for v in gun_ox])+by('muz_xh',[-1 if v<0 else 0 for v in muz_x]))
    f.write(by('rowstars',[int(any(mp[y*64+x]!=128 for x in range(64))) for y in range(16)]+[0])+by('star_row',[s[0] for s in stars])+by('star_col',[s[1] for s in stars]))
import math as _m
with open('build/tables.inc','a') as f:
    f.write(by('logtab',[0]+[int(32*_m.log2(n)) for n in range(1,168)]))      # (no distance is more than 150)
# ---- scrolling code: straight-line code, one instruction pair per character, because it is the fastest way
with open('build/scroll.inc','w') as f:
    p=lambda *a:f.write(''.join('        '+x+'\n' for x in a))
    f.write('MOONCOL = %d\n'%MOON)
    for r in range(7):
        if r==0: f.write('scroll_cityA                    ; X = camera position / 2. Rows 17-20\n')
        if r==4: p('rts'); f.write('scroll_cityB                    ; rows 21-23\n')
        if r==0:                                            # (this one has its characters close together: three at a time)
            p('stx sczx+1','txa','jsr rowzk','tya','clc','adc #48','tax','ldy #12')
            for k in range(3): f.write('sczk    ' if k==0 else '        '); f.write(f'lda ROW0+{52*k},x\n'); p(f'sta SCREEN+{17*40+13*k},y')
            p('dex','dex','dex','dex','dey','bpl sczk'); f.write('sczx    ldx #0\n'); continue
        for c in range(39): p(f'lda '+(f'ROW0+{4*c},y' if r==0 else f'CITYA+{((r-1)*39+c)*65},x' if r<4 else f'CITYB+{((r-4)*39+c)*65},x'),f'sta SCREEN+{(17+r)*40+c}')
    p('rts')
    f.write('scroll_road                     ; X = first column\n')
    p('txa','clc','adc #<(WORLD+23*64)')                     # three columns at a time (all of the road is in one page)
    for k in range(3): p(f'sta sroad{k}+1',*(['adc #13'] if k<2 else []))
    p('ldy #12')
    for k in range(3): f.write(f'sroad{k}  lda WORLD+23*64,y\n'); p(f'sta SCREEN+{24*40+13*k},y')
    p('dey','bpl sroad0','rts')
