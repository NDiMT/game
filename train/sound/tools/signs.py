#!/usr/bin/env python3
"""signs.py <folder of wavs>     can one tell who is about to strike, by ear alone? A phone's share of each foe's sign (above 350 Hz, 20 bands, 24 moments) is compared with that of all the others: 1 = the same. Then each sign is laid under the band at the loudness of the game, at 60 places of the song, and a listener who knows the eleven signs by heart guesses."""
import sys,glob,os,wave,re
import numpy as np
root=os.path.join(os.path.dirname(__file__),'..');F=sys.argv[1]
def read(p):
    w=wave.open(p);d=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768;return np.repeat(d,2) if w.getframerate()==11025 else d
def feel(x,n=24):
    w=1024;h=256;x=np.pad(x,(0,w));i=np.arange(0,len(x)-w,h)[:,None]+np.arange(w);P=np.abs(np.fft.rfft(x[i]*np.hanning(w),axis=1))**2;f=np.fft.rfftfreq(w,1/22050);e=np.geomspace(350,8000,21);B=np.stack([P[:,(f>=a)&(f<b)].sum(1) for a,b in zip(e,e[1:])],1);return np.log10(B+1e-4)
def same(a,b): n=min(len(a),len(b));a=a[:n]-a[:n].mean();b=b[:n]-b[:n].mean();return (a*b).sum()/np.sqrt((a*a).sum()*(b*b).sum())
src=open(root+'/sound.gd').read();lev=dict(re.findall(r'"(\w+)": (-[\d.]+)',re.search(r'const SIGNS := .*',src)[0]));heard=dict(re.findall(r'"([\w~]+)": (-[\d.]+)',open(root+'/levels.gd').read()))
S={k:read(f'{F}/sign_{k}.wav')*10**((min(0,float(v)-float(heard['sign_'+k]))-3)/20) for k,v in lev.items()};T={k:feel(x) for k,x in S.items()};K=list(S)
M=np.array([[same(T[a],T[b]) for b in K] for a in K]);print(' '*12+' '.join(k[:6].rjust(6) for k in K))
for i,k in enumerate(K): print(k.ljust(12)+' '.join(f'{x:6.2f}' for x in M[i]))
o=[(M[i,j],K[i],K[j]) for i in range(len(K)) for j in range(i)];print('most alike:',*[f'{a} + {b} {x:.2f};' for x,a,b in sorted(o)[::-1][:3]])
b=open(root+'/band.gd').read();L=dict(re.findall(r'"(\w+_\w+)": (-?[\d.]+)',re.search(r'const LOUD := .*',b)[0]));base=float(re.search(r'BASE := (-?[\d.]+)',b)[1]);song=sum(read(f'{F}/{k}.wav')*10**((float(L[k])+base)/20) for k in ['road_low','road_war','road_a']);rng=np.random.default_rng(1);ok=0;n=0;wrong={}
for k in K:
    for i in range(60):
        at=rng.integers(0,len(song)-40000);bg=song[at:at+len(S[k])];q=feel(S[k]+bg);g=max(K,key=lambda c:same(q,feel(np.pad(S[c],(0,max(0,len(S[k])-len(S[c]))))[:len(S[k])]+song[(at+9999)%200000:][:len(S[k])])));n+=1;ok+=g==k
        if g!=k: wrong[(k,g)]=wrong.get((k,g),0)+1
print(f'under the band: {ok} of {n} told right',dict(sorted(wrong.items(),key=lambda x:-x[1])[:5]))
