// The Cleric: a broken sun of old gold behind a skull in white linen; a cope like a bell, white with gold borders; chains with small bells; sandals.
vec3 head(vec3 p){vec3 q=(p-SKULL)/1.07;vec3 r=skull(q);r.x=max(r.x,max(-.030-q.z,max(q.y-.062,abs(q.x)-.080)));vec3 e=mirrorx(q);
  // the coif: tight linen round the skull and under the chin, laid in folds; open for the face
  float d=sdEll(q-vec3(0.,.018,-.022),vec3(.0890,.0960,.1080));float a=atan(q.x,q.z);float nk=(length(q.xz*vec2(1.,.90)-vec2(0.,.004))-.0840-.30*max(-q.y-.120,0.));d=smin(d,max(nk,q.y+.05),.05);d+=.0035*(1.-abs(sin(q.y*62.+5.*e.x*8.+q.z*26.))*1.5)*smoothstep(.05,-.03,q.y)+.0025*sin(q.y*30.+q.z*50.);
  float op=(length(vec2(q.x/.0640,(q.y+.034)/(q.y>-.034?.074:.094)))-1.)*.064;float cv=max(op,.018-q.z);r=A(r,max(max(d,-cv),-.215-q.y)*.78,CLOTH,.10);r=A(r,max(max(op-.003,abs(q.z-.012)-.005),d+.008)*.8,VOID,0.);
  r=A(r,max(max(abs(op-.002)-.0050,abs(d)-.0055),.02-q.z)*.7,CLOTH,.05);
  // the band on his brow with a stone, and a veil behind
  vec3 k=q-vec3(0.,.044+.10*0.,-.022);float bn=length(k.xz*vec2(1.10,.92))-.0985;r=A(r,max(max(bn,-(bn+.012)),abs(k.y+.12*k.z)-.0115)*.75,GOLD,.2);for(int i=0;i<7;i++){float b=(float(i)-3.)*.42;vec3 c=k-vec3(sin(b)*.0905,.0110,cos(b)*.1080);c.y+=.12*k.z;r=A(r,sdCone(c,vec3(0.),vec3(0.,i==3?.034:.016,0.),.0060,.0022),GOLD,.1);}
  r=A(r,sdEll(k-vec3(0.,-.0110,.1080),vec3(.0095,.0125,.0070)),GEM,0.);
  // the sun: a ring with rays, a piece of it struck out on his right
  vec3 s=q-vec3(0.,.030,-.100);s.yz=mat2(.985,-.174,.174,.985)*s.yz;float R=length(s.xy),an=atan(s.x,s.y);float gap=abs(an+1.05)-.50+.06*sin(R*160.);float zz=abs(s.z);
  r=A(r,max(max(abs(R-.1720)-.0105,zz-.0055),-gap)*.8,GOLD,.15);r=A(r,max(max(abs(R-.1500)-.0040,zz-.0040),-gap)*.8,GOLD,.3);r=A(r,max(max(abs(R-.1720)-.0040,zz-.0080),-gap)*.8,GOLD,.05);
  float st=.31416,i=floor(an/st+.5),da=(an-i*st)*R,L=mod(i,2.)<.5?.290:.232;float w=.0110*(1.-(R-.178)/(L-.170));r=A(r,max(max(abs(da)-w,zz-.0050*(1.-.5*(R-.178)/.11)),max(max(.176-R,R-L),-gap))*.7,GOLD,.1);
  float j=floor(an/st*2.+.5),db=(an-j*st*.5)*R;r=A(r,max(max(abs(db)-.0034,zz-.0034),max(max(R-.166,.104-R),-gap))*.75,GOLD,.4);
  r.x*=1.07;return r;}
