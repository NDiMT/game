#!/usr/bin/env python3
"""python3 face/make/atlas.py [sheet]   paints everything and packs it: face/art/atlas.bin (webp) + atlas.json {name: [x, y, w, h, pixels of a point or of 1/100]}, face/art/map.bin. About 20 s. See pen.py."""
import json,os,sys,io
from parts import *; from folk import F,CREW,FOES,FOLK; import crayon
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../art'); os.makedirs(D,exist_ok=True)
SMALL='heart heart0 pause play tick cross cog coin engine'.split(); SKIP='start_ shed train one horn'.split()
def all_():
    o=[]; n=3
    for k in TRINKETS+AMMO+REST: o.append((k,fit(L[k],142,n),1.42)); n+=1
    for k in CREW: o.append((k,fit(F[k],168,n),1.68)); n+=1
    for k in FOES: o.append((k,fit(F[k],150 if k=='aunt' else 120,n),1.2)); n+=1
    for k in FOLK: o.append((k,fit(F[k],250,n),2.5)); n+=1
    for k in V:
        if k not in SKIP: z=96 if k in SMALL else 142 if k[:2]=='v_' or k in ('fight','hard','shop','unknown') else 118; o.append((k,fit(V[k],z,n),z/100)); n+=1
    for k,(f,w,h,s) in U.items():
        d=2.5 if k=='logo' else 2.25; p=Pic(int(w*d),s,100*h/w); f(p); o.append((k,p.done(),d))
    return o
def pack(l,W=2048,pad=4):
    l=sorted(l,key=lambda q:(-q[1].height,q[0])); pl={}; shelves=[]; H=pad
    for k,im,z in l:
        w,h=im.width+pad,im.height+pad
        for s in shelves:
            if s[2]+w<=W and h<=s[1]: break
        else: s=[H,h,pad]; shelves.append(s); H+=h
        pl[k]=(s[2],s[0],im,z); s[2]+=w
    H=-(-H//4)*4; a=Image.new('RGBA',(W,H),INK+(0,))
    for k,(x,y,im,z) in pl.items(): a.paste(im,(x,y))
    return a,{k:[x,y,im.width,im.height,round(z,3)] for k,(x,y,im,z) in sorted(pl.items())}
if __name__=='__main__':
    a,j=pack(all_()); b=io.BytesIO(); a.save(b,'WEBP',quality=66,alpha_quality=76,method=6,exact=True); open(D+'/atlas.bin','wb').write(b.getvalue()); json.dump(j,open(D+'/atlas.json','w'),separators=(',',':'))
    m=crayon.crayon_map(1.5); c=io.BytesIO(); m.save(c,'WEBP',quality=62,alpha_quality=80,method=6); open(D+'/map.bin','wb').write(c.getvalue()); print('atlas',a.size,len(b.getvalue())//1024,'K','map',m.size,len(c.getvalue())//1024,'K')
    o=Image.new('RGB',a.size,(150,150,110)); o.paste(a,(0,0),a); o.save('/tmp/claude-0/s/055610348836/scratchpad/train/build/FACE/atlas.png')
