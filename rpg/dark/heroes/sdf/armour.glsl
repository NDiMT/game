// THE TWELVE SETS: what the four slots of armour are made of. One file a set (set_<name>.glsl) gives helm chest uparm forearm hand shin foot; made on his right side only (s=-1), dark/heroes/dress.gd turns it round for the left.
// CLOTH CLOTHB HIDE IRON are the set's own, GOLD is its trim (it carries the rarity), CLOTHC is always the colour of the class that wears it.
#define HQ vec3 q=(p-SKULL)/1.07;vec3 e=mirrorx(q);float ax=e.x;vec3 r=N3();
#define HEND r.x*=1.07;return neck(r,p);
#define ARMQ vec3 r=N3();float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);vec3 c=p-SH(s);float a=atan(q.y,q.z);
#define FOREQ vec3 r=N3();float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/L,0.,1.);float a=atan(q.y,q.z);
#define SHINQ vec3 r=N3();float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);float x=clamp(q.x/L,0.,1.);float a=atan(q.y,q.z);
#define FOOTQ vec3 r=N3(),a=AN(s);vec3 q=p-vec3(a.x+s*.008,0.,0.);
vec3 neck(vec3 r,vec3 p){r=A(r,max(length(p.xz*vec2(1.,.95)-vec2(0.,-.012))-.056-.10*max(1.50-p.y,0.),abs(p.y-1.485)-.055)*.8,CLOTHB,.5);return r;}
float shell(float d,float t){return max(d,-(d+t));}
float band(float d,float t,float y,float h){return max(abs(d)-t,abs(y)-h);}
float cone2(vec3 p,vec3 a,vec3 b,vec3 c,float ra,float rb,float rc){return min(sdCone(p,a,b,ra,rb),sdCone(p,b,c,rb,rc));}
// a flat feather, leaf or tongue of cloth from a to b, w half its width, lying with n outwards
float feather(vec3 p,vec3 a,vec3 b,vec3 n,float w,float th){float L;vec3 q=loc(p,a,b,n,L);float t=clamp(q.x/L,0.,1.);float ww=w*sin(min(t*1.25+.28,1.571+.9*max(t-.5,0.)*1.4))*(1.-smoothstep(.72,1.02,t)*.85);return max(max(abs(q.y+.010*q.z*q.z/(w*w))-th-.004*(1.-abs(q.z)/w),abs(q.z)-ww),max(-q.x,q.x-L))*.7;}
// body: a tube that fits everybody; front cut out for arms
float tb(vec3 p){float w=mix(.148,.192,smoothstep(1.06,1.34,p.y))*(1.-.52*smoothstep(1.38,1.50,p.y));return (length(vec2(p.x/w,(p.z+.003)/(w*.72)))-1.)*w*.66;}
vec3 under(vec3 r,vec3 p,float m){return A(r,max(tb(p)+.003*sin(p.y*90.+p.x*20.),abs(p.y-1.25)-.215)*.8,m,.35);}
// a cuirass, off metres over the body, keeled, y0 its lower edge; out ed: distance to its outline
float cuir(vec3 p,float off,float y0,float keel,out float ed){float ax=abs(p.x);float d=tb(p)-off-step(0.,p.z)*keel*smoothstep(.12,.0,ax)*smoothstep(1.02,1.2,p.y)*smoothstep(1.48,1.3,p.y);
  ed=max(max(ax-.168+.75*max(p.y-1.31,0.),p.y-1.462+.35*max(.07-ax,0.)),y0+.12*ax-p.y);return max(shell(d,.012),ed)*.72;}
