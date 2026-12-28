// CROW FEATHERS: black feathers over boiled leather, a beak to breathe through.
vec3 plumes(vec3 r,vec3 p,vec3 c,vec3 up,float R,float n,float len,float w,float m){return r;}
vec3 helm(vec3 p){HQ float op,d=hood(q,.020,.020,op);r=A(r,max(d,-.190-q.y)*.75,CLOTH,.25);
  // mask: leather over the whole face, seam in the middle, two round glasses, the beak
  float fc=sdEll(q-vec3(0.,-.022,.030),vec3(.084,.106,.082));r=A(r,fc*.8,HIDE,.2);r=A(r,max(fc-.004,ax-.0030)*.8,LEATHER,.7);
  float bk=cone2(q,vec3(0.,-.020,.090),vec3(0.,-.040,.190),vec3(0.,-.110,.285),.044,.030,.0045);bk=smax(bk,ax-.036,.01);r=A(r,bk*.9,HIDE,.15);r=A(r,max(bk-.0036,max(abs(q.z-.128)-.0065,-9.))*.8,GOLD,.2);r=A(r,max(bk-.0030,.232-q.z)*.8,GOLD,.15);r=A(r,max(bk-.0026,max(abs(q.y+.052+.42*(q.z-.09))-.0026,.13-q.z))*.8,VOID,0.);
  vec3 g=e-vec3(.040,.006,.092);vec3 gn=normalize(vec3(.38,.06,.92));float gx=dot(g,gn),gl=length(g-gn*gx);r=A(r,max(abs(gl-.0245)-.0062,abs(gx-.004)-.011)*.85,GOLD,.15);r=A(r,max(gl-.022,abs(gx-.002)-.004),VOID,0.);r=A(r,length(g-gn*.004)-.0095,EYE,0.);
  // feathers laid back from the brow, three rows, and a crest
  for(int j=0;j<3;j++)for(int i=0;i<5;i++){float f=(float(i)-2.)*.40+.2*mod(float(j),2.),y=.085-.050*float(j);vec3 dr=vec3(sin(f),0.,-cos(f));vec3 a0=vec3(sin(f)*.088,y+.020*cos(f),-.030-cos(f)*.074+.030*float(j==0));r=A(r,feather(q,a0,a0+dr*(.105-.012*abs(float(i)-2.))+vec3(0.,.030-.075*float(j),0.),normalize(dr*.5+vec3(0.,1.,0.)),.0290,.0022),CLOTHB,.12+.1*float(j));}
  for(int i=0;i<4;i++){float f=float(i);vec3 a0=vec3((h11(f)-.5)*.02,.112-.016*f,.045-.045*f);r=A(r,feather(q,a0,a0+vec3((h11(f+3.)-.5)*.05,.060-.010*f,-.120-.010*f),vec3(1.,0.,0.),.0220,.0022),CLOTHB,.1);}
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,CLOTH);float ax=abs(p.x),b=tb(p);float ed;
  r=A(r,max(max(shell(b-.016,.010),ax-.160+.7*max(p.y-1.31,0.)),max(p.y-1.44,1.04-p.y))*.7,HIDE,.2);
  for(int i=0;i<4;i++){float y=1.115+.065*float(i);r=A(r,max(max(b-.024,-(b-.010)),max(abs(p.y-y-.10*ax)-.0085,ax-.160))*.7,LEATHER,.3);r=A(r,sdRBox(p-vec3(.036*(mod(float(i),2.)*2.-1.),y,0.)-vec3(0.,0.,.0),vec3(.013,.013,.5),.002)+max(0.,abs(b-.022)-.007)+max(0.,-p.z),GOLD,.2);}
  // a ruff of feathers
  float an=atan(p.x,p.z);for(int j=0;j<2;j++){float n=2.0+.3*float(j),u=(floor(an*n+.5*float(j))+.5-.5*float(j))/n;vec3 dr=vec3(sin(u),0.,cos(u));vec3 a0=vec3(dr.x*(.105+.040*float(j)),1.485-.035*float(j),dr.z*(.088+.040*float(j))-.005);r=A(r,feather(p,a0,a0+dr*(.110+.02*float(j))+vec3(0.,-.050-.075*float(j),0.),normalize(dr*.6+vec3(0.,1.,0.)),.036,.0024),CLOTHB,.12+.12*float(j));}
  {vec3 g=p-vec3(0.,1.410,.150);r=A(r,sdCone(g,vec3(0.,.012,0.),vec3(0.,-.040,.020),.013,.002),BONE,.2);r=A(r,max(length(g.xy-vec2(0.,.010))-.018,abs(g.z)-.009),GOLD,.2);}
  r=sash(r,p,.026);return girdle(r,p,.026,LEATHER);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.056,.046,CLOTH,.004);r=A(r,cup(c,q,.090),HIDE,.2);
  for(int j=0;j<3;j++)for(int i=0;i<4;i++){float f=(float(i)-1.5)*.62+.31*mod(float(j),2.),J=float(j);vec3 dr=normalize(vec3(s*cos(f),0.,sin(f)*.95));vec3 a0=vec3(dr.x*(.060+.020*J),.080-.045*J,dr.z*(.060+.018*J));r=A(r,feather(c,a0,a0+dr*(.080-.012*J)+vec3(0.,-.055-.030*J,0.),normalize(dr+vec3(0.,.8,0.)),.0330,.0024),CLOTHB,.1+.1*J);}
  r=A(r,max(length((c-vec3(s*.030,.086,0.))*vec3(1.,1.5,1.))-.026,-9.),GOLD,.2);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=A(r,sdCone(p,EL(s),WR(s),.046,.036),CLOTH,.3);r=A(r,max(length(q.yz)-mix(.053,.042,x),abs(q.x-L*.56)-L*.34)*.8,HIDE,.2);for(int i=0;i<3;i++){float t=L*(.30+.24*float(i));r=A(r,max(length(q.yz)-mix(.057,.046,x),abs(q.x-t)-.0065)*.8,i==2?GOLD:LEATHER,.3);}
  for(int i=0;i<4;i++){float f=(float(i)-1.5)*.62+1.57;vec3 dr=vec3(0.,sin(f),cos(f));r=A(r,feather(q,vec3(L*.60,dr.y*.044,dr.z*.044),vec3(L*.02,dr.y*.090,dr.z*.090),dr,.0210,.0022),CLOTHB,.12);}return r;}
