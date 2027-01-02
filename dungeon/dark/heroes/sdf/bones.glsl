// What the four friends share: material numbers (quarters: dark/hands/gear.gdshader), forms of armour and cloth, and the skeleton. A hero looks along +z, his right hand at -x. Metres.
#define SH(s) vec3((s)*.195,1.42,-.01)
#define EL(s) vec3((s)*.255,1.145,-.04)
#define WR(s) vec3((s)*.265,.895,.03)
#define HP(s) vec3((s)*.095,.93,0.)
#define KN(s) vec3((s)*.105,.50,.025)
#define AN(s) vec3((s)*.110,.085,-.02)
#define SKULL vec3(0.,1.650,.030)
// ------------------------------------------------------------------ the skull: long, stern, clean. q from its middle; crown at +.103, chin at -.13
float skcase(vec3 q){vec3 e=mirrorx(q);
  float d=sdEll(q-vec3(0.,.022,-.022),vec3(.0720,.080,.094));d=smin(d,sdEll(q-vec3(0.,.026,.026),vec3(.0600,.058,.052)),.02);
  d=smin(d,sdCone(q,vec3(0.,-.034,.034),vec3(0.,-.074,.054),.0400,.0290),.020);                                              // the face, long and narrow
  d=smin(d,sdCone(e,vec3(.0050,-.0020,.0800),vec3(.0560,.0130,.0560),.0098,.0090),.007);                                        // the brow, rising outwards
  d=smin(d,sdCone(e,vec3(.0560,.0120,.0560),vec3(.0600,-.0300,.0440),.0080,.0090),.007);                                        // the outer rim of the socket
  d=smin(d,sdCone(e,vec3(.0210,-.0480,.0700),vec3(.0600,-.0320,.0460),.0100,.0125),.008);                                       // cheek bones
  d=smin(d,sdCaps(e,vec3(.0620,-.0320,.0400),vec3(.0720,-.0250,-.0120),.0062),.005);
  d=smax(d,-sdEll(e-vec3(.0800,-.0020,.0240),vec3(.0190,.0340,.0290)),.012);                                                  // temples
  vec3 o=e-vec3(.0315,-.0165,.0800);o.xy=mat2(.940,.342,-.342,.940)*o.xy;                                                      // sockets: their roof falls towards the nose
  d=smax(d,-(length(max(abs(o)-vec3(.0125,.0075,.020),0.))-.0088),.004);
  vec3 n=q-vec3(0.,-.0460,.0800);float nx=abs(n.x);d=smax(d,-max(max(nx-.0118+.52*max(n.y+.004,0.),nx*.75-(n.y+.0195)),max(max(n.y-.0190,-.0205-n.y+max(.0042-nx,0.)*2.2),-n.z-.018)),.002);                            // the nose
  d=smax(d,-sdEll(e-vec3(.0520,-.0700,.0380),vec3(.0190,.0260,.0300)),.008);                                                   // under the cheek
  d+=.0016*vnoise(q*60.)-.0008;return d;}
vec3 teeth(vec3 r,vec3 q,float y,float up,float zf){float w=.0088,x=clamp(floor(q.x/w)+.5,-3.5,3.5),X=x*w,z=zf-X*X*15.,l=.0072*(1.-.10*abs(abs(x)-.5))*(h11(x*7.7+up)<.16?.45:1.);
   vec3 t=q-vec3(X,y-up*l*.5,z);return A(r,(length(max(abs(t)-vec3(.0022,l*.7,.0030),0.))-.0020)*.9,BONE,.05+.35*step(.7,h11(x*3.3+up*2.)));}
