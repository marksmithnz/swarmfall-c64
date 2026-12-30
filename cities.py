"""The skylines. Each city is three rows of buildings, plus its colours and styles; citygen.asm
turns that into the scrolling picture between waves. A building is (gap before it, width, top row);
width 2-5, gap 0-7, and top row 0 = tallest, 6 = lowest. '|' after a middle building = a mast."""
CITIES=[
# name, sky, horizon, middle colour, near windows, middle window lines, haze lines, far, middle, near
("dusk",    6,4,11, 0,0b00011000,0b10101010, "031 020 141 022 130 031 120 032 131 020 132 130 031 130", "032 233 121|133 232|221 023 332 221|133 232|", "134 343 325 234 345 233 334 245 233 244"),
("sunset",  4,8,9,  1,0b00111100,0b11101110, "022 131 040 123 031 122 030 141 022 131 040 123 032", "041|223 132 031|233 142 121|332 033 231|132 232", "243 135 324 233 145 224 333 245 134 325 243 134"),
("midnight",0,6,11, 2,0b00011000,0b10101010, "041 131 042 030 122 041 241 020 132 031 022 140 031 040", "131|122 133 121|022 332|141 143 241|343 022 131|222", "025 334 243 135 334 145 323 235 244 333 125 234"),
("steel",   6,14,11,0,0b01100110,0b11111110, "132 031 122 020 141 032 131 122 030 142 031 122 131", "233 031 042 121|333 032 221 133 142|231 033 122|332", "144 235 333 124 245 334 135 243 325 134 235 334"),
("toxic",   0,5,11, 1,0b00100100,0b10101010, "030 121 032 140 022 131 030 122 041 131 020 132 031 122", "122 231|043 132 221|033 031 332|122 243 131 232|", "233 124 345 134 225 333 144 235 224 345 133 234"),
("rose",    4,10,2, 0,0b00011000,0b11101110, "141 022 031 130 122 041 132 021 130 031 142 022 131", "032 121|233 142 031|232 223 331|032 143 221|133 332", "034 245 133 324 235 244 133 345 224 135 333 244"),
("blackout",0,11,6, 2,0b00111100,0b10101010, "022 031 140 131 022 130 041 122 031 030 142 031 130 032", "142|231 032 223 131|143 032 222|331 133 131|232 132", "125 334 224 143 335 244 125 233 334 145 223 335"),
("harbour", 6,3,12, 1,0b01100110,0b10101010, "142 033 131 122 043 132 021 143 032 131 123 042 131", "233 132|043 231 122|333 031 143 232|133 021 243 332", "235 144 325 134 245 333 125 344 235 124 335 244"),
]
import random
def parse(s,limit):
    out=[]; x=0; t=s.replace('|','| ').split()
    for b in t:
        g,w,top=map(int,b[:3]); x+=g
        if x>=limit: break
        out.append((g,w,top,b.endswith('|'),x)); x+=w
    return out
NEARPAT=[(0x7f,0xff),(0xf7,0xff),(0x77,0xff),(0x7f,0xf7),(0xf7,0x7f),(0xff,0xff),(0xff,0xff),(0xff,0x7f)]
STYLE=[(0,1,1,0,0,2,2,0),(0,1,0,1,0,2,0,2),(0,1,1,1,0,2,2,2)]
def build(c,fixed,rnd=None,maxc=128):
    """same method as citygen.asm. returns chars (bitmaps from number `fixed` up), table[r][c][s]"""
    rnd=rnd or random.Random(1); name,sky,hor,midc,st,mwin,haze,far,mid,near=c
    far,mid,near=parse(far,46),parse(mid,48),parse(near,56)
    chars=[]; keys={}
    for u,d in NEARPAT[:6]+NEARPAT[7:]: chars.append(bytes((0xff,u,d)[k] for k in STYLE[st]))
    nid=[0,1,2,3,4,5,5,6]; tab=[]; full=0
    for r in range(7):
        cls=[0]*200; fc=[0]*200
        for g,w,t,a,x in mid:
            if r>=t:
                for p in range(4*x,4*(x+w)): cls[p]=1
                if (r-t)%2==0:
                    for cx in range(x,x+w-1,2): cls[4*cx+1]=2
            elif a and r==t-1 and r: cls[4*x+5]=3
        for g,w,t,a,x in far:
            if r>=t:
                for p in range(4*x,4*(x+w)): fc[p]=1
        nr=[0]*56
        for g,w,t,a,x in near:
            if r>=t:
                for q in range(x,min(56,x+w)): nr[q]=fixed+nid[rnd.randrange(8)]
        ids=set(); row=[]
        for c_ in range(39):
            col=[]
            for s in range(65):
                b=(s+3)//4
                if nr[c_+b]: col.append(nr[c_+b]); continue
                pm=4*(c_+b)-s//2; pf=4*(c_+b)-(3*s)//4
                m=tuple(cls[pm:pm+4]); f=tuple(0 if m[i] in(1,2) else fc[pf+i] for i in range(4)); ids.add(m)
                k=(m,f)
                if k not in keys:
                    bm=[]
                    for y in range(8):
                        v=0
                        for i in range(4):
                            hz=2 if f[i] and haze>>(7-y)&1 else 0
                            q=m[i]; v=v*4+(hz if q==0 else 2 if q==1 else (1 if mwin>>(7-y)&1 else 2) if q==2 else (2 if y>=2 else hz))
                        bm.append(v)
                    if fixed+len(chars)<maxc: keys[k]=fixed+len(chars); chars.append(bytes(bm))
                    else: full+=1; keys[k]=fixed+5
                col.append(keys[k])
            row.append(col)
        tab.append(row)
        if len(ids)>16: print(name,'row',r,'has',len(ids),'middle patterns')
    return chars,tab,full
if __name__=='__main__':
    from PIL import Image,ImageDraw
    P=[0,0xffffff,0x813338,0x75cec8,0x8e3c97,0x56ac4d,0x2e2c9b,0xedf171,0x8e5029,0x553800,0xc46c71,0x4a4a4a,0x7b7b7b,0xa9ff9f,0x706deb,0xb2b2b2]
    rgb=lambda c:(P[c]>>16,P[c]>>8&255,P[c]&255)
    I=Image.new('RGB',(312*2+8,100*8))
    for n,c in enumerate(CITIES):
        ch,tab,full=build(c,0,maxc=999); print(c[0],'chars',len(ch))
        for k,s in enumerate((20,56)):
            for y in range(92):
                for x in range(312):
                    if y<36: v=c[1]
                    else:
                        q=ch[tab[(y-36)//8][x//8][s]][(y-36)%8]>>(6-2*(x%8//2))&3; v=(c[2],7,c[3],0)[q]
                    I.putpixel((k*320+x,n*100+y),rgb(v))
    I.save('build/cities.png')
