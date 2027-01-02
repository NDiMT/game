#!/usr/bin/env python3
# tools/strip.py out.jpg "glob" [columns] [x,y,w,h as parts of the picture]   lays the pictures of a film side by side, with their number
import sys,glob
from PIL import Image,ImageDraw
o,g=sys.argv[1:3];c=int(sys.argv[3]) if len(sys.argv)>3 else 4;k=[float(x) for x in sys.argv[4].split(',')] if len(sys.argv)>4 else [0,0,1,1]
l=sorted(glob.glob(g)); im=[]
for i,p in enumerate(l):
    q=Image.open(p).convert('RGB');w,h=q.size;q=q.crop((int(k[0]*w),int(k[1]*h),int((k[0]+k[2])*w),int((k[1]+k[3])*h)));ImageDraw.Draw(q).text((3,3),str(i),fill=(0,0,0));im.append(q)
w,h=im[0].size;r=(len(im)+c-1)//c;s=Image.new('RGB',(w*c+2*c,(h+2)*r),(255,255,255))
for i,q in enumerate(im): s.paste(q,((i%c)*(w+2),(i//c)*(h+2)))
m=1950/max(s.size)
if m<1: s=s.resize((int(s.size[0]*m),int(s.size[1]*m)),Image.LANCZOS)
s.save(o,quality=88);print(len(im),s.size)
