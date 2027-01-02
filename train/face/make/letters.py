"""The hand that letters this game: every letter is a few strokes of a fat brush, written down here as points (x to the right, y up, a capital is 10 high); no other typeface went into it.
python3 letters.py writes face/fonts/head.ttf.bin (fat) and say.ttf.bin (thinner). Small letters are capitals again, a little smaller and drawn anew, as in a comic book."""
import math, random, sys
from pen import spline, straight
# glyph: [width, stroke, ...]; a stroke: [points] straight, or ('c', points) curved, ('o', points) curved and closed, ('.', x, y) a dot
G={
'A':[6.6,[(0.2,0),(3.1,10)],[(3.1,10),(6.4,0)],[(1.3,3.2),(5.4,3.4)]],
'B':[5.9,[(.7,0),(.7,10)],('c',[(.7,9.8),(3.6,9.9),(4.9,8.1),(3.6,5.8),(.9,5.3)]),('c',[(.9,5.3),(4.2,5.4),(5.6,2.8),(4.0,.3),(.7,.1)])],
'C':[6.2,('c',[(5.9,8.2),(4.4,9.9),(1.8,9.0),(.4,5.2),(1.5,1.2),(3.9,.0),(6.0,1.7)])],
'D':[6.3,[(.7,0),(.7,10)],('c',[(.7,9.9),(3.6,9.6),(5.8,7.0),(5.7,3.2),(3.5,.4),(.7,.1)])],
'E':[5.2,[(.7,0),(.7,10)],[(.7,9.8),(5.0,10)],[(.7,5.2),(4.3,5.3)],[(.7,.1),(5.1,.2)]],
'F':[5.0,[(.7,0),(.7,10)],[(.7,9.8),(5.0,10)],[(.7,5.1),(4.2,5.2)]],
'G':[6.5,('c',[(6.0,8.3),(4.4,9.9),(1.8,9.0),(.4,5.2),(1.5,1.2),(3.8,.0),(6.0,1.3)]),[(6.0,.6),(6.1,4.5)],[(3.7,4.4),(6.2,4.6)]],
'H':[6.3,[(.7,0),(.7,10)],[(5.7,0),(5.6,10)],[(.7,5.0),(5.6,5.3)]],
'I':[1.5,[(.7,0),(.8,10)]],
'J':[4.9,('c',[(4.3,10),(4.3,4.0),(3.6,.6),(1.8,.1),(.3,2.0)])],
'K':[6.0,[(.7,0),(.7,10)],[(5.5,9.9),(.9,4.5)],[(2.3,5.8),(5.9,0)]],
'L':[4.9,[(.7,10),(.7,.2)],[(.7,.1),(4.9,.3)]],
'M':[8.0,[(.5,0),(1.2,10)],[(1.2,10),(4.0,3.4)],[(4.0,3.4),(6.8,10)],[(6.8,10),(7.5,0)]],
'N':[6.5,[(.7,0),(.7,10)],[(.7,10),(5.8,.1)],[(5.8,0),(5.8,10)]],
'O':[6.9,('o',[(3.5,10),(6.2,7.8),(6.3,3.0),(3.6,0),(.8,2.4),(.6,7.2)])],
'P':[5.6,[(.7,0),(.7,10)],('c',[(.7,9.9),(3.8,9.9),(5.3,7.5),(3.8,4.9),(.8,4.5)])],
'Q':[7.0,('o',[(3.5,10),(6.2,7.8),(6.3,3.0),(3.6,0),(.8,2.4),(.6,7.2)]),[(4.0,2.8),(6.7,-1.0)]],
'R':[6.0,[(.7,0),(.7,10)],('c',[(.7,9.9),(3.8,9.9),(5.2,7.6),(3.8,5.2),(.8,4.8)]),[(2.7,4.9),(5.8,0)]],
'S':[5.6,('c',[(5.1,8.5),(3.3,10),(.9,8.7),(1.3,6.4),(4.2,4.6),(5.1,2.2),(3.4,.1),(1.5,.3),(.3,1.9)])],
'T':[5.8,[(2.9,0),(2.9,10)],[(.1,9.7),(5.7,10)]],
'U':[6.4,('c',[(.7,10),(.7,4.0),(1.4,.9),(3.2,.0),(5.1,.9),(5.8,4.0),(5.7,10)])],
'V':[6.3,[(.3,10),(3.2,.1)],[(3.2,.1),(6.1,10)]],
'W':[8.8,[(.3,10),(2.3,.1)],[(2.3,.1),(4.4,7.4)],[(4.4,7.4),(6.6,.1)],[(6.6,.1),(8.5,10)]],
'X':[6.1,[(.4,10),(5.7,0)],[(5.6,10),(.3,0)]],
'Y':[6.0,[(.3,10),(3.0,5.0)],[(5.8,10),(3.0,5.0),(2.9,0)]],
'Z':[5.7,[(.5,9.8),(5.3,10)],[(5.3,10),(.4,.2)],[(.4,.1),(5.5,.3)]],
'0':[6.3,('o',[(3.2,10),(5.6,7.6),(5.7,3.0),(3.3,0),(.8,2.4),(.6,7.2)])],
'1':[3.3,[(2.4,0),(2.4,10)],[(2.4,10),(.5,7.9)]],
'2':[5.6,('c',[(.5,8.0),(2.2,9.9),(4.6,9.2),(4.8,6.8),(3.0,3.8),(.4,.3)]),[(.4,.2),(5.3,.4)]],
'3':[5.5,('c',[(.6,9.0),(2.8,10),(4.8,8.3),(3.9,6.0),(2.0,5.5)]),('c',[(2.0,5.5),(4.4,5.0),(5.1,2.6),(3.4,.2),(1.5,.2),(.3,1.6)])],
'4':[6.0,[(3.9,10),(.4,3.4)],[(.4,3.2),(5.8,3.4)],[(4.2,10),(4.2,0)]],
'5':[5.5,[(4.8,9.9),(1.1,9.8)],[(1.1,9.8),(.9,5.6)],('c',[(.9,5.7),(3.2,6.3),(5.0,4.4),(4.6,1.5),(2.6,.0),(.4,1.3)])],
'6':[5.7,('c',[(4.8,9.4),(2.4,8.6),(.8,5.4),(.9,2.0),(2.8,.0),(5.0,1.5),(4.9,4.5),(3.0,5.7),(1.0,4.2)])],
'7':[5.3,[(.4,9.8),(5.0,10)],('c',[(5.0,10),(3.0,5.4),(2.1,0)])],
'8':[5.7,('o',[(2.9,10),(4.7,8.4),(4.1,6.2),(2.9,5.4),(1.5,6.4),(1.1,8.5)]),('o',[(2.9,5.4),(4.9,3.9),(4.8,1.2),(2.8,.0),(.8,1.4),(.9,4.0)])],
'9':[5.7,('c',[(4.8,6.0),(2.9,4.5),(.9,5.8),(.9,8.5),(2.9,10),(4.8,8.5),(4.8,5.0),(3.8,1.6),(1.6,.1)])],
'.':[1.8,('.',.9,.55)], ',':[1.8,[(1.1,1.0),(.5,-1.5)]], ':':[1.8,('.',.9,1.2),('.',.9,5.8)], "'":[1.5,[(.9,10.3),(.6,7.7)]], '"':[3.0,[(.9,10.3),(.7,7.7)],[(2.5,10.3),(2.2,7.7)]],
'!':[2.0,[(1.1,10.4),(.9,3.6)],('.',.9,.5)], '?':[5.0,('c',[(.4,8.1),(2.2,10),(4.4,8.8),(4.1,6.3),(2.4,4.8),(2.2,3.3)]),('.',2.2,.4)],
'-':[3.6,[(.5,4.5),(3.2,4.7)]], '+':[5.2,[(.4,4.6),(4.9,4.8)],[(2.7,7.2),(2.6,2.2)]], '/':[4.6,[(.3,-.6),(4.3,10.4)]], '%':[7.6,[(1.4,0),(6.2,10)],('o',[(1.7,9.8),(2.9,8.4),(1.7,7.0),(.6,8.4)]),('o',[(6.0,3.0),(7.1,1.6),(6.0,.2),(4.8,1.6)])],
'(':[2.7,('c',[(2.4,11),(.8,7.6),(.8,2.6),(2.4,-1)])], ')':[2.7,('c',[(.4,11),(2.0,7.6),(2.0,2.6),(.4,-1)])], '&':[7.0,('c',[(6.6,.1),(1.8,7.2),(2.4,9.8),(4.3,9.2),(3.9,6.6),(1.0,3.6),(1.0,1.0),(3.2,.0),(5.4,1.4),(6.4,4.2)])],
'x':None,
}
def brush(q,w,r,tip=.5,closed=False):
    """one stroke as an outline: upright parts fat, lying ones thinner, its ends cut off crooked"""
    n=len(q); L=[];R=[]; f=r.random()*6.28; k=r.uniform(.94,1.05)
    for i,p in enumerate(q):
        a=q[i-1] if i or closed else p; b=q[(i+1)%n] if i<n-1 or closed else p; dx,dy=b[0]-a[0],b[1]-a[1]; z=math.hypot(dx,dy) or 1; t=i/(n-1); up=abs(dy/z); ww=w*k*(.78+.24*up)*(1+.05*math.sin(t*5+f))*.5
        if not closed: ww*=1.06-.14*t
        L.append((p[0]-dy/z*ww,p[1]+dx/z*ww)); R.append((p[0]+dy/z*ww,p[1]-dx/z*ww))
    if closed: return [L,R[::-1]]
    def cap(p,a,l,rr,s):                                                  # a soft end: three points past it
        d=w*tip*.42; return [(l[0]*.86+rr[0]*.14+math.cos(a)*d*.75,l[1]*.86+rr[1]*.14+math.sin(a)*d*.75),((l[0]+rr[0])/2+math.cos(a)*d*(1+s),(l[1]+rr[1])/2+math.sin(a)*d*(1+s)),(l[0]*.14+rr[0]*.86+math.cos(a)*d*.75,l[1]*.14+rr[1]*.86+math.sin(a)*d*.75)]
    e=math.atan2(q[-1][1]-q[-2][1],q[-1][0]-q[-2][0]); s0=math.atan2(q[0][1]-q[1][1],q[0][0]-q[1][0]); return [L+cap(q[-1],e,L[-1],R[-1],r.uniform(-.2,.2))+R[::-1]+cap(q[0],s0,R[0],L[0],r.uniform(-.2,.2))]
