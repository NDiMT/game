// THE GRAVE ROBBER. Metres, looks along +z, its left = +x. Stooped under a sack: crown of the hood 1.52, the face hangs before the chest. Left hand empty and open (it takes), right hand a hooked knife.
#define RZ .98
vec3 g_fq(vec3 p){vec3 q=(p-vec3(0.,1.335,.235))/RZ;q=rx(q,-.12);return rz(q,-.10);}
vec2 g_head(vec3 p){vec3 q=g_fq(p),e=mir(q);float d=f_bone(q);
 float low=smin(sdCone(e,vec3(.060,-.040,.008),vec3(.050,-.096,.030),.0165,.015),sdCone(e,vec3(.050,-.096,.030),vec3(.012,-.128,.100),.015,.0135),.015);low=smin(low,sdEll(q-vec3(0.,-.09,.02),vec3(.042,.042,.050)),.02);d=smin(d,low,.015);
 float n=smin(sdCone(q,vec3(0.,.010,.088),vec3(.004,-.018,.128),.0115,.0145),sdCone(q,vec3(.004,-.018,.128),vec3(.002,-.052,.138),.0140,.0095),.010);n=smin(n,sdEll(e-vec3(.0135,-.038,.112),vec3(.010,.011,.016)),.008);d=smin(d,n,.012);                      // a nose like a hook
 float s=sdEll(rz(e-vec3(.0335,-.004,.088),-.40),vec3(.0245,.0165,.032));d=smax(d,-s,.006);d=smax(d,-sdEll(e-vec3(.058,-.070,.050),vec3(.014,.030,.028)),.012);
 d+=.0022*sin(e.x*200.+q.y*90.)*sst(.030,.045,e.x)*sst(.02,-.02,q.y);d+=.0016*sin(q.y*300.+6.*sin(q.x*50.))*sst(.030,.06,q.y);
 float m=sdEll(vec3(q.x,q.y+.078-q.x*q.x*7.,q.z-.098),vec3(.048,.0165,.036));vec2 r=vec2(smax(d,-m,.003),(s<.004||m<.003)?HOLLOW:SKIN);
 r=U(r,vec2(teeth(vec3(q.x,q.y-q.x*q.x*7.,q.z),vec3(0.,-.070,.108),.036,.034,4.,.014,.0062),TOOTH));r=U(r,vec2(teeth(vec3(q.x,q.y-q.x*q.x*7.,q.z),vec3(0.,-.091,.106),.034,.032,4.,-.013,.0060),TOOTH));
 r=U(r,vec2(length(q-vec3(-.0335,-.006,.070))-.0125,EYE));
 // a strip of linen over the eye it lost
 {vec3 u=rz(q-vec3(.0,.010,0.),.42);float w=max(abs(d-.0065)-.0045,abs(u.y)-.0165-.002*sin(q.x*140.));w=max(w,-q.z-.02);if(q.x>-.012||q.y>.025)r=U(r,vec2(w*.8,LINEN));}
 for(int i=0;i<5;i++){float f=float(i),h=h11(f*3.7+1.);float x=mod(f,2.)<1.?1.:-1.;vec3 a=vec3(x*(.060+.006*f),.045,.050-.012*f),b=vec3(x*(.076+.004*f),-.040,.060-.012*f),c=vec3(x*(.070+.02*h),-.120-.05*h,.070-.01*f);r=U(r,vec2(smin(sdCone(q,a,b,.0080,.0065),sdCone(q,b,c,.0065,.0018),.004),HAIR));}
 r=U(r,vec2(sdCone(q,vec3(0.,-.07,.0),vec3(0.,-.21,-.075),.040,.044),SKIN));r.x*=RZ;return r;}
