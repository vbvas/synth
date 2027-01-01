import math, wave, sys
FS = 16e6/16/62            # TIM4: 1 MHz / 62 = 16129 Hz
def step(f): return int(round(f*65536/FS))
N = dict(C3=130.8128,G2=97.9989,C=261.6256,D=293.6648,E=329.6276,F=349.2282,G=391.9954,A=440.0)
TPR = 19                    # ticks per eighth (tick = fs/256 = 63 Hz)

envs = {
 'zero':  [0],
 'laser': [6]*16+[5]*12+[4]*10+[3]*4+[0],
 'kick':  [7,7,6,5,4,3,2,1,0],
 'pluck': [7,7,6,6,6,5,5,5,4,4,4,4,3,3,3,3,3,2,2,2,2,2,2,1,1,1,1,1,1,1,0],
 'bass':  [6]*4+[5]*6+[4]*6+[3]*8+[2]*8+[1]*8+[0],
 'hat':   [220,140,80,0],
}
off = {}; o = 0; lines = []
for k,v in envs.items():
    off[k] = o; o += len(v)
    lines.append("        .db     "+", ".join(str(x) for x in v)+"        ; %s (offset %d)"%(k,off[k]))
env_txt = "\n".join(lines)
assert o < 256

S = 'S'
def row(units, hat=False, c1=None, c2=None, c3=None, s1=0, s2=0, s3=0):
    return dict(len=units*TPR, hat=hat, c1=c1, c2=c2, c3=c3, sl=(s1,s2,s3))
def m(n): return ('pluck', N[n])
def bass(n): return ('bass', N[n])
KICK = ('kick', 150.0)       # start pitch; slide -3 per 16 samples -> ~45 Hz
def bar1(b): return [row(3,True,m('G'),bass(b),KICK,s3=-3), row(1,False,m('A')), row(2,True,m('G')), row(2,False,m('F'))]
def bar2(b): return [row(2,True,m('E'),bass(b),KICK,s3=-3), row(2,False,m('F')), row(4,True,m('G'))]
def bar3(b): return [row(2,True,m('D'),bass(b),KICK,s3=-3), row(2,False,m('E')), row(4,True,m('F'))]
rows  = [row(2,False,('laser',2200.0),s1=-13)]
rows += bar1('C3')+bar2('C3')+bar3('G2')+bar2('C3')+bar1('C3')+bar2('C3')
rows += [row(2,True,m('D'),bass('G2'),KICK,s3=-3), row(2,False,m('G')), row(2,True,m('E'),bass('C3'),KICK,s3=-3), row(4,False,m('C')), row(4,False,('zero',0.0))]

def fdb(f): s = step(f); return "0x%02X, 0x%02X"%(s>>8, s&255)
out=[]
def w16(v): v&=0xFFFF; return "0x%02X, 0x%02X"%(v>>8, v&255)
for r in rows:
    anysl = any(r['sl'])
    flags = (1 if r['hat'] else 0)|(2 if r['c1'] else 0)|(4 if r['c2'] else 0)|(8 if r['c3'] else 0)|(0x10 if anysl else 0)
    d = ["        .db     %d, 0x%02X"%(r['len'], flags)]
    if r['hat']: d.append("        .db     %d"%off['hat'])
    for i,c in enumerate((r['c1'],r['c2'],r['c3'])):
        if not c: continue
        env,f = c
        line = "        .db     %d, %s"%(off[env], w16(step(f) if f else 0))
        if anysl: line += ", "+w16(r['sl'][i])
        d.append(line)
    out.append("\n".join(d))
pattern_txt = "\n".join(out)+"\n        .db     0                       ; end: loop"
tpl=open(__import__('os').path.join(__import__('os').path.dirname(__file__),'template.asm')).read()
open(__import__('os').path.join(__import__('os').path.dirname(__file__),'..','src','velvet.asm'),'w').write(tpl.replace('@@ENVS@@',env_txt).replace('@@PATTERN@@',pattern_txt))

# ---- Python model of the engine (same arithmetic) ----
fd=[0,0,0]; sl=[0,0,0]; ph=[0,0,0]; vol=[0,0,0]; envp=[0,0,0]; enp=0; ndens=0; nacc=0; nval=0; rnd=1
envbytes=[]
for v in envs.values(): envbytes+=v
pp=0; rowcnt=1; tickdiv=255
def do_tick():
    global rowcnt,pp,enp,ndens
    rowcnt-=1
    if rowcnt==0:
        if pp>=len(rows): pp=0
        r=rows[pp]; pp+=1; rowcnt=r['len']
        if r['hat']: enp=off['hat']
        for i,c in enumerate((r['c1'],r['c2'],r['c3'])):
            if not c: continue
            envp[i]=off[c[0]]; fd[i]=step(c[1]) if c[1] else 0; sl[i]=r['sl'][i]&0xFFFF
    for i in range(3):
        b=envbytes[envp[i]]
        if b==0: vol[i]=0
        else: envp[i]+=1; vol[i]=(b<<2)&255
    b=envbytes[enp]
    if b==0: ndens=0
    else: enp+=1; ndens=b
total=int(FS*30); samples=[]; mn,mx=255,0
for n in range(total):
    s=nacc+ndens; nacc=s&255
    if s>255:
        rnd=(rnd+0x2175)&0xFFFF
        h=(rnd>>8)&255; h=((h<<1)&255)|(h>>7); rnd=(h<<8)|(rnd&255)
        nacc=h; nval=20 if (rnd&1)==0 else 236
    else: nval=0
    a=128
    for i in range(3):
        ph[i]=(ph[i]+fd[i])&0xFFFF
        a=(a+vol[i])&255 if ph[i]&0x8000 else (a-vol[i])&255
    a=(a+nval)&255
    samples.append(a); mn=min(mn,a); mx=max(mx,a)
    tickdiv=(tickdiv+1)&255
    if tickdiv&15==0:
        for i in range(3): fd[i]=(fd[i]+sl[i])&0xFFFF
    if tickdiv==0: do_tick()
print("rows",len(rows),"env bytes",o,"sample range",mn,mx,"loop length s",round(sum(r['len'] for r in rows)/(FS/256),1))
with wave.open('velvet_preview.wav','wb') as w:
    w.setnchannels(1); w.setsampwidth(1); w.setframerate(int(round(FS)))
    w.writeframes(bytes(samples))
