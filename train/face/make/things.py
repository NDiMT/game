"""Trinkets, ammunition, guns, wagons: one function each, 100 x 100"""
from pen import *
L={}
def pic(f): L[f.__name__]=f; return f
def star(cx,cy,r,r2,n=5,deg=-90): return [(cx+(r if i%2==0 else r2)*math.cos(math.radians(deg+i*180/n)),cy+(r if i%2==0 else r2)*math.sin(math.radians(deg+i*180/n))) for i in range(2*n)]
# ---------------------------------------------------------------- the 16 trinkets
@pic
def loose_spring(p):
    for i in range(5):                                                   # back halves first
        y=78-i*13.5; x=46+i*1.5+(3 if i%2 else -3); p.line([(x-27,y),(x-10,y-12),(x+14,y-13),(x+29,y-6)],8,mix(GREY,NAVY,.35),ink=2.4)
    for i in range(5):
        y=78-i*13.5; x=46+i*1.5+(3 if i%2 else -3); p.line([(x-27,y),(x-14,y+8),(x+12,y+6),(x+27+2,y-6)],9.5,'#c5cbe6',ink=2.8,sh=3)
    p.line([(73,10),(80,6),(88,9)],4,GOLD,ink=2,taper=1); p.line([(82,20),(90,22),(96,19)],4,GOLD,ink=2,taper=1); p.line([(8,88),(5,80),(8,73)],4,GOLD,ink=2,taper=1)
    p.ball(72,24,6,6,RED,sh=3)
@pic
def lucky_ticket(p):
    p.turn(-14); b=[(8,30),(92,26),(93,40),(87,48),(94,56),(94,72),(9,75),(8,62),(14,53),(7,44)]
    p.shape(spline([(x,y,1) for x,y in b]),GOLD,sh=8,hatch=7,lit=5); p.line([(70,31),(71,70)],2.2,INK)
    for i in range(4): p.line([(70.5,33+i*10),(70.5,38+i*10)],3.5,GOLD)
    p.shape(spline([(42,66,1),(24,50),(25,38),(35,35),(42,43,1),(49,35),(60,37),(60,50)]),RED,ink=2.4,sh=5); p.line([(30,43),(33,40)],3.2,'#ffc9b8'); p.back()
@pic
def peppermint(p):
    p.turn(-20)
    for s in (-1,1): p.shape(spline([(50+s*26,50,1),(50+s*46,30,1),(50+s*42,42,1),(50+s*49,50,1),(50+s*42,59,1),(50+s*46,71,1)]),CREAM,sh=6); p.line([(50+s*30,50),(50+s*42,40)],2); p.line([(50+s*30,51),(50+s*42,60)],2)
    m=p.ball(50,50,29,29,CREAM,sh=8,ink=3.2)
    for i in range(6):
        a=i*60; q=[]
        for r,d in ((3,0),(12,14),(21,24),(29.5,30),(29.5,52),(21,48),(12,40),(3,30)): q.append((50+r*math.cos(math.radians(a+d)),50+r*math.sin(math.radians(a+d))))
        p.shape(spline(q),RED,ink=0,sh=0,wob=.2)
    p.shape(oval(50,50,24,24,0,20,15,95)+oval(50,50,28.5,28.5,0,20,15,95)[::-1],mix(RED,NAVY,.5),ink=0,sh=0,a=.45); p.line(oval(50,50,21,21,0,10,195,255),5,'#ffffff'); p.back()
@pic
def horseshoe(p):
    q=spline([(28,10),(13,32),(12,56),(25,80),(50,90),(75,80),(88,56),(87,32),(72,10),(62,15,1),(70,36),(69,55),(61,66),(50,70),(39,66),(31,55),(30,36),(38,15,1)])
    p.shape(q,'#8f9bd0',sh=8,hatch=7,lit=4,ink=3.2)
    for x,y in ((23,34),(23,54),(33,72),(77,34),(77,54),(67,72)): p.ball(x,y,2.8,3.2,None or NAVY,sh=0,ink=0)
    p.eye(41,79.5,4.6,(0,-.3)); p.eye(59,79.5,4.6,(0,-.3)); p.line([(44,90),(50,93),(57,90)],0.1)
    p.line([(40,24),(50,14),(60,24)],0.1); p.shape(star(50,36,15,6.5),GOLD,sh=4,ink=2.6)
