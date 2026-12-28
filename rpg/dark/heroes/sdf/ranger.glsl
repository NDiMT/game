// The Ranger: a deep pointed hood, moss green, over a skull with green lights; leather scales; the winding sheet he was buried in, worn as a scarf; quiver; a long torn cloak.
vec3 head(vec3 p){vec3 q=(p-SKULL)/1.07;vec3 r=faceonly(q);float op,d=hood(q,.046,.075,op);r=hooded(r,q,d,op,CLOTH,CLOTHB,.200);r.x*=1.07;return r;}
vec3 plume(vec3 p){vec3 q=(p-SKULL)/1.07;vec3 r=N3();float d=sdCone(q,vec3(0.,.158,-.150),vec3(0.,.090,-.235),.026,.023);d=smin(d,sdCone(q,vec3(0.,.090,-.235),vec3(.010,-.080,-.265),.022,.011),.02)+.003*sin(q.y*90.);r=A(r,d*.8,CLOTH,.3);r=A(r,length(q-vec3(.010,-.088,-.266))-.0125,GOLD,.4);r.x*=1.07;return r;}
float fr_(vec3 p){return length(vec2(p.x/.158,(p.z-.004)/.112))-1.;}
vec3 chest(vec3 p){vec3 r=N3();float ax=abs(p.x),a=atan(p.x,p.z);float w=mix(.128,.170,smoothstep(1.06,1.34,p.y))*(1.-.45*smoothstep(1.39,1.50,p.y));float b=(length(vec2(p.x/w,(p.z+.002)/(w*.70)))-1.)*w*.62;
  // leather scales in rows, each over the next
  float st=.047,k=floor((p.y-1.04)/st),v=fract((p.y-1.04)/st),u=a*(6.5)+mod(k,2.)*.5,fu=abs(fract(u)-.5);float round_=.5*fu*fu*2.;float vv=v-round_*.55;float sc=b-.012*(1.-clamp(vv,0.,1.))-.003+.010*smoothstep(.40,.5,fu)+.004*step(vv,0.);
  float hole=length((p-vec3(.100,1.150,.080))*vec3(1.,.66,.7))-.068-.012*abs(sin(a*15.))-.008*sin(p.y*60.);
  r=A(r,max(max(sc,max(p.y-1.30,1.045-p.y)),-hole)*.70,HIDE,.15+.5*h11(k*7.+floor(u)));r=A(r,max(b+.026,abs(p.y-1.25)-.19)*.8,VOID,0.);
  for(int i=0;i<4;i++){float y=1.090+float(i)*.042;vec2 e=vec2(length(vec2(p.x/.126,p.z/.088))-1.,p.y-y-.10*(p.z-.05)+.010*sin(p.x*9.));r=A(r,max((length(e*vec2(.10,1.))-.0112)*.8,-p.z),BONE,.2);}
  // the belt across his chest with four small blades in it, and the strap of the quiver
  float s1=dot(p-vec3(0.,1.25,0.),normalize(vec3(-.66,.75,0.)));r=A(r,max(max(b-.025,-(b-.008)),max(abs(s1)-.0165,1.05-p.y))*.7,LEATHER,.2);
  for(int i=0;i<4;i++){float t=float(i)*.052-.075;vec3 c=vec3(t*.75+.000,1.25+t*.66,0.);float z=sqrt(max(1.-c.x*c.x/(.155*.155),0.))*.112+.024;vec3 q=p-vec3(c.x,c.y,z);q.xy=mat2(.92,.39,-.39,.92)*q.xy;
    r=A(r,sdRBox(q-vec3(0.,.026,.004),vec3(.0062,.024,.0062),.004),EBONY,.2);r=A(r,max(max(abs(q.x)-.0105*smoothstep(-.062,-.02,q.y),abs(q.z)-.0045),max(q.y-.004,-.062-q.y))*.8,IRON,.1);r=A(r,sdRBox(q-vec3(0.,.002,.002),vec3(.0125,.0035,.007),.002),IRON,.1);}
  // the winding sheet round his neck
  float y=1.470-.030*smoothstep(.0,.12,p.z);for(int i=0;i<3;i++){float f=float(i);vec2 c=vec2(length(p.xz*vec2(.86,1.)-vec2(0.,.004))-.098-.010*f,p.y-y+.026*f+.012*sin(a*2.+f*2.1));r=A(r,(length(c)-.0205-.0035*sin(a*17.+f*3.+p.y*80.))*.75,CLOTHC,.2+.2*f);}
  // leaves of the collar
  r=A(r,leaves(p-vec3(0.,0.,-.012),1.485,1.165,vec2(.110,.095),vec2(.318,.205),13.,.25,.120),CLOTH,.35);r=A(r,leaves(p-vec3(0.,0.,-.012),1.497,1.290,vec2(.112,.097),vec2(.292,.196),11.,.6,.085),CLOTH,.15);
  return r;}
