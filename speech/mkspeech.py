"""Writes the phoneme table and the taunts for speech.asm. Add a taunt by spelling it in phonemes
(names are in the table P; ' = stressed, _ = pause). The limit is about 2 seconds."""
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import voice
TAUNTS=[
("filthy human!",     "F 'IH L TH IY _ HH Y 'UW M AX N"),
("die, fleshbag!",    "DC D 'AA IY _ F L 'EH SH BC B 'AE GC G"),
("run, little man!",  "R 'AH N _ L 'IH DC D AX L M 'AE N"),
("the earth is ours!","DH AX 'ER TH IH Z 'AA W ER Z"),
("surrender now!",    "S AX R 'EH N DC D ER N 'AA UW"),
("pathetic human!",   "PC P AX TH 'EH DC D IX KC K _ HH Y 'UW M AX N"),
("we will destroy you!","W IY W IH L DC D IX S TC T R 'AO IY Y 'UW"),
("prepare to die!",   "PC P R IY PC P 'EH ER TC T UW DC D 'AA IY"),
("you will die!",     "Y 'UW W IH L DC D 'AA IY"),
("your shield is weak!","Y AO R SH 'IY L DC D IH Z W 'IY KC K"),
("you are doomed!",   "Y UW AA ER DC D 'UW M DC D"),
("weak human!",       "W 'IY KC K _ HH Y 'UW M AX N"),
]
# only for cheats, when they are hit
CHEATING=("not fair! cheating!","N 'AA TC T _ F 'EH ER _ TC T SH 'IY TC T IX NG")
# said only at the end, in this order: the shout, one of the insults, the laugh
GAMEOVER=("game over!","GC G 'EH IY M _ 'AO UW V 'ER")
INSULTS=[
("we told you you were weak!","W IY TC T AO L DC D Y UW Y UW W ER W 'IY KC K"),
("no one can stop us!","N AO UW W AH N KC K AX N S TC T 'AA PC P AH S"),
("all your base belong to us!","AO L Y AX BC B 'EH IY S BC B IX L AO NG T UW AH S"),
]
LAUGH=("muhahahaha","M 'UW HH 'AA HH 'AA")   # the last HH and what follows it go round and round
SCREAM=("aaarrrghhhh!","'AA 'AA 'AA 'AA 'AA 'AA 'ER 'ER 'ER R HH HH HH")      # the mothership's end
DIE=("diiiieeee!!!","DC D 'AA 'AA 'AA 'IY 'IY 'IY 'IY")       # a kamikaze, as it dives. At most 1.37 s, so that it can be said again: see sprest
ALL=TAUNTS+[CHEATING,GAMEOVER]+INSULTS+[LAUGH,SCREAM,DIE]
used=sorted({p.strip("'") for _,s in ALL for p in s.split()})
def write(path):
    Q=voice.Q; by=lambda l,v:l.ljust(8)+'!byte '+','.join(map(str,v))+'\n'
    with open(path,'w') as f:
        f.write('; phonemes: '+' '.join('%d=%s'%(i,n) for i,n in enumerate(used))+'\n')
        col=lambda g:[g(Q[n]) for n in used]
        for l,g in(('phfn',lambda q:q[7]),('phdur',lambda q:q[9]),('phflg',lambda q:q[8]|q[10]<<4)): f.write(by(l,col(g)))
    with open(path.replace('voice.inc','sayings.inc'),'w') as f:
        for i,(t,s) in enumerate(ALL): f.write(by('say%d'%i,[used.index(p.strip("'"))|(128 if "'" in p else 0) for p in s.split()]+[255]))
        f.write('saylo   !byte '+','.join('<say%d'%i for i in range(len(ALL)))+'\nsayhi   !byte '+','.join('>say%d'%i for i in range(len(ALL)))+'\n')
        f.write('NTAUNT = %d\nCHEATING = NTAUNT\nGAMEOVER = NTAUNT+1\nINSULT = NTAUNT+2\nNINSULT = %d\nLAUGH = INSULT+NINSULT\nSCREAM = LAUGH+1\nDIE = SCREAM+1\nPHHH = %d\n'%(len(TAUNTS),len(INSULTS),used.index('HH')))
    with open(path.replace('voice.inc','tables2.inc'),'w') as f:
        f.write(by('sinhi',[s<<4 for s in voice.S256])); f.write(by('multab',[v&255 for r in voice.MUL for v in r]))
    with open(path.replace('voice.inc','clip.inc'),'w') as f: f.write(by('cliptab',[voice.clip(v-256*(v>127)) for v in range(256)])+''.join(by('phf%d'%(k+1),[Q[n][k] for n in used]) for k in range(3))+by('pha12',[Q[n][3]|Q[n][4]<<4 for n in used])+by('pha3n',[Q[n][5]|Q[n][6]<<4 for n in used]))
    return used
if __name__=='__main__':
    write('build/voice.inc')
    for t,s in ALL:
        n=len(voice.say(s.split()))
        print('%-28s %.2fs'%(t,n/voice.RATE)+('  TOO LONG' if n>255*voice.FR else ''))