float g_an(vec3 p){return atan(p.x,p.z-.03);}
vec2 g_hood(vec3 p){vec3 q=g_fq(p);vec3 k=q-vec3(0.,.012,-.012);float a=atan(k.x,k.y);
 float o=sdEll(k,vec3(.122,.150,.158));o=smin(o,sdCone(k,vec3(0.,.080,-.080),vec3(.015,.070,-.225),.090,.036),.05);o=smin(o,sdCone(k,vec3(.015,.060,-.215),vec3(.050,-.130,-.330),.036,.013),.03);
 o+=.0055*sin(k.z*70.+4.*sin(k.y*22.)+k.x*18.)*sst(.09,.0,k.z)+.004*sin(a*9.)+.010*sst(.55,1.,sin(k.y*42.+k.z*26.+2.*sin(k.x*20.)))*sst(.06,-.05,k.z);
 float in_=o+.019;float open=sdEll(k-vec3(0.,-.020,.140),vec3(.092,.140,.158));open=min(open,max(abs(k.x)-.060,max(k.y+.02,-k.z+.02)));
 float d=max(max(o,-in_),-open);d=max(d,-k.y-.150);
 float roll=length(vec2(o+.004,(open-.004)*.8))-.0125-.002*sin(a*22.);roll=max(roll,-k.y-.150);d=smin(d,roll,.012);return vec2(d*RZ*.75,CLOTH);}
vec2 g_mantle(vec3 p){                                                                                                 // over the shoulders, longest behind, its edge in teeth
 float a=g_an(p);vec3 q=p-vec3(0.,0.,.045-.30*(1.30-p.y)*.35);float t=clamp((1.345-p.y)/.46,0.,1.);float w=mix(.088,.240,pow(t,.62));float d=(length(vec2(q.x,q.z*1.24))-w);
 d+=(.016*sin(a*8.+.8*sin(a*3.)+p.y*3.)+.008*sin(a*19.+2.))*sst(.05,.8,t);d-=.014*sst(.55,1.,t);
 float hem=.955-.130*sst(.35,-.6,cos(a))+.075*abs(fract(a*2.55+.2)*2.-1.)+.025*sin(a*5.+1.);float s=max(abs(d)-.0125,max(p.y-1.345,hem-p.y));
 float ho=length(vec2(a-.95,(p.y-1.13)*4.))-.13;s=max(s,-ho*.2);
 float col=length(vec2(length((p.xz-vec2(0.,.085))*vec2(1.,1.1))-.092,p.y-1.325+.22*(p.z-.08)))-.030-.006*sin(a*10.);return vec2(min(s,col)*.7,CLOTH);}                                                               // a roll at the neck
vec2 g_torso(vec3 p){float a=atan(p.x,p.z);float d=sdCone(vec3(p.x,p.y,p.z*1.18),vec3(0.,1.21,.05),vec3(0.,.86,-.06),.150,.112)/1.;d=smin(d,sdEll(p-vec3(0.,.80,-.06),vec3(.128,.10,.108)),.05);d+=.005*sin(p.y*70.+3.*sin(a*2.));
 vec2 r=vec2(d,RAG);
 // a belt, a buckle that was somebody's brooch
 float b=max(d-.014,abs(p.y-.875-.05*p.x)-.021);r=U(r,vec2(b,LEATHER));r=U(r,vec2(sdTorus(rx(p-vec3(-.02,.872,.088),1.5708),.026,.0075),GOLD));
 // pouches, one open
 r=U(r,vec2(sdRBox(p-vec3(-.115,.800,.040),vec3(.036,.046,.028),.018)+.003*sin(p.y*90.),LEATHER));r=U(r,vec2(sdRBox(p-vec3(-.115,.835,.048),vec3(.039,.014,.028),.008),LEATHER));
 // the sack's rope over the breast
 {vec3 A=vec3(-.15,1.255,-.05),B=vec3(-.075,1.15,.185),C=vec3(.13,.93,.090);vec3 q=along(p,A,B,vec3(0.,0.,1.));float e=length(q.xz)-.0145-.003*cos(3.*atan(q.z,q.x)+q.y*150.);e=max(e,max(-q.y,q.y-length(B-A)));q=along(p,B,C,vec3(0.,0.,1.));float f=length(q.xz)-.0145-.003*cos(3.*atan(q.z,q.x)+q.y*150.);f=max(f,max(-q.y,q.y-length(C-B)));r=U(r,vec2(min(e,f)*.8,WOOD));}
 // rings of the dead on a cord
 for(int i=0;i<7;i++){float f=float(i)/6.*2.-1.;vec3 c=vec3(f*.105,1.115-.075*(1.-f*f),.165-.045*f*f+.01*sin(f*9.));float R=.017+.006*h11(f*3.);r=U(r,vec2(sdTorus(rx(rz(p-c,f*.5),1.35+.3*sin(f*17.)),R,.0058),mod(float(i),3.)==1.?IRON:GOLD));}
 return r;}
