// THE BLOAT. Metres, looks along +z, its left = +x. Three or four of the drowned under one skin: a face torn open in front, another still under the skin above it, a rope round all of them.
#define FZ 1.72
vec3 b_fq(vec3 p){vec3 q=(p-vec3(.03,1.02,.475))/FZ;q=rx(q,.24);return rz(q,-.17);}                          // the great face: thrown back, crooked
vec3 b_gq(vec3 p){vec3 q=(p-vec3(-.30,1.275,.095))/1.42;q=ry(q,.38);q=rx(q,.30);return rz(q,.30);}               // the one that never came out
float b_mouth(vec3 q);
float b_h(vec3 p){return dot(p-vec3(0.,.395,.55),normalize(vec3(-.30,1.,.36)));}                                 // height over the rope's plane
float b_an(vec3 p){return atan(p.x,p.z);}
float b_core(vec3 p){
 float d=sdEll(p-vec3(.02,.36,.09),vec3(.53,.38,.48));
 d=smin(d,sdEll(p-vec3(-.06,.40,-.30),vec3(.46,.40,.38)),.15);
 d=smin(d,sdEll(p-vec3(-.02,.07,-.02),vec3(.66,.13,.60)),.16);
 d=smin(d,sdEll(p-vec3(.05,.80,.05),vec3(.40,.36,.36)),.14);
 d=smin(d,sdEll(p-vec3(-.22,1.07,-.16),vec3(.31,.33,.33)),.11);
 d=smin(d,sdEll(p-vec3(.29,.97,-.20),vec3(.25,.27,.28)),.08);
 return d;}
float b_skin(vec3 p){float d=b_core(p),h=b_h(p),a=b_an(p);
 // what presses against it from within
 d=smin(d,sdCone(p,vec3(.20,.34,.18),vec3(.50,.50,.44),.12,.075),.07);d=smin(d,sdCone(p,vec3(.50,.50,.44),vec3(.44,.10,.52),.070,.05),.05);d=smin(d,sdEll(p-vec3(.505,.505,.455),vec3(.062,.058,.056)),.03);          // a knee
 d=smin(d,sdCone(p,vec3(-.30,.78,.18),vec3(-.44,.60,.36),.075,.05),.06);
 {vec2 hd=handat(p,vec3(-.30,.52,.545),vec3(-.28,1.,-.18),vec3(.32,-.20,-1.),1.30,-1.,.12,1.5,SKIN);d=smin(d,hd.x+.004,.040);}                                                   // a palm
 d=smin(d,sdCone(p,vec3(-.10,.26,.20),vec3(-.36,.27,.47),.13,.085),.06);d=smin(d,sdCone(p,vec3(-.36,.27,.47),vec3(-.16,.055,.62),.078,.046),.05);d=smin(d,sdCone(p,vec3(-.16,.055,.62),vec3(-.02,.040,.70),.044,.026),.04);          // another one's leg, folded under
 // ribs of the one on top, her spine, the blade of a shoulder
 {vec3 q=p-vec3(-.22,1.05,-.16);float y=(q.y+.30*q.z-.25*abs(q.x))/.074;float m=sst(.10,.26,length(q.xz))*sst(-.30,-.18,q.y)*sst(.26,.12,q.y);d-=.017*m*sst(.35,.95,ridge(y));}
 {float z=clamp(p.z,-.62,.0),t=(z+.62)/.62;vec3 c=vec3(mix(-.10,-.24,t),mix(.72,1.40,sst(0.,1.,t)),0.);float i=(floor(t*8.)+.5)/8.,zc=-.62+.62*i;vec3 k=vec3(mix(-.10,-.24,i),mix(.74,1.405,sst(0.,1.,i)),zc);d=smin(d,sdEll(p-k,vec3(.034,.040,.028)),.035);}
 d=smin(d,sdCone(p,vec3(-.46,1.12,-.12),vec3(-.40,.86,-.40),.06,.03),.06);
 d=smin(d,sdCone(p,vec3(.40,1.14,-.06),vec3(.50,.84,-.26),.05,.03),.05);
 // the second face: brow, cheeks, an open mouth, all under the skin
 {vec3 q=b_gq(p);float f=f_bone(q);f=smax(f,-sdEll(mir(q)-vec3(.034,-.006,.090),vec3(.026,.021,.032)),.012);f=smin(f,sdCone(mir(q),vec3(.055,-.05,.01),vec3(.018,-.150,.050),.020,.020),.03);f=smin(f,sdEll(q-vec3(0.,-.10,.02),vec3(.040,.060,.040)),.03);f=smax(f,-sdEll(q-vec3(.004,-.096,.074),vec3(.028,.050,.050)),.012);d=smin(d,f*1.42,.040);}
 // skin gathers in folds at the rope and hangs over it
 float g=exp(-h*h*520.);d+=.050*g;float near=exp(-abs(h)*11.);d+=.0075*sin(a*27.+4.*vnoise(p*7.))*near;d-=.020*exp(-pow((h-.085)*17.,2.));
 d+=.012*(vnoise(p*6.5)-.5)+.006*(vnoise(p*15.)-.5);
 // a fold round the great face, where it was pushed through
 {vec3 q=b_fq(p);float l=length(q*vec3(1.,.80,1.)-vec3(0.,-.028,.02));float r=.118;float t=atan(q.x,q.y);d=smin(d,length(vec2(l-r,(q.z+.035)*.8))*FZ-.026-.006*sin(t*9.),.045);d+=.010*sin(t*19.+3.*sin(t*3.))*sst(.26,.13,l)*sst(.08,.13,l);}
 return d;}