// the two ends of the sheet, down his chest
vec3 scarf(vec3 p){vec3 r=N3();vec3 q=p-vec3(-.050,0.,0.);r=A(r,rag(vec3(q.x+.022*sin(p.y*9.),q.yz),1.440,.800,.024,.036,.140,.170,2.6,.12),CLOTHC,.25+.3*smoothstep(1.05,.86,p.y));q=p-vec3(.015,0.,.010);r=A(r,rag(vec3(q.x+.016*sin(p.y*12.+2.),q.yz),1.430,1.040,.020,.030,.135,.165,5.1,.10),CLOTHC,.35);return r;}
vec3 hips(vec3 p){vec3 r=N3();float a=atan(p.x,p.z);float w=mix(.158,.130,smoothstep(.86,1.10,p.y));float b=(length(vec2(p.x/w,p.z/(w*.76)))-1.)*w*.72;
  float t,h;float d=robe(p,1.10,.640,vec2(.132,.104),vec2(.205,.190),15.,1.3,.020,.13,t,h);r=A(r,max(d,-(max(b+.004,p.y-.93)))*.9,CLOTHB,.25+.30*smoothstep(.12,.0,h));          // the skirts of his coat
  for(int k=0;k<2;k++){float s=float(k)*2.-1.;for(int i=0;i<3;i++){float f=float(i);float L;vec3 q=loc(p,vec3(s*(.135-.002*f),.985-.070*f,.050),vec3(s*(.165+.006*f),.900-.070*f,.060),vec3(s,0.,.55),L);r=A(r,lame(q,-.012,L,.070+.004*f,.008,-.034),HIDE,.2+.2*f);r=A(r,length(q-vec3(L*.80,.074+.004*f,.0))-.0065,GOLD,.4);}}
  r=A(r,max(max(b-.024,-(b-.004)),abs(p.y-1.062-.03*p.x)-.0190)*.75,LEATHER,.2);r=A(r,max(max(b-.022,-(b-.004)),abs(p.y-1.010+.10*p.x)-.0130)*.75,LEATHER,.45);
  vec3 k=p-vec3(.010,1.062,.122);r=A(r,max(sdRBox(k,vec3(.026,.024,.007),.006),-sdBox(k,vec3(.015,.013,.03))),GOLD,.2);
  r=A(r,sdRBox(p-vec3(-.140,.980,.062),vec3(.030,.042,.028),.012),LEATHER,.4);r=A(r,sdRBox(p-vec3(-.143,1.000,.080),vec3(.032,.022,.017),.006),LEATHER,.15);r=A(r,length(p-vec3(-.146,.988,.100))-.0075,GOLD,.2);
  // a long knife across his back hip
  {float L;vec3 q=loc(p,vec3(.150,1.020,-.040),vec3(.060,.840,-.150),vec3(1.,0.,-1.),L);r=A(r,sdRBox(q-vec3(L*.60,.0,0.),vec3(L*.60,.0085,.0215),.007),LEATHER,.3);r=A(r,sdRBox(q-vec3(-.012,0.,0.),vec3(.008,.012,.034),.005),IRON,.1);r=A(r,sdCaps(q,vec3(-.02,0.,0.),vec3(-.105,0.,0.),.0125),BONE,.3);r=A(r,length(q-vec3(-.112,0.,0.))-.0175,GOLD,.3);r=A(r,sdRBox(q-vec3(L*1.20,0.,0.),vec3(.022,.011,.024),.006),GOLD,.35);}
  return r;}
