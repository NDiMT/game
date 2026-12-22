# the ending's face laid deeper under the still water: toward the sea's own colour, softened, with a little ripple
import numpy as np
from PIL import Image
from scipy import ndimage as nd
a=np.asarray(Image.open('end_source.jpg').convert('RGB')).astype(np.float32); H,W,_=a.shape
y=np.arange(H)[:,None]; x=np.arange(W)[None,:]
g=np.stack([np.interp(np.arange(H),[0,1150,1700,2300,H],[c0,c0,c1,c2,c3]) for c0,c1,c2,c3 in ((206,176,140,112),(190,176,152,128),(216,212,202,184))],-1)[:,None,:]
dy=(np.sin(x*.004+y*.021)*7+np.sin(y*.011-x*.006)*6); dx=np.sin(y*.017+x*.003)*8
b=np.stack([nd.map_coordinates(nd.gaussian_filter(a[...,c],2.2),[np.clip(y+dy,0,H-1),np.clip(x+dx,0,W-1)],order=1,mode='nearest') for c in range(3)],-1)
k=np.clip((y-1130)/260.,0,1); k=k*k*(3-2*k)
r=np.hypot((x-745)/620.,(y-1800)/760.); deep=.40+.42*np.clip((r-.45)/.65,0,1)
u=b*(1-deep[...,None])+g*deep[...,None]

o=a*(1-k[...,None])+u*k[...,None]
Image.fromarray(np.clip(o,0,255).astype(np.uint8)).save('end.png')