@pic
def matchbox(p):
    p.turn(8); p.line([(62,60),(68,30)],6,'#eac08a',ink=2.6,curve=False)
    p.shape(spline([(69,37),(59,30),(60,18),(67,4,1),(70,13),(77,9,1),(80,24),(77,34)]),ORANGE,ink=2.8,sh=5,shade=RED); p.blob([(69,34),(64,28),(69,17),(74,27)],'#ffe98a',ink=0,sh=0)
    p.poly([(14,50),(70,44),(88,54),(32,61)],'#6d3b2a',sh=0); p.poly([(32,61),(88,54),(87,84),(33,92)],RED,sh=8,hatch=7); p.poly([(14,50),(32,61),(33,92),(15,79)],'#a9784c',sh=6); p.line([(20,62),(28,82)],2); p.line([(18,70),(26,87)],2)
    p.poly([(38,66),(82,60),(81,78),(39,85)],CREAM,sh=0,ink=1.8); p.eye(52,73,5,(.2,-.5)); p.eye(67,71,5,(.1,-.5)); p.line([(56,82),(60,79.5),(64,80.5)],2.4)
    p.back()
@pic
def bellows(p):
    p.turn(50,(50,50)); p.line([(50,70),(50,99)],12,BRASS,ink=2.8,w1=7,curve=False,sh=3)
    p.blob([(50,78),(24,64),(8,40),(20,20),(50,15),(80,20),(92,40),(76,64)],'#7a3b5a',sh=8)
    for a in (-1,1):
        for f in (.25,.5,.75): p.line([(50+a*(26+18*f),24+4*f),(50+a*(27+19*f),42),(50+a*(14+17*f),66-6*f)],2.2)
    p.blob([(50,76),(31,58),(25,37),(33,19),(50,14),(67,19),(75,37),(69,58)],'#e39a55',sh=9,hatch=8,lit=4); p.line([(38,16),(33,-4)],9,WOOD,ink=2.8,curve=False); p.line([(62,16),(67,-4)],9,WOOD,ink=2.8,curve=False)
    p.ball(50,42,9,9,RED,sh=3,ink=2.4); p.ball(50,42,3,3,CREAM,sh=0,ink=0); p.back()
    for x,y,r in ((11,79,8),(4,90,6),(17,92,7)): p.ball(x,y,r,r,'#ffffff',sh=3,ink=2.4)
@pic
def ice_tray(p):
    p.poly([(4,52),(68,38),(97,56),(33,74)],'#4f8fc4',sh=0); p.poly([(33,74),(97,56),(92,71),(34,89)],'#3b6fb0',sh=5); p.poly([(4,52),(33,74),(34,89),(9,67)],'#5aa0d6',sh=5)
    for i,(x,y) in enumerate(((23,44),(44,39.5),(65,35),(36,57),(57,52),(78,47))):
        p.poly([(x-9,y),(x+2,y-5),(x+11,y+1),(x,y+6.5)],'#f2fdff',sh=0,ink=2); p.poly([(x-9,y),(x,y+6.5),(x+.5,y+14),(x-7,y+8)],ICE,sh=0,ink=2); p.poly([(x,y+6.5),(x+11,y+1),(x+10,y+9),(x+.5,y+14)],'#6cb8e4',sh=0,ink=2)
    for x,y,r in ((20,20,8),(80,16,9),(50,15,6)):
        for a in (0,60,120): c,d=math.cos(math.radians(a+10))*r,math.sin(math.radians(a+10))*r; p.line([(x-c,y-d),(x+c,y+d)],3,'#ffffff',ink=2.2,curve=False)
        for a in (0,60,120): c,d=math.cos(math.radians(a+10))*r,math.sin(math.radians(a+10))*r; p.line([(x-c,y-d),(x+c,y+d)],3,'#ffffff',curve=False)
@pic
def toffee_hammer(p):
    p.turn(38); p.line([(50,44),(50,97)],10,WOOD,ink=3,curve=False,sh=4)
    p.shape(spline([(14,16,1),(32,12),(66,13),(86,10,1),(90,28),(86,45,1),(66,40),(33,42),(14,40,1),(12,28)]),'#c3cbe8',sh=8,hatch=7,lit=5,ink=3.2); p.line([(70,13),(72,41)],2.4)
    p.blob([(72,7),(92,6),(97,26),(94,42),(97,57),(90,62),(86,50),(79,54),(74,46)],'#b55d1c',sh=6,lit=4,ink=2.8,sun='#f2b263'); p.back()
    p.shape(star(22,76,12,4.5,4,-90),ICE,sh=0,ink=2.2); p.shape(star(40,90,8,3,4,-90),ICE,sh=0,ink=2)