float b_maw(vec3 p){return b_mouth(b_fq(p))*FZ;}
vec2 b_body(vec3 p){float d=b_skin(p);float m=1e3;d=smax(d,-sdEll(p-vec3(.03,.72,.46),vec3(.11,.20,.10)),.06);
 // two dark places more: under the arm and where the shoulders part
 float o=sdEll(rz(p-vec3(-.02,1.235,.10),.45),vec3(.030,.12,.10));o=min(o,sdEll(rz(p-vec3(.345,.80,.33),-.35),vec3(.035,.115,.10)));o=min(o,sdEll(rz(p-vec3(-.425,.905,.17),.5),vec3(.030,.095,.10)));o+=.02*(vnoise(p*18.)-.5);
 float c=smax(d,-m,.02);c=smax(c,-o,.025);c=max(c,.004-p.y);
 float w=min(m,o);return vec2(c,w<.007?HOLLOW:SKIN);}
vec2 b_guts(vec3 p){float d=b_core(p)+.075+.03*(vnoise(p*9.)-.5);d+=.02*sin(p.y*40.+6.*vnoise(p*5.));return vec2(max(d,.03-p.y),HOLLOW);}
// ---------------------------------------------------------------- the great face: skull, a mouth drawn down as far as skin goes, cheeks torn to strings, all one piece
float b_mouth(vec3 q){vec3 m=q-vec3(.002,-.142,.082);float w=.036+.010*sst(-.07,.05,-m.y)*sst(.10,.03,abs(m.y));float d=sdEll(m,vec3(w,.090,.080));return smin(d,sdEll(q-vec3(0.,-.130,.012),vec3(.036,.062,.050)),.02);}
vec2 b_face(vec3 p){vec3 q=b_fq(p),e=mir(q);
 float d=f_bone(q);
 float low=smin(sdCone(q,vec3(0.,-.045,.022),vec3(0.,-.215,.046),.064,.046),sdEll(q-vec3(0.,-.236,.068),vec3(.040,.026,.036)),.03);
 low=smin(low,sdCone(e,vec3(.062,-.040,.010),vec3(.052,-.165,.036),.018,.016),.02);low=smin(low,sdCone(e,vec3(.052,-.165,.036),vec3(.016,-.240,.092),.017,.016),.02);d=smin(d,low,.022);      // the jaw's bone under it
 // skin drawn in folds from the cheek bones to the corners of the mouth
 float cx=e.x;d+=.0030*sin(cx*330.+q.y*26.+2.*sin(q.y*30.))*sst(.024,.040,cx)*sst(-.02,-.06,q.y)*sst(-.23,-.18,q.y);
 float s=sdEll(rz(e-vec3(.0335,-.006,.085),-.25),vec3(.0245,.0190,.034));d=smax(d,-s,.008);                                                   // sockets
 d=smin(d,(length(vec2(s+.001,(q.z-.078)*.45+.0))-.0052),.006);                                                                               // swollen lids round them
 d=smax(d,-sdEll(e-vec3(.058,-.086,.044),vec3(.016,.034,.026)),.014);                                                                         // where cheeks were
 d=smax(d,-sdEll(e-vec3(.0055,-.040,.108),vec3(.0042,.007,.014)),.003);
 d+=.0016*sin(q.y*300.+6.*sin(q.x*50.))*sst(.045,.07,q.y)*step(0.,q.z);
 float m=b_mouth(q);float lip=length(vec2(m-.002,(q.z-.088+.55*max(-q.y-.17,0.))*.42))-.0068;lip=max(lip,-q.z+.05);d=smin(d,lip,.010);
 vec2 r=vec2(smax(d,-m,.005),(s<.0050||m<.0045)?HOLLOW:SKIN);
 r=U(r,vec2(teeth(q,vec3(0.,-.070,.107),.034,.034,4.,.030,.0068),TOOTH));r=U(r,vec2(teeth(q,vec3(.002,-.218,.106),.028,.030,3.5,-.024,.0062),TOOTH));
 r=U(r,vec2(smin(sdCone(q,vec3(0.,-.200,.030),vec3(.006,-.205,.090),.016,.014),sdCone(q,vec3(.006,-.205,.090),vec3(.020,-.262,.120),.014,.007),.012),FLESH));                             // the tongue over the lip
 for(int i=0;i<6;i++){float f=float(i),z=mod(f,2.)*2.-1.,j=floor(f/2.),h=h11(f*5.1);vec3 a=vec3(z*(.030-.007*j),-.076-.004*j,.090+.010*j),b=vec3(z*(.031-.008*j),-.200-.008*j,.082+.010*j),c=mix(a,b,.5)+vec3(z*(.004-.010*h),.0,-.012);if(i==3||i==4)continue;
  r=U(r,vec2(smin(sdCone(q,a,c,.0062,.0024),sdCone(q,c,b,.0024,.0062),.004),FLESH));}                                                         // strings that still hold
 // one eye is left, white and swollen, the other ran out
 r=U(r,vec2(length(q-vec3(.0335,-.006,.070))-.0172,LINEN));r=U(r,vec2(length(q-vec3(.0335,-.0090,.0835))-.0070,EYE));
 r=U(r,vec2(sdCone(q,vec3(-.034,-.016,.078),vec3(-.046,-.070,.064),.0085,.0040),HOLLOW));
 for(int i=0;i<8;i++){float f=float(i)-3.5,h=h11(f*3.3+9.);vec3 a=vec3(f*.018,.110-.0022*f*f,.012+.01*h),b=vec3(f*.026+.008*(h-.5),.070-.0035*f*f,.076-.0036*f*f+.010),c=vec3(f*.030+.012*(h-.5),.030-.07*h,.092-.0045*f*f+.006);r=U(r,vec2(smin(sdCone(q,a,b,.0075,.0055),sdCone(q,b,c,.0055,.0018),.004),HAIR));}
 r.x*=FZ;return r;}
