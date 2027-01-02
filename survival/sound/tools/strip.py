#!/usr/bin/env python3
"""python3 sound/tools/strip.py <live.wav> [out.png]   level in dB(A) a second as bars, highest peak, clipped samples, left against right; with out.png a picture of it (time to the right, pitch upwards)"""
import sys,wave,numpy as np
w=wave.open(sys.argv[1]);r=w.getframerate();c=w.getnchannels();x=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,c)/32768.;m=x.mean(1)
S=np.fft.rfft(m);f=np.maximum(np.arange(len(S))*r/len(m),1.);A=1.2589*12194**2*f**4/((f**2+20.6**2)*np.sqrt((f**2+107.7**2)*(f**2+737.9**2))*(f**2+12194**2));y=np.fft.irfft(S*A,len(m))
d=[20*np.log10(np.sqrt((y[i:i+r]**2).mean())+1e-6) for i in range(0,len(y)-r+1,r)]
print("secs %.1f  peak %.2f  clipped %d  median %.1f dB(A)  loudest second %.1f  L/R %.1f dB  silent seconds %d"%(len(m)/r,abs(x).max(),(abs(x)>.999).sum(),np.median(d),max(d),20*np.log10((x[:,0].std()+1e-6)/(x[:,-1].std()+1e-6)),sum(v<-60 for v in d)))
print(" ".join("%.0f"%v for v in d))
if len(sys.argv)>2:
    from PIL import Image
    n=2048;h=max(256,len(m)//1500);F=np.array([np.abs(np.fft.rfft(m[i:i+n]*np.hanning(n))) for i in range(0,len(m)-n,h)]).T;k=np.geomspace(2,n//2-1,300).astype(int);P=20*np.log10(F[k][::-1]+1e-4);P=np.clip((P+35)/70,0,1);Image.fromarray((np.stack([P**.8,P**1.6,P**3*.6+.1*P],2)*255).astype('uint8')).save(sys.argv[2])