@pic
def doorbell(p):
    p.ball(47,58,38,37,BRASS,sh=10,hatch=7,lit=6,ink=3.2); p.ball(47,58,25,24.5,'#7a3b3e',sh=0,ink=2.4); p.ball(46,55,18,17.5,CREAM,sh=7,ink=2.8); p.ball(41,50,4.5,3.5,'#ffffff',sh=0,ink=0)
    for x,y in ((17,58),(77,58),(47,27.5),(47,88)): p.ball(x,y,2.6,2.6,INK,sh=0,ink=0)
    p.shape([(73,2),(92,1),(82,16),(97,15),(68,47),(76,25),(62,27)],'#ffe94a',sh=4,shade=ORANGE,ink=3)
@pic
def copper_wire(p):
    c='#e0814a'
    p.line([(8,80),(3,55),(18,30),(14,12)],7,c,ink=2.8,sh=2)
    for rx,ry,d,x,y in ((34,24,20,52,57),(31,26,-35,50,55),(35,21,70,52,55),(28,22,0,50,58),(23,17,45,52,56)): 
        qq=[(a*p.k,b*p.k) for a,b in p._hand(p._t(oval(x,y,rx,ry,d,40)),1)]
        for w,col,o in ((12,INK,.8),(6.6,c,0)): ring=Image.new('L',(p.W,p.H)); ImageDraw.Draw(ring).line([(a+o*p.k*.5,b+o*p.k) for a,b in qq+qq[:2]],fill=255,width=int(w*p.k),joint='curve'); p._put(col,ring)
        r2=Image.new('L',(p.W,p.H)); ImageDraw.Draw(r2).line([(a-1.2*p.k,b-1.5*p.k) for a,b in qq[18:34]],fill=255,width=int(2*p.k),joint='curve'); p._put('#ffc08a',r2)
    p.line([(70,78),(84,90),(95,82)],7,c,ink=2.8,sh=2); p.shape([(20,1),(8,9),(15,11),(6,20),(24,11),(16,9)],'#ffe94a',sh=0,ink=2.2); p.shape(star(94,72,8,3.2,4),'#ffe94a',sh=0,ink=2)
@pic
def hot_mitts(p):
    for s,c in ((1,'#3fa59c'),(0,RED)):
        p.turn(14 if s else -10,(50,60),1,(13,-2) if s else (-9,3)); p.blob([(34,82,1),(30,50),(33,26),(48,16),(63,24),(66,46),(75,40),(84,45),(80,60),(66,72),(65,84,1)],c,sh=9,hatch=8,lit=4,ink=3); p.blob([(30,78),(50,75),(69,79),(69,92),(50,95),(31,91)],CREAM,sh=4)
        if not s: p.shape(spline([(49,62,1),(38,51),(40,42),(49,46,1),(58,41),(60,51)]),GOLD,sh=0,ink=2)
        p.back()
    for x,y in ((20,14),(36,6),(84,14)): p.line([(x,y+12),(x+4,y+7),(x-1,y+2),(x+3,y-4)],3.6,ORANGE,ink=1.8,taper=1)
@pic
def tea_cosy(p):
    p.line([(80,66),(96,60),(97,44)],9,BRASS,ink=3,sh=3); p.line([(20,56),(6,58),(7,74),(20,77)],6,BRASS,ink=2.8)
    p.blob([(16,84,1),(13,58),(24,32),(50,21),(76,32),(87,58),(84,84,1),(50,88)],'#d2547c',sh=10,lit=5,ink=3.2)
    z=lambda y,c,a:p.line([(15+a+i*(70-2*a)/8,y+(5 if i%2 else -4)) for i in range(9)],5,c,curve=False)
    z(70,CREAM,0); z(54,GOLD,3); z(41,CREAM,11); p.blob([(14,80),(50,83),(86,80),(87,91),(50,95),(14,91)],'#7b3f8c',sh=3)
    p.ball(50,15,11,10.5,GOLD,sh=4); 
    for a in range(0,360,40): p.line([(50,15),(50+10*math.cos(math.radians(a)),15+10*math.sin(math.radians(a)))],1.6)
