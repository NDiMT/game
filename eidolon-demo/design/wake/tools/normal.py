# fine relief of a painting: its surface normals, by the open Lotus weights (Apache-2.0), on the processor
import sys,time,numpy as np,torch
from PIL import Image
torch.set_grad_enabled(False); torch.set_num_threads(int(sys.argv[1]))
from diffusers import UNet2DConditionModel,AutoencoderKL,DDIMScheduler
from transformers import CLIPTextModel,CLIPTokenizer
import os
if not os.path.exists('empty.pt'):
    tk=CLIPTokenizer.from_pretrained('w/tokenizer'); te=CLIPTextModel.from_pretrained('w/text_encoder',torch_dtype=torch.float32); ids=tk('',padding='do_not_pad',max_length=tk.model_max_length,truncation=True,return_tensors='pt').input_ids; torch.save(te(ids)[0],'empty.pt'); del te
pe=torch.load('empty.pt').float()
un=UNet2DConditionModel.from_pretrained('w/unet',torch_dtype=torch.bfloat16).eval(); vae=AutoencoderKL.from_pretrained('w/vae').eval(); sc=DDIMScheduler.from_pretrained('w/scheduler'); sf=vae.config.scaling_factor; print('in',un.config.in_channels,un.config.class_embed_type,flush=True)
te=torch.tensor([[1.,0.]]); te=torch.cat([torch.sin(te),torch.cos(te)],-1)
def run(im,seed=0):
    x=torch.from_numpy(np.asarray(im).astype(np.float32)/127.5-1).permute(2,0,1)[None]; z=vae.encode(x).latent_dist.mode()*sf; g=torch.Generator().manual_seed(seed); n=torch.randn(z.shape,generator=g)
    i=torch.cat([z,n],1) if un.config.in_channels==8 else z; t=torch.tensor([999]); o=un(i.bfloat16(),t,encoder_hidden_states=pe.bfloat16(),class_labels=te.bfloat16()).sample.float()
    d=vae.decode(o/sf).sample[0].permute(1,2,0).numpy(); return d/np.maximum(np.linalg.norm(d,axis=-1,keepdims=True),1e-4)
for a in sys.argv[2:]:                      # picture:out:width[:x0,y0,x1,y1]
    p=a.split(':'); im=Image.open(p[0]).convert('RGB'); t=time.time()
    if len(p)>3: im=im.crop([int(v) for v in p[3].split(',')])
    w=int(p[2]); h=round(im.height*w/im.width/64)*64; d=run(im.resize((w,h),Image.LANCZOS)); np.save(p[1]+'.npy',d.astype(np.float16)); Image.fromarray(((d+1)*127.5).clip(0,255).astype(np.uint8)).save(p[1]+'.jpg',quality=92); print(p[1],d.shape,round(time.time()-t),flush=True)