vec2 g_skirt(vec3 p){float a=atan(p.x,p.z+.05);float t=clamp((.87-p.y)/.36,0.,1.);float d=length(vec2(p.x,(p.z+.055)*1.12))-mix(.128,.185,t);d+=(.014*sin(a*9.+p.y*5.)+.007*sin(a*21.))*sst(.05,.6,t);
 float cut=abs(fract(a*1.114+.13)*2.-1.);float hem=.545+.07*sin(a*3.+2.)+.055*abs(fract(a*3.1)*2.-1.);d=max(abs(d)-.0075,max(p.y-.885,hem-p.y));d=max(d,(sst(.15,1.,t)*.20-cut)*.12);return vec2(d*.65,RAG);}
// ---------------------------------------------------------------- arms
#define GLS vec3(.165,1.215,.055)
#define GLE vec3(.300,.985,-.030)
#define GLW vec3(.275,.830,.195)
#define GRS vec3(-.165,1.215,.055)
#define GRE vec3(-.315,.975,-.040)
#define GRW vec3(-.280,.805,.175)
float g_wrap(vec3 p,vec3 a,vec3 b,float ra,float rb,float s){vec3 q=along(p,a,b,vec3(.2,.3,1.));float L=length(b-a),t=clamp(q.y/L,0.,1.);float x=q.y*30.+atan(q.z,q.x)/TAU+.25*sin(q.y*40.+s);float d=length(q.xz)-mix(ra,rb,t)-.0065*sst(.0,.35,ridge(x))+.002;return max(d,max(-q.y,q.y-L))*.8;}
float g_sleeve(vec3 p,vec3 a,vec3 b,float ra,float rb,float s){vec3 q=along(p,a,b,vec3(.2,.3,1.));float L=length(b-a),t=clamp(q.y/L,0.,1.),an=atan(q.z,q.x);float d=length(q.xz)-mix(ra,rb,t)+.006*sin(an*4.+q.y*30.+s)+.004*sin(q.y*80.+an);return max(abs(d)-.007,max(-q.y-.02,q.y-L*.82-.03*sin(an*3.+s)-.012*sin(an*7.)))*.7;}
vec2 g_la(vec3 p){vec2 r=vec2(limb(p,GLS,GLE,.044,.028,vec3(0.,0.,1.)),SKIN);r=S2(r,vec2(length(p-GLE)-.030,SKIN),.015);r=S2(r,vec2(limb(p,GLE,GLW,.031,.019,vec3(1.,0.,0.)),SKIN),.012);
 r=U(r,vec2(g_sleeve(p,GLS,GLE,.066,.060,1.),RAG));r=U(r,vec2(g_wrap(p,mix(GLE,GLW,.22),mix(GLE,GLW,.96),.030,.022,2.),LINEN));
 vec3 f=normalize(vec3(-.10,-.55,.83));r=S2(r,handat(p,GLW,f,vec3(.75,.55,.30),1.12,1.,.42,1.7,SKIN),.008);
 vec3 w=GLW+f*.128;r=U(r,vec2(1e3,GOLD));return r;}
vec2 g_ra(vec3 p){vec2 r=vec2(limb(p,GRS,GRE,.044,.028,vec3(0.,0.,1.)),SKIN);r=S2(r,vec2(length(p-GRE)-.030,SKIN),.015);r=S2(r,vec2(limb(p,GRE,GRW,.031,.019,vec3(1.,0.,0.)),SKIN),.012);
 r=U(r,vec2(g_sleeve(p,GRS,GRE,.066,.060,4.),RAG));r=U(r,vec2(g_wrap(p,mix(GRE,GRW,.12),mix(GRE,GRW,.96),.031,.022,5.),LINEN));
 vec3 f=normalize(vec3(.06,-.50,.86));r=S2(r,handat(p,GRW,f,vec3(-1.,.10,.05),1.04,-1.,1.05,.1,SKIN),.008);return r;}
