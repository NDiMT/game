#!/usr/bin/env python3
"""python3 sound/tools/measure.py <folder from bench.gd>   writes sound/measured.gd: how loud each sound was made (loudest 100 ms, weighed like the ear, A curve; middle of its variants)"""
import sys,glob,os,wave,numpy as np
o={}
for p in glob.glob(sys.argv[1]+"/*.wav"):
    w=wave.open(p);r=w.getframerate();x=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768.;S=np.fft.rfft(x);f=np.maximum(np.arange(len(S))*r/len(x),1.)
    A=1.2589*12194**2*f**4/((f**2+20.6**2)*np.sqrt((f**2+107.7**2)*(f**2+737.9**2))*(f**2+12194**2));y=np.fft.irfft(S*A,len(x));q=int(r*.02)
    e=[np.sqrt((y[i:i+5*q]**2).mean()) for i in range(0,max(1,len(y)-5*q),q)];o.setdefault(os.path.basename(p)[:-4].rsplit("_",1)[0],[]).append(20*np.log10(max(e)+1e-6))
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","measured.gd")
open(d,"w").write("extends RefCounted\n## Written by sound/tools/measure.py: how loud each sound was made, in dB as the ear weighs it. Make it again after changing a recipe.\nconst DB := {"+", ".join('"%s": %.1f'%(k,np.mean(v)) for k,v in sorted(o.items()))+"}\n");print(len(o),"sounds")
