import sys, numpy as np, onnxruntime as ort
from PIL import Image
s=ort.InferenceSession(sys.argv[1])
for f in sys.argv[2:]:
    im=Image.open(f).convert('RGB'); W,H=im.size
    x=np.asarray(im.resize((518,924),Image.BICUBIC),np.float32)/255
    x=((x-[0.485,.456,.406])/[.229,.224,.225]).transpose(2,0,1)[None].astype(np.float32)
    d=s.run(None,{s.get_inputs()[0].name:x})[0].squeeze()
    d=(d-d.min())/(d.max()-d.min()); np.save(f.split('/')[-1].replace('.png','.npy'),d)
    Image.fromarray((d*255).astype('uint8')).save(f.split('/')[-1].replace('.png','_d.png')); print(f,d.shape)
