#!/usr/bin/env python3
"""band.py <folder of wavs> [out=folder/]     the stems of each tune together as sound/band.gd sets them: average loudness of each (as a phone gives it), how far the song stands over the rest, peak of everybody at once, and the notes that are heard against the notes of the chord"""
import sys,re,wave,os
import numpy as np
root=os.path.join(os.path.dirname(__file__),'..');src=open(root+'/band.gd').read();L={k:float(v) for k,v in re.findall(r'"(\w+_\w+)": (-?[\d.]+)',src[src.index('const LOUD'):src.index('const BASE')])};BASE=float(re.search(r'BASE := (-?[\d.]+)',src)[1])
def read(k):
    w=wave.open(f'{sys.argv[1]}/{k}.wav');return np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768
def phone(d,r=22050):
    S=np.fft.rfft(d);f=np.fft.rfftfreq(len(d),1/r);return np.fft.irfft(S/np.sqrt(1+(350/np.maximum(f,1))**6),len(d))
db=lambda x:10*np.log10(x+1e-9)
for name,l in {'home':['home_low','home_top'],'road calm':['road_low','road_banjo'],'road song':['road_low','road_banjo*.55','road_war','road_a'],'road verse':['road_low','road_banjo*.55','road_war','road_b'],'road pause':['road_low','road_banjo','road_war'],'boss 1':['boss_low','boss_brass'],'boss 3':['boss_low','boss_brass','boss_mad']}.items():
    o=0;t=[]
    for k in l:
        k,_,g=k.partition('*');x=read(k)*10**((L[k]+BASE)/20)*float(g or 1);o=o+x;t.append(f"{k} {db((phone(x)**2).mean()):.1f}")
    print(f"{name:11s} all {db((phone(o)**2).mean()):6.1f} dB, peak {20*np.log10(np.abs(o).max()):6.1f} | "+', '.join(t))