def area(p): return sum(p[i-1][0]*p[i][1]-p[i][0]*p[i-1][1] for i in range(len(p)))/2
def letter(ch,w,seed,size=1.0):
    """-> width, outlines (units: capital = 10)"""
    g=G[ch]; r=random.Random(seed*977+ord(ch)); o=[]; lean=math.tan(math.radians(r.uniform(-1.6,2.4))); dy=r.uniform(-.16,.16) if ch.isalnum() else 0; pad=w*.5
    j=lambda p:(p[0]+r.uniform(-.13,.13),p[1]+r.uniform(-.13,.13))
    for s in g[1:]:
        if s[0]=='.': c=[(s[1]+w*.56*math.cos(a*math.pi/5)*r.uniform(.94,1.06),s[2]+w*.56*math.sin(a*math.pi/5)) for a in range(10)]; o.append(c[::-1]); continue
        if s[0] in('c','o'): q=spline([j(p) for p in s[1]],s[0]=='o',5)
        else: q=[]; l=[j(p) for p in s]; q=straight(l,False,4)
        l=brush(q,w,r,closed=s[0]=='o')
        if s[0]=='o': a,b=l; a,b=(a,b) if abs(area(a))>abs(area(b)) else (b,a); o.append(a if area(a)<0 else a[::-1]); o.append(b if area(b)>0 else b[::-1])
        else: o.append(l[0] if area(l[0])<0 else l[0][::-1])
    t=lambda p:((p[0]+p[1]*lean+pad)*size,(p[1]+dy)*size); return (g[0]+w*1.0)*size,[[t(p) for p in c] for c in o]
