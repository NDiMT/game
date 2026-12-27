// The Cleric's icon on a short pole: a saint nobody remembers, on gold. Both sides are painted; +z looks at the one who carries it.
#define IC vec3(0.,.330,0.)
vec3 pole(vec3 p){vec3 r=N3();r=A(r,max(length(p.xz)-.0125,max(-.205-p.y,p.y-.190))*.9,EBONY,.3);r=wrapd(r,p,-.085,.080,.0162,LEATHER);r=ringy(r,p,.088,.0180,.0045,GOLD);r=ringy(r,p,-.092,.0180,.0045,GOLD);r=A(r,length(p-vec3(0.,-.215,0.))-.0195,GOLD,.2);r=A(r,sdCone(p,vec3(0.,-.228,0.),vec3(0.,-.262,0.),.0100,.0015),GOLD,.1);
  r=A(r,smin(sdCone(p,vec3(0.,.130,0.),vec3(0.,.188,0.),.0130,.0230),sdCone(vec3(abs(p.x),p.yz),vec3(0.,.170,0.),vec3(.052,.196,0.),.0110,.0060),.010),GOLD,.2);r=A(r,sdEll(p-vec3(0.,.122,0.),vec3(.0210,.0130,.0210)),GOLD,.15);return r;}
// the saint himself: q in the picture, s = how far the picture's ground lies from the middle
vec3 saint(vec3 r,vec3 p,float s,float k){vec3 q=vec3(p.x,p.y,abs(p.z)-s)/k;float a=atan(q.x,q.y-.040),R=length(q.xy-vec2(0.,.040));
  r=A(r,max(max(R-.0520,.036-R)*1.,abs(q.z)-.0044)*k*.9,GOLD,.0);r=A(r,max(max(R-.0660-.012*step(.5,fract(a*24./6.2832)),.054-R),abs(q.z)-.0026)*k*.6,GOLD,.1);
  float y=q.y;float w=.024+.052*smoothstep(.022,-.070,y);float body=max(abs(q.x)-w,max(y-.012+abs(q.x)*.55,-.128-y));r=A(r,max(body,abs(q.z)-.0072-.0026*cos(q.x*170.))*k*.6,CLOTHB,.2);
  r=A(r,max(max(abs(abs(q.x)-w*.60)-.0038,body+.002),abs(q.z)-.0098)*k*.7,BRAID,.1);
  r=A(r,(sdEll(q-vec3(0.,.038,.002),vec3(.0285,.0365,.0105)))*k,CLOTHB,.1);r=A(r,(sdEll(q-vec3(0.,.034,.0085),vec3(.0180,.0255,.0065)))*k,VOID,0.);r=A(r,(length(vec3(abs(q.x)-.0070,q.y-.038,q.z-.0135))-.0036)*k,EYE,0.);
  r=A(r,sdCone(q,vec3(.030,-.050,.008),vec3(.016,-.018,.012),.0075,.0060)*k,BONE,.1);r=A(r,sdCone(q,vec3(.016,-.018,.012),vec3(.013,.004,.012),.0036,.0024)*k,BONE,0.);r=A(r,sdCone(q,vec3(.020,-.018,.012),vec3(.021,.002,.012),.0034,.0022)*k,BONE,0.);r=A(r,(sdRBox(q-vec3(-.022,-.052,.009),vec3(.0165,.0210,.0050),.002))*k,GOLD,.1);return r;}
float arch2(vec2 q,vec2 b){float r=b.x;float top=b.y-r;return q.y>top?max(length(vec2(abs(q.x)+r*.35,q.y-top))-r*1.35,abs(q.x)-r):box2(q,b);}
vec3 panel0(vec3 p){vec3 r=N3();vec3 q=p-IC;float a=arch2(q.xy,vec2(.0920,.150));r=A(r,max(a+.004,abs(q.z)-.0080)*.85,GOLD,.45);r=A(r,max(abs(a)-.0080,abs(q.z)-.0150)*.85,EBONY,.25);r=A(r,max(abs(a+.0085)-.0024,abs(q.z)-.0165)*.85,GOLD,.1);
  r=saint(r,q-vec3(0.,-.010,0.),.0080,1.);r=A(r,max(sdCone(q,vec3(0.,.148,0.),vec3(0.,.205,0.),.0085,.0012),-9.),GOLD,.05);r=A(r,sdCone(vec3(abs(q.x),q.yz),vec3(0.,.170,0.),vec3(.024,.174,0.),.0058,.0020),GOLD,.05);return r;}
// its two shutters, hung on the sides (closed they would lie before it): made open
vec3 wing_(vec3 p,float s){vec3 r=N3();vec3 q=vec3(p.x*s,p.yz)-IC-vec3(.147,.0,0.);float a=max(box2(q.xy-vec2(0.,-.020),vec2(.0440,.130)),q.y-.110+.85*max(q.x+.030,0.)*1.);r=A(r,max(a+.003,abs(q.z)-.0050)*.8,GOLD,.45);r=A(r,max(abs(a)-.0055,abs(q.z)-.0095)*.8,EBONY,.25);
  float z=abs(q.z)-.0050;float bd=max(abs(q.x)-.0095-.016*smoothstep(.02,-.10,q.y),max(q.y-.010,-.118-q.y));r=A(r,max(bd,abs(z)-.0040)*.7,CLOTHB,.2);r=A(r,sdEll(vec3(q.x,q.y-.026,z),vec3(.0125,.0165,.0065)),VOID,0.);r=A(r,max(abs(length(vec2(q.x,q.y-.026))-.0220)-.0030,abs(z)-.0030),GOLD,0.);
  for(int i=0;i<2;i++)r=A(r,sdCaps(q,vec3(-.049,-.085+.13*float(i),0.),vec3(-.049,-.065+.13*float(i),0.),.0062),IRON,.2);return r;}
