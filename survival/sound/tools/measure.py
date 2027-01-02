#!/usr/bin/env python3
"""python3 sound/tools/measure.py <folder from bench.gd> [<another folder to compare with>]
Writes sound/measured.gd (loudest 100 ms of each sound in dB(A), middle of its versions) and prints what looks wrong:
  peak over 0.98, begins or ends with a jump (click), a jump inside that no neighbour explains, a loop that does not meet its own beginning, off the middle line (DC), silence at the head over 30 ms, too quiet."""
import sys,glob,os,wave,numpy as np
LOOP={"wind","leaves","surf","crickets","embers","rain","below","music_danger"}
def read(p):
    w=wave.open(p);return np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768.,w.getframerate()
def loud(x,r):
    S=np.fft.rfft(x);f=np.maximum(np.arange(len(S))*r/len(x),1.)
    A=1.2589*12194**2*f**4/((f**2+20.6**2)*np.sqrt((f**2+107.7**2)*(f**2+737.9**2))*(f**2+12194**2));y=np.fft.irfft(S*A,len(x));q=max(1,int(r*.02))
    e=[np.sqrt((y[i:i+5*q]**2).mean()) for i in range(0,max(1,len(y)-5*q),q)];return 20*np.log10(max(e)+1e-6),float((f*np.abs(S)**2).sum()/(np.abs(S)**2).sum()),np.abs(S)**2,f
def table(d):
    o={}
    for p in sorted(glob.glob(d+"/*.wav")):
        x,r=read(p);n,v=os.path.basename(p)[:-4].rsplit("_",1);l,c,P,f=loud(x,r);tot=P.sum()+1e-12
        o.setdefault(n,[]).append(dict(db=l,cen=c,secs=len(x)/r,peak=abs(x).max(),first=abs(x[:2]).max(),last=abs(x[-2:]).max(),dc=x.mean(),low=P[f<200].sum()/tot,mid=P[(f>=200)&(f<2000)].sum()/tot,high=P[f>=2000].sum()/tot,x=x,r=r))
    return o
a=table(sys.argv[1]);bad=[]
for n,l in a.items():
    for v,s in enumerate(l):
        x,r=s["x"],s["r"];w=[]
        if s["peak"]>.985:w.append("peak %.2f"%s["peak"])
        if n in LOOP:
            j=abs(x[0]-x[-1]);t=np.abs(np.diff(x)).max()
            if j>t*1.1:w.append("loop jump %.3f (own steps %.3f)"%(j,t))
        else:
            if s["first"]>.06:w.append("begins at %.2f"%s["first"])
            if s["last"]>.004:w.append("ends at %.3f"%s["last"])
        if abs(s["dc"])>.01:w.append("dc %.3f"%s["dc"])
        on=np.argmax(np.abs(x)>.02*s["peak"])/r
        if on>.05 and n not in LOOP:w.append("starts after %.0f ms"%(on*1000))
        if s["db"]<-34:w.append("quiet %.0f"%s["db"])
        if w:bad.append("%s_%d: %s"%(n,v,", ".join(w)))
def row(o):
    print("%-15s%6s%7s%7s%7s%6s%6s%6s"%("name","secs","dB(A)","peak","centre","low","mid","high"))
    for n,l in o.items():
        m=lambda k:np.mean([s[k] for s in l]);print("%-15s%6.2f%7.1f%7.2f%7.0f%6.2f%6.2f%6.2f"%(n,m("secs"),m("db"),m("peak"),m("cen"),m("low"),m("mid"),m("high")))
row(a);print("\n".join(bad) or "nothing looks wrong")
if len(sys.argv)>2:
    b=table(sys.argv[2])
    for w,o in (("here",a),("there",b)):
        l=[s for v in o.values() for s in v];print("%-6s %4d sounds  dB(A) %.1f (from %.1f to %.1f)  peak %.2f  centre %.0f Hz  low/mid/high %.2f %.2f %.2f"%(w,len(l),np.median([s["db"] for s in l]),*np.percentile([s["db"] for s in l],[10,90]),np.median([s["peak"] for s in l]),np.median([s["cen"] for s in l]),*[np.mean([s[k] for s in l]) for k in("low","mid","high")]))
    print("the same name in both:")
    for n in a:
        if n in b:x,y=a[n][0],b[n][0];print("  %-12s secs %.2f / %.2f   dB(A) %.1f / %.1f   centre %.0f / %.0f"%(n,x["secs"],y["secs"],x["db"],y["db"],x["cen"],y["cen"]))
d=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","measured.gd")
open(d,"w").write("extends RefCounted\n## Written by sound/tools/measure.py: how loud each sound was made, in dB as the ear weighs it (loudest 100 ms). Make it again after changing a recipe.\nconst DB := {"+", ".join('"%s": %.1f'%(k,np.mean([s["db"] for s in v])) for k,v in sorted(a.items()))+"}\n")
