"""What hands do, what is on the glass, what lies on the map, and the parts pages are made of"""
from things import *
from letters import letter
V={}
def pic(f): V[f.__name__]=f; return f
def arrow(p,a,b,w=9,head=15,col='#ffffff',ink=3):
    dx,dy=b[0]-a[0],b[1]-a[1]; z=math.hypot(dx,dy); dx/=z;dy/=z; n=(-dy,dx); c=(b[0]-dx*head,b[1]-dy*head); h=w*.5
    p.shape(straight([(a[0]+n[0]*h,a[1]+n[1]*h),(c[0]+n[0]*h,c[1]+n[1]*h),(c[0]+n[0]*head*.8,c[1]+n[1]*head*.8),b,(c[0]-n[0]*head*.8,c[1]-n[1]*head*.8),(c[0]-n[0]*h,c[1]-n[1]*h),(a[0]-n[0]*h,a[1]-n[1]*h)],n=3),col,ink=ink,sh=0)
def shell_(p,x,y,k=1,deg=0):
    p.turn(deg,(50,50),k,(x-50,y-50)); p.blob([(31,84,1),(31,38),(36,20),(50,4),(64,20),(69,38),(69,84,1),(50,88)],RED,sh=8,ink=3.2/k,lit=5); p.blob([(30,46),(50,49),(70,46),(70,84,1),(50,88),(30,84,1)],CREAM,sh=7,ink=2.4/k); p.blob([(27,78),(50,82),(73,78),(73,92),(50,96),(27,92)],BRASS,sh=4,ink=2.8/k); p.back()
def spade(p,x,y,k=1,deg=0,coal=False):
    p.turn(deg,(50,50),k,(x-50,y-50)); p.line([(50,8),(50,60)],8,WOOD,ink=3,curve=False,sh=2); p.line([(37,7),(63,7)],8.5,WOOD,ink=3,curve=False)
    p.shape(spline([(34,54,1),(66,54,1),(70,66),(64,86),(50,97),(36,86),(30,66)]),'#9fabd8',sh=8,lit=4,hatch=7,ink=3.2); p.line([(50,58),(50,72)],3.4,'#6f79ab'); p.back()
@pic
def v_take(p): shell_(p,40,56,.86,-8); p.blob([(98,46),(78,42),(62,50),(50,48),(47,55),(56,60),(48,63),(47,70),(56,71),(50,76),(53,82),(64,80),(80,82),(99,74)],'#fff6e2',sh=5,ink=3); p.line([(57,60),(68,60)],2.2); p.line([(57,70.5),(68,70)],2.2); arrow(p,(18,46),(18,8),9,16,GOLD)
@pic
def v_load(p):
    p.ball(50,76,42,19,BRASS,sh=7,ink=3.3); p.ball(50,73,31,12,INK,sh=0,ink=2); shell_(p,50,36,.74,180); p.shape(oval(50,73,31.5,12.5,0,20,8,172)+[(20,92),(80,92)][::-1],BRASS,sh=5,ink=0); p.line(oval(50,73,31,12,0,14,8,172),2.6); arrow(p,(90,20),(90,54),8,14,GOLD); arrow(p,(10,20),(10,54),8,14,GOLD)
@pic
def v_aim(p):
    ring=oval(50,50,34,34,0,40); 
    for w,c in ((15,INK),(8.5,CREAM)): m=Image.new('L',(p.W,p.H)); q=[(a*p.k,b*p.k) for a,b in p._hand(p._t(ring),.8)]; ImageDraw.Draw(m).line(q+q[:2],fill=255,width=int(w*p.k),joint='curve'); p._put(c,m)
    for a in range(0,360,90): c,s=math.cos(math.radians(a)),math.sin(math.radians(a)); p.line([(50+c*19,50+s*19),(50+c*49,50+s*49)],8,RED,ink=3,curve=False)
    p.ball(50,50,5.5,5.5,RED,sh=0,ink=2.6)
