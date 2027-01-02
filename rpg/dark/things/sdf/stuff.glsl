// ---------------------------------------------------------------- the urn: ashes of somebody, sealed with wax
vec3 urn(vec3 p){vec3 k=N3();float r=length(p.xz),an=atan(p.x,p.z),y=p.y;
  float R=y<.10?mix(.155,.085,smoothstep(.02,.10,y)):y<.44?mix(.085,.268,smoothstep(.0,1.,pow((y-.10)/.34,.75))):y<.60?mix(.268,.125,smoothstep(.44,.62,y)):.125+.03*smoothstep(.62,.66,y);
  float fl=.006*cos(an*18.)*smoothstep(.12,.2,y)*smoothstep(.40,.30,y);
  float d=max(max(r-R-fl,-y),y-.665);
  d=min(d,max(max(abs(y-.045)-.022,r-.170),-(r-.05)));                                            // foot
  float band=max(abs(y-.44)-.045,r-.283);d=min(d,band);float a=mod(an+.2618,.5236)-.2618;vec2 q=vec2(a*.27,y-.44);d=max(d,-max(max(abs(length(q)-.026)-.007,abs(y-.44)-.036),.268-r));   // a ring of eyes
  d+=.004*chips(p,14.);
  // a piece out of the shoulder, and the crack that runs from it
  vec3 h=p-vec3(.17,.565,.10);d=max(d,-(length(h)-.062-.02*chips(p,30.)));float cr=abs(an-1.05-.25*sin(y*17.)-.07*sin(y*61.))*R;d=max(d,-max(max(cr-.006,.24-R),y-.56));
  k=A(k,d*.7,STONE,.35+.4*smoothstep(.2,.0,y));k=A(k,max(r-.105,abs(y-.52)-.10),IRON,1.);
  // lid with a small weeping head, wax over its edge
  float ly=y-.685;d=max(length(vec3(p.x,(p.y-.66)*1.5,p.z))-.158,.662-y);d=min(d,max(r-.166,abs(y-.672)-.014));k=A(k,d*.75,STONE,.3);
  vec3 s=p-vec3(0.,.79,0.);float hd=smin(sdEll(s,vec3(.050,.062,.052)),sdCone(s,vec3(0.,-.03,0.),vec3(0.,-.075,0.),.045,.085),.03);hd=smax(hd,-sdEll(s-vec3(0.,-.005,.045),vec3(.030,.042,.028)),.012);k=A(k,hd,STONE,.2);
  float w=.030+.075*pow(max(sin(an*3.+1.)*.5+.5*sin(an*7.),0.),1.5);float wx=max(abs(r-.162+(.655-y)*.25)-.013,max(y-.690,.660-w*1.2-y));k=A(k,smax(wx,-9.,.01)*.8,CLOTH,.0);
  return k;}
