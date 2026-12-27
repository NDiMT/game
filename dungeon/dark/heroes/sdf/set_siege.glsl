// SIEGE PLATE: a gate that learned to walk. Horns, slabs as thick as a thumb, rivets.
vec3 helm(vec3 p){HQ
  vec3 k=q-vec3(0.,-.004,-.010);float d=sdEll(k-vec3(0.,.018,0.),vec3(.118,.122,.128));float sd=length(k.xz*vec2(1.04,.92))-.1160-.012*smoothstep(-.03,-.13,k.y);float b=k.y>.018?d:sd;b=max(b,-.140-k.y);r=A(r,b*.75,IRON,.2);
  float fr=max(max(length(k.xz*vec2(1.04,.88)-vec2(0.,.004))-.1270-.010*smoothstep(-.02,-.12,k.y),abs(k.y+.050)-.094),max(-k.z+.012,-(length(k.xz)-.09)));float vis=min(max(abs(k.y-.004)-.0095,ax-.074),max(ax-.0080,abs(k.y+.055)-.070));fr=max(fr,-vis);r=A(r,fr*.75,IRON,.1);r=A(r,max(max(vis,sd-.004),-k.z),VOID,0.);
  r=A(r,max(length(k.xz*vec2(1.04,.88)-vec2(0.,.004))-.1330,max(abs(k.y-.034)-.0135,-k.z-.02))*.75,GOLD,.15);r=A(r,length(e-vec3(.034,-.001,.088))-.0100,EYE,0.);
  r=A(r,max(max(ax-.013,abs(length(k.yz-vec2(.018,0.))-.126)-.010),.03-k.y)*.75,IRON,.05);
  for(int i=0;i<5;i++){float f=float(i)*.40+.18;r=A(r,length(vec3(ax,k.yz)-vec3(sin(f)*.128,.034,cos(f)*.140))-.0072,IRON,.0);r=A(r,length(vec3(ax,k.yz)-vec3(.030+.006*f,-.125+.0*f,.128-.02*float(i)))-.0001,IRON,.0);}
  for(int i=0;i<3;i++)r=A(r,length(e-vec3(.052,-.040-.030*float(i),.108-.004*float(i)))-.0062,IRON,.0);
  // the horns of a bull, one tip lost
  vec3 h0=vec3(.100,.045,-.006),h1=vec3(.190,.055,.006),h2=vec3(.236,.130,.024),h3=vec3(.226,.215,.050);float hd=min(sdCone(e,h0,h1,.036,.031),min(sdCone(e,h1,h2,.031,.021),sdCone(e,h2,h3,.021,.003)));hd+=.0016*sin(length(e-h0)*210.);if(q.x<0.)hd=max(hd,q.y-.165+.25*(ax-.23)+.012*abs(fract(q.z*40.)-.5));r=A(r,hd*.85,BONE,.25);
  {float L2;vec3 g=loc(e,h0,h1,vec3(0.,1.,0.),L2);r=A(r,max(length(g.yz)-.0400,abs(g.x-.024)-.012)*.8,GOLD,.2);r=A(r,max(length(g.yz)-.0360,abs(g.x-.075)-.006)*.8,GOLD,.2);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,MAIL);float ax=abs(p.x),ed;
  for(int i=0;i<4;i++){float f=float(i),y=1.105+f*.085;float t=tb(p)-.026-.012*f*.6;float d=max(shell(t,.016),max(abs(p.y-y-.03*ax)-.050,ax-.172+.8*max(p.y-1.31,0.)));r=A(r,d*.72,IRON,.14+.05*f);r=A(r,max(max(abs(t)-.0070,abs(p.y-y-.03*ax+.046)-.0050),ax-.165+.8*max(p.y-1.31,0.))*.72,i==0?GOLD:IRON,.1);}
  for(int i=0;i<3;i++)for(int j=0;j<2;j++){vec3 g=vec3(.050+.060*float(j),1.145+.085*float(i),0.);float z=.125+.020*float(i)-.35*g.x*g.x*10.*.1;vec3 h=vec3(ax,p.y,p.z)-vec3(g.x,g.y,.150-.40*g.x+.012*float(i));r=A(r,length(h*vec3(1.,1.,.6))-.0095,GOLD,.2);}
  r=girdle(r,p,.030,LEATHER);r=A(r,sdRBox(p-vec3(0.,1.060,.150),vec3(.040,.026,.014),.004),GOLD,.15);
  {vec3 g=p-vec3(0.,1.475,.0);float d=length(g.xz*vec2(.82,1.))-.112-.35*max(g.y,0.);r=A(r,max(shell(d,.014),abs(g.y-.010)-.044)*.7,IRON,.12);r=A(r,max(abs(d)-.0085,abs(g.y-.052)-.0070)*.7,GOLD,.2);}
  r=sash(r,p,.050);return r;}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.058,.047,MAIL,.002);
  for(int i=0;i<3;i++){float f=float(i);vec3 g=c-vec3(s*(.030+.022*f),.052-.052*f,0.);float an=s*(-.42-.20*f);g.xy=mat2(cos(an),-sin(an),sin(an),cos(an))*g.xy;float d=sdRBox(g,vec3(.082-.010*f,.0150,.092-.008*f),.008);r=A(r,d*.85,IRON,.12+.06*f);vec3 h=vec3(g.x-s*(.072-.010*f),g.y-.004,abs(g.z)-(.074-.008*f));r=A(r,length(h)-.0130,i==0?GOLD:IRON,.1);r=A(r,sdRBox(g-vec3(s*(.080-.010*f),0.,0.),vec3(.0062,.0185,.094-.008*f),.003),i==0?GOLD:IRON,.05);}
  r=A(r,sdCone(c,vec3(s*.040,.070,0.),vec3(s*.075,.145,0.),.024,.003),IRON,.1);return elbow(r,p,s,IRON);}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.040,.034),MAIL,.4);for(int i=0;i<3;i++){float f=float(i),t=L*(.20+.27*f);float v=ngon(q.yz,6.,.058-.002*f+.10*clamp(t-q.x+.03,0.,.06)*.3);r=A(r,max(shell(v,.014),abs(q.x-t)-.034)*.78,IRON,.12);r=A(r,max(abs(v)-.0050,abs(q.x-t-.030)-.0055)*.78,i==2?GOLD:IRON,.1);r=A(r,length(vec3(q.x-t,abs(q.y)-.058,q.z))-.0085,GOLD,.2);}return r;}
vec3 hand(vec3 p,float s){return knuckles(glove(p,s,IRON,IRON,.0036),p,s,.004,IRON);}
vec3 shin(vec3 p,float s){SHINQ r=greave(r,q,L,x,MAIL);for(int i=0;i<3;i++){float f=float(i),t=L*(.24+.27*f);float v=ngon(q.yz,6.,.066-.003*f);r=A(r,max(shell(v,.013),abs(q.x-t)-.052)*.78,IRON,.12);r=A(r,max(abs(v)-.0050,abs(q.x-t-.048)-.0055)*.78,i==1?GOLD:IRON,.1);}r=A(r,sdCone(p-KN(s),vec3(0.,0.,.06),vec3(0.,.02,.115),.026,.004),IRON,.05);return knee(r,p,s,IRON,1.18);}
vec3 foot(vec3 p,float s){FOOTQ r=sabaton(r,q*vec3(.92,.92,.96),IRON);r=A(r,sdRBox(q-vec3(0.,.040,.150),vec3(.044,.032,.026),.010),IRON,.1);r=A(r,sdRBox(q-vec3(0.,.062,.130),vec3(.048,.006,.010),.002),GOLD,.2);return r;}