@pic
def v_bang(p): p.shape(star(50,50,50,25,10,8),RED,sh=0,ink=3.4); p.shape(star(50,50,38,18,10,8),GOLD,sh=0,ink=0); p.shape(star(50,50,24,11,10,8),'#fff8d8',sh=0,ink=0)
@pic
def v_lift(p): p.turn(0,(50,62),.8); longnose(p); p.back(); arrow(p,(20,38),(20,2),10,17,GOLD); arrow(p,(80,24),(80,-6),10,17,GOLD)
@pic
def v_set(p): p.turn(0,(50,70),.8); longnose(p); p.back(); arrow(p,(34,-6),(34,28),11,18,GOLD)
@pic
def v_coal(p):
    spade(p,42,46,1.0,128); 
    for x,y,r in ((70,52,13),(84,62,11),(64,66,12),(78,74,12)): p.shape(straight([(x-r,y+2),(x-r*.4,y-r),(x+r*.7,y-r*.7),(x+r,y+r*.3),(x+r*.2,y+r),(x-r*.7,y+r*.7)]),'#463457',sh=4,shade='#231531',ink=2.8); p.line([(x-r*.4,y-r*.5),(x+r*.2,y-r*.5)],2.4,'#8f86b0')
@pic
def v_mend(p):
    p.turn(-20); p.poly([(4,66),(96,62),(97,84),(5,88)],WOOD,sh=6,hatch=7); p.ball(18,76,2.6,2.6,INK,sh=0,ink=0); p.line([(64,62),(63,42)],4,GREY,ink=2.2,curve=False); p.line([(56,42),(71,42)],5,GREY,ink=2.2,curve=False); p.back()
    p.turn(30,(60,30)); p.line([(62,28),(62,80)],8.5,WOOD,ink=3,curve=False); p.shape(spline([(36,8,1),(74,8,1),(88,16),(90,30,1),(74,30,1),(36,32,1)]),'#aab4de',sh=7,lit=4,ink=3.2); p.back()
@pic
def v_wind(p):
    p.line([(50,54),(50,98)],13,BRASS,ink=3.2,curve=False,sh=4)
    for s in (-1,1): p.ball(50+s*24,34,24,22,BRASS,sh=7,ink=3.3,lit=4 if s<0 else 0); p.ball(50+s*25,34,11,10,'#8a5a1c',sh=0,ink=2.6)
    p.ball(50,42,10,13,BRASS,sh=3,ink=2.8); p.line([(50,80),(64,80)],6,BRASS,ink=2.6,curve=False); p.line([(50,92),(64,92)],6,BRASS,ink=2.6,curve=False)
@pic
def v_whack(p): p.shape(star(70,68,32,14,8,10),GOLD,sh=0,ink=3.2); p.shape(star(70,68,18,8,8,30),'#fff8d8',sh=0,ink=0); p.turn(-48,(50,50)); p.line([(50,-2),(50,64)],8.5,WOOD,ink=3,curve=False); p.shape(spline([(30,50,1),(72,50,1),(75,72,1),(28,72,1)]),'#aab4de',sh=6,lit=4,ink=3.2); p.back()
@pic
def v_unhook(p):
    for s,x,y,d in ((-1,24,62,-35),(1,76,38,-35)):
        ring=oval(x,y,23,14,d,34)
        for w,c in ((16,INK),(9,'#aab4de')): m=Image.new('L',(p.W,p.H)); q=[(a*p.k,b*p.k) for a,b in p._hand(p._t(ring),.8)]; ImageDraw.Draw(m).line(q+q[:2],fill=255,width=int(w*p.k*.72),joint='curve'); p._put(c,m)
    for q in ([(44,30),(36,14)],[(52,26),(54,8)],[(56,72),(62,90)],[(48,74),(44,92)]): p.line(q,6,GOLD,ink=2.6,curve=False)
@pic
def v_hook(p):
    p.line([(4,96),(46,52)],9,WOOD,ink=3,curve=False); p.line([(46,52),(56,40),(78,38),(88,22),(76,6),(58,12)],10,'#aab4de',ink=3.2,w1=5); p.line([(40,58),(52,46)],11,BRASS,ink=2.8,curve=False); p.turn(8,(76,76)); p.poly([(58,62),(94,60),(95,94),(59,96)],WOOD,sh=6,hatch=7); p.line([(60,64),(94,93)],4,'#8a4f35',curve=False); p.back()
