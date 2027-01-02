// TAX COLLECTOR: the dead owe as well. A hat as tall as the debt, coins sewn on wherever they fit.
vec3 helm(vec3 p){HQ r=skull(q);r.x=max(r.x,q.y-.072);
  vec3 k=q-vec3(0.,.052,-.014);k.x-=.35*k.y*k.y+.0*k.y;k.z+=.30*k.y*k.y;float l=length(k.xz*vec2(1.04,.93)),an=atan(k.x,k.z);float R=.1060+.016*pow(clamp(k.y/.27,0.,1.),2.)-.010*sin(clamp(k.y/.27,0.,1.)*3.14);
  float dent=.022*smoothstep(.060,.0,length(k-vec3(-.085,.175,.075)));float h=max(l-R+dent,max(-k.y-.01,k.y-.262-.012*sin(an*2.)));r=A(r,h*.75,CLOTH,.12);r=A(r,max(l-.1000,abs(k.y-.262)-.006),CLOTHB,.2);
  float by=k.y+.004-.55*max(l-.12,0.)*max(l-.12,0.)*8.*abs(sin(an))*1.-.012*sin(an*2.+1.);float br=max(max(abs(by)-.0062,l-.192-.004*sin(an*5.)),.09-l);r=A(r,br*.7,CLOTH,.2);r=A(r,(length(vec2(l-.192-.004*sin(an*5.),by))-.0068)*.75,GOLD,.25);
  r=A(r,max(l-R-.0050,abs(k.y-.034)-.0260)*.75,CLOTHB,.1);
  {float n=9./6.2832,u=(floor(an*n)+.5)/n;vec3 nn=vec3(sin(u),0.,cos(u));r=coin(r,k,nn*vec3(.1060,0.,.1185)+vec3(0.,.036+.004*sin(u*7.),0.),nn,.0245);}
  // a card in the band, a glass before one eye
  r=A(r,sdRBox((k-vec3(.070,.085,.082))*vec3(.9,1.,1.),vec3(.022,.040,.014),.003)+.0*q.x,BONE,.2);
  {vec3 g=q-vec3(.034,-.016,.099);r=A(r,max(abs(length(g.xy)-.0225)-.0040,abs(g.z)-.0050),GOLD,.1);r=A(r,chain(q,vec3(.056,-.022,.098),vec3(.090,-.110,.050),.0085,.0022)*.8,GOLD,.2);}
  // his own white hair, tied
  for(int i=0;i<4;i++){float f=(float(i)-1.5)*.5;vec3 a0=vec3(sin(f)*.080,.030,-.040-cos(f)*.052);r=A(r,sdCone(q,a0,a0+vec3(sin(f)*.030,-.130,-.020),.026,.0100),HAIR,.2);}for(int i=0;i<2;i++){r=A(r,sdCone(e,vec3(.078,.030,.006),vec3(.092,-.050-.03*float(i),-.004-.016*float(i)),.0170,.0085),HAIR,.2);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,CLOTHB);float ax=abs(p.x),a=atan(p.x,p.z),b=tb(p);float v=max(ax-.028-.30*max(p.y-1.15,0.),-p.z);r=A(r,max(max(b-.022-.003*sin(p.y*50.+p.x*30.),-(b+.002)),max(abs(p.y-1.24)-.215,-v))*.68,CLOTH,.18);r=A(r,max(max(abs(b-.022)-.0085,abs(v)-.0085),max(-p.z,abs(p.y-1.24)-.21))*.68,GOLD,.2);
  for(int i=0;i<4;i++){float y=1.10+.062*float(i);r=A(r,max(length(p.xy-vec2(0.,y))-.0105,max(abs(b-.012)-.012,-p.z)),GOLD,.1);}
  // rows of coins on both sides
  {float n=5.4,row=floor((p.y-1.09)/.062),u=(floor(a*n+.5*mod(row,2.))+.5-.5*mod(row,2.))/n;float yy=1.09+(row+.5)*.062;if(row>=0.&&row<5.&&abs(a)>.30&&abs(a)<2.2){float w=mix(.148,.192,smoothstep(1.06,1.34,yy))*(1.-.52*smoothstep(1.38,1.50,yy))+.026;vec3 nn=vec3(sin(u),0.,cos(u));vec3 o=vec3(nn.x*w,yy,nn.z*w*.74);float k=1./length(vec2(o.x/w,o.z/(w*.74)));o.xz*=k;r=coin(r,p,o,normalize(nn+vec3(0.,.25,0.)),.0270);}}
  // the collar of a man of standing
  {float l=length(p.xz*vec2(.86,1.)-vec2(0.,-.004))-.100-.30*max(p.y-1.46,0.);float top=1.530-.16*max(p.z,0.)*4.*smoothstep(.0,.1,p.z)*smoothstep(.06,.0,ax);r=A(r,max(shell(l,.010),max(p.y-top,1.440-p.y))*.65,CLOTH,.1);r=A(r,max(abs(l)-.0070,abs(p.y-top)-.0060)*.65,GOLD,.2);}
  {vec3 g=p-vec3(0.,1.425,.130);r=A(r,sdEll(g,vec3(.026,.024,.020)),BONE,.1);r=A(r,feather(p,vec3(0.,1.425,.146),vec3(.010,1.315,.172),vec3(0.,.1,1.),.034,.0035),BONE,.2);}
  r=sash(r,p,.040);r=girdle(r,p,.030,LEATHER);r=A(r,sdEll(p-vec3(-.120,1.045,.110),vec3(.036,.046,.030)),HIDE,.3);r=A(r,max(length((p-vec3(-.120,1.083,.110)).xz)-.018,abs(p.y-1.083)-.007),GOLD,.2);return r;}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.064,.054,CLOTH,.005);{float l=length(c*vec3(.95,1.1,.88)-vec3(s*.010,0.,0.))-.090;r=A(r,max(shell(l,.012),max(q.x-.040,-q.y-.035))*.75,CLOTHB,.2);}
  for(int j=0;j<3;j++)for(int i=0;i<4;i++){float J=float(j),f=(float(i)-1.5)*.62+.31*mod(J,2.);float el=1.05-.52*J;vec3 u=vec3(s*cos(f)*cos(el),sin(el),sin(f)*cos(el)*1.1);u=normalize(u);r=coin(r,c-vec3(s*.010,0.,0.),u*vec3(.104,.092,.112),normalize(u+vec3(0.,.25,0.)),.0290);}
  r=A(r,max(length(q.yz)-.066,abs(q.x-L*.84)-.010)*.75,GOLD,.2);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.054,.044)+.003*sin(q.x*50.),CLOTH,.2);float cr=.054+.016*x;r=A(r,max(shell(length(q.yz)-cr,.010),abs(q.x-L*.74)-.036)*.7,CLOTHB,.15);r=A(r,max(abs(length(q.yz)-cr)-.0070,abs(q.x-L*.74+.036)-.0060)*.7,GOLD,.2);{float n=5./6.2832,u=(floor(a*n)+.5)/n;vec3 nn=vec3(0.,sin(u),cos(u));r=coin(r,q,vec3(L*.76,nn.yz*(cr+.002)),nn,.0190);}
  r=A(r,(length(vec2(length(q.yz)-.046,q.x-L*.97))-.0135-.004*sin(a*9.))*.7,BONE,.1);return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=glove(p,s,HIDE,HIDE,.0002);for(int j=0;j<4;j+=1){vec3 a,b,c,d;hfj(j,a,b,c,d);float L;vec3 k=loc(q,a,b,vec3(1.,0.,0.),L);r=A(r,max(abs(length(k.yz)-.0140)-.0035,abs(k.x-L*.45)-.0050),GOLD,.1);if(mod(float(j),2.)==0.)r=A(r,length(k-vec3(L*.45,.0170,0.))-.0072,GEM,0.);}return r;}
