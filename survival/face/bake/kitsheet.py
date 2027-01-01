import sys,glob,os,numpy as np
from PIL import Image,ImageDraw
l=sorted(glob.glob(sys.argv[1]+'/*.rgba'));c=12;r=-(-len(l)//c);S=140;im=Image.new('RGB',(c*S,r*(S+12)),(96,92,120));d=ImageDraw.Draw(im)
for i,f in enumerate(l):
    n,s=os.path.basename(f)[:-5].split('@');s=int(s);q=np.fromfile(f,np.float32).reshape(s,s,4);a=q[...,3:];c3=np.clip(q[...,:3]/np.maximum(a,1e-4),0,1)**(1/2.2)
    t=Image.fromarray((np.concatenate([c3,np.clip(a,0,1)],2)*255).astype('uint8'),'RGBA').resize((S-6,S-6),Image.LANCZOS);im.paste(t,(i%c*S,i//c*(S+12)),t);d.text((i%c*S+2,i//c*(S+12)+S-4),n,fill=(255,255,255))
im.save(sys.argv[2])