vec3 plume(vec3 p){vec3 r=N3();vec3 q=vec3(p.x,p.y,-p.z);r=A(r,rag(q,1.730,1.120,.070,.125,.118,.215,1.4,.14),CLOTH,.10+.30*smoothstep(1.35,1.15,p.y));return r;}
vec3 chest(vec3 p){vec3 r=N3();float ax=abs(p.x),a=atan(p.x,p.z);float w=mix(.130,.172,smoothstep(1.06,1.34,p.y))*(1.-.45*smoothstep(1.39,1.50,p.y));float b=(length(vec2(p.x/w,(p.z+.002)/(w*.74)))-1.)*w*.62;
  r=A(r,max(b-.006-.0070*folds(a,15.,.7,p.y),max(p.y-1.46,1.03-p.y))*.72,CLOTH,.10);
  // the stole: two dark red bands with gold signs, from the neck down
  float z=.118+.040*smoothstep(1.05,1.25,p.y)*smoothstep(1.50,1.30,p.y);float sx=abs(ax-.052-.25*max(p.y-1.36,0.))-.0240;r=A(r,max(max(b-.0190,-(b+.004)),max(max(sx,-p.z),max(p.y-1.45,1.03-p.y)))*.7,CLOTHC,.05);
  // chain of office with three small bells and a key
  float cy=1.265+2.4*p.x*p.x;for(int i=0;i<13;i++){float f=(float(i)-6.)*.0235;float y=1.235+3.6*f*f;vec2 g=vec2(f,y);float zz=sqrt(max(1.-f*f/(.172*.172),0.))*.127+.018;vec3 q=p-vec3(g,zz);float an=atan(7.2*f,1.);q.xy=mat2(cos(an),sin(an),-sin(an),cos(an))*q.xy;q=mod(float(i),2.)<.5?q:q.xzy;r=A(r,length(vec2(length(vec2(q.x*.62,q.y))-.0095,q.z))-.0034,GOLD,.2);}
  for(int i=0;i<3;i++){float f=(float(i)-1.)*.066;vec3 q=p-vec3(f,1.185+4.*f*f,.150);float y=q.y;float R=.0100+.0105*smoothstep(.004,-.030,y);r=A(r,max(length(q.xz)-R,max(y-.008,-.030-y))*.8,GOLD,.15);r=A(r,length(q-vec3(0.,.010,0.))-.0055,GOLD,.1);r=A(r,length(q-vec3(0.,-.034,0.))-.0055,IRON,.3);}
  return r;}
// the cope: a bell of heavy white cloth over the shoulders, open in front, gold borders, a high stiff collar
float cope(vec3 p,out float t,out float h,out float op){t=clamp((1.500-p.y)/1.05,0.,1.2);float a=atan(p.x,p.z);vec2 R=mix(vec2(.112,.100),vec2(.250,.172),sin(min(t*3.2,1.)*1.5));R+=vec2(.150,.190)*max(t-.24,0.)*1.25;float l=(length((p.xz+vec2(0.,.012))/R)-1.)*min(R.x,R.y);
  float f=1.-abs(sin(a*5.5+.4+.4*sin(p.y*4.)))*1.5,g=1.-abs(sin(a*2.7+1.+.5*sin(p.y*3.)))*1.4;l+=(.006+.040*smoothstep(.06,.75,t))*(f*.75+g*.55)*(1.-.5*smoothstep(.5,.0,a*a));float hem=.480-.090*max(-cos(a),0.)+.055*h11(floor(a*3.1)+2.)*(1.-abs(fract(a*3.1)-.5)*1.6)+.02*sin(a*7.);h=(p.y-hem);op=max(abs(p.x)-.034-.105*min(t*1.2,1.)-.012*sin(p.y*13.),-p.z);return l;}
vec3 capes(vec3 p){vec3 r=N3();float t,h,op;float l=cope(p,t,h,op);float d=max(max(max(l,-(l+.017)),max(p.y-1.500,-h*.8)),-op);r=A(r,d*.62,CLOTH,clamp(.60-h*2.6,0.,.60));
  r=A(r,max(max(abs(l+.008)-.0130,abs(op-.012)-.0165),max(p.y-1.500,.015-h))*.62,BRAID,.1);
  // collar
  vec3 q=p-vec3(0.,1.500,-.012);float a=atan(q.x,q.z);float R=.112+.42*max(q.y,0.);float c=length(q.xz*vec2(.94,1.))-R;float top=.105*smoothstep(1.0,2.4,abs(a))+.005;r=A(r,max(max(max(c,-(c+.010)),max(q.y-top,-.03-q.y)),-(abs(a)-.55)*.1)*.65,CLOTH,.05);r=A(r,max(max(abs(c+.004)-.0095,abs(q.y-top)-.0095),-(abs(a)-.55)*.1)*.65,GOLD,.15);
  // the clasp: a gold plate with a stone between two short chains
  vec3 k=p-vec3(0.,1.405,.196);r=A(r,max(length(k.xy*vec2(1.,.85))-.0300-.004*cos(atan(k.x,k.y)*8.),abs(k.z)-.0070)*.8,GOLD,.2);r=A(r,sdEll(k-vec3(0.,0.,.006),vec3(.0135,.0155,.0090)),GEM,0.);r=A(r,chain(p,vec3(.026,1.408,.194),vec3(.075,1.432,.168),.0095,.0028)*.8,GOLD,.3);r=A(r,chain(p,vec3(-.026,1.408,.194),vec3(-.075,1.432,.168),.0095,.0028)*.8,GOLD,.3);
  return r;}
