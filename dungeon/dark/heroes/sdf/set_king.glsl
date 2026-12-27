// THE KING'S OWN: made for the guard that did not guard him. A helm that is a crown, fur, purple gone black.
vec3 helm(vec3 p){HQ
  vec3 k=q-vec3(0.,.008,-.014);float dm=length(k*vec3(1.06,.98,.92))-.1080,sd=length(k.xz*vec2(1.06,.92))-.1080-.012*smoothstep(-.04,-.14,k.y);float b=k.y>0.?dm:sd;float ya=q.y;
  float eye=min(max(abs(q.y-.004-.35*(ax-.034))-.0125,abs(ax-.036)-.027),max(ax-.0100-.10*max(-.03-q.y,0.),abs(q.y+.085)-.062));float sh=max(b,-.146-q.y+.30*max(q.z,0.));float cut=max(max(eye,-q.z),-(b+.02));r=A(r,max(sh,-cut)*.72,IRON,.12);r=A(r,max(max(eye,b+.006),-q.z),VOID,0.);r=A(r,length(e-vec3(.034,.002,.076))-.0095,EYE,0.);
  r=A(r,max(max(abs(b)-.0062,abs(eye-.0052)-.0045),-q.z)*.75,GOLD,.15);
  // the crown: seven points, one bent, one gone
  float an=atan(q.x,q.z-(-.014)),bn=length((q.xz-vec2(0.,-.014))*vec2(1.05,.93))-.1150-.26*max(q.y-.055,0.);float by=q.y-.062;r=A(r,band(bn,.0085,by,.0190)*.75,GOLD,.12);float n=8./6.2832,u=floor(an*n+.5),v=(an-u/n)*.118;float tall=u==2.?.018:u==0.?.128:u==-3.?.060:.092;float pt=max(abs(bn)-.0062,max(abs(v)-.0270*clamp(1.-(q.y-.072)/tall,0.,1.)-.002*step(q.y,.072+tall),.060-q.y));r=A(r,pt*.7,GOLD,.1);
  {vec3 o=vec3(sin(u/n)*(.1165+.26*tall),.074+tall,cos(u/n)*(.127+.26*tall)-.014);if(u!=2.)r=A(r,length(q-o)-.0100,GOLD,.1);vec3 g=vec3(sin(u/n)*.1190,.062,cos(u/n)*.1310-.014);r=A(r,sdEll(q-g,vec3(.0125,.0145,.0125)),mod(u,2.)==0.?GEM:IRON,0.);}
  // cloth under the back of it
  {vec3 g=q-vec3(0.,-.120,-.040);float l=length(g.xz*vec2(.92,.86))-.098-.34*max(-g.y,0.)-.005*sin(an*9.);r=A(r,max(shell(l,.012),max(g.y-.03,max(-.075-g.y+.02*abs(sin(an*4.)),q.z-.045)))*.65,CLOTH,.2);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,MAIL);float ed,ax=abs(p.x),a=atan(p.x,p.z),b=tb(p);r=A(r,cuir(p,.022,1.055,.034,ed),IRON,.10);r=A(r,edge_(p,.022,1.055,.034,.0085),GOLD,.12);float f=b-.022-step(0.,p.z)*.034*smoothstep(.12,.0,ax)*smoothstep(1.02,1.2,p.y)*smoothstep(1.48,1.3,p.y);
  // on it: a crown over an open mouth
  {vec2 u=p.xy-vec2(0.,1.285);float m=abs(length(u*vec2(1.,1.5)-vec2(0.,-.035))-.040)-.0055;float cz=fract(u.x*26.+.5)-.5;float cr=max(abs(u.x)-.056,max(.022-u.y,u.y-.044-.034*(1.-abs(cz)*2.)));float ray=max(abs(abs(u.x)-.090-.25*(u.y))-.0045,abs(u.y)-.085);r=A(r,max(max(abs(f-.002)-.0070,-p.z),min(min(m,cr),ray))*.7,GOLD,.12);for(int i=0;i<4;i++){float x=(float(i)-1.5)*.017;r=A(r,max(max(abs(f-.002)-.006,-p.z),max(abs(u.x-x)-.0040,abs(u.y+.010)-.010))*.7,GOLD,.1);}}
  // ermine
  {vec2 R=mix(vec2(.108,.098),vec2(.232,.172),sin(clamp((1.500-p.y)/.15,0.,1.)*1.5));float l=(length(p.xz/R)-1.)*min(R.x,R.y);float hem=1.365-.030*cos(a)+.012*sin(a*13.);float d=max(max(l,-(l+.030)),max(p.y-1.505,hem-p.y));d-=.0065*vnoise(p*vec3(70.,34.,70.));float sp=length(vec2(fract(a*2.4+floor(p.y*22.)*.5)-.5,(fract(p.y*22.)-.5)*1.0)*vec2(.42,.05)*1.)-.016;r=A(r,d*.6,sp<0.?EBONY:HAIR,.1);}
  {vec3 g=p-vec3(0.,1.405,.170);r=A(r,max(length(g.xy)-.026,abs(g.z)-.010),GOLD,.1);r=A(r,sdEll(g-vec3(0.,0.,.008),vec3(.015,.015,.010)),GEM,0.);}
  r=sash(r,p,.050);return girdle(r,p,.028,CLOTHB);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.057,.046,MAIL,.002);r=A(r,cup(c-vec3(s*.012,.006,0.),q,.106),IRON,.10);r=cupedge(r,c-vec3(s*.012,.006,0.),q,.106);r=lames(r,q,.086,2.);
  for(int i=0;i<5;i++){float f=(float(i)-2.)*.44;vec3 u=normalize(vec3(s*(.55+.2*cos(f)),.80,sin(f)*1.15));r=A(r,sdCone(c,u*.098,u*(.158-.012*abs(float(i)-2.)),.0145,.0030),GOLD,.1);r=A(r,length(c-u*(.160-.012*abs(float(i)-2.)))-.0075,GOLD,.1);}
  r=A(r,max(max(abs(length((c-vec3(s*.012,.006,0.))*vec3(.96,1.10,.88))-.108)-.007,abs(c.z)-.0085),max(-q.y,q.x-.03))*.8,GOLD,.12);r=A(r,feather(q,vec3(.040,-.075,0.),vec3(.205,-.105,.01),vec3(0.,-1.,0.),.052,.0035),CLOTH,.3);return elbow(r,p,s,IRON);}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.040,.034),MAIL,.4);r=vamb(r,q,L,x,10.,IRON);{float d=(length(vec2(length(q.yz)-.050,(q.x-L*.90)*.9))-.0190)-.006*vnoise(p*vec3(80.));r=A(r,d*.65,HAIR,.1);}r=cuffring(r,q,L*.70,.053,.012,IRON);for(int i=0;i<4;i++){float f=float(i)*1.571+.785;vec2 u=vec2(sin(f),cos(f));r=A(r,sdCone(q,vec3(L*.66,u*.054),vec3(L*.40,u*.068),.0110,.0020),GOLD,.1);}return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=glove(p,s,IRON,IRON,.0016);r=A(r,sdEll(q-vec3(.078,.0,.036),vec3(.008,.013,.013)),GEM,0.);r=A(r,max(abs(length(q.yz-vec2(0.,.036))-.018)-.0045,abs(q.x-.077)-.006)*.8,GOLD,.1);return r;}
vec3 shin(vec3 p,float s){SHINQ r=greave(r,q,L,x,IRON);float v=ngon(q.yz,8.,mix(.060,.047,x)+.012*sin(x*3.1));r=A(r,max(v-.0045,min(abs(q.x-L*.90),abs(q.x-L*.14))-.0095)*.8,GOLD,.15);r=A(r,max(max(abs(v)-.0055,abs(abs(q.z)-.024*(1.-x*.5))-.0040),max(-q.y,abs(q.x-L*.5)-L*.36))*.7,GOLD,.15);return knee(r,p,s,IRON,1.08);}
vec3 foot(vec3 p,float s){FOOTQ r=sabaton(r,q,IRON);r=A(r,sdCone(p,vec3(a.x+s*.008,.026,.165),vec3(a.x+s*.008,.020,.215),.022,.004),GOLD,.1);return r;}