@pic
def tennis_racket(p):
    p.turn(40); p.line([(50,62),(50,98)],9,WOOD,ink=3,curve=False); p.line([(50,78),(50,99)],11.5,NAVY,ink=2.6,curve=False)
    p.ball(50,33,29,32,RED,sh=8,ink=3.2); m=p.ball(50,33,21.5,24.5,'#f8eecb',sh=0,ink=2.2)
    for x in range(34,70,7): p.line([(x,33-23*math.sqrt(max(0,1-((x-50)/21)**2))),(x,33+23*math.sqrt(max(0,1-((x-50)/21)**2)))],1.7,'#8a6a5a')
    for y in range(14,56,7): p.line([(50-20.5*math.sqrt(max(0,1-((y-33)/24)**2)),y),(50+20.5*math.sqrt(max(0,1-((y-33)/24)**2)),y)],1.7,'#8a6a5a')
    p.back(); p.ball(20,76,12,12,'#dcec5a',sh=5,ink=2.8); p.line([(10,72),(18,76),(20,87)],2.4,CREAM); p.line([(33,92),(38,84),(40,76)],3.2,INK,taper=1)
@pic
def big_apron(p):
    p.line([(34,20),(36,4),(64,4),(66,20)],6,NAVY,ink=2); p.line([(20,46),(4,52),(6,66)],6,NAVY,ink=2); p.line([(80,46),(96,52),(93,64)],6,NAVY,ink=2)
    p.blob([(32,17,1),(50,21),(68,17,1),(71,38),(84,47,1),(86,76),(80,92),(50,96),(20,92),(14,76),(16,47,1),(29,38)],CREAM,sh=9,hatch=8,ink=3.2)
    p.blob([(25,56,1),(75,56,1),(74,78),(66,84),(34,84),(26,78)],RED,sh=7,ink=2.6); p.line([(50,57),(50,84)],2.2)
    for x,c in ((36,BRASS),(61,BRASS)): p.turn(-8 if x<50 else 10,(x,50)); p.shape(spline([(x-6,58,1),(x-6.5,46),(x,35),(x+6.5,46),(x+6,58,1)]),c,sh=4,ink=2.4); p.line([(x-6,50),(x+6,50)],2); p.back()
    p.line([(28,60),(47,60)],2.4,mix(RED,CREAM,.4)); p.line([(54,60),(72,60)],2.4,mix(RED,CREAM,.4))
@pic
def glue_pot(p):
    p.turn(18,(62,30)); p.line([(62,2),(61,48)],7,WOOD,ink=2.8,curve=False); p.back()
    p.blob([(18,40,1),(16,70),(24,90),(50,95),(76,90),(84,70),(82,40,1)],'#4b76b8',sh=10,hatch=7,lit=4,ink=3.2); p.ball(50,40,34,11,'#35508c',sh=0,ink=3); p.ball(50,41.5,28,7.5,CREAM,sh=0,ink=2)
    p.blob([(20,40),(32,44),(46,47),(48,66),(41,68),(38,57),(33,55),(31,76),(23,76),(22,56)],CREAM,sh=4,ink=2.6); p.blob([(51,44),(57,30),(67,31),(69,44),(62,49)],'#b9713c',sh=4,ink=2.4)
    p.poly([(53,62),(77,59),(77,76),(54,79)],GOLD,sh=0,ink=2); p.line([(59,69.5),(72,68)],3.4); p.line([(65,62.5),(66,75)],3.4)
@pic
def piggy_bank(p):
    p.line([(86,50),(95,44),(92,38),(88,43),(96,48)],3.4,PINK,ink=2)
    for x in (30,62): p.line([(x,74),(x-1,91)],12,mix(PINK,RED,.25),ink=2.8,curve=False)
    p.blob([(17,56),(24,36),(46,26),(72,30),(88,50),(82,72),(60,83),(34,81)],PINK,sh=11,hatch=8,lit=5,ink=3.3); p.shape(spline([(28,37,1),(25,19,1),(43,29,1)]),mix(PINK,RED,.3),sh=3)
    p.blob([(8,52),(20,48),(26,56),(24,68),(12,69),(6,61)],'#f7aab0',sh=4); p.ball(12,59,1.9,3,INK,sh=0,ink=0); p.ball(19,59.5,1.9,3,INK,sh=0,ink=0); p.eye(33,48,5.6,(-.3,0)); p.line([(25,72),(31,75),(37,71)],2.2)
    p.line([(52,35),(68,37.5)],5,INK); p.ball(61,16,13,13,GOLD,sh=5,ink=2.8); p.ball(61,16,7.5,7.5,None or BRASS,sh=0,ink=1.6)