vec3 hips(vec3 p){vec3 r=N3();float a=atan(p.x,p.z);float b=(length(vec2(p.x/.146,p.z/.114))-1.)*.114;r=A(r,max(b-.016,abs(p.y-1.055)-.0225)*.75,CLOTHC,.05);r=A(r,max(max(b-.0195,-b),abs(abs(p.y-1.055)-.0205)-.0045)*.75,GOLD,.2);
  for(int i=0;i<9;i++){float an=(float(i)-4.)*.42;vec3 q=p-vec3(sin(an)*.166,1.055,cos(an)*.131);r=A(r,length(q)-.0085,GOLD,.2);}
  return r;}
// the bells at his belt, on three chains of their own lengths
vec3 bells(vec3 p){vec3 r=N3();for(int i=0;i<3;i++){float f=float(i);vec3 a=vec3(.105+.030*f,1.045,.120-.042*f),b=a+vec3(.022,-.130-.085*mod(f*1.7,2.),.018);r=A(r,chain(p,a,b,.0105,.0030)*.8,IRON,.2);vec3 q=p-b;float R=.0125+.0225*smoothstep(.0,-.050,q.y)+.006*smoothstep(-.044,-.056,q.y);r=A(r,max(max(length(q.xz)-R,-max(length(q.xz)-R+.006,q.y+.040)),max(q.y-.006,-.056-q.y))*.75,GOLD,.25);r=A(r,length(q-vec3(0.,-.058,0.))-.0085,IRON,.3);}
  return r;}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float d=robe(p-vec3(0.,0.,-.010),1.07,.045,vec2(.138,.108),vec2(.290,.275),15.,2.1,.042,.075,t,h);r=A(r,max(d,.09*0.-9.),CLOTH,clamp(.66-h*2.2,0.,1.));r=A(r,max(d+.02,p.y-.9),VOID,0.);
  for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 q=vec3(p.x-s*(.052+.045*(1.05-p.y)),p.yz);r=A(r,rag(q,1.040,.300-.05*float(i),.025,.034,.126,.292,2.+float(i)*3.,.02),CLOTHC,.10+.3*smoothstep(.42,.30,p.y));}return r;}
vec3 uparm(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);float a=atan(q.y,q.z);r=A(r,sdCone(p,SH(s),EL(s),.062,.056)+.005*sin(q.x*52.+2.*sin(a*2.)),CLOTH,.12);return r;}
vec3 forearm(vec3 p,float s){vec3 r=forebone(N3(),p,s);float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/(L*.78),0.,1.15),a=atan(q.y,q.z);float R=mix(.054,.088,x*x)-.008*x*(1.-abs(sin(a*3.5+q.x*7.))*1.4);float d=length(q.yz)-R;float hm=q.x-L*.78-.010*sin(a*3.);r=A(r,max(max(d,-max(d+.011,-q.x+L*.40)),max(-q.x-.02,hm))*.75,CLOTH,.10);r=A(r,max(max(abs(d+.004)-.0120,abs(hm+.014)-.0150),-9.)*.7,BRAID,.1);r=A(r,max(d+.010,abs(q.x-L*.38)-.006),VOID,0.);
  for(int i=0;i<3;i++)r=A(r,max(length(q.yz)-.0350+.002*mod(float(i),2.),abs(q.x-L*(.80+.085*float(i))-.006*sin(a+float(i)*2.))-.0135)*.8,CLOTH,.30);r=A(r,max(length(q.yz)-.0385,abs(q.x-L*.985)-.0070)*.8,GOLD,.2);return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=handbone(N3(),q,BONE,.0);r=A(r,sdRBox(q-vec3(.055,-.006,.046),vec3(.0165,.048,.030),.012)+.0015*sin(q.z*330.),CLOTH,.35);vec3 a,b,c,d;hfj(2,a,b,c,d);{float L;vec3 k=loc(q,a,b,vec3(1.,0.,0.),L);r=A(r,max(abs(length(k.yz)-.0148)-.0034,abs(k.x-L*.5)-.0055),GOLD,.2);r=A(r,length(k-vec3(L*.5,.0175,0.))-.0075,GEM,0.);}return r;}
vec3 thigh(vec3 p,float s){return legbone(N3(),p,s);}
vec3 shin(vec3 p,float s){vec3 r=shinbone(N3(),p,s);float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);for(int i=0;i<2;i++)r=A(r,max(length(q.yz)-.0420,abs(q.x-L*(.80+.12*float(i)))-.0080)*.8,LEATHER,.3);return r;}
vec3 foot(vec3 p,float s){vec3 r=footbone(N3(),p,s);vec3 a=AN(s),q=p-vec3(a.x+s*.004,0.,.045);r=A(r,sdRBox(q-vec3(0.,.006,.010),vec3(.044,.009,.125),.007),LEATHER,.3);for(int i=0;i<2;i++){vec3 k=q-vec3(0.,.022,-.010+.070*float(i));r=A(r,max(length(k.xy*vec2(.85,1.))-.040+.008*float(i),abs(k.z+.3*k.y)-.0085)*.8,LEATHER,.2);}return r;}