// quiver over the right shoulder
vec3 quiv(vec3 p){vec3 r=N3();float L;vec3 q=loc(p,vec3(-.155,1.500,-.190),vec3(.090,1.000,-.165),vec3(0.,0.,-1.),L);float x=clamp(q.x/L,0.,1.);float d=length(q.yz*vec2(1.,.82))-mix(.060,.046,x)+.004*smoothstep(.02,.0,abs(fract(x*3.)-.5)*.1);
  float o=max(d,max(-q.x,q.x-L));o=max(o,-max(d+.009,q.x-.030));r=A(r,o*.8,LEATHER,.2+.2*step(.5,fract(x*4.)));r=A(r,max(d+.012,abs(q.x-.034)-.004)*.8,VOID,0.);
  r=A(r,max(max(d-.0060,-d-.004),min(min(abs(q.x-.012)-.0130,abs(q.x-L*.45)-.0100),abs(q.x-L+.014)-.0150))*.8,HIDE,.6);r=A(r,max(max(d-.0090,-d-.004),min(abs(q.x-.003)-.0042,abs(q.x-L+.004)-.0050))*.8,GOLD,.35);
  for(int i=0;i<7;i++){float f=float(i);float an=f*2.4;vec3 c=q-vec3(0.,cos(an)*.030*step(.5,f),sin(an)*.034*step(.5,f));c.y-=c.x*.10*cos(an);c.z-=c.x*.10*sin(an);float up=.110+.045*h11(f+2.);
    r=A(r,max(length(c.yz)-.0050,max(c.x-.05,-up-c.x)),WOOD,.3);float fl=max(max(-up-c.x+.010+.5*abs(c.y),c.x+up-.080),0.);float a2=an;vec2 e=mat2(cos(a2),sin(a2),-sin(a2),cos(a2))*c.yz;e=abs(e);float vane=min(max(e.x-.0026,e.y-.0170),max(e.y-.0026,e.x-.0170));r=A(r,max(vane,max(-up-c.x+.6*max(e.x,e.y),c.x+up-.075))*.75,CLOTHC,.1+.3*mod(f,2.));}
  return r;}
vec3 cape(vec3 p){vec3 r=N3();vec3 q=vec3(p.x,p.y,-p.z);float t=clamp((1.45-p.y)/1.3,0.,1.);float d=rag(q,1.455,.185,.155,.250,.120,.225,2.2,.30);float slit=.010+.030*t+.03*sin(p.y*11.);d=max(d,-max(abs(p.x-.045+.02*sin(p.y*8.))-slit*smoothstep(.80,.55,p.y),p.y-.80));r=A(r,d,CLOTH,.2+.38*smoothstep(.75,.25,p.y));return r;}
vec3 uparm(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);float a=atan(q.y,q.z);r=A(r,sdCone(p,SH(s),EL(s),.060,.047)+.004*sin(q.x*70.+2.*sin(a*2.)),CLOTHB,.3);
  if(s>0.){for(int i=0;i<3;i++){float f=float(i),t0=.015+f*.044;r=A(r,lame(q-vec3(0.,.006,0.),t0-.02,t0+.052,.078-f*.004,.012,.006),HIDE,.2+.2*f);r=A(r,length(q-vec3(t0+.035,.082-f*.004,0.))-.0065,GOLD,.3);}}
  else for(int i=0;i<3;i++)r=A(r,max(length(q.yz)-.057+.003*float(i),abs(q.x-L*(.52+.13*float(i))-.012*sin(a+float(i)))-.0165)*.8,CLOTHC,.25+.1*float(i));
  return r;}
