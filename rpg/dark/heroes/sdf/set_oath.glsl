// THE BROKEN OATH: a great helm with a cross on it, one arm of the cross struck off; soot-dark plate, dried blood.
vec3 helm(vec3 p){HQ
  vec3 k=q-vec3(0.,-.012,-.008);float tp=smoothstep(.02,.15,k.y);float sd=length(k.xz*vec2(1.07,.90))-.1150+.022*tp-.030*smoothstep(.055,.0,ax)*smoothstep(.02,.09,k.z)*.55-.012*smoothstep(-.05,-.13,k.y);
  float b=smax(sd,max(k.y-.128,-.135-k.y),.012);b=max(b,-(k.y+.135+.030*smoothstep(.03,.10,k.z)*-1.+.03));r=A(r,b*.72,IRON,.18);
  r=A(r,max(max(max(sd-.004,-.03-sd),abs(k.y-.012)-.0085),max(ax-.080,-k.z))*.8,VOID,0.);r.x=max(r.x,-max(max(abs(k.y-.012)-.0080,max(ax-.078,-k.z)),-(sd+.012)));
  r=A(r,max(max(abs(sd)-.0072,ax-.0125),max(-k.z,abs(k.y+.002)-.126))*.75,GOLD,.15);
  r=A(r,max(max(abs(sd)-.0070,abs(k.y-.036)-.0095),max(-k.z,max(q.x-.088,-.040-q.x-.35*(k.y-.036))))*.75,GOLD,.15);
  r=A(r,length(e-vec3(.034,.001,.082))-.0095,EYE,0.);
  for(int i=0;i<3;i++)for(int j=0;j<2;j++){vec3 h=vec3(.034+.020*float(i),-.055-.024*float(j),0.);r=A(r,max(length(e.xy-h.xy)-.0056,max(abs(sd)-.004,-k.z)),VOID,0.);}
  r=A(r,max(abs(sd)-.0060,abs(k.y-.118)-.0080)*.8,IRON,.0);
  float cr=max(abs(q.x+.055+.35*(k.y+.02)+.010*sin(k.y*110.))-.0030,max(-k.z,-(k.y-.03)));r.x=max(r.x,-max(cr,-(sd+.008)));
  // the cross that stands on it
  vec3 t=q-vec3(0.,.116,-.006);r=A(r,sdRBox(t-vec3(0.,.070,0.),vec3(.0120,.082,.0090),.003),GOLD,.12);r=A(r,sdRBox(t-vec3(.030,.092,0.),vec3(.036,.0120,.0090),.003),GOLD,.12);
  {float jag=-.020-.012*abs(fract(t.y*70.)-.5)-t.x;r=A(r,max(sdRBox(t-vec3(-.030,.092,0.),vec3(.036,.0120,.0090),.003),jag),IRON,.7);}
  r=A(r,sdCyl(t,.030,.010),IRON,.1);
  // a torn collar of cloth under it
  {vec3 g=p-vec3(0.,1.478,-.005);float an=atan(g.x,g.z);r=A(r,(length(vec2(length(g.xz*vec2(.86,1.))-.094,g.y))-.024-.005*sin(an*9.+g.y*60.))*.7/1.07,CLOTH,.35);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,MAIL);float ed;r=A(r,cuir(p,.020,1.060,.030,ed),IRON,.18);r=A(r,edge_(p,.020,1.060,.030,.0075),GOLD,.2);float b=tb(p)-.020-step(0.,p.z)*.030*smoothstep(.12,.0,abs(p.x))*smoothstep(1.02,1.2,p.y)*smoothstep(1.48,1.3,p.y);
  // the cross again, large, its left arm gone; a cloth under it
  vec2 u=p.xy-vec2(0.,1.285);float cl=max(max(b-.007-.0025*sin(p.x*70.+p.y*6.),-(b+.001)),max(abs(u.x)-.062-.02*(1.3-p.y),max(-p.z,max(p.y-1.425,1.02+.020*abs(fract(p.x*16.)-.5)*2.-p.y))));r=A(r,cl*.62,CLOTHC,.2+.4*smoothstep(1.12,1.03,p.y));
  float cr=min(max(abs(u.x)-.013,abs(u.y+.020)-.105),max(abs(u.y-.030)-.013,max(u.x-.056,-.026-u.x-.4*(u.y-.03))));r=A(r,max(max(abs(b-.009)-.0055,-p.z),cr)*.7,GOLD,.12);
  r=girdle(r,p,.022,LEATHER);r=A(r,sdRBox(p-vec3(0.,1.060,.130),vec3(.026,.022,.018),.004),GOLD,.2);
  {float g=length(p.xz*vec2(.90,1.)-vec2(0.,-.004))-.092-.10*max(1.47-p.y,0.);r=A(r,max(shell(g,.009),abs(p.y-1.470)-.030)*.75,IRON,.15);r=A(r,max(abs(g)-.0062,abs(p.y-1.500)-.0055)*.75,GOLD,.25);}return r;}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.056,.045,MAIL,.002);r=A(r,cup(c-vec3(s*.014,.002,0.),q,.106),IRON,.15);r=cupedge(r,c-vec3(s*.014,.002,0.),q,.106);r=lames(r,q,.088,3.);
  vec3 g=c-vec3(-s*.045,.090,0.);r=A(r,max(sdRBox(g,vec3(.0060,.060,.080),.003),length(g.yz)-.080)*.8,IRON,.1);r=A(r,max(max(abs(g.x)-.0085,abs(length(g.yz)-.077)-.0050),-g.y-.02)*.8,GOLD,.15);return elbow(r,p,s,IRON);}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.040,.032),MAIL,.4);r=vamb(r,q,L,x,8.,IRON);float cr=.040+.026*pow(clamp((L-q.x)/.10,0.,1.),1.2);float cu=ngon(q.yz,8.,cr);r=A(r,max(shell(cu,.008),max(L-.095-q.x,q.x-L*1.02))*.75,IRON,.1);r=A(r,max(abs(cu)-.0048,abs(q.x-L+.093)-.0062)*.75,GOLD,.2);
  r=A(r,max(max(abs(cu)-.0052,abs(q.x-L+.045)-.034),abs(q.z)-.0052)*.75,GOLD,.2);r=A(r,max(max(abs(cu)-.0052,abs(q.x-L+.060)-.0052),abs(q.z)-.024)*.75,GOLD,.2);return r;}
vec3 hand(vec3 p,float s){return glove(p,s,IRON,IRON,.0022);}
vec3 shin(vec3 p,float s){SHINQ r=greave(r,q,L,x,IRON);float v=ngon(q.yz,8.,mix(.060,.047,x)+.012*sin(x*3.1));r=A(r,max(max(abs(v)-.0050,abs(q.z)-.0055),max(-q.y,abs(q.x-L*.5)-L*.40))*.75,GOLD,.15);r=A(r,max(v-.0042,abs(q.x-L*.90)-.009)*.8,GOLD,.2);return knee(r,p,s,IRON,1.05);}
vec3 foot(vec3 p,float s){FOOTQ return sabaton(r,q,IRON);}