vec3 skull(vec3 q){vec3 r=N3();vec3 e=mirrorx(q);float d=skcase(q);
  float crack=max(abs(q.x-.022-.010*sin(q.y*90.)-.006*sin(q.y*230.))-.0011,max(.024-q.y,-q.z));d=max(d,-(crack-.0004));       // one old crack over the brow
  r=A(r,d*.85,BONE,.15+.35*smoothstep(.0,-.08,q.y));
  r=A(r,sdEll(e-vec3(.0310,-.0170,.0440),vec3(.0240,.0210,.0190)),VOID,0.);r=A(r,sdEll(q-vec3(0.,-.0460,.0480),vec3(.0130,.0190,.0180)),VOID,0.);
  r=A(r,length(e-vec3(.0290,-.0185,.0620))-.0068,EYE,0.);
  r=teeth(r,q,-.0880,1.,.0790);
  return r;}
vec3 jaw(vec3 q){vec3 r=N3();vec3 e=mirrorx(q);                                       // hangs on (.066,-.045,-.012)
  float d=smin(sdCone(e,vec3(.0660,-.0430,-.0100),vec3(.0570,-.0960,.0040),.0085,.0120),sdCone(e,vec3(.0570,-.0960,.0040),vec3(.0180,-.1220,.0600),.0120,.0120),.008);
  d=smin(d,sdEll(q-vec3(0.,-.1230,.0640),vec3(.0240,.0140,.0110)),.010);r=A(r,d*.85,BONE,.3);
  r=teeth(r,q,-.1050,-1.,.0745);r=A(r,sdEll(q-vec3(0.,-.0980,.0200),vec3(.0400,.0260,.0400)),VOID,0.);return r;}
// ------------------------------------------------------------------ the rest of the bones
vec3 spine(vec3 r,vec3 p,float y0,float y1){float st=.034,y=clamp(floor((p.y-y0)/st)+.5,.5,floor((y1-y0)/st)-.5)*st+y0;vec3 q=p-vec3(0.,y,-.045);r=A(r,sdEll(q,vec3(.026,.0150,.024)),BONE,.35);r=A(r,sdCone(q,vec3(0.,0.,-.02),vec3(0.,-.010,-.050),.009,.004),BONE,.3);r=A(r,sdCaps(p,vec3(0.,y0,-.045),vec3(0.,y1,-.045),.014),BONE,.6);return r;}
vec3 ribs(vec3 r,vec3 p){for(int i=0;i<6;i++){float f=float(i),y=1.165+f*.044,w=.118+.028*sin((f+.6)/6.2*3.14)-.012*f*step(3.5,f);vec2 q=vec2(p.x/w,(p.z+.0)/(w*.78));float l=(length(q)-1.)*w*.8;float dy=p.y-y+.30*(p.z-.02);r=A(r,(length(vec2(l,dy))-.0098)*.85,BONE,.35);}
  r=A(r,sdCone(p,vec3(0.,1.20,.098),vec3(0.,1.39,.078),.013,.020)*.9,BONE,.3);return r;}
