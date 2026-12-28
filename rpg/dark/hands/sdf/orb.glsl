// The Mage's orb: it hangs over the hand and is not held. The middle is the origin.
vec3 vcell(vec3 p,out float e){vec3 i=floor(p),b=vec3(0.);float d=9.,d2=9.;for(int x=-1;x<2;x++)for(int y=-1;y<2;y++)for(int z=-1;z<2;z++){vec3 c=i+vec3(x,y,z);vec3 o=c+.2+.6*vec3(h31(c),h31(c+17.),h31(c+31.));float l=length(p-o);if(l<d){d2=d;d=l;b=c;}else if(l<d2)d2=l;}e=d2-d;return b;}
// black glass that has cracked, a light in the cracks
vec3 core0(vec3 p){vec3 r=N3();float e;vcell(normalize(p)*2.1+3.3,e);float l=length(p);r=A(r,l-.0560,GLOW,0.);r=A(r,max(l-.0620,-(e-.090)*.030)*.8,EBONY,.1);return r;}
float hoop(vec3 p,float R,float w,float t){float l=length(p.xz);return (length(max(abs(vec2(l-R,p.y))-vec2(t,w),0.))-.0016)*.9;}
vec3 ringA(vec3 p){vec3 r=N3();float d=hoop(p,.0980,.0085,.0016),a=atan(p.x,p.z);r=A(r,d,abs(p.y)<.0052?RUNE:IRON,.1);r=A(r,max(hoop(p,.0980,.0110,.0030),abs(abs(p.y)-.0092)-.0022),INLAY,.05);vec2 k=polar(p,2.);r=A(r,sdCone(vec3(k.x,p.y,k.y),vec3(0.,0.,.100),vec3(0.,0.,.126),.0080,.0010),IRON,0.);return r;}
vec3 ringB(vec3 p){vec3 r=N3();r=A(r,hoop(p,.0790,.0040,.0022),GOLD,.1);vec2 k=polar(p,12.);r=A(r,max(max(abs(k.x)-.0016,abs(p.y)-.0028),abs(k.y-.0830)-.0060)*.9,GOLD,0.);r=A(r,length(p-vec3(.0790,0.,0.))-.0100,GEM,0.);r=A(r,length(p+vec3(.0790,0.,0.))-.0070,BONE,.1);return r;}
// it has burst, and has not noticed: pieces of a shell round a star
vec3 star_(vec3 p){vec3 r=N3();vec3 a=abs(p);r=A(r,(length(p)-.0230)*.9,GLOW,0.);float d=min(sdCone(a,vec3(0.),vec3(0.,.060,0.),.0140,.0008),min(sdCone(a,vec3(0.),vec3(.052,0.,0.),.0130,.0008),sdCone(a,vec3(0.),vec3(0.,0.,.052),.0130,.0008)));r=A(r,d*.9,GEM,0.);return r;}
vec3 shell(vec3 p,int w){vec3 r=N3();vec3 c=w==0?vec3(.55,.62,.55):w==1?vec3(-.75,.25,.45):w==2?vec3(.10,-.55,.80):w==3?vec3(.35,.10,-.90):vec3(-.45,-.45,-.70);c=normalize(c);vec3 q=p-c*.020;float l=length(q),e;vec3 n=normalize(q);vcell(n*3.+float(w)*5.,e);float cut=acos(clamp(dot(n,c),-1.,1.))*l-.052-.012*sin(atan(n.x,n.y)*5.+float(w)*2.)-.008*sin(atan(n.z,n.y)*9.);float s=max(max(l-.0680,.0585-l),cut);r=A(r,s*.7,l<.0600?GLOW:EBONY,.05);return r;}
vec3 s1_(vec3 p){return shell(p,0);} vec3 s2_(vec3 p){return shell(p,1);} vec3 s3_(vec3 p){return shell(p,2);} vec3 s4_(vec3 p){return shell(p,3);} vec3 s5_(vec3 p){return shell(p,4);}
// a planet of bone with a gate in it, two moons
vec3 core2(vec3 p){vec3 r=N3();float l=length(p);vec3 n=normalize(p);float e;vcell(n*4.,e);float d=l-.0600+.0028*step(e,.10);float mo=length(n.xy-vec2(0.,.05))-.42;r=A(r,max(d,-max(mo*.06,-n.z*.1))*.8,BONER,.25);r=A(r,l-.0500,GLOW,0.);r=A(r,(length(vec2((length(n.xy-vec2(0.,.05))-.46)*.060,l-.0600+9.*step(n.z,0.)))-.0050)*.9,GOLD,.1);float a=atan(n.x,n.y-.05);
  for(int i=0;i<10;i++){float b=float(i)*.6283;vec3 u=normalize(vec3(sin(b)*.40,cos(b)*.40+.05,.90));vec3 v=normalize(vec3(sin(b)*.20,cos(b)*.20+.05,.97));r=A(r,sdCone(p,u*.0600,v*.0600,.0050,.0008),BONE,.05);}return r;}
vec3 moonA(vec3 p){vec3 r=N3();vec3 q=p-vec3(.104,0.,0.);r=A(r,length(q)-.0160+.0018*step(.5,vnoise(q*160.)),BONE,.3);return r;}
vec3 moonB(vec3 p){vec3 r=N3();vec3 q=p-vec3(-.092,0.,0.);r=A(r,length(q)-.0105,GEM,0.);r=A(r,hoop(q.xzy,.0165,.0020,.0012),GOLD,.1);return r;}
vec3 o1(vec3 p){vec3 r=N3();r=A(r,sdCone(p,vec3(0.,-.078,0.),vec3(0.,-.118,0.),.0085,.0010),IRON,.05);r=A(r,sdCone(p,vec3(0.,-.078,0.),vec3(0.,-.064,0.),.0085,.0030),IRON,.05);r=ringy(r,p,-.080,.0095,.0030,IRON);return r;}
vec3 o2(vec3 p){vec3 r=N3();r=A(r,sdCone(p,vec3(0.,.080,0.),vec3(0.,.112,0.),.0070,.0010),GOLD,.05);vec2 k=polar(p,5.);r=A(r,sdCone(vec3(k.x,p.y,k.y),vec3(0.,.078,.006),vec3(0.,.094,.020),.0042,.0008),GOLD,0.);r=A(r,length(p-vec3(0.,.080,0.))-.0090,GEM,0.);return r;}
vec3 o3(vec3 p){vec3 r=N3();for(int i=0;i<7;i++){float a=float(i)*.8976,h=.030*sin(float(i)*2.3);vec3 c=vec3(sin(a)*.120,h,cos(a)*.120);r=A(r,sdCone(p,c-vec3(0.,.013,0.),c+vec3(0.,.017,0.),.0062,.0008),i%2==0?GLOW:BLACK,0.);}return r;}
vec3 all_(vec3 p){return core0(p);}