// ---------------------------------------------------------------- the keg: somebody has shut a fire in it
vec3 keg(vec3 p){vec3 k=N3();float r=length(p.xz),an=atan(p.x,p.z),y=p.y-.47,t=y/.47,R=.268+.072*(1.-t*t);
  float n=13.,s=6.28318/n,i=floor(an/s),f=abs(fract(an/s)-.5),h=h11(i*2.7+1.),h2=h11(i*5.1+4.);float g=(.5-f)*s*R;                     // staves
  float gap=.005+.030*step(.42,h)*smoothstep(.85,.1,abs(t-(h2-.5)*.8))*(.6+.6*vnoise(vec3(y*22.,i,1.)));
  float top=.455+(h2-.5)*.025;float d=max(max(max(r-R-(h-.5)*.012-.003*sin(an*90.),R-.045-r),abs(y)-top),gap-g);k=A(k,d*.75,WOOD,.35+.5*h2);
  float glow=max(r-R+.030,abs(y)-.40);k=A(k,glow,EMBER,0.);
  for(int j=0;j<4;j++){float b=float(j)-1.5,by=b*.245+.0*b,br=.268+.072*(1.-pow(by/.47,2.));float bw=.026+.004*vnoise(vec3(an*4.,b,2.));k=A(k,max(max(r-br-.017-.003*vnoise(vec3(an*9.,b,5.)),br-.02-r),abs(y-by)-bw)*.8,IRON,.42);}
  for(int j=0;j<2;j++){float by=float(j)*.735-.3675,br=.268+.072*(1.-pow(by/.47,2.))+.018;float a8=6.28318/9.,ai=floor(an/a8+.5)*a8;k=A(k,length(p-vec3(sin(ai)*br,by+.47,cos(ai)*br))-.013,IRON,.1);}
  // the lid: boards, stove in, coals showing
  float ly=y-.415,b2=floor(p.x/.095+.5),e=abs(p.x-b2*.095);d=max(max(abs(ly+(h11(b2+9.)-.5)*.02)-.012,r-.262),e-.044);d=max(d,-(length((p-vec3(.04,.885,.03)))-.135-.05*chips(p,16.)));k=A(k,d*.8,WOOD,.6);
  float co=length(vec3(p.x-.04,(p.y-.835)*1.4,p.z-.03))-.135-.030*vnoise(p*26.)-.022*vnoise(p*51.);k=A(k,co*.6,vnoise(p*19.+3.)>.44?EMBER:LEATHER,.9);
  // a plate with a mouth, so that one knows it by its face
  vec3 q=p-vec3(0.,.485,0.);float pr=.355;d=max(abs(length(q.xz)-pr)-.009,ngon(vec2(atan(q.x,q.z)*pr,q.y),6.,.098));float ax=atan(q.x,q.z)*pr;
  float hole=min(max(abs(abs(ax)-.036)-.022+max(0.,q.y-.012)*.3,abs(q.y-.020+abs(ax)*.35)-.013),max(abs(ax)-.056,abs(q.y+.040+.25*abs(ax)-.012*step(.5,fract(ax*36.)))-.013));d=max(d,-hole);if(p.z>0.){k=A(k,d*.8,IRON,.25);k=A(k,max(max(length(q.xz)-.346,.30-length(q.xz)),hole+.001),EMBER,0.);}
  return k;}
// ---------------------------------------------------------------- the chest, and its lid (joint at its back edge)
float strapX(vec3 p){return min(abs(p.x)-.038,abs(abs(p.x)-.345)-.034);}
vec3 chest(vec3 p){vec3 k=N3(),q=p-vec3(0.,.265,0.);vec3 b=vec3(.43,.205,.275);
  float d=sdRBox(q,b,.014);float gy=abs(fract((p.y-.06)/.136)-.5)*.136;d=max(d,.0045-gy*1.-step(b.x-.02,0.)+(-.0));float in_=sdBox(q-vec3(0.,.06,0.),b-vec3(.035,.02,.035));d=max(d,-in_);k=A(k,d*.8,WOOD,.45);
  float sh=sdRBox(q,b+.013,.010);d=max(sh,strapX(p));d=max(d,-sdBox(q-vec3(0.,.06,0.),b-vec3(.03,.0,.03)));k=A(k,d,IRON,.38);
  d=max(sh+.001,min(abs(q.y+.180)-.026,abs(q.y-.186)-.022));d=max(d,-sdBox(q-vec3(0.,.08,0.),b-vec3(.03,-.1,.03)));k=A(k,d,IRON,.45);
  vec3 c=abs(q)-vec3(b.x,0.,b.z);k=A(k,max(sdRBox(q,b+.017,.012),-min(c.x+.050,c.z+.050)+0.),IRON,.3);                                      // corners
  {vec3 r=vec3(abs(p.x),p.y,abs(p.z));for(int j=0;j<3;j++){float y=.085+.18*float(j);k=A(k,length(r-vec3(.345,y,.290))-.0145,IRON,.05);k=A(k,length(r-vec3(.0,y*1.0,.290))-.0145,IRON,.05);}}
  vec3 f=vec3(abs(p.x)-.38,p.y-.035,abs(p.z)-.23);k=A(k,sdEll(f,vec3(.058,.045,.058)),IRON,.5);                                            // feet, paws
  for(int j=0;j<3;j++){float a=float(j)-1.;k=A(k,sdEll(f-vec3(.028*a+.012,-.015,.035-.008*abs(a)),vec3(.015,.020,.030)),IRON,.3);}
  k=A(k,skullSd(p-vec3(0.,.345,.265),.80),BONE,.35);                                                                                  // the lock is a skull; it bites on the hasp
  // what is in it
  vec3 g=p-vec3(0.,.40,0.);float hp=g.y-.075*exp(-dot(g.xz*vec2(2.6,4.),g.xz*vec2(2.6,4.)))+.0;vec3 cell=floor(p*36.);float coin=.030*h31(cell);k=A(k,max(sdBox(q-vec3(0.,.03,0.),b-vec3(.036,.0,.036)),(hp-coin*.6-.022*vnoise(p*31.))*.5),GOLD,.1);
  return k;}
