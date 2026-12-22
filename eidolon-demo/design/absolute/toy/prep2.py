import numpy as np, json
from PIL import Image
from scipy import ndimage as nd
D0='/home/user/game/eidolon-demo/design/absolute/'
O='ptoy/'
STONE=dict(A='A_veil_1',B='B2_2',C='C3_1',D='D_final'); LIVE=dict(A='AL_A5',B='AL_B2',C='AL_C1',D='AL_D2')
def load(n,sz): return Image.open(D0+n+'.png').convert('RGB').resize(sz,Image.LANCZOS)
def destreak(a):   # the model's faint horizontal strokes in the haze, off the statue only (mask given)
    return a
yy=np.arange(1376)[:,None].astype(np.float32)
bgD=np.interp(np.arange(1376),[0,300,600,800,900,1000,1100,1200,1300,1376],[.02,.03,.04,.1,.21,.34,.495,.645,.775,.87])[:,None]
masks={}; pl=np.asarray(load('PLATE',(768,1376)),np.float32)
acc=np.zeros_like(pl); wt=np.zeros((1376,768,1),np.float32)
for k,s in STONE.items():
    d=np.load(dict(D_final='D_1').get(s,s)+'.npy'); d=nd.zoom(d,(1376/924,768/518),order=1)
    m=(d>bgD+np.interp(yy,[0,900,1100,1200],[.12,.12,.09,.05]))
    m=nd.binary_opening(m,iterations=1); lab,n=nd.label(m); sz=nd.sum(m,lab,range(1,n+1)); m=lab==(1+int(np.argmax(sz)))
    m[1225:]=False
    g=np.interp(yy,[0,225,330,700,1000,1376],[60,70,230,260,560,680])
    W=g*(d-.68)
    # smooth W within the statue a little, so the waterline is a calm curve
    w=m.astype(np.float32); Ws=nd.gaussian_filter(W*w,9)/np.maximum(nd.gaussian_filter(w,9),1e-3); W=np.where(m,Ws,W)
    print(k,'W range',np.percentile(W[m],[0,1,50,99,100]).round(0)); R=np.clip((W+190)/300*255,0,255); G=nd.gaussian_filter(w,.8)*255
    im=np.stack([R,G,G*0],-1).astype(np.uint8)
    Image.fromarray(im).resize((384,688),Image.BILINEAR).save(O+f'z{k}.png',optimize=True)
    masks[k]=m
    st=np.asarray(load(s,(768,1376)),np.float32); far=~nd.binary_dilation(m,iterations=14)
    if k!='A': far[850:]=False
    else:
        far[830:]&=True; far[960:,:560]=False; far[1180:,:]=False; far[820:1010,:130]=False
    acc+=(st-pl)*far[...,None]; wt+=far[...,None]
    load(s,(1152,2064)).save(O+f's{k}.jpg',quality=86,optimize=True,progressive=True)
    load(LIVE[k],(768,1376)).save(O+f'a{k}.jpg',quality=84,optimize=True,progressive=True)
acc/=np.maximum(wt,1); w1=(wt>0).astype(np.float32)
num=sum(nd.gaussian_filter(acc,(s,s,0))*c for s,c in((40,1),(120,.02))); den=sum(nd.gaussian_filter(w1,(s,s,0))*c for s,c in((40,1),(120,.02)))
pl2=pl+num/np.maximum(den,1e-5)
pl2=nd.gaussian_filter(pl2,(6,3,0))
Image.fromarray(np.clip(pl2,0,255).astype(np.uint8)).resize((384,688),Image.LANCZOS).save(O+'plate.png')
Image.fromarray(np.clip(pl2,0,255).astype(np.uint8)).resize((384,688),Image.LANCZOS).save(O+'plate.jpg',quality=92)
# the islet, sharp: crop (480,120,1096,1224) of 1536x2752 -> in 768 scale x 240..548, y 60..612; keep the top (y 60..250)
isl=Image.open(D0+'ISLET.png').convert('RGB'); iw,ih=isl.size; sc=iw/308
isl.crop((int(60*sc),int(20*sc),int(190*sc),int(175*sc))).save(O+'islet_full.png'); print('islet src',isl.size,sc)
v=Image.new('RGB',(1540,900))
for i,k in enumerate('ABCD'):
    z=Image.open(O+f'z{k}.png'); v.paste(Image.fromarray((np.asarray(z)[...,1])).convert('RGB').resize((300,537)),(305*i,0))
v.paste(Image.open(O+'plate.png').resize((300,537)),(1225,0))
a=Image.open(D0+'A_veil_1.png').convert('RGB').crop((600,160,860,470)).resize((300,357)); v.paste(a,(0,540)); v.paste(Image.open(O+'islet_full.png').resize((300,357)),(310,540))
v.save('prep2.jpg',quality=88)
