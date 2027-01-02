// MOSS WARDEN: what the wood gave back. A hood grown over, antlers, bark.
float mossy(vec3 p,float d,float k){return d-.010*k*vnoise(p*55.)-.006*k*vnoise(p*120.);}
vec3 helm(vec3 p){HQ r=faceonly(q);float op,d=hood(q,.030,.050,op);r=hooded(r,q,d,op,CLOTH,HIDE,.190);
  float m=max(mossy(q,sdEll(q-vec3(0.,.052,-.040),vec3(.108,.092,.118))-.002,1.),-.030-q.y+.6*(q.z+.02));m=max(m,-op*1.);r=A(r,m*.6,CLOTHB,.12);
  // antlers, uneven
  vec3 g=e;float hi=q.x>0.?1.:.86;vec3 b0=vec3(.046,.100,-.014),b1=vec3(.112,.165,-.050)*vec3(1.,hi,1.),b2=vec3(.178,.250,-.040)*vec3(1.,hi,1.),b3=vec3(.168,.350,.000)*vec3(1.,hi,1.);float t=min(sdCone(g,b0,b1,.0170,.0150),min(sdCone(g,b1,b2,.0150,.0115),sdCone(g,b2,b3,.0115,.0030)));
  t=min(t,sdCone(g,mix(b0,b1,.35),vec3(.070,.180,.070),.0115,.0025));t=min(t,sdCone(g,b1,vec3(.095,.265,.000)*vec3(1.,hi,1.),.0120,.0025));t=min(t,sdCone(g,b2,vec3(.252,.300,-.060)*vec3(1.,hi,1.),.0095,.0025));if(q.x>0.)t=min(t,sdCone(g,mix(b1,b2,.5),vec3(.205,.180,.020),.0095,.0025));
  t-=.0022*vnoise(q*70.);r=A(r,t*.9,BONE,.45);r=A(r,mossy(q,length((g-b0-vec3(.006,.006,0.))*vec3(1.,1.4,1.))-.026,1.)*.6,CLOTHB,.1);
  for(int i=0;i<5;i++){float f=(float(i)-2.)*.42;vec3 a=vec3(sin(f)*.092,.052-.02*abs(f),.040+cos(f)*.040);r=A(r,feather(q,a,a+vec3(sin(f)*.020,-.030,.018),vec3(sin(f),.5,cos(f)),.0150,.0020),i==2?GOLD:CLOTHB,.2);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,HIDE);float ed,ax=abs(p.x);float b=tb(p);
  for(int i=0;i<5;i++){float f=float(i),x0=-.105+.0525*f;float d=max(max(shell(b-.020-.004*sin(p.y*60.+f*2.)-.003*vnoise(p*90.),.012),abs(p.x-x0-.01*sin(p.y*20.+f))-.0225),max(max(p.y-1.40-.02*sin(f*3.),1.075+.02*sin(f*5.)-p.y),-p.z+.01));r=A(r,d*.62,WOOD,.3);}
  r=A(r,max(max(b-.027,-(b-.012)),max(min(abs(p.y-1.32),abs(p.y-1.16))-.009,ax-.168))*.7,LEATHER,.3);
  // a mantle of moss and leaves
  {float an=atan(p.x,p.z);vec2 R=mix(vec2(.105,.095),vec2(.235,.175),sin(clamp((1.495-p.y)/.17,0.,1.)*1.5));float l=(length(p.xz/R)-1.)*min(R.x,R.y);float hem=1.330+.060*abs(sin(an*3.5))+.03*sin(an*2.);float m=max(max(l,-(l+.020)),max(p.y-1.498,hem-p.y));r=A(r,mossy(p,m,.9)*.55,CLOTHB,.12);
   float u=floor(an*2.3+.5)/2.3;vec3 dr=vec3(sin(u),0.,cos(u));vec3 a0=vec3(dr.x*.195,1.385,dr.z*.150);r=A(r,feather(p,a0,a0+dr*.030+vec3(0.,-.095,0.),dr+vec3(0.,.3,0.),.026,.0022),CLOTH,.2);}
  {vec3 g=p-vec3(0.,1.400,.155);r=A(r,max(abs(length(g.xy)-.020)-.0055,abs(g.z)-.010),GOLD,.2);r=A(r,sdEll(g,vec3(.013,.013,.012)),GEM,0.);}
  r=sash(r,p,.034);return girdle(r,p,.030,LEATHER);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.060,.050,CLOTH,.004);float l=length(c*vec3(.95,1.1,.85)-vec3(s*.012,0.,0.))-.098;float m=max(shell(l,.03),max(q.x-.050-.012*sin(a*4.),-q.y-.055));r=A(r,mossy(p,m,1.1)*.55,CLOTHB,.12);
  for(int i=0;i<3;i++){float f=float(i),an=(f-1.)*.75;vec3 a0=vec3(s*.075,.040,sin(an)*.075);r=A(r,feather(c,a0,a0+vec3(s*.050,-.120,sin(an)*.030),vec3(s,.4,sin(an)),.034,.0035),WOOD,.25);r=A(r,feather(c,a0+vec3(s*.004,.018,0.),a0+vec3(s*.050,-.040,sin(an)*.034),vec3(s,.5,sin(an)),.022,.0022),CLOTH,.15);}
  r=A(r,sdCone(c,vec3(s*.045,.080,-.01),vec3(s*.105,.165,-.03),.0125,.0025),BONE,.4);r=A(r,sdCone(c,vec3(s*.072,.118,-.018),vec3(s*.130,.130,.010),.0080,.0020),BONE,.4);r=A(r,max(length(c-vec3(s*.045,.080,-.01))-.020,-9.),GOLD,.2);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.050,.036),CLOTH,.3);for(int i=0;i<4;i++){float f=float(i)*1.571+.4;vec2 d=vec2(cos(f),sin(f));float w=dot(q.yz,vec2(-d.y,d.x));r=A(r,max(max(abs(dot(q.yz,d)-.050+.012*x)-.0070-.002*sin(q.x*70.),abs(w)-.024),abs(q.x-L*.52)-L*.36)*.7,WOOD,.3);}
  r=A(r,max(length(q.yz)-.060+.012*x,min(abs(q.x-L*.32),abs(q.x-L*.72))-.0075)*.75,LEATHER,.3);float m=max(length(q.yz)-.056,abs(q.x-L*.95)-.018);r=A(r,mossy(p,m,.9)*.55,CLOTHB,.1);r=A(r,max(abs(length(q.yz)-.054)-.006,abs(q.x-L*.72)-.0036),GOLD,.2);return r;}
