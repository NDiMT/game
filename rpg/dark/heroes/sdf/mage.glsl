// The Mage: a cone of cold blue from the floor to a tall mitre that is broken off; wide sleeves, hems burned away, a book on a chain, bare bones for feet.
vec3 head(vec3 p){vec3 q=(p-SKULL)/1.07;vec3 r=faceonly(q);float op,d=hood(q,.040,-1.,op);r=hooded(r,q,d,op,CLOTH,BRAID,.200);vec3 e=mirrorx(q);
  // the mitre: two tall pointed boards, front and back, on an iron band. The front one is broken off on a slant
  vec3 m=q-vec3(0.,.070,-.020);m.z+=.10*m.y;float y=m.y,R=.0990+.030*sin(clamp(y/.30,0.,1.)*2.2);float side=length(m.xz*vec2(1.,.92))-R;float pt=max(abs(m.x)-.128*sqrt(max(1.-pow(max(y,0.)/.335,2.2),0.)),y-.335);
  float fz=abs(m.z)-.030*(1.-y*1.6)-.0;float board=max(max(side,-(side+.017)),max(max(pt,-fz),-y-.012));
  float jag=.020*(abs(fract(m.x*19.+.3)-.5)*2.)+.012*(abs(fract(m.x*47.)-.5)*2.);float br=y-(.205+1.05*(m.x*-1.)*.62-jag);float front=max(board,max(-m.z,br)),back=max(board,m.z);float ch=.10+.85*smoothstep(-.070,-.004,br);
  r=A(r,front*.62,CLOTH,ch<.62?.05:ch);r=A(r,back*.62,CLOTHB,.05);
  float ed=max(max(abs(side+.007)-.0125,abs(pt+.004)-.0095),max(-fz-.006,-y));r=A(r,max(ed,m.z>0.?br+.004:-9.)*.65,BRAID,.1);
  {vec3 g=m-vec3(0.,.085,sqrt(max(R*R,0.))/.92);r=A(r,length(max(abs(g)-vec3(.006,.012,.0),0.))-.0085,GEM,0.);r=A(r,max(length(max(abs(g)-vec3(.006,.012,.0),0.))-.0135,abs(g.z)-.006),GOLD,.1);}
  float bn=length(m.xz*vec2(1.,.92))-.1060;r=A(r,max(max(bn,-(bn+.014)),abs(y-.004+.10*m.z)-.0165)*.75,RUNE,.2);r=A(r,max(abs(bn)-.0040,abs(abs(y-.004+.10*m.z)-.0150)-.0036)*.75,IRON,.05);
  for(int i=0;i<4;i++){float b=(float(i)-1.5)*.72;r=A(r,length(m-vec3(sin(b)*.107,.004,cos(b)*.115-.0))-.0065,IRON,.0);}
  r.x*=1.07;return r;}