@pic
def v_haul(p):
    for i in range(8):
        a,b=i*45-22,i*45+23; q=oval(50,52,44,43,0,10,a,b)+oval(50,52,20,19.5,0,10,a,b)[::-1]; p.shape(q,RED if i%2 else CREAM,sh=5,ink=2.6)
    p.line(oval(50,52,44,43,0,40,0,358),4); p.line(oval(50,52,20,19.5,0,30,0,357),3.4); p.line([(66,10),(84,2),(98,10)],5,GOLD,ink=2.6)
@pic
def v_shovel(p): spade(p,50,50,1.06,-42)
@pic
def v_go(p):
    p.blob([(32,28,1),(60,26),(76,38),(78,58),(64,74),(44,74),(30,60)],BRASS,sh=8,lit=5,hatch=7,ink=3.3); p.shape(spline([(34,27,1),(2,24,1),(2,46,1),(32,50,1)]),BRASS,sh=5,ink=3.2); p.poly([(36,26),(48,26),(46,38),(38,38)],INK,sh=0,ink=0); p.ball(56,53,11,11,'#8a5a1c',sh=0,ink=2.6); p.ball(53,50,4,4,RED,sh=0,ink=1.6)
    for q in ([(38,16),(34,2)],[(52,14),(56,0)],[(66,20),(78,8)]): p.line(q,6,'#ffffff',ink=2.6,curve=False)
@pic
def v_swap(p):
    p.blob([(28,64),(28,44),(36,34),(50,30),(64,34),(72,44),(72,64),(50,70)],RED,sh=7,ink=3.2,lit=4); p.blob([(18,64),(50,56),(82,64),(76,74),(50,68),(24,74)],'#8f2433',sh=0,ink=3)
    p.line([(10,44),(14,20),(36,8)],7,'#ffffff',ink=2.8); p.shape([(34,-4),(52,6),(36,19)],'#ffffff',sh=0,ink=2.8); p.line([(90,56),(88,82),(64,94)],7,'#ffffff',ink=2.8); p.shape([(66,106),(48,96),(64,82)],'#ffffff',sh=0,ink=2.8)
@pic
def v_eat(p):
    p.blob([(8,70),(10,48),(28,32),(50,28),(72,32),(90,48),(92,70),(70,80),(30,80)],'#e9993f',sh=10,hatch=7,lit=6,ink=3.3)
    for x in (32,50,68): p.line([(x-4,40),(x+4,52)],3.4,'#a85a24')
    for x in (34,52,68): p.line([(x,22),(x+5,14),(x-2,7),(x+3,-2)],4,'#ffffff',ink=1.8,taper=1)
@pic
def v_pass(p): shell_(p,34,48,.7,-20); arrow(p,(56,42),(98,42),11,19,GOLD); p.blob([(20,98),(16,84),(30,76),(56,78),(70,72),(74,78),(60,90),(44,98)],'#fff6e2',sh=4,ink=3)
@pic
def v_buy(p): coin(p); p.blob([(4,92),(6,74),(24,66),(52,72),(74,62),(84,68),(66,84),(44,96)],'#fff6e2',sh=5,ink=3)
@pic
def coin(p): p.ball(50,42,38,38,BRASS,sh=7,ink=3.6,lit=5); p.ball(50,42,26,26,GOLD,sh=0,ink=2.2); p.shape(star(50,42,17,8),'#fff0a8',sh=0,ink=2)
@pic
def cog(p):
    q=[]; 
    for i in range(8):
        for a,r in ((-13,36),(-9,48),(9,48),(13,36)): b=math.radians(i*45+a); q.append((50+r*math.cos(b),50+r*math.sin(b)))
    p.shape(straight(q,n=3),'#aab4de',sh=8,lit=4,ink=3.4); p.ball(50,50,14,14,INK,sh=0,ink=2); p.ball(50,50,24,24,None or '#8f9bd0',sh=0,ink=1.6); p.ball(50,50,11,11,INK,sh=0,ink=1.6)
