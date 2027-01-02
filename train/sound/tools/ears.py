#!/usr/bin/env python3
"""ears.py <folder of wavs> [name ...] [sheet=out.png] [brief]     nobody can listen here: what numbers say about every sound
 peak dBFS | full: share of samples at the ceiling (1/1000) | all / phone: loudness of the loudest 50 ms, whole and as a phone's small speaker gives it (above 350 Hz, 18 dB an octave) | tail: loudness of the phone part 150-300 ms after the peak against the peak (weight)
 mid: middle of the spectrum Hz | loops: seam = jump where the end meets the beginning / usual jump (bad over 4), dip = loudness in the 60 ms about the seam against the same place in other bars (dB) | music: beats a minute as heard, and how sure (1 = every beat where it should be)
 levels=<project>/sound/levels.gd writes down how loud a phone plays each of them: sound.gd turns them by it
 BAD marks: clipping over 5/1000 in music, a phone that hears nothing (phone < all - 9 for short ones), a seam one hears. sheet= draws the spectra to look at."""
import sys,os,glob,wave
import numpy as np
a=[x for x in sys.argv[2:] if '=' not in x and x!='brief'];o=dict(x.split('=',1) for x in sys.argv[2:] if '=' in x)
LOOPS=['chug','rails','boil','roll','thresher','fire'];TUNE={'road':(5012,64,8),'home':(4410,96,6),'boss':(4354,64,8)}
def read(p):
    w=wave.open(p);return np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768,w.getframerate()
def phone(d,r):
    S=np.fft.rfft(d);f=np.fft.rfftfreq(len(d),1/r);return np.fft.irfft(S/np.sqrt(1+(350/np.maximum(f,1))**6),len(d))
db=lambda x:10*np.log10(x+1e-9)
def env(d,r,s=.05):
    n=max(1,min(len(d),int(r*s)));return np.convolve(d*d,np.ones(n)/n,'valid' if len(d)>n else 'same')
def main():
    bad=0;pics=[];lev={};files=sorted(glob.glob(sys.argv[1]+'/*.wav'))
    for p in files:
        k=os.path.basename(p)[:-4]
        if k.startswith('i_') and not a: continue
        if a and not any(k.startswith(x) for x in a): continue
        d,r=read(p);h=phone(d,r);e=env(d,r);q=env(h,r);at=q.argmax();tail=q[min(len(q)-1,at+int(.15*r)):at+int(.3*r)];S=np.abs(np.fft.rfft(d))**2;f=np.fft.rfftfreq(len(d),1/r);c=np.cumsum(S);mid=f[np.searchsorted(c,c[-1]/2)]
        full=(np.abs(d)>.9985).mean()*1000;t=f"{k:18s}{len(d)/r:6.2f}s peak {20*np.log10(np.abs(d).max()+1e-9):5.1f} full {full:5.1f} all {db(e.max()):6.1f} phone {db(q.max()):6.1f} tail {db(tail.mean())-db(q.max()) if len(tail) else -99:6.1f} mid {mid:5.0f}";w=[]
        music=k.split('_')[0] in TUNE and '_' in k
        if db(q.max())<db(e.max())-9: w.append('a phone hardly hears it')
        if music and full>1: w.append('clips')
        if k in LOOPS or music:
            z=np.concatenate([d[-int(.03*r):],d[:int(.03*r)]]);j=abs(d[0]-d[-1]);u=np.percentile(np.abs(np.diff(z)),90)+1e-4;t+=f" seam {j/u:4.1f}"
            if j/u>4: w.append('one hears the seam')
        if music:
            s,n,b=TUNE[k.split('_')[0]];
            if len(d)!=s*n: w.append(f'length {len(d)} not {s*n}')
            bar=s*b;E=[np.sqrt((d[i*bar-600:i*bar+600]**2).mean()) if i else np.sqrt((z**2).mean()) for i in range(n//b)];t+=f" dip {20*np.log10(E[0]/np.mean(E[1:])+1e-9):5.1f}"
            hop=147;m=len(d)//hop;F=np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(np.pad(d,(0,512)),512)[::hop][:m]*np.hanning(512),axis=1));on=np.maximum(0,np.diff(np.log1p(20*F),axis=0)).sum(1);on-=on.mean();A=np.fft.irfft(np.abs(np.fft.rfft(on,2*len(on)))**2)[:len(on)];lo,hi=int(.25*r/hop),int(.62*r/hop);L=lo+A[lo:hi].argmax();t+=f" heard {60*r/hop/L:5.1f} bpm (eighth = {60*r/s/2:.1f} beats) sure {A[L]/A[0]:.2f}"
        lev[k]=round(float(db(q.max())),1)
        if w: bad+=1;t+='   BAD '+', '.join(w)
        if 'brief' not in sys.argv or w: print(t)
        pics.append((k,d,r))
    print('sounds',len(pics),'bad',bad)
    if 'levels' in o: open(o['levels'],'w').write('extends RefCounted\n## Written by sound/tools/ears.py levels=..: dB of the loudest 50 ms of each noise as a small speaker gives it. Make it anew when a recipe has changed.\nconst HEARD := {'+', '.join(f'"{k}": {v}' for k,v in lev.items())+'}\n')
    if 'sheet' in o: draw(pics,o['sheet'])
def draw(pics,out):
    from PIL import Image,ImageDraw
    W,H,C=230,110,6;R=(len(pics)+C-1)//C;im=Image.new('RGB',(W*C,(H+14)*R),(20,16,28));g=ImageDraw.Draw(im)
    for i,(k,d,r) in enumerate(pics):
        n=512;hop=max(1,(len(d))//(W-6));x=np.pad(d,(n//2,n));idx=np.arange(0,min(len(d),hop*(W-6)),hop)[:,None]+np.arange(n);F=np.abs(np.fft.rfft(x[idx]*np.hanning(n),axis=1))
        fr=np.fft.rfftfreq(n,1/r);ys=np.geomspace(90,min(9000,r/2.05),H);P=np.stack([F[:,min(len(fr)-1,np.searchsorted(fr,y))] for y in ys],1);P=np.clip((20*np.log10(P+1e-4)+30)/65,0,1).T[::-1]
        c=np.stack([np.clip(P*1.6,0,1),np.clip(P*1.5-.4,0,1),np.clip(.25+P-1.6*np.maximum(P-.5,0),0,1)],2);X,Y=(i%C)*W+3,(i//C)*(H+14)+13;im.paste(Image.fromarray((c*255).astype(np.uint8)),(X,Y));g.text((X,Y-12),f"{k} {len(d)/r:.2f}s",fill=(255,240,200));y=Y+H-int(np.searchsorted(ys,350));g.line((X,y,X+W-6,y),fill=(80,200,180))
    im.save(out)
main()
