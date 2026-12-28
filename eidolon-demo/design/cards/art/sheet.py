from PIL import Image,ImageFilter
import numpy as np
F=['kneel','headless','unfin','head','gorgon','colossus','lamp','bells'];cw,g=504,24;ch=int(cw*1039/744);w=2*cw+3*g;h=4*ch+5*g
yy,xx=np.mgrid[0:h,0:w];b=np.array([34,28,54])[None,None]*(1.25-.5*(yy/h))[...,None];W=Image.fromarray(b.astype('uint8'))
for i,f in enumerate(F):
    c=Image.open(f'c/{f}.png').resize((cw,ch),Image.LANCZOS);x=g+(i%2)*(cw+g);y=g+(i//2)*(ch+g);s=Image.new('L',(w,h),0);s.paste(c.split()[3],(x,y+8));W.paste(Image.new('RGB',(w,h),(8,5,16)),(0,0),s.filter(ImageFilter.GaussianBlur(10)).point(lambda v:int(v*.7)));W.paste(c,(x,y),c)
W.save('../cards_sheet.jpg',quality=91);print(W.size)
