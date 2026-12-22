# the arm cut out of the painting: a hand-laid outline, made exact by the picture's own edges
import cv2, numpy as np
from PIL import Image
a=cv2.imread('r/whole_a1.png'); H,W=a.shape[:2]
poly=np.array([(330,850),(400,815),(470,830),(520,900),(545,1050),(540,1250),(535,1400),(640,1420),(760,1470),(860,1500),(940,1492),(1010,1490),(1130,1510),(1135,1550),(1110,1575),(1160,1580),(1195,1560),(1205,1510),(1240,1495),(1275,1510),(1270,1570),(1230,1610),(1140,1645),(1050,1640),(930,1615),(760,1615),(600,1605),(470,1570),(400,1500),(350,1350),(300,1150),(295,1000)],np.int32)
m=np.full((H,W),cv2.GC_BGD,np.uint8); f=np.zeros((H,W),np.uint8); cv2.fillPoly(f,[poly],255)
out=cv2.dilate(f,np.ones((45,45),np.uint8)); inn=cv2.erode(f,np.ones((41,41),np.uint8))
m[out>0]=cv2.GC_PR_BGD; m[f>0]=cv2.GC_PR_FGD; m[inn>0]=cv2.GC_FGD
B=lambda *p,w=9: cv2.polylines(m,[np.array(p,np.int32)],False,cv2.GC_BGD,w)
B((284,960),(284,1060),(292,1180),(312,1290),(345,1400),w=16); B((530,1010),(533,1090),(540,1180),(548,1260),(550,1380),w=14); B((507,890),(522,950),(530,1010),w=12)
B((990,1642),(1060,1660),(1150,1672),w=16); B((1132,1548),(1128,1572),w=9); B((930,1636),(990,1642),w=12); B((600,1628),(760,1636),(930,1636),w=12)
x0,y0,x1,y1=230,760,1350,1720
s=a[y0:y1,x0:x1]; mm=m[y0:y1,x0:x1].copy(); bg=np.zeros((1,65)); fg=np.zeros((1,65))
cv2.grabCut(s,mm,None,bg,fg,6,cv2.GC_INIT_WITH_MASK)
r=((mm==1)|(mm==3)).astype(np.uint8)*255
n,l,st,_=cv2.connectedComponentsWithStats(r); k=1+np.argmax(st[1:,4]); r=(l==k).astype(np.uint8)*255
M=np.zeros((H,W),np.uint8); M[y0:y1,x0:x1]=r; for p in ([(516,1000),(520,1090),(530,1190),(600,1190),(600,980)],[(940,1612),(1010,1622),(1080,1634),(1130,1634),(1180,1622),(1240,1604),(1240,1700),(940,1700)],[(505,880),(520,960),(516,1000),(600,1000),(600,880)]): cv2.fillPoly(M,[np.array(p,np.int32)],0)
M=(cv2.GaussianBlur(M,(0,0),2.2)>140).astype(np.uint8)*255
cv2.imwrite('r/arm_mask0.png',M)
for n in ('whole_a1','whole_s'):
    q=cv2.imread(f'r/{n}.png').astype(float); al=(cv2.GaussianBlur(M,(0,0),1.5)/255.)[...,None]; g=np.array([0,200,0.]); c=(q*al+g*(1-al))[760:1720,230:1350]; cv2.imwrite(f'r/cut_{n}.jpg',c)