vec3 chest_lid(vec3 p){vec3 k=N3(),q=p-vec3(0.,.0,.288);float R=.300,y=q.y+.105;float cy=length(vec2(q.z,y))-R;float in_=length(vec2(q.z,y))-R+.040;     // a slice of a barrel, its joint behind
  float a=atan(q.z,y),gr=abs(fract(a/.30+.5)-.5)*.30*R;float d=max(max(max(cy,-in_),abs(q.x)-.43),-q.y+.002);d=max(d,.0045-gr);d=min(d,max(max(max(cy+.004,-q.y+.002),abs(abs(q.x)-.415)-.018),0.*q.x-9.));k=A(k,d*.8,WOOD,.45);
  d=max(max(max(cy-.014,-in_+.0),-q.y+.0),strapX(q));k=A(k,d,IRON,.38);d=max(max(max(cy-.012,-in_),abs(q.x)-.444),min(abs(q.y-.022)-.024,-(abs(q.x)-.405)));d=max(d,-q.y);k=A(k,d,IRON,.45);
  {float s=.36,ai=floor(a/s+.5)*s;vec3 r=vec3(abs(q.x),q.yz);vec2 e=vec2(cos(ai),sin(ai))*(R+.014);k=A(k,length(r-vec3(.345,e.x-.105,e.y))-.0145,IRON,.05);k=A(k,length(r-vec3(0.,e.x-.105,e.y))-.0145,IRON,.05);}
  vec3 h=q-vec3(0.,.012,R-.0);k=A(k,sdRBox(h-vec3(0.,-.020,.018),vec3(.026,.060,.010),.006),IRON,.2);
  k=A(k,max(q.y>-.02?abs(length(vec2(q.z*1.,y))-R+.044)-.004:9.,max(abs(q.x)-.40,-q.y+.004)),CLOTH,.4);
  return k;}
// ---------------------------------------------------------------- what is found: a stand of gold with a round window in it (the glass is drawn by loot.gd), centre of the window at y = .62, its radius .17
vec3 relic(vec3 p){vec3 k=N3();vec3 w=p-vec3(0.,.62,0.);float r=length(w.xy),a=atan(w.x,w.y);k=A(k,max(abs(r-.195)-.026,abs(w.z)-.030)-.004,GOLD,.2);k=A(k,max(abs(r-.178)-.010,abs(w.z)-.040),GOLD,.0);
  float s=6.28318/16.,i=floor(a/s+.5),b=i*s;vec2 d=vec2(sin(b),cos(b));float L=mod(i,2.)==0.?.130:.075;if(abs(b)<2.6){float al=dot(w.xy,d)-.215,ac=dot(w.xy,vec2(d.y,-d.x))+(mod(i,2.)==0.?0.:.010*sin(al*60.));k=A(k,max(max(abs(ac)*.9-.019*(1.-al/L),abs(w.z)-.010),max(-al,al-L)),GOLD,.15);}
  for(int j=0;j<8;j++){float c=(float(j)+.5)*.7854;k=A(k,length(w-vec3(sin(c)*.200,cos(c)*.200,.034))-.013,mod(float(j),2.)<1.?BONE:CLOTH,.1);}
  k=A(k,sdCone(p,vec3(0.,.14,0.),vec3(0.,.42,0.),.030,.018),GOLD,.25);k=A(k,sdEll(p-vec3(0.,.27,0.),vec3(.050,.040,.050))+.004*cos(atan(p.x,p.z)*8.),GOLD,.2);float f=length(p.xz)*(1.+.08*cos(atan(p.x,p.z)*6.));k=A(k,max(f-mix(.17,.035,smoothstep(.0,.16,p.y)),max(-p.y,p.y-.17))*.8,GOLD,.35);k=A(k,max(abs(f-.165)-.012,abs(p.y-.018)-.018),GOLD,.1);
  for(int q=0;q<2;q++){float x=q==0?-1.:1.;k=A(k,sdCaps(p,vec3(x*.02,.40,0.),vec3(x*.10,.475,0.),.011),BONE,.3);for(int j=0;j<3;j++){float g=float(j);k=A(k,sdCaps(p,vec3(x*.10,.475,(g-1.)*.018),vec3(x*(.145-.01*g),.530,(g-1.)*.026),.0085),BONE,.3);}}return k;}                                                                                       // two small hands of bone hold it
