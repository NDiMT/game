// The Mage's tome: lies open on the left hand, its back along z, pages up. Boards of black wood and hide, iron corners, a chain.
#define TC vec3(0.,.075,-.050)
vec3 half_(vec3 p,float s){vec3 r=N3();vec3 q=p-TC;q.x*=s;r=A(r,sdRBox(q-vec3(.098,-.004,0.),vec3(.092,.0062,.128),.004),HIDE,.25);
  float x=q.x/.180;float h=.006+.026*pow(max(sin(clamp(x,0.,1.)*2.9+.25),0.),.55);float d=max(max(q.y-h,-q.y),max(max(-q.x+.002,q.x-.176-.004*sin(q.y*600.)),abs(q.z)-.118-.0015*sin(q.y*900.)));r=A(r,d*.75,q.y>h-.003&&x<.93&&abs(q.z)<.108&&x>.08?BONER:BONE,.10+.35*step(q.y,h-.003));
  vec3 c=vec3(q.x-.176,q.y+.004,abs(q.z)-.114);r=A(r,max(sdBox(c,vec3(.018,.0092,.018)),-(c.x+c.z+.012)*.7),IRON,.15);r=A(r,length(vec3(q.x-.178,q.y+.012,abs(q.z)-.116))-.0085,IRON,.1);
  r=A(r,max(abs(length(vec2(q.x-.100,q.z))-.034)-.0045,abs(q.y+.010)-.0045)*.8,IRON,.1);return r;}
vec3 rt(vec3 p){return half_(p,1.);} vec3 lf(vec3 p){return half_(p,-1.);}
vec3 back_(vec3 p){vec3 r=N3();vec3 q=p-TC;r=A(r,max(length(q.xy-vec2(0.,.002))-.0165,abs(q.z)-.128)*.9,HIDE,.3);for(int i=0;i<4;i++)r=A(r,max(length(q.xy-vec2(0.,.002))-.0195,abs(q.z-.070*(float(i)-1.5))-.0050)*.9,IRON,.2);
  r=A(r,chain(p,TC+vec3(0.,-.010,.128),TC+vec3(.020,-.120,.150),.0105,.0032)*.8,IRON,.2);
  vec3 k=q-vec3(.004,.030,.150);r=A(r,max(max(abs(k.x)-.0085,abs(k.y+.045+.9*max(k.z-.0,0.))-.0020),abs(k.z)-.040)*.6,CLOTH,.3);return r;}
vec3 pg(vec3 p){vec3 r=N3();vec3 q=p-TC;float d=max(max(abs(q.y-.030-.010*sin(q.x*17.))-.0022,abs(q.z)-.114),max(.004-q.x,q.x-.168));return A(r,d*.7,BONER,.0);}
vec3 o1(vec3 p){vec3 r=N3();vec3 q=p-TC;float x=abs(q.x);r=A(r,max(max(abs(q.y+.004)-.0085,x-.194),max(.176-x,abs(abs(q.z)-.05)-.012))*.7,IRON,.05);r=A(r,length(vec3(x-.188,q.y+.004,abs(q.z)-.05))-.0095,IRON,.05);return r;}
vec3 o2(vec3 p){vec3 r=N3();vec3 q=p-TC;float x=abs(q.x);r=A(r,max(abs(length(vec2(x-.100,q.z))-.026)-.0032,abs(q.y+.0120)-.0050)*.8,GOLD,.1);r=A(r,sdEll(vec3(x-.100,q.y+.0110,q.z),vec3(.016,.008,.016)),GEM,0.);r=A(r,max(max(abs(q.y+.004)-.0078,abs(abs(q.z)-.129)-.0024),max(x-.160,.02-x))*.8,GOLD,.1);for(int i=0;i<3;i++)r=A(r,max(length(q.xy-vec2(0.,.002))-.0200,abs(q.z-.070*(float(i)-1.))-.0030)*.9,GOLD,.1);return r;}
vec3 o3(vec3 p){vec3 r=N3();vec3 q=p-TC;vec3 e=vec3(abs(q.x),q.y,abs(q.z));for(int i=0;i<2;i++){vec3 a=vec3(.180,.0,.110-.110*float(i));r=A(r,sdCone(e,a,a+vec3(.030,.018,.016-.016*float(i)),.0085,.0008),i==1?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return AU(AU(rt(p),lf(p)),back_(p));}