# ---------------------------------------------------------------- what goes into the gun
def _shell(p,tip,body=CREAM,band=BRASS):
    p.blob([(28,92,1),(27,52),(73,52),(72,92,1),(50,96)],body,sh=10,hatch=7,ink=3.2); p.blob([(25,80),(50,84),(75,80),(75,91),(50,96),(25,91)],band,sh=5); p.blob([(26,52),(50,56),(74,52),(74,61),(50,65),(26,61)],band,sh=4)
@pic
def doorknob(p):
    p.blob([(36,70,1),(40,55),(60,55),(64,70,1),(50,73)],BRASS,sh=6); p.ball(50,82,31,12,'#d99a26',sh=5,lit=3); p.ball(50,78,23,7,BRASS,sh=3)
    p.blob([(50,8),(76,16),(83,35),(72,54),(50,60),(28,54),(17,35),(24,16)],BRASS,sh=11,hatch=7,lit=7,ink=3.4); p.ball(50,33,15,15,'#d99a26',sh=0,ink=2); p.ball(50,31,3.6,4,INK,sh=0,ink=0); p.line([(50,32),(50,40)],4); p.line([(27,30),(33,18),(42,13)],5,'#fff6c8',taper=1)
@pic
def hotcoal(p):
    p.shape(spline([(22,62),(14,42),(24,26),(22,10,1),(36,20),(44,3,1),(56,17),(68,8,1),(74,26),(87,24,1),(86,46),(80,66)]),ORANGE,sh=6,shade=RED,ink=3.2); p.blob([(30,56),(26,42),(38,32),(44,20),(56,32),(70,30),(73,48),(66,60)],'#ffd24a',ink=0,sh=0)
    p.shape(straight([(18,62),(30,46),(52,42),(74,48),(85,66),(78,86),(54,94),(26,89)]),'#4a3450',sh=9,shade='#2b1b38',ink=3.2); 
    for q in ([(24,58),(34,68),(30,80)],[(34,68),(50,66),(58,76),(54,90)],[(50,66),(60,54),(58,46)],[(58,76),(74,72),(80,64)]): p.line(q,5.5,'#ff6a1e',curve=False)
    for q in ([(34,68),(50,66),(58,76)],[(50,66),(60,54)]): p.line(q,2.4,'#ffe07a',curve=False)
@pic
def pincushion(p):
    for x,y,a,b,c in ((30,38,20,10,ICE),(50,30,50,4,CREAM),(68,36,80,10,GOLD),(18,54,3,34,CREAM),(82,52,97,32,ICE)): p.line([(x,y),(a,b)],2.6,'#dfe5f5',ink=1.5,curve=False); p.ball(a,b,5.6,5.6,c,sh=2,ink=2.2)
    p.blob([(50,90),(20,86),(8,66),(16,44),(38,34),(62,34),(84,44),(92,66),(80,86)],'#d8406c',sh=11,hatch=7,lit=5,ink=3.3)
    for q in ([(50,38),(32,52),(28,84)],[(50,38),(50,60),(50,89)],[(50,38),(68,52),(72,84)]): p.line(q,2.4)
    p.shape(spline([(50,30,1),(56,38),(68,38,1),(60,45),(63,55,1),(50,49),(37,55,1),(40,45),(32,38,1),(44,38)]),'#3a9a6a',sh=3,ink=2.4)
@pic
def jam(p):
    p.blob([(20,34,1),(15,50),(16,82),(26,94),(74,94),(84,82),(85,50),(80,34,1)],'#c2274f',sh=10,hatch=7,ink=3.3); p.line([(24,50),(23,76)],5,'#ff8d9c',taper=1); p.ball(36,84,4,3,'#7d1038',sh=0,ink=0); p.ball(66,46,3.5,3,'#7d1038',sh=0,ink=0)
    p.poly([(32,54),(76,51),(77,77),(33,80)],CREAM,sh=5,ink=2.3); p.blob([(54,74),(44,66),(45,58),(54,57),(63,57),(65,66)],RED,sh=3,ink=1.8); p.line([(50,57),(54,54),(59,57)],3,'#3a9a6a')
    p.blob([(14,34),(24,25),(18,18),(30,8),(50,5),(70,8),(82,18),(76,25),(87,34),(72,37),(60,33),(50,37),(38,33),(27,38)],'#f4f0dc',sh=6,ink=3)
    for x,y in ((34,15),(50,12),(66,16),(42,24),(59,24),(26,31),(74,31)): p.ball(x,y,3.3,2.6,'#4b86c8',sh=0,ink=0)
    p.line([(21,26),(50,30),(79,26)],3.4,RED,ink=1.4)