def font(path,name,w,gap,small):
    from fontTools.fontBuilder import FontBuilder; from fontTools.pens.ttGlyphPen import TTGlyphPen
    U=70; gl={'.notdef':TTGlyphPen(None).glyph(),'space':TTGlyphPen(None).glyph()}; m={'.notdef':(300,0),'space':(int(3.3*U),0)}; cm={32:'space'}
    for ch in [c for c in G if G[c]]:
        for lower in ((0,1) if ch.isalpha() else (0,)):
            wd,c=letter(ch,w,2+lower*5,small if lower else 1.0); n='u%04X'%(ord(ch.lower() if lower else ch)); p=TTGlyphPen(None)
            for q in c:
                q=[(round(x*U),round(y*U)) for x,y in q]; q=[a for i,a in enumerate(q) if a!=q[i-1]]; p.moveTo(q[0]); [p.lineTo(a) for a in q[1:]]; p.closePath()
            gl[n]=p.glyph(); m[n]=(round((wd+gap)*U),0); cm[ord(ch.lower() if lower else ch)]=n
            if gl[n].numberOfContours>1: gl[n].flags[0]|=0x40                  # its strokes lie over one another
    for a,b in ((0x2019,0x27),(0x2014,0x2d),(0x2013,0x2d),(0xd7,ord('x'))): cm[a]=cm[b]
    f=FontBuilder(1000,isTTF=True); order=list(gl); f.setupGlyphOrder(order); f.setupCharacterMap(cm); f.setupGlyf(gl); g=f.font['glyf']; f.setupHorizontalMetrics({k:(m[k][0],getattr(g[k],'xMin',0) or 0) for k in order}); f.setupHorizontalHeader(ascent=820,descent=-200); f.setupNameTable({'familyName':name,'styleName':'Regular'}); f.setupOS2(sTypoAscender=820,sTypoDescender=-200,usWinAscent=860,usWinDescent=240); f.setupPost(keepGlyphNames=False); f.save(path)