// ---------------------------------------------------------------- arms and legs of others
#define LS vec3(.42,.80,.18)
#define LE vec3(.75,.68,.34)
#define LW vec3(.64,.125,.62)
#define RS vec3(-.42,.70,.20)
#define RE vec3(-.77,.50,.30)
#define RW vec3(-.55,.100,.70)
#define TS vec3(-.06,1.22,-.20)
#define TE vec3(.23,1.46,-.04)
#define TW vec3(.42,1.235,.19)
vec2 b_la(vec3 p){float d=limb(p,LS,LE,.092,.056,vec3(0.,1.,0.));d=smin(d,sdEll(p-LE-vec3(.012,.010,0.),vec3(.054,.054,.054)),.03);d=smin(d,limb(p,LE,LW,.066,.036,vec3(1.,0.,0.)),.03);d=smin(d,sdCone(p,LW,LW+vec3(-.004,-.050,.036),.039,.036),.02);
 {vec3 q=along(p,LE,LW,vec3(1.,0.,0.));d-=.004*sst(.4,.9,ridge(q.y*26.+.4*sin(atan(q.z,q.x))))*sst(.10,.0,q.y);}
 vec2 r=vec2(d+.004*(vnoise(p*22.)-.5),SKIN);
 return S2(r,handat(p,LW+vec3(-.004,-.055,.030),vec3(-.10,-.16,1.),vec3(0.,1.,.12),1.38,1.,-.42,1.7,SKIN),.018);}