vec3 shin(vec3 p,float s){SHINQ r=A(r,sdCone(p,KN(s),AN(s),.060,.047),HIDE,.2);float v=length(q.yz)-.070;r=A(r,max(shell(v-.004*sin(a*6.),.012),abs(q.x-L*.12)-.030)*.75,HIDE,.25);r=A(r,max(abs(v)-.0068,abs(q.x-L*.12+.030)-.0060)*.75,GOLD,.2);for(int i=0;i<4;i++)r=A(r,length(q-vec3(L*(.34+.15*float(i)),.044,.040*1.))-.0105,GOLD,.15);r=A(r,max(length(q.yz)-.056,abs(q.x-L*.90)-.0090)*.8,LEATHER,.3);return r;}
vec3 foot(vec3 p,float s){vec3 a=AN(s);vec3 r=boot(p,s,HIDE);vec3 q=p-vec3(a.x+s*.008,0.,0.);r=A(r,max(sdRBox(q-vec3(0.,.080,.066),vec3(.028,.024,.006),.003),-sdRBox(q-vec3(0.,.080,.066),vec3(.017,.013,.02),.002)),GOLD,.1);r=A(r,sdRBox(q-vec3(0.,.072,.060),vec3(.045,.010,.010),.003),LEATHER,.3);r=A(r,sdRBox(q-vec3(0.,.016,-.052),vec3(.034,.018,.020),.003),WOOD,.2);return r;}