vec3 wr_(vec3 p){return wing_(p,1.);} vec3 wl_(vec3 p){return wing_(p,-1.);}
// a round one with rays
vec3 panel1(vec3 p){vec3 r=N3();vec3 q=p-IC-vec3(0.,.012,0.);float R=length(q.xy),a=atan(q.x,q.y);r=A(r,max(R-.1080,abs(q.z)-.0080)*.9,GOLD,.45);r=A(r,(length(max(abs(vec2(R-.1080,q.z))-vec2(.0045,.0090),0.))-.0030),EBONY,.2);r=A(r,(length(vec2(R-.0990,abs(q.z)-.0095))-.0030),GOLD,.1);
  float w=6.2832/16.,i=floor(a/w+.5),m=mod(a+w*.5,w)-w*.5,L=mod(i,2.)<.5?.198:.160;vec2 e=vec2(sin(m),cos(m))*R;if(mod(i,2.)>.5)e.x+=.0060*sin((e.y-.11)*90.);float d2=max(abs(e.x)-.0140*(1.-(e.y-.10)/(L-.10)),.100-e.y);r=A(r,sharp(d2*.85,q.z,.0055,.6),GOLD,.05);r=saint(r,q-vec3(0.,.016,0.),.0080,.80);return r;}
// a cross with a small window, and somebody's skull behind it
vec3 panel2(vec3 p){vec3 r=N3();vec3 q=p-IC;float c=min(box2(q.xy,vec2(.0360,.150)),box2(q.xy-vec2(0.,.036),vec2(.112,.0340)));for(int i=0;i<3;i++){vec2 e=i==0?vec2(0.,.150):vec2(i==1?.112:-.112,.036);c=min(c,length(q.xy-e)-.0430);}r=A(r,max(c+.004,abs(q.z)-.0110)*.85,GOLD,.35);r=A(r,max(abs(c)-.0060,abs(q.z)-.0160)*.85,GOLD,.12);
  float R=length(q.xy-vec2(0.,.036));r=A(r,(length(vec2(R-.0420,abs(q.z)-.0110))-.0060),GOLD,.05);if(R<.039)r=N3();vec3 k=vec3(q.x,q.y-.036,abs(q.z));if(R<.041){r=A(r,abs(q.z)-.0030,VOID,0.);r=A(r,sdEll(k-vec3(0.,.007,.004),vec3(.0250,.0245,.0130)),BONE,.2);r=A(r,sdEll(k-vec3(0.,-.018,.004),vec3(.0150,.0130,.0100)),BONE,.3);r=A(r,length(vec3(abs(k.x)-.0095,k.y-.002,k.z-.0140))-.0068,VOID,0.);r=A(r,length(vec3(abs(k.x)-.0095,k.y-.002,k.z-.0195))-.0030,EYE,0.);r=A(r,length((k-vec3(0.,-.010,.0140))*vec3(1.4,1.,1.))-.0040,VOID,0.);}
  for(int i=0;i<4;i++){vec2 e=i==0?vec2(0.,.158):i==1?vec2(.118,.036):i==2?vec2(-.118,.036):vec2(0.,-.095);r=A(r,sdEll(vec3(q.xy-e,abs(q.z)-.0115),vec3(.0125,.0125,.0070)),GEM,0.);r=A(r,max(abs(length(q.xy-e)-.0155)-.0028,abs(abs(q.z)-.0110)-.0035),GOLD,.05);}
  vec2 d=q.xy-vec2(0.,.036);float an=abs(abs(atan(d.x,d.y))-.785);float wd=min(abs(abs(atan(d.x,d.y))-.785),abs(abs(atan(d.x,d.y))-2.356));float l=length(d);r=A(r,sharp(max(wd*l-.0100*(1.-(l-.05)/.085),max(.045-l,l-.135))*.9,q.z,.0050,.6),GOLD,.05);return r;}
vec3 o1(vec3 p){vec3 r=N3();r=ringy(r,p,.104,.0160,.0035,GOLD);r=studs(r,p,.122,.0205,8.,.0036,GOLD);return r;}
vec3 o2(vec3 p){vec3 r=N3();vec2 k=polar(p,4.);r=A(r,sdEll(vec3(k.x,p.y-.122,k.y-.0200),vec3(.0072,.0085,.0055)),GEM,0.);r=ringy(r,p,.0,.0180,.0026,GOLD);r=ringy(r,p,-.045,.0180,.0026,GOLD);r=ringy(r,p,.045,.0180,.0026,GOLD);r=A(r,sdEll(vec3(p.x,p.y+.215,abs(p.z)-.0175),vec3(.0090,.0090,.0050)),GEM,0.);return r;}
vec3 o3(vec3 p){vec3 r=N3();vec3 q=vec3(abs(p.x),p.yz);for(int i=0;i<3;i++){float f=float(i);vec3 a=vec3(.020+.016*f,.184+.004*f,0.);r=A(r,sdCone(q,a,a+vec3(.010+.004*f,-.034+.006*f,0.),.0058,.0008),i==1?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return pole(p);}
vec3 a0(vec3 p){return AU(pole(p),panel0(p));} vec3 a1(vec3 p){return AU(pole(p),panel1(p));} vec3 a2(vec3 p){return AU(pole(p),panel2(p));}
