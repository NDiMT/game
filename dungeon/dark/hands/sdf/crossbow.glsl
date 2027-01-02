// The crossbow: a coffin plank for a stock, limbs of black steel, an iron stirrup, a goat's foot to span it.
vec3 stock(vec3 p){vec3 r=N3();float z=p.z;float h=mix(.022,.030,smoothstep(-.10,.16,z))+.010*smoothstep(.16,.25,z),y=p.y-.030+.05*max(z-.05,0.);float w=mix(.017,.021,smoothstep(-.1,.2,z));r=A(r,(length(max(vec3(abs(p.x)-w+.005,abs(y)-h+.005,abs(z+.065)-.335),0.))-.005)*.8,WOOD,.25+.2*step(.5,fract(z*9.)));
  r=A(r,(length(max(vec3(abs(p.x)-.0125,abs(p.y+.040+.25*z*0.)-.062,abs(z-.010-.28*(p.y+.04)*-1.)-.0125),0.))-.0065)*.8,WOOD,.4);r=A(r,max(length(vec2(p.x,z-.010+.28*(p.y+.04))*vec2(1.,.82))-.0205-.0010*sin(p.y*430.),abs(p.y+.040)-.036)*.75,HIDE,.3);
  // the groove, the plate on top, the nut
  r=A(r,max(max(abs(p.x)-.0135,abs(p.y-.0545)-.0030),abs(z+.225)-.170)*.8,IRON,.2);r=A(r,max(max(abs(p.x)-.0045,abs(p.y-.0600)-.004),9.),VOID,0.);r=A(r,max(length(p.yz-vec2(.048,-.075))-.0140,abs(p.x)-.0100),BONE,.2);
  r=A(r,max(max(abs(p.x)-.0235,abs(abs(z+.175)-.075)-.0130),abs(p.y-.033)-.0285)*.8,IRON,.2);for(int i=0;i<2;i++)for(int j=0;j<2;j++)r=A(r,length(vec3(abs(p.x)-.0235,p.y-.020-.026*float(j),z+.100+.15*float(i)))-.0045,IRON,.05);
  // trigger bar below
  r=A(r,smin(sdCaps(p,vec3(0.,.002,-.050),vec3(0.,-.030,-.070),.0050),sdCaps(p,vec3(0.,-.030,-.070),vec3(0.,-.050,-.050),.0045),.01),IRON,.1);r=A(r,sdRBox(p-vec3(0.,.020,.275),vec3(.0230,.046,.007),.004),IRON,.25);return r;}
vec3 nose(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,.040,-.405);r=A(r,sdRBox(p-vec3(0.,.036,-.365),vec3(.0245,.0300,.030),.006),IRON,.15);r=A(r,max(abs(length((q-vec3(0.,0.,-.028)).xz*vec2(1.,.92))-.0400)-.0050,abs(q.y)-.0065)*.8,IRON,.1);
  // rope that binds the limbs on
  for(int i=0;i<2;i++){float s=float(i)*2.-1.;float L;vec3 k=loc(p,vec3(s*.028,.005,-.335),vec3(s*.028,.075,-.395),vec3(1.,0.,0.),L);r=A(r,max(length(k.yz)-.0095-.0014*sin(k.x*520.+atan(k.y,k.z)),abs(k.x-L*.5)-L*.55)*.8,CLOTHC,.3);}return r;}
vec3 limbc(vec3 p,float s){vec3 r=N3();vec3 q=vec3(p.x*s,p.y-.040,p.z);float t=clamp(q.x/.24,0.,1.);float z=q.z+.366-.066*t*t*1.02;float d=(length(max(abs(vec2(q.y,z))-vec2(mix(.0175,.0085,t),mix(.0050,.0026,t)),0.))-.0022)*.8;r=A(r,max(d,max(.010-q.x,q.x-.252)),IRON,.05);r=A(r,max(max(abs(q.y)-.0045,abs(z+.0070-.003*t)-.0014),max(.04-q.x,q.x-.215))*.8,RUNE,.0);
  r=A(r,length(max(abs(q-vec3(.244,.0,-.302))-vec3(.006,.008,.006),0.))-.0040,IRON,.1);return r;}
vec3 limbr(vec3 p){return limbc(p,1.);} vec3 limbl(vec3 p){return limbc(p,-1.);}
vec3 sr(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,.052,-.300);r=A(r,max(length(q.yz)-.0032-.0005*sin(q.x*900.),max(-q.x-.002,q.x-.24))*.9,CLOTHC,.1);return r;}
vec3 sl(vec3 p){return sr(vec3(-p.x,p.yz));}
vec3 arrow(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,.0635,0.);r=A(r,max(length(q.xy)-.0055,max(q.z+.085,-.420-q.z)),WOOD,.3);float z=q.z+.455;vec2 e=vec2(abs(q.x)+abs(q.y),0.);r=A(r,max(e.x*.72-.0115*clamp((z+.040)/.045,0.,1.),max(-.040-z,z-.030))*.8,IRON,.0);r=A(r,max(max(min(abs(q.x)-.0012,abs(q.y)-.0012),length(q.xy)-.0150),max(q.z+.095,-.165-q.z+.0*e.x))*.8,LEATHER,.2);return r;}
vec3 o1(vec3 p){vec3 r=N3();float ax=abs(p.x);for(int i=0;i<2;i++){float x=.075+.075*float(i),t=x/.24;vec3 q=vec3(ax-x,p.y-.040,p.z+.366-.066*t*t);r=A(r,max(length(max(abs(q.yz)-vec2(mix(.0175,.0085,t),mix(.0050,.0026,t)),0.))-.0060,abs(q.x)-.0065)*.8,IRON,.05);}return r;}
vec3 o2(vec3 p){vec3 r=N3();float ax=abs(p.x);r=A(r,max(max(abs(ax-.0225)-.0035,abs(p.z-.10)-.075),abs(p.y-.030+.05*max(p.z-.05,0.)-.008*sin(p.z*75.))-.0035)*.7,GOLD,.1);r=A(r,sdEll(vec3(ax-.0225,p.y-.033,p.z+.175),vec3(.006,.0125,.0125)),GEM,0.);r=A(r,max(abs(length(vec2(p.y-.033,p.z+.175))-.0145)-.0024,abs(ax-.0235)-.0032),GOLD,.1);
  for(int i=0;i<2;i++){float x=.110+.095*float(i),t=x/.24;vec3 q=vec3(ax-x,p.y-.040,p.z+.366-.066*t*t);r=A(r,max(length(max(abs(q.yz)-vec2(mix(.0175,.0085,t),mix(.0050,.0026,t)),0.))-.0058,abs(q.x)-.0032)*.8,GOLD,.05);}return r;}
vec3 o3(vec3 p){vec3 r=N3();float ax=abs(p.x);for(int i=0;i<3;i++){float x=.055+.065*float(i),t=x/.24;vec3 a=vec3(x,.056-.006*t,-.366+.066*t*t);r=A(r,sdCone(vec3(ax,p.yz),a,a+vec3(.016,.022,-.020),.0060,.0008),i==1?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return AU(AU(stock(p),nose(p)),AU(limbr(p),limbl(p)));}