vec2 b_ra(vec3 p){float d=limb(p,RS,RE,.080,.045,vec3(0.,1.,0.));d=smin(d,sdEll(p-RE-vec3(-.010,.006,0.),vec3(.045)),.03);d=smin(d,limb(p,RE,RW,.052,.029,vec3(1.,0.,0.)),.03);d=smin(d,sdCone(p,RW,RW+vec3(.004,-.036,.032),.033,.031),.02);
 vec2 r=vec2(d+.004*(vnoise(p*22.)-.5),SKIN);
 r=S2(r,handat(p,RW+vec3(.004,-.042,.026),vec3(.22,-.14,1.),vec3(0.,1.,.12),1.30,-1.,-.40,1.6,SKIN),.016);
 return r;}
// a sleeve is left on it, torn off below the elbow
vec2 b_sleeve(vec3 p){vec3 q=along(p,RS,RE,vec3(0.,1.,0.));float a=atan(q.z,q.x),rr=mix(.112,.080,clamp(q.y/.38,0.,1.))+.007*sin(a*5.+q.y*40.)+.006*sin(q.y*70.+a*2.);float s=abs(length(q.xz)-rr)-.007;s=max(s,max(-q.y-.02,q.y-.345-.045*sin(a*3.)-.02*sin(a*8.)));return vec2(s*.7,RAG);}
vec2 b_ta(vec3 p){float d=limb(p,TS,TE,.070,.038,vec3(0.,0.,1.));d=smin(d,sdEll(p-TE,vec3(.040)),.02);d=smin(d,limb(p,TE,TW,.044,.024,vec3(1.,0.,0.)),.02);d=smin(d,sdEll(p-TW,vec3(.028)),.015);
 return S2(vec2(d,SKIN),handat(p,TW+vec3(.003,-.004,.004),vec3(.22,-1.,.22),vec3(.35,.3,1.),1.15,1.,.30,.9,SKIN),.014);}
vec2 b_foot(vec3 p,vec3 k,vec3 n,vec3 a,vec3 f){float d=limb(p,k,n,.092,.055,vec3(1.,0.,0.));d=smin(d,sdEll(p-n,vec3(.054)),.03);d=smin(d,limb(p,n,a,.054,.031,vec3(1.,0.,0.)),.03);
 d=smin(d,sdCone(p,a,f,.036,.026),.025);for(int i=0;i<4;i++){float x=(float(i)-1.5)*.020;d=smin(d,sdCone(p,f+vec3(x,0.,.02),f+vec3(x*1.3,-.012,-.045+.008*float(i)),.0115,.008),.008);}
 return vec2(d,SKIN);}
vec2 b_ll(vec3 p){return b_foot(p,vec3(.24,.24,-.40),vec3(.40,.20,-.68),vec3(.27,.055,-.93),vec3(.28,.045,-1.06));}
vec2 b_rl(vec3 p){return b_foot(p,vec3(-.26,.24,-.42),vec3(-.44,.13,-.64),vec3(-.50,.05,-.90),vec3(-.56,.045,-1.02));}
// ---------------------------------------------------------------- rope and rags
float b_twist(vec2 c,float s,float r){float a=atan(c.y,c.x);return length(c)-r*(1.+.20*cos(3.*a+s));}
vec2 b_rope(vec3 p){float c=b_core(p)-.004,h=b_h(p),a=b_an(p);float d=length(vec2(c-.002,h-.024))-.029;d=min(d,length(vec2(c-.006,h+.032+.012*sin(a*2.+1.)))-.028);      // round and plain: horde.gdshader twists it (twist)
 vec3 k=p-vec3(-.335,.262,.455);d=min(d,b_twist(vec2(length(k.xy)-.040,k.z-.012),atan(k.x,k.y)*9.,.024));d=min(d,sdEll(k,vec3(.040,.046,.034))+.004*sin(k.y*150.+k.x*90.));   // the knot
 return vec2(d*.7,WOOD);}
