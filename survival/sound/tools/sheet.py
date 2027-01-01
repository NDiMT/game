#!/usr/bin/env python3
"""python3 sound/tools/sheet.py <folder of wavs> <out.png> [name name ..]   spectrograms with the envelope below, one tile a sound; and a table:
peak, loudness (loudest 50 ms, dB), the same as a phone gives it (nothing much under 450 Hz), length to -20 and -40 dB, middle of the spectrum at the blow and later, share of energy under 200 Hz / over 4 kHz.
python3 sound/tools/sheet.py <one.wav> <out.png>   a long recording in lines of 10 s, with loudness"""
import sys,wave,glob,os,numpy as np
from PIL import Image,ImageDraw
def load(p):
    w=wave.open(p);n=w.getnchannels();a=np.frombuffer(w.readframes(w.getnframes()),'<i2').reshape(-1,n)/32768.;return a,w.getframerate()
STOPS=np.array([[0,0,0],[30,10,60],[120,20,90],[220,60,50],[250,160,40],[255,255,200]],float)
def paint(db,lo=-85,hi=-10):
    t=np.clip((db-lo)/(hi-lo),0,1)*5;i=np.minimum(t.astype(int),4);f=(t-i)[...,None];return (STOPS[i]*(1-f)+STOPS[i+1]*f).astype(np.uint8)
def spec(x,r,width,height,win=512,top=11025.,low=50.):
    hop=max(1,(len(x))/width);x=np.concatenate([np.zeros(win//2),x,np.zeros(win)]);h=np.hanning(win)
    S=np.stack([np.abs(np.fft.rfft(x[int(k*hop):int(k*hop)+win]*h)) for k in range(width)],1)/(win/4)
    f=np.exp(np.linspace(np.log(top),np.log(low),height));k=np.clip(f/r*win,0,S.shape[0]-1.001);i=k.astype(int);w=(k-i)[:,None]
    return 20*np.log10(S[i]*(1-w)+S[i+1]*w+1e-7)
def stats(x,r):
    q=int(r*.01);n=max(1,len(x)//q);e=np.array([np.sqrt((x[i*q:(i+5)*q]**2).mean()) for i in range(n)])+1e-7;d=20*np.log10(e);m=d.argmax();pk=d[m]
    def till(z):
        k=np.where(d[m:]>pk-z)[0];return (m+k[-1]+1)*q/r
    def cen(a):
        s=np.abs(np.fft.rfft(a*np.hanning(len(a))))**2 if len(a)>32 else np.ones(9);f=np.arange(len(s))*r/max(len(a),1);return (s*f).sum()/(s.sum()+1e-12)
    s=np.abs(np.fft.rfft(x))**2;f=np.arange(len(s))*r/len(x);ph=np.fft.irfft(np.fft.rfft(x)/np.sqrt(1+(450/np.maximum(f,1))**6),len(x));phone=20*np.log10(max(np.sqrt((ph[i*q:(i+5)*q]**2).mean()) for i in range(n))+1e-7);o=np.abs(x).argmax();a=max(0,o-int(.004*r))
    return dict(phone=phone,peak=np.abs(x).max(),loud=pk,t20=till(20),t40=till(40),c0=cen(x[a:a+int(.02*r)]),c1=cen(x[o+int(.06*r):o+int(.16*r)]),low=s[f<200].sum()/s.sum(),high=s[f>4000].sum()/s.sum())
if os.path.isdir(sys.argv[1]):
    want=sys.argv[3:];fs=sorted(glob.glob(sys.argv[1]+"/*.wav"))
    if want:fs=[f for w in want for f in fs if os.path.basename(f).rsplit("_",1)[0]==w or os.path.basename(f)[:-4]==w]
    W,H,cols=230,150,6;im=Image.new("RGB",(cols*W,((len(fs)+cols-1)//cols)*(H+44)),(16,16,20));dr=ImageDraw.Draw(im)
    print("%-15s %5s %6s %6s %5s %5s %6s %6s %5s %5s %5s"%("name","peak","loud","phone","t20","t40","cent0","cent60","<200",">4k","secs"))
    for i,f in enumerate(fs):
        a,r=load(f);x=a.mean(1);n=os.path.basename(f)[:-4];s=stats(x,r);X,Y=(i%cols)*W,(i//cols)*(H+44)
        im.paste(Image.fromarray(paint(spec(x,r,W-6,H,top=min(11025.,r/2)))),(X,Y));k=max(1,len(x)//(W-6))
        for c in range(W-6):
            v=np.abs(x[c*k:(c+1)*k]);v=v.max() if len(v) else 0;dr.line((X+c,Y+H+16-v*15,X+c,Y+H+16+v*15),fill=(150,190,170))
        dr.text((X+3,Y+2),"%s %.2fs"%(n,len(x)/r),fill=(255,255,255))
        for hz in (100,1000,5000):y=Y+H*(np.log(min(11025.,r/2)/hz)/np.log(min(11025.,r/2)/50.));dr.line((X,y,X+5,y),fill=(120,220,255))
        print("%-15s %5.2f %6.1f %6.1f %5.2f %5.2f %6d %6d %5.2f %5.2f %5.2f"%(n,s["peak"],s["loud"],s["phone"],s["t20"],s["t40"],s["c0"],s["c1"],s["low"],s["high"],len(x)/r))
    im.save(sys.argv[2])
else:
    a,r=load(sys.argv[1]);x=a.mean(1);W=1300;H=150;n=int(np.ceil(len(x)/r/10));im=Image.new("RGB",(W,n*(H+50)),(16,16,20));dr=ImageDraw.Draw(im)
    for i in range(n):
        y=x[i*10*r:(i+1)*10*r];w=int(W*len(y)/(10*r))
        if w<8:continue
        im.paste(Image.fromarray(paint(spec(y,r,w,H,win=1024))),(0,i*(H+50)));k=len(y)//w
        for c in range(w):
            v=np.abs(y[c*k:(c+1)*k]).max();dr.line((c,i*(H+50)+H+24-v*23,c,i*(H+50)+H+24+v*23),fill=(220,80,60) if v>.97 else (150,190,170))
        for s in range(10):dr.text((s*W//10+2,i*(H+50)+2),"%d"%(i*10+s),fill=(255,255,255))
    im.save(sys.argv[2]);q=r//10;e=np.array([np.sqrt((a[j:j+q]**2).mean()) for j in range(0,len(a)-q,q)])+1e-6
    print("peak %.3f  over .99: %d samples  RMS %.1f dB  loudest second %.1f dB  quietest second %.1f dB  left-right %.1f dB"%(np.abs(a).max(),(np.abs(a)>.99).sum(),20*np.log10(np.sqrt((a**2).mean())),20*np.log10(max(np.sqrt((e[j:j+10]**2).mean()) for j in range(len(e)-9))),20*np.log10(min(np.sqrt((e[j:j+10]**2).mean()) for j in range(len(e)-9))),20*np.log10(np.sqrt((a[:,0]**2).mean())/np.sqrt((a[:,-1]**2).mean()))))
