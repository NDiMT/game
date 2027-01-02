// A long coat to the calf, open over a waistcoat; a neckcloth; trousers and boots. Undertaker, dealer and gravedigger wear the same cut in three dyes.
#define OFF .017
#define WA .004
vec3 chest(vec3 p){vec3 r=N3();float in_=trunk(p,.006,.006);r=A(r,max(in_,max(1.045-p.y,p.y-1.50))*.8,CLOTHB,.15);if(p.z>0.){float i=clamp(floor((p.y-1.06)/.043+.5),0.,7.);r=A(r,(length(vec3(p.x-.012,p.y-1.06-i*.043,in_-.003))-.0068)*.8,GOLD,.4);r=A(r,max(abs(in_-.0015)-.0032,abs(p.x-.026)-.0022)*.7,CLOTHB,.0);vec3 k=vec3(abs(p.x)-.070,p.y-1.115+.10*(abs(p.x)-.07),in_);r=A(r,max(max(abs(k.x)-.028,abs(k.y)-.0065),abs(k.z-.001)-.003)*.7,CLOTHB,.1);}
  float d=coat(p,OFF,.066,.060,WA)-.006*smoothstep(1.16,1.06,p.y);float v=.036+.085*smoothstep(1.10,1.40,p.y);float op=max(abs(p.x)-v,-p.z);r=A(r,max(max(d,max(1.045-p.y,p.y-1.52)),-max(op,-(in_-.001)))*.68,CLOTH,.10);
  float w=.030+.030*smoothstep(1.24,1.42,p.y);float lp=abs(abs(p.x)-v-w*.75)-w*.75;lp=max(lp,.020-abs(p.x+0.)*0.-.0);float nk=max(abs(p.y-1.385-.30*(abs(p.x)-.10))-.0035,-lp-.030);r=A(r,max(max(abs(d-.0045)-.0055,max(lp,-nk)),max(max(1.20-p.y,p.y-1.49),-p.z))*.7,CLOTH,.0);
  r=A(r,nape(p,.0920,.030,.40)*.75,CLOTH,.0);                                                                            // a turned collar
  vec3 q=p-vec3(0.,1.512,.006);float a=atan(q.x,q.z);r=A(r,(length(vec2(length(q.xz*vec2(1.,.97))-.0830,(q.y-.004-.030*q.z*4.)*.62))-.0235-.0026*sin(a*7.+q.y*80.))*.7,CLOTHC,.1);
  if(p.z>0.){vec3 e=p-vec3(.004,1.440,.122);e.z-=.20*(1.44-p.y);r=A(r,sdEll(e-vec3(0.,.040,.010),vec3(.021,.017,.015))*.8,CLOTHC,.1);r=A(r,max(max(abs(e.x)-.018-.16*max(.03-e.y,0.),abs(e.z-.004-.004*sin(e.x*150.))-.0110),abs(e.y+.035)-.070)*.7,CLOTHC,.15);}
  if(p.z>0.){for(int i=0;i<3;i++){vec3 b=vec3(abs(p.x)-v-.012-.006*float(i),p.y-1.07-.052*float(i),d-.002);if(p.x>0.)r=A(r,(length(b)-.0092)*.8,GOLD,.3);}}return r;}
vec3 hips(vec3 p){return N3();}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float a=atan(p.x,p.z);float d=robe(p,1.10,.330,vec2(.166,.130),vec2(.290,.285),9.,4.4,.020,.018,t,h);float op=abs(a)-.20-.26*t;r=A(r,max(max(d,-(d+.012)),-op*.16)*.8,CLOTH,clamp(.55-h*2.6,.10,1.));r=A(r,max(max(abs(d+.004)-.0065,abs(op*.17-.012)-.0045),-(p.y-.36))*.7,CLOTH,.0);
  float t2,h2;float dd=robe(p,1.09,.955,vec2(.164,.126),vec2(.168,.132),4.,1.4,.003,.004,t2,h2);r=A(r,dd,CLOTHB,.2);
  if(p.y>.80&&p.y<1.0){vec3 k=vec3((abs(a)-1.02)*.18,p.y-.930-.03*(abs(a)-1.02),d);r=A(r,max(max(abs(k.x)-.052,abs(k.y)-.021),abs(d)-.0085)*.7,CLOTH,.0);r=A(r,(length(vec3(k.x,k.y+.008,d-.009))-.0070)*.8,GOLD,.3);}return r;}
vec3 beads(vec3 p){return N3();}
vec3 uparm(vec3 p,float s){UQ;return A(r,arm_(p,q,s,.066,.060)*.85,CLOTH,.10+.2*smoothstep(.7,1.,x));}
vec3 forearm(vec3 p,float s){vec3 r=cuffed(p,s,.058,.052,CLOTH,CLOTH,.006);float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=q.x/L,c=length(q.yz)-.0640-.004*sin(x*9.);r=A(r,max(max(c,-(c+.012)),abs(q.x-L*.790)-.038)*.8,CLOTH,.05);for(int i=0;i<2;i++){vec3 b=q-vec3(L*(.72+.13*float(i)),-.0665,.004);r=A(r,(length(b)-.0078)*.8,GOLD,.3);}return r;}
vec3 thigh(vec3 p,float s){vec3 r=trousers(p,s,CLOTHB);r.x+=.011*smoothstep(.40,.60,p.y);return r;}
vec3 foot(vec3 p,float s){return boots(p,s,LEATHER,.13);}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