vec2 b_end(vec3 p){vec3 a=vec3(-.340,.245,.500),b=vec3(-.352,-.06,.520);a=vec3(-.34,.80,.50);b=vec3(-.34,.22,.50);vec3 q=along(p,a,b,vec3(1.,0.,0.));float d=b_twist(q.xz,q.y*70.,.021);d=max(d,max(-q.y,q.y-.55));
 float f=1e3;for(int i=0;i<5;i++){float g=float(i)*1.2566;vec3 s=vec3(cos(g)*.010,.54,sin(g)*.010);f=min(f,sdCone(q,s,s+vec3(cos(g)*.022,.07,sin(g)*.022),.008,.003));}return vec2(min(d*.75,f),WOOD);}
vec2 b_rag(vec3 p){float c=b_core(p),h=b_h(p),a=b_an(p);                                                      // what they wore, wet, held by the rope, in strips to the floor; the knee comes through
 float k=sdCone(p,vec3(.50,.50,.44),vec3(.44,.10,.52),.070,.05);c=smin(c,k,.05);c=smin(c,sdCone(p,vec3(-.10,.26,.20),vec3(-.36,.27,.47),.13,.085),.06);
 float low=sst(-.02,-.34,h);float f=(.026*sin(a*9.+2.5*sin(a*2.)+p.y*2.)+.006*sin(a*23.+p.y*7.))*low;float d=abs(c-.022-.060*low*low-f)-.010;
 float cut=ridge(a*2.07+.35*sin(p.y*5.+floor(a*2.07)*3.));float slit=(.12+.50*low)*(.6+.6*h11(floor(a*2.07+.5)))-cut;                                                                      // gaps between the strips, wider below
 float hem=.012+.20*pow(h11(floor(a*2.07)*5.3+2.),2.)+.03*sin(a*31.);d=max(d,max(h+.006,hem-p.y));d=max(d,slit*.10);
 float o=length((p-vec3(.47,.36,.52))*vec3(1.,.8,1.))-.150-.03*sin(atan(p.x-.47,p.y-.36)*7.);o=min(o,length((p-vec3(-.24,.10,.60))*vec3(.75,1.,1.))-.20-.03*sin(atan(p.x+.24,p.y-.1)*8.));d=max(d,-o);d=max(d,.004-p.y);return vec2(d*.6,RAG);}
// ---------------------------------------------------------------- all, paint
vec2 b_all(vec3 p){vec2 r=b_body(p);r=U(r,b_rope(p));if(p.z>.15&&abs(p.x)<.36&&p.y>.4){r=U(r,b_face(p));}if(p.x>.3)r=U(r,b_la(p));if(p.x<-.3){r=U(r,b_ra(p));r=U(r,b_sleeve(p));}if(p.y<.5)r=U(r,b_rag(p));if(p.y>1.05)r=U(r,b_ta(p));if(p.z<-.4){r=U(r,b_ll(p));r=U(r,b_rl(p));}return r;}
vec2 b_paint(vec3 p){float n=fbm(p*13.),m=b_maw(p),h=b_h(p);
 float bl=sst(.050,.0,m+.05*(n-.5))*.85*step(-.004,m);bl=max(bl,sst(.62,.80,vnoise(vec3(p.x*30.,p.y*3.5,p.z*22.)))*sst(.20,.02,m)*step(p.y,.70)*.9);                                   // it ran down from the mouth
 float o=sdEll(rz(p-vec3(-.02,1.235,.10),.45),vec3(.030,.12,.10));o=min(o,sdEll(rz(p-vec3(.345,.80,.33),-.35),vec3(.035,.115,.10)));o=min(o,sdEll(rz(p-vec3(-.425,.905,.17),.5),vec3(.030,.095,.10)));bl=max(bl,sst(.030,.0,o)*.7);
 float raw=sst(.05,.02,abs(h-.0))*sst(.52,.70,vnoise(p*9.+2.));bl=max(bl,raw*.75);
 float dirt=sst(.15,.0,p.y+.14*(n-.5))*.75;dirt=max(dirt,sst(.64,.74,vnoise(vec3(p.x*16.,p.y*3.,p.z*16.)+5.))*sst(1.5,.9,p.y)*.75);{vec3 g=b_gq(p);bl=max(bl,.0);dirt=max(dirt,sst(.030,.012,length((mir(g)-vec3(.034,-.006,.075))*vec3(1.,1.2,.6)))*.55);}
 return vec2(clamp(bl,0.,1.),clamp(dirt,0.,1.));}