H=[(50,90,1),(14,58),(6,34),(20,14),(38,14),(50,28,1),(62,14),(80,14),(94,34),(86,58)]
@pic
def heart(p): p.shape(spline(H),RED,sh=9,ink=5,wob=.5); p.line([(20,36),(24,26),(33,23)],7,'#ffd2c0',taper=1)
@pic
def heart0(p): p.shape(spline(H),'#54466e',sh=0,ink=5,wob=.5)
@pic
def engine(p):
    for x,r in ((26,12),(50,12),(76,10)): p.ball(x,86,r,r,NAVY,sh=3,ink=3); p.ball(x,86,r*.4,r*.4,BRASS,sh=0,ink=0)
    p.poly([(6,24),(36,22),(36,78),(8,78)],RED,sh=5,hatch=7); p.poly([(13,32),(29,31),(29,50),(13,51)],'#ffe98a',sh=0,ink=2.4); p.poly([(1,14),(42,11),(42,24),(2,26)],NAVY,sh=3)
    p.blob([(34,38,1),(80,38),(92,56),(80,78,1),(34,78,1)],RED,sh=8,lit=4); p.line([(52,39),(52,78)],5.5,BRASS,ink=2); p.line([(70,39),(70,78)],5.5,BRASS,ink=2); p.poly([(64,38),(80,38),(84,8),(60,8)],NAVY,sh=4); p.blob([(54,10),(72,2),(90,10),(86,16),(58,16)],RED,sh=0,ink=3); p.shape([(86,76),(103,92),(80,92)],BRASS,sh=3)
@pic
def pause(p): p.line([(33,18),(32,84)],19,INK,ink=0,curve=False); p.line([(67,17),(68,83)],19,INK,ink=0,curve=False)
@pic
def play(p): p.shape(spline([(26,12,1),(86,48,1),(27,88,1)]),INK,sh=0,ink=3)
@pic
def door(p): p.poly([(14,6),(60,4),(60,96),(14,94)],WOOD,sh=6,hatch=7); p.ball(49,52,4,4,BRASS,sh=0,ink=2); arrow(p,(58,50),(104,50),13,21,GOLD)
@pic
def horn(p): p.shape(spline([(4,38,1),(24,36,1),(56,12,1),(58,88,1),(24,64,1),(4,62,1)]),BRASS,sh=8,lit=4,ink=3.4); p.ball(58,50,8,38,'#8a5a1c',sh=0,ink=3)
def waves(p,n):
    for i in range(n): r=18+i*15; p.line(oval(62,50,r,r*1.1,0,10,-42,42),7,INK)
@pic
def sound0(p): p.turn(0,(0,50),.86); horn(p); p.back(); p.line([(66,32),(98,68)],9,RED,ink=3,curve=False); p.line([(98,32),(66,68)],9,RED,ink=3,curve=False)
@pic
def sound1(p): p.turn(0,(0,50),.86); horn(p); waves(p,1); p.back()
@pic
def sound2(p): p.turn(0,(0,50),.86); horn(p); waves(p,2); p.back()
@pic
def sound3(p): p.turn(0,(0,50),.86); horn(p); waves(p,3); p.back()
@pic
def note(p): p.line([(36,78),(36,20),(80,10),(80,68)],8,INK,curve=False); p.line([(36,26),(80,16)],13,INK,curve=False); p.ball(26,80,15,11.5,RED,deg=-15,sh=3,ink=3.2); p.ball(70,70,15,11.5,RED,deg=-15,sh=3,ink=3.2)
@pic
def shake(p):
    p.turn(-12); p.poly([(30,10),(70,10),(70,90),(30,90)],NAVY,sh=5); p.poly([(36,20),(64,20),(64,76),(36,76)],ICE,sh=0,ink=2); p.ball(50,83,3,3,CREAM,sh=0,ink=0); p.back()
    for q in ([(14,26),(6,40),(14,54)],[(86,44),(94,58),(86,72)]): p.line(q,6,ORANGE,ink=2.4,curve=False)