@pic
def icepudding(p):
    p.ball(50,86,42,9,CREAM,sh=4,ink=3); p.blob([(18,84,1),(21,58),(28,36),(36,22),(50,18),(64,22),(72,36),(79,58),(82,84,1),(50,88)],ICE,sh=11,shade='#5b9ad6',hatch=8,lit=6,ink=3.3)
    p.blob([(31,34),(36,20),(50,15),(64,20),(70,34),(66,48),(60,38),(53,52),(46,39),(38,46)],'#ffffff',sh=4,ink=2.4); p.ball(51,10,7,7,RED,sh=3,ink=2.4); p.line([(52,4),(58,-2)],2.4)
    p.eye(41,62,6.6,(.1,-.2)); p.eye(60,62,6.6,(-.1,-.2)); p.ball(50.5,75,4,4.6,INK,sh=0,ink=0)
@pic
def thunderjar(p):
    p.blob([(24,26,1),(15,42),(15,82),(25,94),(75,94),(85,82),(85,42),(76,26,1)],'#bfe6e2',sh=8,shade='#6a9cc0',ink=3.3); p.blob([(24,52),(28,38),(42,35),(52,31),(64,36),(76,42),(74,55),(60,60),(40,60)],'#5d4a8c',sh=6,ink=2.4)
    p.shape([(50,54),(64,52),(56,64),(66,63),(42,90),(48,70),(38,71)],'#ffe94a',sh=0,ink=2.5); p.line([(22,46),(22,76)],4.4,'#ffffff',taper=1)
    p.blob([(20,12),(50,8),(80,12),(81,26),(50,30),(19,26)],BRASS,sh=6,hatch=6,ink=3); p.line([(30,13),(30,26)],2); p.line([(70,13),(70,26)],2); p.line([(50,12),(50,28)],2)
# ---------------------------------------------------------------- guns and wagons
def _mount(p): p.blob([(20,70),(50,66),(78,70),(82,86),(50,92),(16,86)],CREAM,sh=6,ink=3); [p.ball(x,80,2,2,INK,sh=0,ink=0) for x in (28,42,56,70)]; p.shape(spline([(34,74,1),(40,46),(58,46),(66,74,1)]),RED,sh=7,ink=2.8)
@pic
def longnose(p):
    _mount(p); p.turn(-24,(48,52)); p.shape(spline([(12,40),(18,66),(40,70,1),(80,62,1),(81,40,1),(40,33,1),(18,34)]),TEAL,sh=9,hatch=7,lit=4,ink=3.3); p.ball(13,51,5,6,BRASS,sh=2)
    for x in (30,52): p.line([(x,34.5),(x+2,69)],6,BRASS,ink=2)
    p.shape(spline([(78,36,1),(92,30),(97,50),(93,72),(78,66,1)]),BRASS,sh=6,ink=3); p.ball(93,51,5.5,17,INK,sh=0,ink=0); p.back(); p.ball(50,66,10,10,BRASS,sh=3); p.ball(50,66,3,3,INK,sh=0,ink=0)
@pic
def widemouth(p):
    _mount(p); p.turn(-22,(48,52)); p.shape(spline([(15,42),(18,62),(34,68),(62,78,1),(64,22,1),(34,33)]),TEAL,sh=10,hatch=7,lit=5,ink=3.3); p.ball(15,51,5,6,BRASS,sh=2); p.line([(36,33),(38,67)],6,BRASS,ink=2)
    p.ball(70,50,17,37,BRASS,sh=8,ink=3.3); p.ball(72,50,11.5,29,INK,sh=0,ink=0); p.line([(62,77),(70,86),(83,74)],7,BRASS,ink=2.6); p.poly([(66,25),(72,24),(70,33)],CREAM,sh=0,ink=1.2); p.poly([(75,25),(80,28),(76,35)],CREAM,sh=0,ink=1.2); p.back(); p.ball(46,68,9,9,BRASS,sh=3); p.ball(46,68,2.8,2.8,INK,sh=0,ink=0)
