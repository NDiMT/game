#!/usr/bin/env python3
# tools/sheet.py out.png columns a.png b.png ...   puts pictures side by side
import sys
from PIL import Image
o,c=sys.argv[1],int(sys.argv[2]);I=[Image.open(f).convert("RGB") for f in sys.argv[3:]]
w=max(i.width for i in I);h=max(i.height for i in I);r=-(-len(I)//c);S=Image.new("RGB",(c*w+(c-1)*8,r*h+(r-1)*8),(90,30,110))
for k,i in enumerate(I):S.paste(i,(k%c*(w+8),k//c*(h+8)))
S.save(o)
