#!/usr/bin/env python3
"""room.py <tape.wav> <what the game printed with hear=1>     what came out of the loudspeaker in a real fight, measured
 For every kind of noise: how often, how loud a phone gives the tape in its first 200 ms, and by how much that stands out of the 300 ms before it (dB; the music and all else included). Peak, ceiling, loudness in calm and in waves, and each band state."""
import sys,wave,re,collections
import numpy as np
w=wave.open(sys.argv[1]);r=w.getframerate();c=w.getnchannels();d=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float).reshape(-1,c)/32768;m=d.mean(1)
S=np.fft.rfft(m);f=np.fft.rfftfreq(len(m),1/r);h=np.fft.irfft(S/np.sqrt(1+(350/np.maximum(f,1))**6),len(m));n=int(.05*r);e=np.convolve(h*h,np.ones(n)/n,'same')[::r//200];db=lambda x:10*np.log10(np.maximum(x,1e-9));E=db(e)
T0=None;ev=[];st=[];
for l in open(sys.argv[2],errors='ignore'):
    q=l.split()
    if l.startswith('TAPE') and 'begins' in l: T0=float(q[1])
    elif l.startswith('HEAR'): ev.append((float(q[1]),q[2].split('~')[0],float(q[3])))
    elif l.startswith('BAND'): st.append((float(q[1]),q[2]))
print(f"{len(m)/r:.1f} s, peak {20*np.log10(np.abs(d).max()+1e-9):.1f} dBFS, at the ceiling {(np.abs(d)>.998).mean()*1e6:.0f} of a million, loudness as a phone gives it: middle {np.median(E):.1f}, loudest {E.max():.1f}, quietest tenth {np.percentile(E,10):.1f}")
loud=[int((t-T0)*200) for t,k,v in ev if k in('boom','belch','bigkill','load','bat','whack','ram')];lag=max(range(-60,61),key=lambda L:np.sum([E[i+L+2:i+L+14].mean()-E[i+L-16:i+L-4].mean() for i in loud if 80<i<len(E)-100]));T0-=lag/200;print(f"  the tape runs {lag*5} ms behind the print (counted in)")
for i,(t,s) in enumerate(st):
    a=max(0,int((t-T0)*200)+100);b=int((st[i+1][0]-T0)*200) if i+1<len(st) else len(E)
    if b-a>200: print(f"  band {s:6s} from {t-T0:5.1f} s: middle {np.median(E[a:b]):.1f} dB")
g=collections.defaultdict(list)
for t,k,v in ev:
    i=int((t-T0)*200)+2
    if i<70 or i+50>=len(E): continue
    k=re.sub(r'^(say|ouch|yay|aaah|die)_.*',r'\1',k);g[k].append((E[i:i+40].max(),E[i:i+40].max()-np.median(E[i-60:i-2]),v))
print(f"  {'noise':18s} times  wanted  heard  stands out")
for k,l in sorted(g.items(),key=lambda x:-np.mean([y[0] for y in x[1]])): a=np.array(l);print(f"  {k:18s}{len(l):5d} {a[:,2].mean():7.1f} {a[:,0].mean():6.1f} {a[:,1].mean():8.1f}")
