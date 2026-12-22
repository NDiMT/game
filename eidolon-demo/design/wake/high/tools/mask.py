import cv2,numpy as np
A=cv2.imread('o/a1.png'); H,W=A.shape[:2]
# the water's line round her, by hand along the foam's inner edge; above it her outline, found by its colours
line=[(150,2020),(215,2075),(300,2090),(380,2130),(470,2160),(560,2225),(680,2285),(780,2330),(860,2345),(1000,2330),(1130,2320),(1230,2275),(1310,2230),(1360,2160)]
poly=np.array(line+[(1370,2070),(1290,1960),(1230,1850),(1225,1500),(1200,1350),(1120,1050),(1000,900),(985,600),(930,430),(800,380),(660,400),(590,520),(540,700),(480,880),(330,1000),(270,1200),(230,1500),(170,1800)],np.int32)
f=np.zeros((H,W),np.uint8); cv2.fillPoly(f,[poly],255); m=np.full((H,W),cv2.GC_BGD,np.uint8); m[cv2.dilate(f,np.ones((61,61),np.uint8))>0]=cv2.GC_PR_BGD; m[f>0]=cv2.GC_PR_FGD; m[cv2.erode(f,np.ones((71,71),np.uint8))>0]=cv2.GC_FGD
s=cv2.resize(A,(W//2,H//2),interpolation=cv2.INTER_AREA); ms=m[::2,::2].copy(); b=np.zeros((1,65)); g=np.zeros((1,65)); cv2.grabCut(s,ms,None,b,g,5,cv2.GC_INIT_WITH_MASK); r=(((ms==1)|(ms==3))*255).astype(np.uint8); r=cv2.resize(r,(W,H),interpolation=cv2.INTER_LINEAR)
n,l,st,_=cv2.connectedComponentsWithStats((r>127).astype(np.uint8)); r=(l==1+np.argmax(st[1:,4])).astype(np.uint8)*255; r=(cv2.GaussianBlur(cv2.morphologyEx(r,cv2.MORPH_CLOSE,np.ones((25,25),np.uint8)),(0,0),4)>127).astype(np.uint8)*255; cv2.imwrite('o/mask0.png',r)
J=A.copy(); c,_=cv2.findContours(r,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(J,c,-1,(0,255,0),5)
for x in range(0,W,200): cv2.putText(J,str(x),(x,60),0,1.4,(0,0,255),3)
for y in range(200,H,200): cv2.putText(J,str(y),(4,y),0,1.4,(255,0,0),3)
cv2.imwrite('o/mask0.jpg',cv2.resize(J,(768,1376)))
