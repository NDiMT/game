import sys, json, numpy as np, trimesh
from PIL import Image
from scipy import ndimage as nd
ply, img, out = sys.argv[1:4]
m=trimesh.load(ply,process=False); lo,hi=m.bounds
x=np.asarray(Image.open(img).convert('RGB')).astype(np.float32); g=x[...,1]-np.maximum(x[...,0],x[...,2]); a=g<45; lab,n=nd.label(a); a=lab==1+int(np.argmax(nd.sum(a,lab,range(1,n+1)))); ys,xs=np.where(a); H,W=a.shape
json.dump(dict(x0=xs.min()/W,x1=(xs.max()+1)/W,y0=ys.min()/H,y1=(ys.max()+1)/H,mx0=float(lo[0]),mx1=float(hi[0]),my0=float(lo[1]),my1=float(hi[1]),K=(float(sys.argv[4])/(hi[0]-lo[0]) if len(sys.argv)>4 else 40.0/(hi[1]-lo[1]))),open(out+'.json','w'))
core=nd.binary_erosion(a,iterations=5); i=nd.distance_transform_edt(~core,return_distances=False,return_indices=True); c=x[i[0],i[1]]; c[...,1]=np.minimum(c[...,1],np.maximum(c[...,0],c[...,2])); 
Image.fromarray(c.clip(0,255).astype(np.uint8)).resize((1024,1024),Image.LANCZOS).save(out+'.jpg',quality=90); print(open(out+'.json').read())
