// STARLESS NIGHT: the darkest blue there is, and one star of metal over the brow because the sky has none.
vec3 helm(vec3 p){HQ r=faceonly(q);float op,d=hood(q,.034,.100,op);r=hooded(r,q,d,op,CLOTH,CLOTHB,.200);
  float bn=length(q.xz*vec2(1.02,.93)-vec2(0.,-.018))-.1130,by=q.y-.062-.10*(q.z);r=A(r,band(bn,.0075,by,.0125)*.75,GOLD,.15);r=A(r,band(bn-.004,.0050,by,.0040)*.75,GEM,.1);
  // the star: eight rays, standing before the point of the hood
  vec3 t=q-vec3(0.,.195,.062);t.yz=mat2(.985,.174,-.174,.985)*t.yz;float R=length(t.xy);float st=star8(t.xy,.135,.030);r=A(r,max(st,abs(t.z)-.0030-.055*max(.085-R,0.)*.35)*.8,GOLD,.1);r=A(r,sdEll(t-vec3(0.,0.,.006),vec3(.0190,.0190,.0130)),GEM,0.);r=A(r,max(abs(R-.062)-.0036,abs(t.z)-.0052),GOLD,.2);
  for(int i=0;i<4;i++){float f=(float(i)<2.?-1.:1.)*(.62+.52*mod(float(i),2.));vec3 o=vec3(sin(f)*.112,.070,cos(f)*.114-.018);r=A(r,sdCone(q,o,o+vec3(sin(f)*.018,.085-.03*mod(float(i),2.),cos(f)*.012),.0085,.0012),GOLD,.1);}
  for(int i=0;i<2;i++){float z=float(i);vec3 o=vec3(.112,-.010-.055*z,-.010);r=A(r,sdEll(e-o,vec3(.006,.018,.010)),GOLD,.2);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,CLOTH);float a=atan(p.x,p.z),b=tb(p);r=A(r,max(max(b-.014-.006*folds(a,17.,.7,p.y),-(b+.002)),abs(p.y-1.235)-.205)*.65,CLOTH,.10);
  {float ed;r=A(r,max(cuir(p,.024,1.23,.018,ed),-p.z-.02),IRON,.12);r=A(r,edge_(p,.024,1.23,.018,.0065),GOLD,.15);}
  {vec3 g=p-vec3(0.,1.345,.0);float z=tb(vec3(g.x,p.y,p.z))-.044;r=A(r,max(max(star8(g.xy,.072,.018),abs(z)-.0065),-p.z)*.7,GOLD,.1);r=A(r,max(max(length(g.xy)-.013,abs(z)-.012),-p.z)*.8,GEM,0.);}
  for(int i=0;i<6;i++){float f=(float(i)-2.5)*.030;r=A(r,max(max(b-.026,-(b-.012)),max(abs(p.x-f*(1.+.6*(1.23-p.y)))-.0032,max(-p.z,abs(p.y-1.15-.04*h11(float(i)))-.065)))*.7,GOLD,.25);}
  // a high collar like two wings
  {float ax=abs(p.x);float l=length(p.xz*vec2(.85,1.)-vec2(0.,-.01))-.098-.42*max(p.y-1.45,0.);float top=1.505+.075*smoothstep(.06,.13,ax)-.10*smoothstep(-.02,.09,p.z);r=A(r,max(shell(l,.009),max(p.y-top,1.43-p.y))*.65,CLOTHB,.1);r=A(r,max(abs(l)-.0068,abs(p.y-top)-.0065)*.65,GOLD,.15);}
  r=sash(r,p,.026);return girdle(r,p,.026,CLOTHB);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.062,.054,CLOTH,.005);r=A(r,cup(c-vec3(s*.010,.006,0.),q,.098),IRON,.12);r=cupedge(r,c-vec3(s*.010,.006,0.),q,.098);
  for(int i=0;i<5;i++){float f=(float(i)-2.)*.52;vec3 u=normalize(vec3(s*cos(f),.62-.25*abs(f),sin(f)));r=A(r,sdCone(c,u*.085,u*(.185-.022*abs(float(i)-2.)),.0150,.0012),GOLD,.1);}
  r=A(r,sdEll(c-vec3(s*.098,.030,0.),vec3(.012,.018,.018)),GEM,0.);r=A(r,max(abs(length(q.yz)-.062)-.007,abs(q.x-L*.82)-.0065),GOLD,.2);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.052,.036)+.003*sin(q.x*70.),CLOTHB,.25);float cr=.043+.030*x*x;r=A(r,max(shell(length(q.yz)-cr,.009),max(L*.36-q.x,q.x-L*.98))*.75,IRON,.12);r=cuffring(r,q,L*.93,.072,.010,CLOTH);r=A(r,max(abs(length(q.yz)-cr)-.0065,abs(q.x-L*.37)-.0062)*.75,GOLD,.2);
  for(int i=0;i<4;i++){float f=float(i)*1.571+.785;vec2 u=vec2(sin(f),cos(f));r=A(r,max(max(abs(dot(q.yz,u)-cr)-.0075,star8(vec2(dot(q.yz,vec2(u.y,-u.x)),q.x-L*.66),.034,.008)),-9.)*.6,GOLD,.1);}return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=glove(p,s,CLOTHB,CLOTH,.0002);r=A(r,max(star8(vec2(q.y,q.z-.036),.026,.007),abs(q.x-.076)-.0045)*.8,GOLD,.1);return r;}
vec3 shin(vec3 p,float s){SHINQ r=A(r,sdCone(p,KN(s),AN(s),.058,.044)+.0025*sin(q.x*60.),CLOTHB,.25);float v=length(q.yz)-mix(.063,.050,x);r=A(r,max(max(v,-(v+.02)),max(-q.y-.01,abs(q.x-L*.48)-L*.38))*.75,IRON,.12);r=A(r,max(max(abs(v)-.0070,abs(abs(q.x-L*.48)-L*.38)-.0055),-q.y-.01)*.75,GOLD,.2);r=A(r,max(max(abs(v)-.0075,star8(vec2(q.z,q.x-L*.20),.036,.009)),-q.y)*.7,GOLD,.1);return r;}
vec3 foot(vec3 p,float s){vec3 a=AN(s);vec3 r=boot(p,s,HIDE);r=A(r,sdCone(p,vec3(a.x+s*.008,.030,.150),vec3(a.x+s*.008,.070,.205),.026,.004),HIDE,.2);r=A(r,length(p-vec3(a.x+s*.008,.074,.206))-.0110,GOLD,.1);r=A(r,max(length((p-a).xz)-.060,abs(p.y-a.y-.050)-.0065),GOLD,.2);return r;}