#define GK vec3(-.246,.735,.262)
vec2 g_knife(vec3 p){                                                                                                    // a pruning hook, whetted down to half; the haft runs through the fist
 vec3 u=normalize(vec3(.02,.80,.60)),x=vec3(1.,0.,0.),v=normalize(cross(x,u));x=cross(u,v);vec3 q=p-GK;q=vec3(dot(q,x),dot(q,u),dot(q,v));                                                    // q.y along the haft, q.z = the way the hook looks (forward, down)
 vec2 r=vec2(max(length(q.xz*vec2(1.2,1.))-.0150-.0016*sin(q.y*190.),abs(q.y)-.070),LEATHER);r=U(r,vec2(max(length(q.xz)-.0185,abs(q.y-.074)-.008),IRON));r=U(r,vec2(sdEll(q-vec3(0.,-.078,0.),vec3(.017,.013,.018)),IRON));
 vec2 c=q.yz-vec2(.175,.075);float a=atan(c.y,-c.x);float R=length(c);                                                           // the bow: from the haft up, over and down to a point
 float t=clamp((a+1.0)/3.6,0.,1.);float w=.0215*(1.-pow(t,2.2))+.0015;float e=abs(R-.100+.008*t)-w;e=max(e,max(-(a+1.02)*.1,(a-2.62)*.1));if(a<-1.02||a>2.7)e=min(length(c-vec2(-cos(-1.0),sin(-1.0))*.100)-.012,1e3);
 float bl=max(e,abs(q.x)-.0052*(1.-.7*sst(-.02,.02,.100-R))-.0012);r=U(r,vec2(bl*.75,IRON));r=U(r,vec2(sdCone(q,vec3(0.,.07,0.),vec3(0.,.105,-.008),.012,.010),IRON));return r;}
// ---------------------------------------------------------------- legs in rags
vec2 g_leg(vec3 p,float s){vec3 H=vec3(.080,.785,-.060),K=vec3(.125,.450,.095),A=vec3(.120,.100,-.050);vec2 r=vec2(limb(p,H,K,.070,.044,vec3(0.,0.,1.)),RAG);r.x+=.004*sin(p.y*60.+p.x*40.+s);r=S2(r,vec2(sdEll(p-K-vec3(0.,.0,.008),vec3(.044,.048,.044)),RAG),.02);
 r=U(r,vec2(g_wrap(p,mix(K,A,.02),A,.042,.034,s),LINEN));vec3 f=p-A;
 float ft=smin(sdCone(p,A,A+vec3(.010,-.058,.065),.040,.036),sdCone(p,A+vec3(.010,-.058,.065),A+vec3(.022,-.068,.150),.038,.024),.02);ft=max(ft,-p.y+.004);ft-=.0055*sst(.0,.4,ridge(f.z*22.+f.y*14.+.2*sin(f.x*60.)));r=U(r,vec2(ft*.85,LINEN));
 r=U(r,vec2(sdCone(p,A+vec3(.030,-.02,.02),A+vec3(.075,-.085,-.030),.010,.004),LINEN));r=U(r,vec2(max(length(vec2(length((p-K-vec3(0.,-.055,-.004)).xz)-.045,p.y-K.y+.055))-.009,-1.),LEATHER));return r;}