if __name__=='__main__':
    import os; d=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../fonts/'); font(d+'head.ttf.bin','Gulp Brush',2.25,.15,.88); font(d+'say.ttf.bin','Gulp Pen',1.78,.36,.88); print([os.path.getsize(d+k) for k in ('head.ttf.bin','say.ttf.bin')])
    from PIL import Image,ImageDraw,ImageFont; im=Image.new('RGB',(1000,560),'#fff2d0'); dr=ImageDraw.Draw(im); y=6
    for f,z,t in (('head',52,'MIND THE GULP 1234567890'),('head',34,'Take a load! Who? "Pim" & Oona (x2) 50%'),('head',20,'ABCDEFGHIJKLMNOPQRSTUVWXYZ abcdefghijklmnopqrstuvwxyz'),('say',26,'The quick brown fox jumps over the lazy dog, twice.'),('say',18,'You nap. It was lovely. It is closer. Every 3rd shot fires twice: +60%'),('say',14,'Toffee Hammer: Every 6th shot chills. Frozen foes burst. 1/2 - 3'),('head',16,'SHOVEL LOAD TAKE COAL MEND UNHOOK WHACK READY GO!')): dr.text((10,y),t,font=ImageFont.truetype(d+f+'.ttf.bin',z),fill='#1b0d2a'); y+=int(z*1.45)
    im.crop((0,0,1000,y+10)).save('/tmp/claude-0/s/055610348836/scratchpad/train/build/FACE/font.png')
