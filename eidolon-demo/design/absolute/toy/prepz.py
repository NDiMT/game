# the height maps again: the statue's own heights carried out past its edge, so no edge reads as deep water
import numpy as np
from PIL import Image
from scipy import ndimage as nd
yy=np.arange(1376)[:,None].astype(np.float32)
bgD=np.interp(np.arange(1376),[0,300,600,800,900,1000,1100,1200,1300,1376],[.02,.03,.04,.1,.21,.34,.495,.645,.775,.87])[:,None]
for k,s in dict(A='A_veil_1',B='B2_2',C='C3_1',D='D_1').items():
    d=np.load(s+'.npy'); d=nd.zoom(d,(1376/924,768/518),order=1)
    m=(d>bgD+np.interp(yy,[0,900,1100,1200],[.12,.12,.09,.05]))
    m=nd.binary_opening(m,iterations=1); lab,n=nd.label(m); sz=nd.sum(m,lab,range(1,n+1)); m=lab==(1+int(np.argmax(sz))); m[1225:]=False
    W=np.interp(yy,[0,225,330,700,1000,1376],[60,70,230,260,560,680])*(d-.68)
    core=nd.binary_erosion(m,iterations=5)|(m&(yy<240)&nd.binary_erosion(m,iterations=1))   # (the depth's own edge is soft: read it a little inside)
    i=nd.distance_transform_edt(~core,return_distances=False,return_indices=True); W=W[i[0],i[1]]
    Ws=nd.gaussian_filter(W,7)
    R=np.clip((Ws+190)/300*255,0,255); G=nd.gaussian_filter(m.astype(np.float32),.8)*255
    Image.fromarray(np.stack([R,G,G*0],-1).astype(np.uint8)).resize((384,688),Image.BILINEAR).save(f'ptoy/z{k}.png',optimize=True)