vec2 g_ll(vec3 p){return g_leg(p,1.);}
vec2 g_rl(vec3 p){return g_leg(vec3(-p.x,p.yz),3.);}
// ---------------------------------------------------------------- what it carries
#define GT vec3(-.015,1.330,-.165)
float g_bag(vec3 p){vec3 q=p-vec3(.03,1.03,-.335);float d=sdEll(q-vec3(0.,.03,.01),vec3(.175,.215,.150));d=smin(d,sdEll(q-vec3(.01,-.125,-.02),vec3(.200,.130,.175)),.09);d=smin(d,sdCone(p,vec3(.02,1.17,-.30),GT,.105,.030),.10);
 // what is in it presses out: the corner of a box, a cup's foot, a skull, a thigh bone
 d=smin(d,sdRBox(ry(rz(q-vec3(.130,-.045,-.090),.5),.6),vec3(.062,.050,.058),.006),.030);d=smin(d,sdEll(q-vec3(-.125,-.085,-.105),vec3(.070,.078,.075)),.030);d=smin(d,sdCone(q,vec3(-.10,.04,-.11),vec3(.09,.13,-.10),.024,.020),.035);d=smin(d,length(q-vec3(.105,.145,-.100))-.034,.02);d=smin(d,sdEll(q-vec3(.02,-.19,-.10),vec3(.075,.045,.065)),.03);
 float a=atan(q.x,q.z);d+=(.020*pow(abs(sin(a*4.5+1.4*sin(p.y*8.))),.7)-.010)*sst(1.02,1.24,p.y);                                                       // drawn together under the knot
 d+=.0085*sin(p.y*46.+5.*sin(a*2.)+3.*sin(q.x*17.))*sst(1.12,.92,p.y)+.007*sin(q.x*38.+q.y*31.+3.*sin(q.y*21.));return d;}
vec2 g_sack(vec3 p){float d=g_bag(p);vec2 r=vec2(d,SACK);
 {vec3 c=p-GT;vec3 u=normalize(vec3(-.05,.55,.42));float y=dot(c,u);vec3 w=c-u*y;float a=atan(w.x,w.z);float R=.030+.55*max(y,0.);r=U(r,vec2(max(abs(length(w)-R-.006*sin(a*8.))-.007,max(-y,y-.085-.012*sin(a*5.)))*.7,SACK));r=U(r,vec2((length(vec2(length(w)-.034,y))-.0125)*.85,WOOD));}                                    // tied, its lips above the knot
 {vec3 q=p-vec3(.03,1.03,-.335);float g1=abs(q.x+.25*q.y-.012),g2=abs(q.y+.02-.18*q.x);float ro=length(vec2(g1,d-.004))-.0115;ro=min(ro,length(vec2(g2,d-.004))-.0115);ro-=.0018*sin((q.x+q.y)*260.);r.x+=.018*exp(-min(g1,g2)*46.)*step(p.y,1.22);if(p.y<1.24)r=U(r,vec2(ro*.7,WOOD));}
 // a patch in another cloth, sewn badly
 {vec3 q=p-vec3(-.075,1.075,-.505);float e=max(max(abs(q.x+.15*q.y)-.062,abs(q.y-.1*q.x)-.055),abs(d-.004)-.006);r=U(r,vec2(e*.8,RAG));for(int i=0;i<6;i++){float f=float(i)*1.047;vec2 k=vec2(cos(f)*.063,sin(f)*.056);float st=max(length(q.xy-k-(q.xy-k)*0.)-.013,abs(d-.010)-.004);st=max(st,abs((q.xy-k).x*sin(f)-(q.xy-k).y*cos(f))-.0035);r=U(r,vec2(st,LINEN));}}
 return r;}
vec2 g_loot(vec3 p){                                                                                                    // comes out at the top when it has taken: a branched candlestick, a cup, a dead man's hand with its ring
 vec2 r=vec2(1e3,GOLD);vec3 u=normalize(vec3(.30,1.,-.10));vec3 q=along(p,vec3(.03,1.24,-.27),vec3(.03,1.24,-.27)+u,vec3(1.,0.,0.));
 float d=length(q.xz)-.0125-.006*sst(.5,1.,ridge(q.y*13.));d=max(d,max(-q.y,q.y-.33));for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 k=q-vec3(s*.052,.235,0.);float t=max(length(vec2(length(k.xy)-.052,k.z))-.0095,k.y);d=min(d,t);d=min(d,max(length(vec2(q.x-s*.104,q.z))-.0100,abs(q.y-.262)-.028));d=min(d,sdCyl(q-vec3(s*.104,.292,0.),.021,.005));}
 d=min(d,sdCyl(q-vec3(0.,.330,0.),.023,.006));r=U(r,vec2(d*.85,GOLD));r=U(r,vec2(min(sdCyl(q-vec3(0.,.365,0.),.0125,.032),min(sdCyl(q-vec3(.104,.315,0.),.0115,.022),sdCyl(q-vec3(-.104,.310,0.),.0115,.016))),WAX));
 vec3 c=rz(rx(p-vec3(-.115,1.385,-.255),.35),.55);float cu=max(abs(length(c*vec3(1.,.72,1.))-.050)-.0065,c.y-.022);cu=min(cu,max(length(c.xz)-.010,abs(c.y+.095)-.035));cu=min(cu,sdCyl(c-vec3(0.,-.128,0.),.034,.006));cu=min(cu,length(vec2(length(c.xz)-.0475,c.y-.022))-.0075);r=U(r,vec2(cu*.85,GOLD));
 r=U(r,handat(p,vec3(.155,1.235,-.245),vec3(.55,.80,.25),vec3(.3,-.3,.9),1.05,1.,.65,1.4,SKIN));r=U(r,vec2(sdCone(p,vec3(.155,1.235,-.245),vec3(.10,1.13,-.30),.021,.026),SKIN));return r;}