// two ribbons down his back from the mitre
vec3 plume(vec3 p){vec3 r=N3();for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 q=vec3(p.x-s*(.040+.05*max(1.75-p.y,0.)),p.y,-p.z);r=A(r,rag(q,1.735,1.215-.05*float(i),.017,.024,.130,.205,2.+3.*float(i),.05),BRAID,.2+.5*smoothstep(1.34,1.22,p.y));}return r;}
vec3 chest(vec3 p){vec3 r=N3();float ax=abs(p.x),a=atan(p.x,p.z);float w=mix(.130,.176,smoothstep(1.06,1.34,p.y))*(1.-.45*smoothstep(1.39,1.50,p.y));float b=(length(vec2(p.x/w,(p.z+.002)/(w*.72)))-1.)*w*.62;
  float v=max(ax-.010-.36*max(p.y-1.17,0.),-p.z);                                          // open at the front down to the belt: the ribs
  float cl=b-.012-.0050*folds(a,13.,.7,p.y);r=A(r,max(max(cl,max(p.y-1.45,1.035-p.y)),-max(v,.040-p.z))*.70,CLOTH,.08);r=A(r,max(max(b+.012,abs(p.z-.036)-.006),max(v-.02,abs(p.y-1.25)-.19))*.8,VOID,0.);
  for(int i=0;i<6;i++){float y=1.150+float(i)*.044;vec2 e=vec2(length(vec2(p.x/(.105+.018*sin(float(i)*.5)),p.z/.098))-1.,p.y-y+.55*ax);r=A(r,max((length(e*vec2(.10,1.))-.0125)*.8,max(.03-p.z,ax-.1)),BONE,.20);}
  r=A(r,sdCone(p,vec3(0.,1.13,.100),vec3(0.,1.39,.096),.0090,.0160)*.9,BONER,.15);
  r=A(r,max(max(cl-.0060,-cl-.006),max(abs(v)-.0130,max(max(p.y-1.44,1.05-p.y),-p.z)))*.65,BRAID,.15);
  // the collar: leaves of heavy cloth, gold hemmed, a standing back
  float op=max(ax-.030-.62*max(1.47-p.y,0.),-p.z);
  // it stands out over the shoulders in points
  {float sa=abs(sin(a));vec2 R=mix(vec2(.112,.100),vec2(.300,.205)+vec2(.075,0.)*pow(sa,8.),sin(clamp((1.490-p.y)/.24,0.,1.)*1.5));float l=(length(p.xz/R)-1.)*min(R.x,R.y)-.012*(1.-abs(sin(a*4.5+.8*sin(p.y*9.)))*1.6)*smoothstep(1.47,1.30,p.y);
   float hem=1.262-.115*pow(max(-cos(a),0.),2.)-.045*pow(sa,10.)+.050*abs(fract(a*2.2)-.5)+.02*h11(floor(a*2.2)),h=p.y-hem;r=A(r,max(max(max(l,-(l+.014)),max(p.y-1.490,-h*.8)),-op)*.68,CLOTH,clamp(.62-h*3.4,0.,1.));}
  {vec3 g=p-vec3(0.,1.215,.128);float d=length(g.xy);r=A(r,max(abs(d-.022)-.0050,abs(g.z)-.006),GOLD,.2);r=A(r,sdEll(g,vec3(.014,.014,.010)),GEM,0.);}
  return r;}
vec3 hips(vec3 p){vec3 r=N3();float a=atan(p.x,p.z);float b=(length(vec2(p.x/.150,p.z/.114))-1.)*.114;
  for(int i=0;i<3;i++){float f=float(i);r=A(r,(length(vec2(b-.004,p.y-1.075+.024*f+.012*sin(a+f)))-.0135-.0028*sin(a*46.+p.y*160.))*.75,CLOTHC,.25+.1*f);}
  // the end of the rope, knotted; and the chain that carries the book
  r=A(r,sdEll(p-vec3(-.045,1.050,.128),vec3(.022,.020,.018)),CLOTHC,.4);
  r=A(r,chain(p,vec3(.075,1.060,.105),vec3(.180,.985,.055),.0125,.0032)*.8,IRON,.2);r=A(r,length(p-vec3(.185,.982,.050))-.016,GOLD,.3);
  return r;}
// the robe: every hem burned away in tongues, black
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float d=robe(p-vec3(0.,0.,-.015),1.09,.015,vec2(.142,.112),vec2(.355,.330),19.,.8,.044,.115,t,h);float a=atan(p.x,p.z);
  float s=max(abs(p.x)-(.004+.115*t*t),-p.z);float slit=max(s,p.y-.80);d=max(d,-max(slit,.06-p.z));                 // open below in front
  float pn=clamp(1.02-(h-.03*sin(a*4.+1.)-.03*sin(a*11.))*2.9,0.,1.);float m=CLOTH;
  r=A(r,d,m,pn);r=A(r,max(d+.02,p.y-.9)*1.,VOID,0.);
  // a long front cloth, silver on blue, over the opening's upper half
  vec3 q=p;float fr=rag(q,1.075,.215,.050,.082,.130,.300,3.3,.13);float ax=abs(q.x),ww=mix(.050,.082,t);r=A(r,fr,CLOTHC,.2+.75*smoothstep(.48,.24,p.y+.04*sin(p.x*60.)));
  return r;}
