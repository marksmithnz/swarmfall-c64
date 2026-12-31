"""The mothership, in PETSCII. The left half is drawn here and mirrored; the shapes themselves
come from the C64's character ROM when the fight begins. Two lines a row: shapes, then colours."""
# key -> screen code (upper case/graphics set). 128 up = reversed
KEY={' ':32,'#':160,'/':233,'\\':223,'7':105,'L':95,'-':192,'|':221,'+':219,'o':209,'O':215,'x':214,
 ':':102,'=':98,'^':226,'_':100,'<':225,'>':97,'T':242,'t':241,'[':235,']':243,'d':218,'.':46,
 'i':93,'m':64,'n':91}
SHIP="""
                 /##
                 333
              /#|##-
              333137
            /#####+#
            33333333
      /###-###|##o##
      66666666333133
   /#|####-####|####
   66666666666663333
 /##o##o##o##o##o##-
 6666666666666666663
/##################-
44444444444444444446
::::::::::::::::::::
44444444444444444444
L##-##+###-###+/####
66666666666666633333
  L##|####|####|----
  66666666666663337777
    L#-##+#-##-|----
    66666666666633337777
       L##|####|    
       66666666333333
          L##-#+####
          6666666333
             L#x#^^^
             6663333
"""
W=20; H=14
def rows():
    l=SHIP.strip('\n').split('\n'); m=[]; c=[]
    for r in range(H):
        a=l[2*r].ljust(W)[:W]; b=l[2*r+1].ljust(W)[:W]
        m.append(a); c.append([int(q) if q!=' ' else 0 for q in b])
    return m,c
def mirrored(b): return bytes(int(f'{v:08b}'[::-1],2) for v in b)
def build(rom=None):
    """codes used (left ones first, then those needing a mirrored copy), left map, colours, right-hand slot of each"""
    m,c=rows(); used=[]
    for r in m:
        for q in r:
            if KEY[q] not in used and q!=' ': used.append(KEY[q])
    return used,[[0 if q==' ' else used.index(KEY[q])+1 for q in r] for r in m],c
# pods: (column of the centre, row of the top, kind) kind 1 = beam, 0 = bombs. First 3, then 5, then 7
PODS=[(6,7,1),(34,7,1),(20,11,0),(12,9,0),(28,9,0),(10,3,1),(30,3,1)]
def pic(rows): return rows
# a shield over a pod: thick at the rim, with the light catching it
BUBBLE=[]
for _y in range(21):
    _r=''
    for _x in range(12):
        _d=(((_x*2-11)/11.5)**2+((_y-10)/10.5)**2)**.5
        _r+='.' if _d>1 else 'o' if _d>.8 else 'k' if 3<=_x<=4 and 4<=_y<=6 else 's'
    BUBBLE.append(_r)
POD_L=["...kkkkkk...","..koooooos..",".koossssoos.",".kosskksoos.",".koskkkksos.","kooskkkkssos","kooskkkkssos",".koskkkksos.",".kosskksoos.",".koossssoos.","..koooooos..","...ssssss...","...kosoks...","...kosoks...","...kosoks...","....koks....","....koks....","....kkkk....","............","............","............"]
POD_B=["..kkkkkkkk..",".koooooooos.","kooooooooos.","kosssssssoos","koskkkksssos","koskkkkssoos","kosssssssoos","kooooooooos.",".ksossossos.",".ksossossos.",".ksossossos.","..ks.ks.ks..","..kk.kk.kk..","............","............","............","............","............","............","............","............"]
WRECK=["............","....s..s....","..s.ss.s.s..",".ss.sooss...","..soo.oos.s.",".so.o.o.oos.","..oo...oo...",".s.o.o..os..","..so..o.os..",".ss.oo.os.s.","...s.osss...","..s.ss..s...",".....s......","....s.......","............","............","............","............","............","............","............"]
_X=1
CORE1=["....oooo....","..ookkkkoo..",".ookkkkkkoo.",".okkookkkko.","ookoookkkkoo","okkookkkkkko","okkkkkkkkkko","okkkkkssskko","okkkkssskkko","ookkkkkkkkoo",".okkkkkkkko.",".ookkkkkkoo.","..ookkkkoo..","....oooo....",".....oo.....",".....oo.....","....okko....",".....oo.....","............","............","............"]
CORE2=["o...oooo...o",".ooooooooooo"[0:12],".ooookkoooo.",".oookkkkooo.","oookkkkkkooo","ookkkkkkkkoo","ookkksskkkoo","ookkksskkkoo","ookkkkkkkkoo","oookkkkkkooo",".oookkkkooo.",".ooookkoooo.",".oooooooooo.","o...oooo...o","....oooo....",".....oo.....",".....oo.....","....okko....","......o.....","............","............"]
def spr(rows):
    v={'.':0,'s':1,'o':2,'k':3}; b=[]
    for r in rows:
        r=(r+'.'*12)[:12]
        for k in range(0,12,4): b.append(sum(v[c]<<(6-2*i) for i,c in enumerate(r[k:k+4])))
    return b+[0]
SYM=[32,160,102,98,226,100,192,221,219,209,215,214,46,91,64]      # look the same in a mirror (nearly)
def write(path):
    used,mp,col=build(); by=lambda l,v:l.ljust(8)+'!byte '+','.join(map(str,v))+'\n'
    mir=[u for u in used if u not in SYM]
    with open(path,'w') as f:
        f.write('NSHAPE = %d\nNMIRR = %d\n'%(len(used),len(mir))); assert len(used)+len(mir)<=13 and len(used)<16
        f.write(by('shapes',used+mir)+by('lefts',[128]+[129+i for i in range(len(used))]))
        f.write(by('rights',[128]+[129+(len(used)+mir.index(u) if u in mir else i) for i,u in enumerate(used)]))
        f.write('shipmap\n'+''.join(by('',[m|c<<4 for m,c in zip(mr,cr)]) for mr,cr in zip(mp,col)))
        f.write(by('podx',[(24+c*8-12)&255 for c,r,k in PODS])+by('podxh',[(24+c*8-12)>>8 for c,r,k in PODS])+by('pody',[50+r*8 for c,r,k in PODS])+by('podkind',[k for c,r,k in PODS]))
        f.write('pics\n'+''.join(by('',spr(p)) for p in (POD_L,POD_B,WRECK,CORE1,CORE2,BUBBLE)))
if __name__=='__main__':
    write('build/bossdata.inc')
