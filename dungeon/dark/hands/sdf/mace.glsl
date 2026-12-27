// The Knight's mace: six wings of iron round a shaft, a thorn on top.
vec3 haft(vec3 p){vec3 r=N3();r=A(r,max(length(p.xz)-.0125,max(-.215-p.y,p.y-.37))*.9,IRON,.3);r=wrapd(r,p,-.125,.105,.0165,LEATHER);r=ringy(r,p,.112,.0190,.004,IRON);r=ringy(r,p,-.132,.0190,.004,IRON);
  r=A(r,(length(max(abs(vec2(length(p.xz),p.y-.150))-vec2(.030,.0),0.))-.0050)*.9,IRON,.1);r=A(r,max(ngon(p.xz,8.,.0265),abs(p.y+.205)-.020)*.8,IRON,.15);r=A(r,sdCone(p,vec3(0.,-.225,0.),vec3(0.,-.250,0.),.014,.005),IRON,.1);
  r=A(r,max(ngon(p.xz,8.,.0175),abs(p.y-.26)-.012)*.8,IRON,.2);r=A(r,max(ngon(p.xz,8.,.0225+.010*(p.y-.35)/.03),abs(p.y-.352)-.018)*.8,IRON,.2);return r;}
vec3 headm(vec3 p){vec3 r=N3();vec2 q=polar(p,6.);float y=p.y;r=A(r,max(length(p.xz)-.0265-.006*sin((y-.36)*17.),max(.36-y,y-.555))*.85,IRON,.25);
  float o=.0880-1.25*abs(y-.452)*.55-.35*abs(abs(y-.452)-.030)-.020*step(.0,-(abs(y-.500)-.0045));o=min(o,.0880);float th=.0085*(1.-.80*smoothstep(.045,.090,q.y))+.0012;float w=max(max(abs(q.x)-th,q.y-o),max(.363-y,y-.545));
  w=max(w,-(length(vec2(q.y-.050,y-.430))-.0095));r=A(r,w*.8,IRON,.1);
  r=A(r,sdCone(p,vec3(0.,.555,0.),vec3(0.,.640,0.),.0190,.0010)*.9,IRON,.05);r=ringy(r,p,.560,.0225,.004,IRON);return r;}
vec3 m1(vec3 p){vec3 r=N3();r=ringy(r,p,.378,.0360,.006,IRON);r=studs(r,p,.378,.0400,12.,.0040,IRON);vec2 q=polar(p,6.);r=A(r,max(max(abs(q.x)-.0125,abs(p.y-.470)-.0045),max(q.y-.074,.030-q.y))*.8,IRON,.05);r=ringy(r,p,.30,.0165,.012,IRON);return r;}
vec3 m2(vec3 p){vec3 r=N3();vec2 q=polar(p,6.);r=ringy(r,p,.392,.0375,.0035,GOLD);r=ringy(r,p,.528,.0350,.0035,GOLD);r=A(r,max(max(abs(q.x)-.0100,abs(length(vec2(q.y-.050,p.y-.430))-.0115)-.0024),.03-q.y),GOLD,.1);r=ringy(r,p,.168,.0165,.007,GOLD);r=ringy(r,p,.0,.0185,.003,GOLD);r=ringy(r,p,-.065,.0185,.003,GOLD);
  for(int i=0;i<2;i++){float s=float(i)*2.-1.;r=A(r,sdEll(p-vec3(s*.0265,-.205,0.),vec3(.006,.010,.010)),GEM,0.);r=A(r,max(abs(length(p.yz-vec2(-.205,0.))-.0115)-.0022,abs(p.x-s*.0265)-.0035),GOLD,.1);}return r;}
vec3 m3(vec3 p){vec3 r=N3();vec2 q=polar(vec3(p.x*.866-p.z*.5,p.y,p.x*.5+p.z*.866),6.);r=A(r,sdEll(vec3(q.x,p.y-.450,q.y-.030),vec3(.0125,.070,.0135)),COAL,.2);r=A(r,sdCone(vec3(q.x,p.y,q.y),vec3(0.,.500,.034),vec3(0.,.560,.054),.0060,.0008),BLACK,.0);r=A(r,sdCone(vec3(q.x,p.y,q.y),vec3(0.,.395,.036),vec3(0.,.350,.056),.0060,.0008),BLACK,.0);return r;}
vec3 all_(vec3 p){return AU(haft(p),headm(p));}
