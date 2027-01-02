# python3 sheet.py <raw folder> out.png [size] [cols]  all raw pictures side by side, big and at 40 pixels, to look at
import sys,glob,os,numpy as np
from PIL import Image
d,out=sys.argv[1:3];s=int(sys.argv[3]) if len(sys.argv)>3 else 128;c=int(sys.argv[4]) if len(sys.argv)>4 else 12
l=sorted(glob.glob(d+'/*.rgba'));r=-(-len(l)//c);bg=np.array([.10,.07,.16]);im=np.zeros((r*(s+46),c*s,3))+bg
for i,f in enumerate(l):
    q=np.fromfile(f,np.float32).reshape(s,s,4);y,x=i//c*(s+46),i%c*s;im[y:y+s,x:x+s]=q[...,:3]+(1-q[...,3:])*bg
    t=np.array(Image.fromarray((np.clip(im[y:y+s,x:x+s],0,1)**(1/2.2)*255).astype('uint8')).resize((40,40),Image.LANCZOS))/255.;im[y+s+2:y+s+42,x+44:x+84]=t**2.2
Image.fromarray((np.clip(im,0,1)**(1/2.2)*255).astype('uint8')).save(out);print(len(l),[os.path.basename(f)[:-5] for f in l])
