//@ fn=boot box=-2.0,-.3,-2.2,2.0,7.4,4.5 cell=.085 tris=2300 aoh=.3 crease=.78 edge=.16 dust=30
//@ fn=leg box=-2.4,5.4,-3.0,2.4,17,3.0 cell=.15 tris=520 aoh=.5 crease=.7 edge=.3
// OLD NOON's boot: 5.5 m of iron and leather with nails under it, so that he stays down. Toe to +z.
float ft(vec2 p,float g){float z=p.y;float w=mix(1.02,1.42,sst(-1.4,1.9,z));w=mix(w,1.25,sst(2.2,3.8,z));vec2 c=vec2(p.x-.10*sst(0.,3.,z),z-clamp(z,-.55,2.45));return length(c*vec2(1./w*1.3,1.))-1.28-g;}
vec3 boot(vec3 p){vec3 r;float y=p.y;
 float so=max(ft(p.xz,.0)*.8,abs(y-.34)-.34);so=max(so,-max(abs(p.z-.35)-.42,y-.26));r=vec3(so+chis(p,.9)*.05,ID(13),.2+.7*vnoise(p*1.8));
 float a=0.;for(float i=0.;i<30.;i++){float t=i/30.*6.2832;vec2 o;float s=sin(t),c=cos(t);o=vec2(s*1.05*mix(.98,1.20,sst(-1.,1.,c)),.95+c*2.72);float k=ft(o,0.);o-=normalize(o-vec2(.1,clamp(o.y,-.55,2.45)))*k;vec3 n=p-vec3(o.x,.38,o.y);r=M3(r,vec3(sdEll(n,vec3(.15,.13,.15)),ID(5),.5));}                 // nail heads
 // the shoe: leather, creased where he bends it
 float up=smin(sdEll(p-vec3(.1,.95,2.05),vec3(1.10,1.05,1.55)),sdEll(p-vec3(0.,1.2,-.1),vec3(1.05,1.35,1.35)),.5);up=smin(up,sdCone(p,vec3(0.,1.4,-.15),vec3(0.,6.3,-.05),1.02,1.28),.55);up=max(up,.5-y);
 up+=.10*fold(p.z*3.3+y*1.5)*sst(1.0,1.7,y)*sst(3.0,2.2,y)*step(.2,p.z)+chis(p,.8)*.10;r=M3(r,vec3(up,ID(22),vnoise(p*1.3)));
 // toe cap of iron with a ridge, heel plate
 float tc=max(sdEll(p-vec3(.1,.95,2.05),vec3(1.20,1.16,1.67)),1.75-p.z+.2*abs(p.x));tc-=.07*sst(.12,.04,abs(p.x-.1));r=M3(r,vec3(tc+chis(p,1.1)*.045,ID(13),.15+.6*vnoise(p*2.2)));for(float i=-2.;i<3.;i++){vec3 o=vec3(.1+i*.42,1.55-abs(i)*.24-.03*i*i,1.98+abs(i)*.06);r=M3(r,vec3(sdSphere(p-o-vec3(0.,.22,0.),.105),ID(5),.4));}
 float hp=max(sdEll(p-vec3(0.,1.2,-.1),vec3(1.16,1.45,1.46)),max(p.z+.75,y-1.9));r=M3(r,vec3(hp,ID(13),.5));
 // the shaft: one clean sleeve of old leather, a seam up the front, a turned-down cuff
 float an=atan(p.x,p.z+.1);float R=1.02+(y-1.4)*.060;float cu=max(abs(length(p.xz+vec2(0.,.07))-R-.24)-.17,max(5.75+.16*sin(an*3.+.6)-y,y-6.85));cu=min(cu,length(vec2(length(p.xz+vec2(0.,.07))-R-.30,y-6.82))-.20);r=M3(r,vec3(cu,ID(6),.25+.45*vnoise(p*1.6)));
 // three iron bands, each closed by one big buckle on the outer side
 for(float i=0.;i<3.;i++){float h=i<1.?1.95:i<2.?3.45:4.95;float tl=h+(i<1.?.16*p.z:.07*p.x);float q=length(p.xz+vec2(0.,.1-(i<1.?.12:0.)))-(1.02+(h-1.4)*.058)-.13;float s=length(max(vec2(abs(q)-.07,abs(y-tl)-(i<1.?.24:.17)),0.))-.03;r=M3(r,vec3(s,ID(13),.05+.25*vnoise(p*2.)));
  for(float s2=-1.;s2<2.;s2+=2.){vec3 b=p-vec3(s2*(1.02+(h-1.4)*.058+.30),h,-.02);float bk=max(sdRBox(b,vec3(.10,.40,.46),.08),-sdBox(b,vec3(.3,.20,.25)));bk=min(bk,sdRBox(b,vec3(.07,.36,.07),.04));r=M3(r,vec3(bk,ID(4),.15));}}
 return r;}
vec3 leg(vec3 p){float y=p.y,an=atan(p.x,p.z);float R=mix(1.08,2.05,sst(6.,14.,y));float d=length(p.xz-vec2(.10*sin(y),.0))-R;d-=.13*fold(an*2.5+sin(y*.8)*.5)*sst(5.6,8.,y);d-=.10*sst(.35,.0,abs(y-6.95-.1*sin(an*2.)));return vec3(d*.8+chis(p,.35)*.05,ID(21),.25+.5*vnoise(p*.9));}
