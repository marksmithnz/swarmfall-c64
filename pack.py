"""Packs the boss program. n = 1-127: n bytes follow. 128 up: repeat n-125 bytes from (next byte)+1 back. 0 = end"""
b=open('build/boss.bin','rb').read(); out=bytearray(); lit=bytearray(); i=0
def flush():
    global lit
    while lit: out.append(min(127,len(lit))); out.extend(lit[:127]); lit=lit[127:]
def best(i):
    m=(0,0)
    for o in range(1,min(i,256)+1):
        n=0
        while n<130 and i+n<len(b) and b[i+n-o]==b[i+n]: n+=1
        if n>m[0]: m=(n,o)
    return m
while i<len(b):
    n,o=best(i)
    if n>=3 and not(best(i+1)[0]>n+1): flush(); out+=bytes((n+125,o-1)); i+=n
    else: lit.append(b[i]); i+=1
flush(); out.append(0); open('build/boss.pck','wb').write(out); print('boss',len(b),'packed',len(out)); assert len(out)<=2304,'boss program too long'
# unpack again to be sure
d=bytearray(); i=0
while out[i]:
    n=out[i]; i+=1
    if n<128: d+=out[i:i+n]; i+=n
    else:
        o=out[i]+1; i+=1
        for _ in range(n-125): d.append(d[-o])
assert d==b