@pic
def calm(p): p.poly([(30,10),(70,10),(70,90),(30,90)],NAVY,sh=5); p.poly([(36,20),(64,20),(64,76),(36,76)],ICE,sh=0,ink=2); p.ball(50,83,3,3,CREAM,sh=0,ink=0)
@pic
def back(p): arrow(p,(92,50),(12,50),20,36,CREAM,3.2)
@pic
def cross(p): p.line([(18,18),(82,82)],15,RED,ink=3.6,curve=False); p.line([(82,18),(18,82)],15,RED,ink=3.6,curve=False)
@pic
def tick(p): p.line([(10,52),(36,82),(90,14)],15,'#8fd24a',ink=3.8,curve=False)
@pic
def key(p):
    for w,c in ((21,INK),(13,BRASS)): m=Image.new('L',(p.W,p.H)); q=[(a*p.k,b*p.k) for a,b in p._t(oval(28,34,18,18,0,30))]; ImageDraw.Draw(m).line(q+q[:2],fill=255,width=int(w*p.k*.72),joint='curve'); p._put(c,m)
    p.line([(42,46),(92,92)],10,BRASS,ink=3,curve=False); p.line([(72,72),(84,60)],9,BRASS,ink=3,curve=False); p.line([(86,86),(96,76)],9,BRASS,ink=3,curve=False)
@pic
def one(p): p.turn(0,(50,50),.8); from folk import F; F['gaskell'](p); p.back()
@pic
def chute(p): p.poly([(6,18),(34,10),(92,68),(70,90)],'#8f9bd0',sh=8,hatch=7); [p.shape(straight([(x-8,y),(x,y-9),(x+9,y-3),(x+5,y+8),(x-6,y+8)]),'#463457',sh=3,ink=2.6) for x,y in ((34,34),(54,52),(70,72))]
@pic
def plates(p): p.poly([(10,12),(88,8),(92,88),(12,92)],'#9fabd8',sh=9,hatch=7,lit=5); p.line([(50,11),(51,89)],3); [p.ball(x,y,4.4,4.4,BRASS,sh=0,ink=2) for x in (20,40,61,80) for y in (21,79)]
@pic
def belly(p): p.ball(50,54,44,38,'#d9884a',sh=11,hatch=7,lit=6,ink=3.4,sun='#ffd3a0'); [p.ball(50+36*math.cos(math.radians(a)),54+30*math.sin(math.radians(a)),3.6,3.6,BRASS,sh=0,ink=1.8) for a in range(0,360,40)]; p.line([(28,44),(50,38),(72,44)],6,INK)
@pic
def bowtie(p): p.shape(spline([(50,50,1),(12,22,1),(6,50),(12,80,1)]),RED,sh=7,hatch=7,ink=3.4); p.shape(spline([(50,50,1),(88,22,1),(94,50),(88,80,1)]),RED,sh=7,hatch=7,ink=3.4); p.ball(50,51,11,13,'#c02f2a',sh=4,ink=3.2); [p.ball(x,y,3.4,3.4,CREAM,sh=0,ink=0) for x,y in ((20,42),(28,60),(78,42),(72,60))]
@pic
def lunch(p): p.poly([(10,38),(90,34),(92,88),(12,92)],WOOD,sh=8,hatch=7); p.line([(50,36),(51,90)],10,RED,ink=2.4,curve=False); p.shape(spline([(50,36,1),(26,10),(18,30)]),RED,sh=3); p.shape(spline([(50,36,1),(74,8),(84,28)]),RED,sh=3); p.ball(50,34,7,6,RED,sh=0,ink=2.6)
def drawer(f):
    def g(p): p.poly([(4,54),(96,50),(96,92),(5,95)],'#a8673c',sh=7,hatch=7); p.poly([(10,44),(90,41),(96,52),(4,55)],'#5c3148',sh=0); f(p); p.poly([(4,62),(96,58),(96,92),(5,95)],'#c07a48',sh=6,hatch=7); p.ball(50,76,6,6,BRASS,sh=2,ink=2.4)
    return g
@drawer
def _w(p):
    from folk import F; p.turn(0,(50,40),.56,(0,-4)); F['fire'](p); p.back()
