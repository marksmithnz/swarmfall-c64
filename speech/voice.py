"""An exact model of the C64's speech code (speech.asm): bit for bit the same samples.

It is also the easiest way to understand it, or to try out a new taunt:

    python voice.py "F 'IH L TH IY _ HH Y 'UW M AX N"              writes said.wav
    python voice.py "F 'IH L TH IY _ HH Y 'UW M AX N" 60 deep.wav   deeper: 50 = squeaky, 65 = deep

The phoneme names are in tuned.py. ' in front = stressed, _ = a pause. See SPEECH.txt."""
import math
from tuned import P as P0

RATE=985248/166.0       # samples a second: the PAL C64's clock, an interrupt every 166 cycles
FR=48                   # samples in a frame. The mouth moves once a frame
PITCH=50                # samples between two pulses of the vocal cords
NAMES=list(P0)

# A wave is an 8-bit phase: add a step for each sample, and 256 is once round. So a step is
# hz*256/RATE. inc2 is twice that, so that gliding from one pitch to another is smoother.
inc2=lambda hz:max(0,min(254,int(round(hz*512/RATE))))

# The two look-up tables. A sine of 256 steps, 0-15; and "multiply", which takes one of those and
# a loudness 0-15. The 6502 has no multiply instruction, and there would be no time for one.
S256=[max(0,min(15,int(round(7.5+7.5*math.sin(i*2*math.pi/256))))) for i in range(256)]
MUL=[[int(round((s-7.5)*a/7.5*2)) for a in range(16)] for s in range(16)]

# The sum of three waves and the hiss has to fit in 4 bits. A bit too loud on purpose: the
# clipping adds a rasp that suits them.
GAIN=1.25
def clip(v): return (max(-32,min(31,int(v*GAIN)))+32)>>2

def quant(P,speed=1.1):
    """tuned.py in hertz -> the small numbers the C64 uses"""
    Q={}
    for n,q in P.items():
        Q[n]=(inc2(q[0]),inc2(q[1]),inc2(q[2]),     # pitches of the three formants
              q[3],q[4],q[5],                       # their strengths
              q[6],inc2(q[7])>>1,q[8],              # hiss: strength, pitch, samples between flips
              max(1,min(31,int(round(q[9]*speed)))),# length in frames
              q[10])                                # glide: 0 jump, 1 half way each frame, 2 a quarter
    return Q
Q=quant(P0)

def say(ph,Q=None,pitch=PITCH,maxn=99999,fall=5):
    """list of phonemes -> list of samples 0-15"""
    Q=Q or globals()['Q']
    strip=lambda p:p.strip("'"); f0=Q[strip(ph[0])]
    cur=list(f0[:3])            # where the three formants are now
    amp=[0,0,0]                 # and how strong
    p=[0,0,0]; pn=0             # phases of the three waves, and of the hiss
    per=1; stage=2; T0=pitch    # samples until the next pulse; how far the ringing has faded
    rnd=0x5a; fl=1              # the shift register that makes the hiss random
    out=[]; f=0
    for s in ph:
        q=Q[strip(s)]; d=q[9]
        d=d+(d>>2)+(d>>3) if "'" in s else d            # stressed: 3/8 longer
        g=q[10]
        for _ in range(d):                              # ---- a frame: move the mouth (spframe)
            for i in range(3):
                e=q[i]-cur[i]; st=(abs(e)+(1<<g)-1)>>g; cur[i]+=st if e>0 else -st
                e=q[3+i]-amp[i]; st=min(abs(e),4) if g else abs(e); amp[i]+=st if e>0 else -st
            na=q[6]; f+=1
            T0=pitch+(f>>fall)                          # the voice drops slightly as it goes
            I=[c>>1 for c in cur]
            for _ in range(FR):                         # ---- a sample (sample)
                per-=1
                if per==0: per=T0; p=[0,0,0]; stage=0   # the vocal cords snap: start again, loud
                elif per==32: stage=1                   # half as loud
                elif per==14: stage=2                   # a quarter
                v=0
                for i in range(3):
                    p[i]=(p[i]+I[i])&255; v+=MUL[S256[p[i]]][amp[i]>>stage]
                if na:                                  # hiss: a wave that flips over at random
                    pn=(pn+q[7])&255; fl-=1
                    if fl==0:
                        fl=q[8]; fb=rnd&1; rnd>>=1
                        if fb: rnd^=0xb8; pn^=0x80
                    v+=MUL[S256[pn]][na]
                out.append(clip(v))
                if len(out)>=maxn: return out
    if len(out)&1: out.append(8)                        # two samples to a byte
    return out

if __name__=='__main__':
    import sys,wave
    if len(sys.argv)<2: print(__doc__); print('Phonemes:',' '.join(NAMES)); sys.exit()
    ph=sys.argv[1].upper().split(); bad=[p for p in ph if p.strip("'") not in Q]
    if bad: sys.exit('No such phoneme: %s\nThere are: %s'%(' '.join(bad),' '.join(NAMES)))
    s=say(ph,pitch=int(sys.argv[2]) if len(sys.argv)>2 else 55); name=sys.argv[3] if len(sys.argv)>3 else 'said.wav'
    w=wave.open(name,'wb'); w.setnchannels(1); w.setsampwidth(1); w.setframerate(int(round(RATE)))
    w.writeframes(bytes(x*16+8 for x in s)); w.close()
    print('%s: %.2f seconds'%(name,len(s)/RATE)+(' (over 2 is too long for the game)' if len(s)>255*FR else ''))
