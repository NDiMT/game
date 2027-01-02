// The Cleric's morning star: a haft like a processional staff, three heads.
vec3 haft(vec3 p){vec3 r=N3();r=A(r,max(length(p.xz)-.0135-.0012*cos(p.y*62.),max(-.235-p.y,p.y-.440))*.85,EBONY,.25);r=wrapd(r,p,-.120,.105,.0170,LEATHER);r=ringy(r,p,.113,.0190,.0050,GOLD);r=ringy(r,p,-.127,.0190,.0050,GOLD);
  r=A(r,sdEll(p-vec3(0.,.255,0.),vec3(.0235,.0170,.0235)),GOLD,.2);r=ringy(r,p,.232,.0175,.0030,GOLD);r=ringy(r,p,.278,.0175,.0030,GOLD);r=A(r,length(p-vec3(0.,-.245,0.))-.0215,GOLD,.2);r=A(r,sdCone(p,vec3(0.,-.260,0.),vec3(0.,-.292,0.),.0105,.0015),GOLD,.1);
  r=A(r,sdCone(p,vec3(0.,.380,0.),vec3(0.,.440,0.),.0170,.0270),GOLD,.15);r=ringy(r,p,.385,.0200,.0035,GOLD);return r;}
vec3 dirs(int i,float n){float f=(float(i)+.5)/n,y=1.-2.*f,a=float(i)*2.39996;return vec3(cos(a)*sqrt(max(0.,1.-y*y)),y,sin(a)*sqrt(max(0.,1.-y*y)));}
vec3 head0(vec3 p){vec3 r=N3();vec3 c=p-vec3(0.,.492,0.);float l=length(c);r=A(r,l-.0540,IRON,.2);r=A(r,max(l-.0580,min(abs(c.y)-.0075,min(abs(c.x),abs(c.z))-.0055)),GOLD,.1);
  for(int i=0;i<18;i++){vec3 k=dirs(i,18.);r=A(r,sdCone(c,k*.046,k*(.104+.012*h11(float(i)+3.)),.0145,.0008)*.9,IRON,0.);r=A(r,max(length(c-k*.0545)-.0165,abs(dot(c,k)-.0560)-.0040),IRON,.1);}return r;}
// a star of eight blades in a broken ring: what they followed, and it did not help
vec3 head1(vec3 p){vec3 r=N3();vec3 c=p-vec3(0.,.525,0.);r=A(r,length(c)-.0270,GOLD,.1);
  for(int k=0;k<2;k++){vec3 q=k==0?c:c.zyx;float a=atan(q.z,q.y),w=6.2832/8.,m=mod(a+w*.5,w)-w*.5,l=length(q.yz),i=floor((a+w*.5)/w),L=mod(i,2.)<.5?.125:.074;if(k==1){float far=abs(q.z);if(far>.02&&mod(i,2.)>.5)L=.064;}vec2 e=vec2(sin(m),cos(m))*l;float d2=max(abs(e.x)-.0190*(1.-e.y/L),-e.y);r=A(r,sharp(d2*.9,q.x,.0070,.55),abs(e.x)<.0026&&e.y>.03&&e.y<L*.72?INLAY:IRON,.05);}
  float R=length(c.yz),an=atan(c.z,c.y);r=A(r,max(max(abs(R-.0920)-.0062,abs(c.x)-.0048),-(abs(an-2.45)-.32))*.85,RUNE,.1);r=A(r,max(max(abs(abs(R-.0920)-.0062)-.0024,abs(c.x)-.0066),-(abs(an-2.45)-.34))*.85,GOLD,.1);
  r=A(r,sdCone(p,vec3(0.,.435,0.),vec3(0.,.505,0.),.0200,.0140),GOLD,.1);return r;}
// a barrel full of nails with a spit on it
vec3 head2(vec3 p){vec3 r=N3();float y=p.y,l=length(p.xz);float R=.0400+.0130*sin(clamp((y-.425)/.165,0.,1.)*3.1416);r=A(r,max(l-R-.0014*abs(sin(atan(p.x,p.z)*5.)),max(.425-y,y-.590))*.85,EBONY,.3);for(int i=0;i<3;i++){float h=.440+.067*float(i);r=A(r,(length(max(abs(vec2(l-(i==1?.0545:.0440),y-h))-vec2(.0012,.0060),0.))-.0024),IRON,.15);}
  for(int k=0;k<4;k++){float h=k==0?.458:k==1?.488:k==2?.526:.556;vec3 q=p;float s=float(k)*.39;q.xz=mat2(cos(s),sin(s),-sin(s),cos(s))*q.xz;vec2 e=polar(q,8.);float R2=k==1||k==2?.051:.047;r=A(r,sdCone(vec3(e.x,y,e.y),vec3(0.,h,R2-.004),vec3(0.,h+.005,R2+.036),.0062,.0008),IRON,0.);r=A(r,length((vec3(e.x,y,e.y)-vec3(0.,h,R2))*vec3(1.,1.,1.6))-.0088,IRON,.1);}
  vec2 q=vec2(abs(p.z),y);float d2=max(q.x-.0195*(1.-clamp((y-.63)/.13,0.,1.))-.0,max(.585-y,y-.76));r=A(r,sharp(d2,p.x,.0095,.8),IRON,.05);return r;}
vec3 o1(vec3 p){vec3 r=N3();r=ringy(r,p,.180,.0165,.0045,IRON);r=ringy(r,p,.330,.0165,.0045,GOLD);r=studs(r,p,.255,.0225,8.,.0040,GOLD);r=ringy(r,p,.410,.0245,.0035,GOLD);return r;}
vec3 o2(vec3 p){vec3 r=N3();vec2 k=polar(p,4.);r=A(r,sdEll(vec3(k.x,p.y-.255,k.y-.0225),vec3(.0080,.0105,.0060)),GEM,0.);r=ringy(r,p,.0,.0190,.0028,GOLD);r=ringy(r,p,-.062,.0190,.0028,GOLD);r=ringy(r,p,.058,.0190,.0028,GOLD);vec2 j=polar(p,6.);r=A(r,max(length(vec2(j.x,p.y-.355+.5*0.))-.0042,abs(j.y-.0150)-.0045),GOLD,0.);r=A(r,sdEll(p-vec3(0.,-.245,.0205),vec3(.0100,.0100,.0050)),GEM,0.);return r;}
vec3 o3(vec3 p){vec3 r=N3();vec2 k=polar(p,5.);vec3 q=vec3(k.x,p.y,k.y);r=A(r,sdCone(q,vec3(0.,.392,.020),vec3(0.,.430,.052),.0066,.0008),GLOW,0.);r=A(r,sdCone(q,vec3(0.,.345,.012),vec3(0.,.318,.036),.0060,.0008),BLACK,0.);return r;}
vec3 all_(vec3 p){return haft(p);}
vec3 a0(vec3 p){return AU(haft(p),head0(p));} vec3 a1(vec3 p){return AU(haft(p),head1(p));} vec3 a2(vec3 p){return AU(haft(p),head2(p));}