V['drawer_warm']=_w
@drawer
def _c(p):
    for a in (0,60,120): c,d=math.cos(math.radians(a+10))*26,math.sin(math.radians(a+10))*26; p.line([(50-c,32-d),(50+c,32+d)],8,'#ffffff',ink=2.8,curve=False)
V['drawer_cold']=_c
@drawer
def _r(p): p.turn(0,(50,40),.5,(0,-4)); coin(p); p.back()
V['drawer_rich']=_r
@pic
def washline(p): p.line([(8,96),(12,10)],7,NAVY,ink=2.8,curve=False); p.line([(92,96),(88,10)],7,NAVY,ink=2.8,curve=False); p.line([(12,18),(50,32),(88,18)],3.4); p.turn(0,(34,48),.3); p.back(); p.shape(spline([(24,26,1),(42,30,1),(44,58,1),(22,56,1)]),RED,sh=4,ink=2.6); p.shape(spline([(54,31,1),(74,26,1),(76,56,1),(56,60,1)]),GOLD,sh=4,ink=2.6)
@pic
def unknown(p):
    p.line([(28,32),(32,12),(54,6),(72,18),(68,36),(50,46),(49,58)],14,'#c88ae0',ink=3.6); p.ball(49,73,9,8.5,'#c88ae0',sh=3,ink=3.4); p.line([(45,80),(42,93),(32,96)],4.5,INK); p.line([(54,80),(57,93),(68,95)],4.5,INK)
@pic
def fight(p): spade(p,50,48,1.0,42); spade(p,50,48,1.0,-42); p.shape(star(50,48,15,7,8),GOLD,sh=0,ink=2.6)
@pic
def hard(p):
    p.blob([(50,86),(36,86),(33,74),(14,64),(10,40),(24,18),(50,12),(76,18),(90,40),(86,64),(67,74),(64,86)],CREAM,sh=9,hatch=8,ink=3.5); p.ball(34,48,11,12,INK,sh=0,ink=0); p.ball(66,48,11,12,INK,sh=0,ink=0); p.ball(37,45,3.6,3.6,RED,sh=0,ink=0); p.ball(69,45,3.6,3.6,RED,sh=0,ink=0); p.shape([(50,57),(44,67),(56,67)],INK,sh=0,ink=0)
    for x in (43,50,57): p.line([(x,76),(x,87)],2.8)
    p.turn(12,(66,14)); p.shape(spline([(66,14,1),(44,0,1),(44,28,1)]),RED,sh=4); p.shape(spline([(66,14,1),(88,0,1),(88,28,1)]),RED,sh=4); p.ball(66,14,6.5,7,RED,sh=0,ink=2.6); p.back()
@pic
def shop(p): p.line([(36,14),(50,0),(64,14)],5,INK); p.poly([(26,22),(74,20),(82,84),(18,86)],BRASS,sh=6,ink=3.3); p.poly([(34,30),(66,29),(71,76),(29,77)],'#fff3a0',sh=0,ink=2.4); p.poly([(20,16),(80,14),(74,24),(26,26)],NAVY,sh=0); p.poly([(14,84),(86,82),(88,94),(12,96)],NAVY,sh=0); p.turn(0,(50,52),.44,(0,4)); coin(p); p.back()
@pic
def shed(p): p.turn(0); v_mend(p); p.back()
@pic
def start(p): p.line([(24,98),(22,4)],7,WOOD,ink=3,curve=False); p.shape(spline([(24,8,1),(56,2),(88,12,1),(78,30),(90,48,1),(54,42),(26,52,1)]),RED,sh=7,hatch=7,ink=3.3)
@pic
def train(p): engine(p)
if __name__=='__main__':
    import sys; l=[]; only=sys.argv[2:] or list(V); px=int(sys.argv[1]) if len(sys.argv)>1 else 120
    for i,k in enumerate(only): l.append((k,fit(V[k],px,i+3)))
    sheet(l,'/tmp/claude-0/s/055610348836/scratchpad/train/build/FACE/signs.png',cols=10)
