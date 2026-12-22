# image -> 3D with the open TripoSG weights (MIT), on the processor alone: slow, but nothing is spent
import sys, os, time, types, json, numpy as np, torch
m=types.ModuleType('torch_cluster'); m.fps=None; sys.modules['torch_cluster']=m
T=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,T+'/code')
from PIL import Image
img,out,steps,seed=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); cfg=float(sys.argv[5]) if len(sys.argv)>5 else 7.0
torch.set_num_threads(4); torch.set_grad_enabled(False)
dt=torch.bfloat16 if os.environ.get('BF16')=='1' else torch.float32
from transformers import Dinov2Model, BitImageProcessor
fe=BitImageProcessor.from_pretrained(T+'/w/feature_extractor_dinov2'); enc=Dinov2Model.from_pretrained(T+'/w/image_encoder_dinov2')
im=Image.open(img).convert('RGB'); px=fe(im,return_tensors='pt').pixel_values; emb=enc(px).last_hidden_state; del enc; print('embedded',tuple(px.shape),tuple(emb.shape),flush=True)
from midi.models.transformers.triposg_transformer import TripoSGDiTModel
from midi.schedulers.scheduling_rectified_flow import RectifiedFlowScheduler
tr=TripoSGDiTModel.from_pretrained(T+'/w/transformer',torch_dtype=dt).eval(); sch=RectifiedFlowScheduler.from_pretrained(T+'/w/scheduler')
g=torch.Generator().manual_seed(seed); lat=torch.randn((1,tr.config.width if hasattr(tr.config,'width') else 2048,tr.config.in_channels),generator=g)
sch.set_timesteps(steps); e2=torch.cat([torch.zeros_like(emb),emb]).to(dt); t0=time.time()
for i,t in enumerate(sch.timesteps):
    n=tr(torch.cat([lat]*2).to(dt),t.expand(2),encoder_hidden_states=e2,return_dict=False)[0].float(); u,c=n.chunk(2); lat=sch.step(u+cfg*(c-u),t,lat,return_dict=False)[0]
    print(f'step {i+1}/{steps} {time.time()-t0:.0f}s',flush=True)
del tr; torch.save(lat,out+'.pt')