vec3 pelvis(vec3 r,vec3 p){vec3 e=mirrorx(p);float d=smin(sdCone(e,vec3(.02,.965,-.05),vec3(.115,1.02,-.005),.030,.022),sdCone(e,vec3(.115,1.02,-.005),vec3(.045,.90,.045),.022,.018),.03);return A(r,d*.8,BONE,.3);}
vec3 armbone(vec3 r,vec3 p,float s){r=A(r,phal(p,SH(s),EL(s),.0270),BONE,.25);r=A(r,length(p-SH(s))-.030,BONE,.25);r=A(r,length((p-EL(s))*vec3(.8,1.,1.))-.0255,BONE,.25);return r;}
vec3 forebone(vec3 r,vec3 p,float s){vec3 o=vec3(.004,0.,.0125);r=A(r,phal(p,EL(s)+o,WR(s)+o*.9,.0165),BONE,.25);r=A(r,phal(p,EL(s)-o,WR(s)-o*.9,.0150),BONE,.25);r=A(r,length((p-WR(s))*vec3(1.,1.1,1.))-.0225,BONE,.35);return r;}
// the fist: the same hand as in dark/hands, in its own space: grip along y, knuckles at -z, back of the hand at +x
vec3 fist(vec3 p,float s){vec3 q=p-(WR(s)+vec3(-s*.052,-.086,.03));return vec3(s*q.x,q.z,q.y);}
void hfj(int j,out vec3 a,out vec3 b,out vec3 c,out vec3 d){float y=.0475-.0315*float(j),k=j==3?.88:j==1?1.06:1.;a=vec3(.052,y,-.004);b=vec3(.037,y,-.054*k);c=vec3(-.019,y-.003,-.056*k);d=vec3(-.043,y-.007,-.016);}
vec3 handbone(vec3 r,vec3 q,float m,float fat){for(int j=0;j<4;j++){vec3 a,b,c,d;hfj(j,a,b,c,d);r=A(r,phal(q,vec3(.054,-.018-.006*(float(j)-1.5),.066),a,.0115+fat),m,.3);r=A(r,phal(q,a,b,.0125+fat),m,.2);r=A(r,phal(q,b,c,.0115+fat),m,.2);r=A(r,sdCone(q,c,d,.0100+fat*.6,.0060),BONE,.2);}
  r=A(r,phal(q,vec3(.047,.030,.052),vec3(.014,.0815,.030),.0135+fat),m,.2);r=A(r,phal(q,vec3(.014,.0815,.030),vec3(-.029,.074,-.006),.0120+fat),m,.2);r=A(r,sdCone(q,vec3(-.029,.074,-.006),vec3(-.052,.062,-.022),.0095,.0050),BONE,.2);
  r=A(r,sdEll(q-vec3(.050,-.012,.070),vec3(.018,.040,.020)),m,.4);return r;}
vec3 legbone(vec3 r,vec3 p,float s){r=A(r,phal(p,HP(s),KN(s),.0330),BONE,.25);r=A(r,sdEll(p-KN(s)-vec3(0.,.005,.018),vec3(.030,.032,.022)),BONE,.2);return r;}
vec3 shinbone(vec3 r,vec3 p,float s){r=A(r,phal(p,KN(s),AN(s),.0290),BONE,.25);r=A(r,phal(p,KN(s)+vec3(s*.024,-.02,-.012),AN(s)+vec3(s*.020,0.,0.),.0140),BONE,.3);return r;}
vec3 footbone(vec3 r,vec3 p,float s){vec3 a=AN(s);r=A(r,sdEll(p-vec3(a.x,.035,-.045),vec3(.026,.032,.040)),BONE,.3);r=A(r,sdEll(p-a-vec3(0.,-.022,.015),vec3(.030,.030,.045)),BONE,.35);
  for(int i=0;i<4;i++){float x=(float(i)-1.5)*.0195;vec3 b=vec3(a.x+x,.030,.070),c=vec3(a.x+x*1.25+s*.004,.013,.125-.010*abs(float(i)-1.2)),d=c+vec3(x*.15,-.003,.040);r=A(r,phal(p,a+vec3(x*.6,-.030,.02),b,.0115),BONE,.3);r=A(r,phal(p,b,c,.0105),BONE,.3);r=A(r,sdCone(p,c,d,.0085,.0040),BONE,.3);}return r;}
vec3 boot(vec3 p,float s,float m){vec3 r=N3(),a=AN(s),q=p-vec3(a.x+s*.008,0.,0.);float h=.056+.05*smoothstep(.10,-.04,p.z);float f=sdRBox(q-vec3(0.,h*.5+.002,.048),vec3(.043-.012*smoothstep(.06,.16,p.z),h*.5,.120),.026);
  r=A(r,smin(f,sdCone(p,a+vec3(0.,.07,0.),a+vec3(0.,-.04,.01),.050,.048),.03),m,.4);r=A(r,sdRBox(q-vec3(0.,.010,.048),vec3(.048,.010,.126),.008),LEATHER,.7);return r;}
