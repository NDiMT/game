// The Knight's flail: a haft, three long links, a ball of thorns. The chain is made standing up from the haft and falls in the game.
vec3 haft(vec3 p){vec3 r=N3();r=A(r,max(length(p.xz)-.0130,max(-.205-p.y,p.y-.325))*.9,WOOD,.4);r=wrapd(r,p,-.120,.105,.0168,LEATHER);r=ringy(r,p,.112,.0185,.004,IRON);r=ringy(r,p,-.128,.0185,.004,IRON);r=A(r,length(p-vec3(0.,-.205,0.))-.0215,IRON,.2);
  float x=abs(p.x);r=A(r,max(max(x-.0170,abs(p.z)-.0050),max(.17-p.y,p.y-.33))*.7,IRON,.2);r=A(r,max(length(p.xz)-.0190,abs(p.y-.318)-.022)*.85,IRON,.2);r=studs(r,p,.318,.0190,6.,.0050,IRON);r=A(r,link_(p-vec3(0.,.350,0.),.004,.0115,.0040),IRON,.1);for(int i=0;i<3;i++)r=A(r,length(vec3(x-.0165,p.y-.19-.04*float(i),p.z))-.0050,IRON,.1);return r;}
vec3 lk(vec3 p,float y,bool t){vec3 r=N3();vec3 q=p-vec3(0.,y+.040,0.);if(t)q=q.zyx;return A(r,link_(q,.030,.0125,.0048),IRON,.2);}
vec3 lk1(vec3 p){return lk(p,.360,true);} vec3 lk2(vec3 p){return lk(p,.440,false);} vec3 lk3(vec3 p){return lk(p,.520,true);}
vec3 dirs(int i){float f=(float(i)+.5)/14.,y=1.-2.*f,a=float(i)*2.39996;return vec3(cos(a)*sqrt(1.-y*y),y,sin(a)*sqrt(1.-y*y));}
vec3 ball(vec3 p){vec3 r=N3();vec3 c=p-vec3(0.,.675,0.);r=A(r,link_(p-vec3(0.,.608,0.),.006,.0110,.0042),IRON,.1);float d=length(c)-.0460;r=A(r,d,IRON,.25);r=A(r,max(length(c)-.0495,min(abs(c.y)-.0070,abs(c.x)-.0070)),IRON,.1);
  for(int i=0;i<14;i++){vec3 k=dirs(i);r=A(r,sdCone(c,k*.040,k*.0820,.0125,.0008)*.9,IRON,.0);}return r;}
vec3 f1(vec3 p){vec3 r=N3();r=ringy(r,p,.150,.0175,.006,IRON);r=ringy(r,p,.255,.0190,.006,IRON);r=studs(r,p,.255,.0215,8.,.0035,IRON);return r;}
vec3 f2(vec3 p){vec3 r=N3();r=ringy(r,p,.296,.0205,.003,GOLD);r=ringy(r,p,.340,.0190,.003,GOLD);r=ringy(r,p,-.010,.0190,.003,GOLD);r=ringy(r,p,-.186,.0215,.003,GOLD);r=A(r,length(p-vec3(0.,-.224,0.))-.0100,GEM,0.);return r;}
vec3 b2(vec3 p){vec3 r=N3();vec3 c=p-vec3(0.,.675,0.);r=A(r,max(length(c)-.0515,min(abs(c.y),abs(c.x))-.0035),GOLD,.1);return r;}
vec3 b3(vec3 p){vec3 r=N3();vec3 c=p-vec3(0.,.675,0.);vec3 q=abs(c);float d=length(c)-.0505-.002*sin(c.x*200.)*sin(c.y*210.);d=max(d,-(min(q.x,q.y)-.0095));d=max(d,-(abs(q.x-q.y)-.004));return A(r,d*.8,COAL,.2);}
vec3 all_(vec3 p){vec3 r=AU(haft(p),ball(p));return AU(r,AU(lk1(p),AU(lk2(p),lk3(p))));}