def _flat(p,c):
    for x in (26,74): p.ball(x,88,10.5,10.5,RED,sh=4,ink=3); p.ball(x,88,4,4,BRASS,sh=0,ink=1.6)
    p.poly([(5,70),(95,69),(95,82),(5,83)],c,sh=5,ink=3.2); p.line([(7,71.5),(93,70.5)],3,mix(c,CREAM,.5))
@pic
def turret(p):
    p.blob([(30,70),(33,58),(67,58),(70,70)],RED,sh=4); _flat(p,'#4d9a5c'); p.ball(50,60,30,7,CREAM,sh=3); p.turn(-14,(50,40)); p.shape(spline([(34,34,1),(74,30,1),(75,52,1),(34,53,1)]),TEAL,sh=6); p.shape(spline([(72,26,1),(84,23),(86,41),(84,58),(73,55,1)]),BRASS,sh=5); p.ball(84,41,3.6,12,INK,sh=0,ink=0); p.back()
    p.ball(42,40,31,8,'#6f4a86',sh=4,ink=3); p.blob([(23,38,1),(24,18),(32,10),(52,10),(60,18),(62,38,1),(42,42)],'#6f4a86',sh=8,hatch=7); p.line([(24,32),(42,36),(61,32)],5,GOLD,ink=1.6)
@pic
def canteen(p):
    p.line([(14,70),(14,26)],6,WOOD,ink=2.6,curve=False); p.line([(86,70),(86,26)],6,WOOD,ink=2.6,curve=False); _flat(p,'#e6a93a'); p.poly([(30,46),(70,46),(71,70),(29,70)],'#55608f',sh=7); p.poly([(37,53),(60,53),(60,65),(37,65)],ORANGE,sh=0,ink=2,wob=.3)
    for x in (36,50,64): p.blob([(x-9,46,1),(x-7,37),(x,34),(x+7,37),(x+9,46,1)],'#e99a4a',sh=4,ink=2.4); p.line([(x,31),(x+3,27),(x,23)],2.4,'#ffffff',taper=1)
    for i in range(6): a=6+i*14.8; b=10+i*13.4; p.shape(spline([(b,8,1),(b+13.4,8,1),(a+14.8,26,1),(a+7.4,33),(a,26,1)]),RED if i%2==0 else CREAM,sh=3,ink=2.4)
@pic
def henhouse(p):
    _flat(p,'#69a04a'); p.shape(spline([(14,70,1),(15,34,1),(85,34,1),(86,70,1)]),'#a8673c',sh=6); p.shape(spline([(4,38,1),(50,4,1),(96,38,1),(88,44,1),(50,16,1),(12,44,1)]),RED,sh=5,ink=3); p.ball(50,58,23,20,'#45264a',sh=0,ink=2.4)
    p.blob([(26,70,1),(28,52),(40,46),(44,32),(56,30),(62,40),(61,50),(74,56),(76,70,1)],'#fbf6ea',sh=7); p.shape(spline([(45,33,1),(44,25),(50,28),(53,22),(57,28),(61,27),(58,35,1)]),RED,sh=0,ink=2.2); p.eye(53,41,4.6,(.3,0)); p.shape([(60,40),(70,44),(60,48)],ORANGE,sh=0,ink=2)
    p.line([(18,70),(50,73),(82,70)],6,GOLD,ink=2)
TRINKETS='loose_spring lucky_ticket peppermint horseshoe matchbox bellows ice_tray toffee_hammer doorbell copper_wire hot_mitts tea_cosy tennis_racket big_apron glue_pot piggy_bank'.split()
AMMO='doorknob hotcoal pincushion jam icepudding thunderjar'.split(); REST='longnose widemouth turret canteen henhouse'.split()
if __name__=='__main__':
    import sys,time; t=time.time(); l=[]; only=sys.argv[2:] or TRINKETS+AMMO+REST; px=int(sys.argv[1]) if len(sys.argv)>1 else 160
    for i,k in enumerate(only): l.append((k,fit(L[k],px,i+3)))
    sheet(l,'/tmp/claude-0/s/055610348836/scratchpad/train/build/FACE/things.png'); print(round(time.time()-t,1))