vec3 hand(vec3 p,float s){return knuckles(glove(p,s,HIDE,LEATHER,.0008),p,s,.012,GOLD);}
vec3 shin(vec3 p,float s){SHINQ r=A(r,sdCone(p,KN(s),AN(s),.060,.045),HIDE,.25);for(int i=0;i<4;i++){float t=L*(.22+.20*float(i));r=A(r,max(length(q.yz)-mix(.064,.049,x),abs(q.x-t)-.0065)*.8,i==0?GOLD:LEATHER,.3);}
  for(int i=0;i<3;i++){float f=(float(i)-1.)*.7+1.57;vec3 dr=vec3(0.,cos(f),-s*sin(f));dr=vec3(0.,cos(f)*.6,(p.x*s>0.?1.:1.)*sin(f));r=A(r,feather(q,vec3(L*.12,dr.y*.052,dr.z*.052),vec3(L*.60,dr.y*.090,dr.z*.090),dr,.0220,.0022),CLOTHB,.12);}return r;}
vec3 foot(vec3 p,float s){vec3 r=boot(p,s,HIDE);vec3 a=AN(s);for(int i=0;i<3;i++){float x=(float(i)-1.)*.026;r=A(r,sdCone(p,vec3(a.x+x,.034,.130),vec3(a.x+x*1.2,.006,.190),.0120,.002),GOLD,.15);}return r;}