float edge_(vec3 p,float off,float y0,float keel,float t){float ed;cuir(p,off,y0,keel,ed);float ax=abs(p.x);float d=tb(p)-off-step(0.,p.z)*keel*smoothstep(.12,.0,ax)*smoothstep(1.02,1.2,p.y)*smoothstep(1.48,1.3,p.y);return max(abs(d)-.0062,abs(ed+t*.7)-t)*.72;}
// the sash of his class, over one shoulder or round the belt
vec3 sash(vec3 r,vec3 p,float off){float b=tb(p)-off;float st=dot(p-vec3(0.,1.25,0.),normalize(vec3(.66,.75,0.)));r=A(r,max(max(b-.006-.004*sin(st*190.),-(b+.004)),max(abs(st)-.030,max(abs(p.x)-.175,abs(p.y-1.25)-.2)))*.62,CLOTHC,.25);return r;}
vec3 girdle(vec3 r,vec3 p,float off,float m){float b=tb(p)-off;return A(r,max(shell(b,.012),abs(p.y-1.060)-.020)*.75,m,.25);}
// a cup over the shoulder, k its size; and the plates under it
float cup(vec3 c,vec3 q,float k){float l=length(c*vec3(.96,1.10,.88))-k;return max(max(l,-(l+.010)),max(-(q.y+.030),q.x-.030))*.8;}
vec3 cupedge(vec3 r,vec3 c,vec3 q,float k){float l=length(c*vec3(.96,1.10,.88))-k;return A(r,max(max(abs(l)-.0075,abs(q.x-.027)-.0075),-(q.y+.03))*.8,GOLD,.2);}
vec3 lames(vec3 r,vec3 q,float r0,float n){for(int i=0;i<3;i++){float f=float(i);if(f<n)r=A(r,lame(q-vec3(0.,.010,0.),.022+f*.036,.072+f*.036,r0-f*.0070,.012,.012),IRON,.15+.1*f);}return r;}
vec3 sleeve(vec3 r,vec3 p,float s,float a0,float a1,float m,float w){float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);return A(r,sdCone(p,SH(s),EL(s),a0,a1)+w*sin(q.x*62.+2.*sin(atan(q.y,q.z)*2.)),m,.35);}
vec3 elbow(vec3 r,vec3 p,float s,float m){vec3 e=p-EL(s);r=A(r,sdEll(e-vec3(s*.006,0.,-.014),vec3(.050,.052,.052)),m,.15);return A(r,length(e-vec3(s*.050,0.,0.))-.0120,GOLD,.2);}
// the lower arm: a plate tube, bandage, a leather bracer
vec3 vamb(vec3 r,vec3 q,float L,float x,float n,float m){float v=ngon(q.yz,n,mix(.054,.040,x)+.006*sin(x*3.1));return A(r,max(v,max(.020-q.x,q.x-L*.84))*.8,m,.15);}
vec3 wraps(vec3 r,vec3 q,float L,float a,float r0,float r1,float n,float m){float x=clamp(q.x/L,0.,1.);float t=q.x*n+a/6.2832*1.6,f=abs(fract(t)-.5)*2.;return A(r,max(length(q.yz)-mix(r0,r1,x)-.0045*(1.-f*f),max(-.01-q.x,q.x-L*1.0))*.7,m,.25+.35*f*f);}
vec3 cuffring(vec3 r,vec3 q,float at,float R,float h,float m){float l=length(q.yz)-R;r=A(r,max(shell(l,.008),abs(q.x-at)-h)*.8,m,.15);return A(r,max(abs(l)-.0052,abs(abs(q.x-at)-h)-.0050)*.8,GOLD,.25);}
vec3 glove(vec3 p,float s,float m,float back,float fat){vec3 q=fist(p,s);vec3 r=handbone(N3(),q,m,fat);r=A(r,sdRBox(q-vec3(.058,-.002,.036),vec3(.018,.054,.040),.012),back,.12);r=A(r,max(abs(q.x-.066)-.017,max(abs(q.z-.008)-.0050,abs(q.y)-.057))*.8,GOLD,.2);return r;}
vec3 knuckles(vec3 r,vec3 p,float s,float len,float m){vec3 q=fist(p,s);for(int j=0;j<4;j++){vec3 a,b,c,d;hfj(j,a,b,c,d);r=A(r,sdCone(q,a+vec3(.004,0.,-.002),a+vec3(.012+len*.6,0.,-.010-len),.0125,.002),m,.15);}return r;}
vec3 greave(vec3 r,vec3 q,float L,float x,float m){r=A(r,max(ngon(q.yz,8.,mix(.060,.047,x)+.012*sin(x*3.1)),max(.030-q.x,q.x-L*.95))*.8,m,.14);return r;}
vec3 knee(vec3 r,vec3 p,float s,float m,float k){vec3 e=p-KN(s);r=A(r,sdEll(e-vec3(0.,-.004,.018),vec3(.056,.058,.056)*k),m,.12);return A(r,max(abs(length(e.xy-vec2(0.,-.004))-.036*k)-.0045,abs(e.z-.060*k)-.012),GOLD,.2);}
vec3 sabaton(vec3 r,vec3 q,float m){for(int i=0;i<4;i++){float f=float(i),z=-.030+f*.048,h=.105-.020*f;float d=max(max(abs(q.x)*(.95+.10*f)+q.y*.42-.064+.004*f,q.y+.20*(q.z-z)-h),max(z-.004-q.z,q.z-z-.055+max(abs(q.x)-.01,0.)*.5));r=A(r,max(d,-q.y)*.75,m,.15);}
  return A(r,sdRBox(q-vec3(0.,.010,.052),vec3(.044,.010,.124),.008),LEATHER,.6);}
vec3 candle(vec3 r,vec3 p,vec3 a,float h,float R){vec3 q=p-a;r=A(r,max(length(q.xz)-R-.0018*sin(atan(q.x,q.z)*5.+a.x*90.)-.004*smoothstep(.02,.0,q.y),max(-q.y-.004,q.y-h))*.8,WAX,.12);return A(r,sdCone(q,vec3(0.,h+.006,0.),vec3(0.,h+.034,0.),.0088,.0015),GLOW,0.);}
vec3 coin(vec3 r,vec3 p,vec3 a,vec3 n,float R){float L;vec3 q=loc(p,a,a+n*.01,vec3(.13,1.,.21),L);float l=length(q.yz);r=A(r,max(l-R,abs(q.x)-.0040),INLAY,.1);return A(r,max(abs(l-R*.92)-.0030,abs(q.x)-.0058),INLAY,.3);      // coins stay gold whatever the trim is
}
float star8(vec2 q,float R,float r){float a=atan(q.x,q.y),s=.7854;float k=floor(a/s+.5);a=a-k*s;float l=length(q),R2=mod(k,2.)==0.?R:R*.62;vec2 u=vec2(l*cos(a),abs(l*sin(a)));vec2 A_=vec2(R2,0.),B=vec2(r*cos(s*.5),r*sin(s*.5));vec2 d=B-A_;return dot(u-A_,normalize(vec2(-d.y,d.x))*-1.)*.9;}