vec3 hand(vec3 p,float s){return glove(p,s,HIDE,LEATHER,.0012);}
vec3 shin(vec3 p,float s){SHINQ r=A(r,sdCone(p,KN(s),AN(s),.058,.046),HIDE,.4);for(int i=0;i<3;i++){float f=(float(i)-1.)*.8;vec2 d=vec2(cos(f),sin(f));float w=dot(q.yz,vec2(-d.y,d.x));r=A(r,max(max(abs(dot(q.yz,d)-.056+.010*x)-.0075-.002*sin(q.x*60.),abs(w)-.024),abs(q.x-L*.45)-L*.34)*.7,WOOD,.3);}
  r=A(r,max(length(q.yz)-.068+.012*x,min(abs(q.x-L*.28),abs(q.x-L*.66))-.0080)*.75,LEATHER,.3);r=A(r,max(abs(length(q.yz)-.060)-.006,abs(q.x-L*.66)-.004),GOLD,.2);float m=max(length(q.yz)-.072,abs(q.x-.012)-.024);return A(r,mossy(p,m,1.)*.55,CLOTHB,.1);}
vec3 foot(vec3 p,float s){vec3 r=boot(p,s,HIDE);vec3 a=AN(s);r=A(r,mossy(p,max(length((p-a-vec3(0.,.045,0.)).xz)-.058,abs(p.y-a.y-.045)-.016),.9)*.55,CLOTHB,.1);r=A(r,sdRBox(p-a-vec3(0.,.000,.060),vec3(.050,.040,.010),.006),LEATHER,.3);return r;}