// the book: black boards, gold corners, an eye of cold light on it, chained
vec3 book(vec3 p){vec3 r=N3();vec3 q=p-vec3(.215,.800,.060);float an=1.25;q.xz=mat2(cos(an),sin(an),-sin(an),cos(an))*q.xz;q.xy=mat2(.985,.174,-.174,.985)*q.xy;
  r=A(r,chain(p,vec3(.190,.975,.052),vec3(.207,.905,.056),.0125,.0032)*.8,IRON,.2);
  float bd=sdRBox(vec3(q.x,q.y,abs(q.z)-.0255),vec3(.066,.092,.0052),.003);r=A(r,bd,HIDE,.3);r=A(r,max(sdRBox(q-vec3(.004,0.,0.),vec3(.058,.084,.024),.002)+.0010*sin(q.z*900.),-9.),BONE,.4);r=A(r,max(length(vec2(q.x+.060,q.z))-.0285,abs(q.y)-.092),HIDE,.2);
  for(int i=0;i<3;i++)r=A(r,max(length(vec2(q.x+.060,q.z))-.0315,abs(q.y-.055*(float(i)-1.))-.0055),GOLD,.3);
  vec3 c=vec3(abs(q.x-.000)-.056,abs(q.y)-.080,abs(q.z)-.0265);r=A(r,max(sdBox(c,vec3(.0125,.0145,.0068)),-(c.x+c.y+.0105)*.7),GOLD,.2);
  r=A(r,max(abs(length(q.xy)-.030)-.0042,abs(abs(q.z)-.0300)-.0038),GOLD,.15);r=A(r,sdEll(vec3(q.xy,abs(q.z)-.0300),vec3(.0190,.0110,.0070)),GEM,0.);r=A(r,sdRBox(vec3(q.x-.062,abs(q.y)-.045,q.z),vec3(.010,.008,.0320),.003),IRON,.2);
  return r;}
vec3 uparm(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);float a=atan(q.y,q.z);r=A(r,sdCone(p,SH(s),EL(s),.068,.062)+.006*sin(q.x*48.+2.*sin(a*2.)),CLOTH,.08);return r;}
// the sleeve: a wide bell from the elbow, long below, burned at its edge
float slv(vec3 p,float s,float w,float drop,out float hem){float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/(L*.93),0.,1.15);vec3 dn=vec3(0.,0.,-1.);float a=atan(p.x-mix(EL(s).x,WR(s).x,x),p.z-mix(EL(s).z,WR(s).z,x));
  float back=.5-.5*cos(a);float R=mix(.056,w,x*x)+drop*x*x*back*back;float f=1.-abs(sin(a*3.5+1.+q.x*6.))*1.4;float d=length(q.yz)-R+.012*x*f;hem=L*.93+.030*back-.030*abs(fract(a*2.3)-.5)-q.x;return max(d*.7,max(-q.x-.02,-hem*.8));}
vec3 forearm(vec3 p,float s){vec3 r=N3();r=forebone(r,p,s);float h;float d=slv(p,s,.098,.085,h);float in_=max(d,-max(d+.012,.045-h-.09+.0));float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);in_=max(d,-max(d+.012,-q.x+L*.50));r=A(r,in_,CLOTH,clamp(1.02-h*6.0,0.,1.));r=A(r,max(max(d+.012,abs(q.x-L*.48)-.006),-9.),VOID,0.);
  for(int i=0;i<2;i++)r=A(r,max(length(q.yz)-.0330,abs(q.x-L*.90+.025*float(i))-.0060)*.8,GOLD,.3);return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=handbone(N3(),q,BONER,.0);vec3 a,b,c,d;hfj(1,a,b,c,d);{float L;vec3 k=loc(q,a,b,vec3(1.,0.,0.),L);r=A(r,max(abs(length(k.yz)-.0145)-.0030,abs(k.x-L*.5)-.0050),GOLD,.2);r=A(r,length(k-vec3(L*.5,.0170,0.))-.0066,GEM,0.);}return r;}
vec3 thigh(vec3 p,float s){return legbone(N3(),p,s);}
vec3 shin(vec3 p,float s){vec3 r=shinbone(N3(),p,s);float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);if(s<0.)r=A(r,max(length(q.yz)-.0400,abs(q.x-L*.90)-.0100)*.8,IRON,.6);return r;}
vec3 foot(vec3 p,float s){return footbone(N3(),p,s);}