vec2 g_keys(vec3 p){vec3 c=p-vec3(.165,.800,.115);vec2 r=vec2(length(vec2(length(c.yz)-.062,c.x))-.0085,IRON);
 for(int i=0;i<6;i++){float f=float(i),a=(f-2.5)*.36,s=.85+.4*h11(f*3.3);vec2 d2=vec2(sin(a),-cos(a));vec3 o=vec3((mod(f,2.)-.5)*.018,d2.y*.062,d2.x*.062);vec3 q=c-o;vec2 g=vec2(sin(a*.45),-cos(a*.45));float y=dot(q.yz,g.yx),z=dot(q.yz,vec2(-g.x,g.y));z=dot(q.zy,vec2(g.y,-g.x));float L=.115*s;
  float k=length(vec2(length(vec2(y-.012,z))-.017*s,q.x))-.0052;k=min(k,max(length(vec2(q.x,z))-.0058,abs(y-.035-L*.5)-L*.5));k=min(k,sdBox(vec3(q.x,y-.026-L,z-.013),vec3(.0032,.006,.013)));k=min(k,sdBox(vec3(q.x,y-.010-L,z-.010),vec3(.0032,.0045,.010)));r=U(r,vec2(k*.85,mod(f,3.)==0.?GOLD:mod(f,3.)==1.?IRON:RUST));}
 return r;}
// ---------------------------------------------------------------- all, paint
vec2 g_all(vec3 p){vec2 r=g_torso(p);if(p.y>1.05){r=U(r,g_head(p));r=U(r,g_hood(p));}if(p.y>.85)r=U(r,g_mantle(p));if(p.z<.0&&p.y>.7)r=U(r,g_sack(p));if(p.y<.95){r=U(r,g_skirt(p));r=U(r,g_ll(p));r=U(r,g_rl(p));}if(p.x>.1)r=U(r,g_la(p));if(p.x<-.1)r=U(r,g_ra(p));return r;}
vec2 g_bagw(vec3 p){return g_sack(p);}
vec2 g_paint(vec3 p){vec3 q=g_fq(p);float n=fbm(p*17.);float dirt=sst(.40,.0,p.y+.2*(n-.5))*.85;dirt=max(dirt,sst(.58,.74,vnoise(p*vec3(9.,5.,9.)+2.))*.75);
 float bl=sst(.012,.003,sdEll(vec3(q.x,q.y+.078-q.x*q.x*7.,q.z-.098),vec3(.044,.0135,.036)))*.55;float s=length((mir(q)-vec3(.0335,-.004,.088))*vec3(1.,1.3,.6));bl=max(bl,sst(.034,.024,s)*step(0.,q.z)*.40);bl=max(bl,sst(.03,.0,length(p-vec3(-.246,.70,.33))-.10)*sst(.5,.62,n)*.0);
 {vec3 u=q-vec3(.034,.0,.10);bl=max(bl,sst(.028,.010,length(u*vec3(1.,1.,.4)))*.9);}if(p.y>1.15&&p.z>.2)dirt*=.35;return vec2(bl,dirt);}
