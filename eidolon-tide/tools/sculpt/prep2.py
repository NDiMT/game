import numpy as np, json
from PIL import Image
from scipy import ndimage as nd
from prepimg_f import square
S='/tmp/claude-0/-home-user-game/9db9e6f7-f322-58a8-a673-ecffb8a05976/scratchpad/absolute/'
def key(p):
    x=np.asarray(Image.open(p).convert('RGB')).astype(np.float32); g=x[...,1]-np.maximum(x[...,0],x[...,2]); a=1-np.clip((g-12)/60,0,1); lab,n=nd.label(a>.5); m=lab==1+int(np.argmax(nd.sum(a>.5,lab,range(1,n+1)))); a=a*nd.binary_dilation(m,iterations=2); x[...,1]=np.minimum(x[...,1],np.maximum(x[...,0],x[...,2])+2); return x,a
x,a=key(S+'v2/ref2_3.png'); print(a.shape); J={}
J['body']=square(x,a,'body.png'); H=a.shape[0]; k=H/650
b=np.zeros_like(a); y1=int(322*k); b[:y1]=a[:y1]; J['bust']=square(x,b,'bust.png'); J['size']=H
json.dump(J,open('crops.json','w')); print(J)
v=Image.new('RGB',(1208,600)); v.paste(Image.open('body.png').resize((600,600)),(0,0)); v.paste(Image.open('bust.png').resize((600,600)),(608,0)); v.save('in2.jpg')