vec3 forearm(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/L,0.,1.),a=atan(q.y,q.z);
  if(s>0.){r=A(r,sdCone(p,EL(s),WR(s),.044,.030),CLOTHB,.4);float d=length(q.yz)-mix(.050,.037,x);r=A(r,max(d,max(L*.22-q.x,q.x-L*.97))*.8,HIDE,.2);r=A(r,max(d-.0050,min(abs(q.x-L*.24)-.007,abs(q.x-L*.95)-.007))*.8,LEATHER,.1);
    float l1=abs(fract(q.x*26.)-.5)/26.,cr=abs(abs(a)*.045-.030*abs(fract(q.x*13.)*2.-1.));r=A(r,max(max(d-.0035,cr-.0032),max(L*.27-q.x,q.x-L*.9))*.7,CLOTHC,.2);
    r=A(r,sdRBox(q-vec3(L*.60,mix(.050,.037,.6)+.003,0.),vec3(.060,.005,.016),.004),IRON,.15);}
  else{r=forebone(r,p,s);for(int i=0;i<4;i++)r=A(r,max(length(q.yz)-.0385+.002*mod(float(i),2.),abs(q.x-L*(.52+.125*float(i))-.010*sin(a+float(i)*1.7))-.0145)*.8,CLOTHC,.25+.08*float(i));r=A(r,sdCone(p,EL(s),mix(EL(s),WR(s),.30),.047,.044)+.004*sin(a*6.),CLOTHB,.4);}
  return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=handbone(N3(),q,BONE,.0006);r=A(r,sdRBox(q-vec3(.056,-.004,.038),vec3(.0185,.054,.036),.013),HIDE,.3);for(int j=0;j<4;j++){vec3 a,b,c,d;hfj(j,a,b,c,d);r=A(r,sdCone(q,a,mix(a,b,.55),.0165,.0150),HIDE,.3);}r=A(r,max(length(q.xy-vec2(.047,-.018))-.036,abs(q.z-.085)-.012)*.8,LEATHER,.4);return r;}
vec3 thigh(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,HP(s),KN(s),vec3(0.,0.,1.),L);float a=atan(q.y,q.z);r=A(r,sdCone(p,HP(s),KN(s),.078,.054)+.005*sin(q.x*42.+2.*sin(a*2.)),CLOTHB,.35);
  for(int i=0;i<2;i++)r=A(r,max(length(q.yz)-.070+.010*float(i),abs(q.x-L*(.48+.20*float(i))-.01*sin(a))-.0110)*.8,LEATHER,.3);if(s>0.)r=A(r,sdEll(p-KN(s)-vec3(0.,.002,.022),vec3(.048,.058,.046)),HIDE,.4);else r=A(r,sdEll(p-KN(s)-vec3(0.,.005,.030),vec3(.036,.040,.034)),BONE,.2);return r;}
vec3 shin(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);float x=clamp(q.x/L,0.,1.),a=atan(q.y,q.z);float R=mix(.056,.046,x)+.008*sin(x*3.1);
  for(int i=0;i<7;i++){float f=float(i);r=A(r,max(length(q.yz)-R-.003*mod(f,2.),abs(q.x-L*(.10+.135*f)-.014*sin(a+f*2.3))-.0300)*.8,mod(f,3.)<.5?CLOTHB:CLOTHC,.25+.10*mod(f*1.7,2.));}
  float cr=abs(fract(q.x*8.+a/6.2832)-.5)/8.,c2=abs(fract(q.x*8.-a/6.2832)-.5)/8.;r=A(r,max(max(length(q.yz)-R-.0085,-(length(q.yz)-R)),max(min(cr,c2)-.0045,max(L*.1-q.x,q.x-L*.92)))*.7,LEATHER,.4);return r;}
vec3 foot(vec3 p,float s){vec3 r=boot(p,s,HIDE);vec3 a=AN(s);for(int i=0;i<3;i++){float f=float(i);vec3 q=p-vec3(a.x,.060-.012*f,.030+.040*f);r=A(r,max(length(q.xy*vec2(.95,1.+.1*f))-.057+.002*f,abs(q.z+.2*q.y)-.0060)*.8,CLOTHC,.35);}return r;}
