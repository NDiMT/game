// The Knight's shield (from dark/arms/sdf, with grades): seven oak boards behind an iron rim, held by a bar behind the boss. The bar runs along y through the origin, the face looks along -z. One bite is out of it, one cut goes through.
#define SR .305
float shz(float r){return -.047+.36*r*r;}
vec3 boards(vec3 p){float r=length(p.xy),an=atan(p.x,p.y),pw=.088,i=floor(p.x/pw+.5),f=abs(p.x-i*pw),h=h11(i*3.3+2.);
  float zc=shz(r)+(h-.5)*.007+.0012*sin(p.y*(30.+20.*h)+i),th=.0075;
  float edge=SR-.004;
  // the bite: up and outwards, each board broken at its own height, splinters along the grain
  float bt=smoothstep(.62,.18,abs(an-.72));edge-=bt*(.030+.075*h+.034*abs(fract(p.x*62.+h)-.5)+.020*abs(fract(p.x*27.)-.5));
  float d=max(max(abs(p.z-zc)-th,r-edge),f-pw*.5+.0022+.0016*vnoise(vec3(p.y*20.,i,0.)));
  // sword cuts: long wedges in the face, one right through
  vec2 q=mat2(.86,.51,-.51,.86)*(p.xy-vec2(.02,.165));float g=max(abs(q.y)-.0062*(1.-abs(q.x)/.085),abs(q.x)-.085);d=max(d,-g);
  q=mat2(.70,-.71,.71,.70)*(p.xy-vec2(-.13,-.12));g=max(abs(q.y)-.006,abs(q.x)-.11);d=max(d,-max(g,p.z-zc+.001));
  q=mat2(.94,.34,-.34,.94)*(p.xy-vec2(.14,-.10));g=max(abs(q.y)-.005,abs(q.x)-.07);d=max(d,-max(g,p.z-zc+.002));
  q=mat2(.30,.95,-.95,.30)*(p.xy-vec2(-.16,.10));g=max(abs(q.y)-.005,abs(q.x)-.08);d=max(d,-max(g,p.z-zc+.001));
  d=max(d,-(length(p.xy)-.062));
  return vec3(d*.8,WOOD,.3+.5*smoothstep(.2,.3,r));}
vec3 irons(vec3 p){vec3 q=p;float r=length(p.xy),an=atan(p.x,p.y);vec3 k=N3();
  // the rim, in pieces, torn open where the bite is
  float zc=shz(SR),tear=smoothstep(.50,.42,abs(an-.72)),bend=.014*smoothstep(.75,.45,abs(an-.72));
  float seg=abs(fract(an*8./6.2832+.21)-.5)*6.2832/8.*r;
  float rd=max(max(abs(r-SR+.002)-.0085,abs(p.z-zc-bend)-.0145),max(-(max(abs(p.z-zc-bend)-.0100,r-SR-.002)),.0016-(3.1416/8.*r-seg)));
  float nb=vnoise(vec3(an*9.,1.,2.));rd+=.0022*nb+tear*.03;k=A(k,rd*.8,IRON,.25+.3*nb);
  float a8=6.2832/16.,ai=floor(an/a8+.5)*a8;if(abs(ai-.72)>.45){k=A(k,length(vec3(p.xy-vec2(sin(ai),cos(ai))*(SR-.018),abs(p.z-shz(SR-.018))-.0085))-.0062,IRON,.3);}
  // the boss: a dome with a flange, beaten in on one side
  float bz=shz(0.);vec3 b=p-vec3(0.,0.,bz+.022);float dome=length(b)-.083+.016*smoothstep(.055,.0,length(b-vec3(.035,.030,-.068)));dome=max(max(dome,-(dome+.0050)),b.z+.018);
  k=A(k,dome*.8,IRON,.15);float zf=shz(r)-.0095;k=A(k,max(abs(r-.083)-.0165,abs(p.z-zf)-.0032)*.85,IRON,.3);k=A(k,max(abs(r-.0985)-.0026,abs(p.z-zf+.001)-.0042)*.85,GOLD,.4);
  for(int i=0;i<6;i++){float t=float(i)*1.0472+.3;k=A(k,length(p-vec3(sin(t)*.086,cos(t)*.086,zf-.0030))-.0060,IRON,0.);}
  k=A(k,sdCone(p,vec3(0.,0.,bz-.056),vec3(0.,0.,bz-.088),.013,.004),IRON,.0);
  // behind: two battens with clenched nails, the bar for the hand on its feet
  float y=abs(p.y)-.150;float bz2=shz(length(vec2(p.x,.150)))+.0125;float bl=sqrt(max(.0,SR*SR-.0225))-.030;k=A(k,max(max(abs(y)-.0135-.002*sin(p.x*40.),abs(p.z-bz2)-.0060),abs(p.x)-bl+.01*h11(floor(p.y*4.)))*.85,IRON,.42);
  for(int i=0;i<5;i++){float x=(float(i)-2.)*.092;vec3 c=vec3(x,.150,shz(length(vec2(x,.150)))+.020);k=A(k,length(vec3(p.x,abs(p.y),p.z)-c)-.0062,IRON,.1);}
  k=A(k,sdRBox(p-vec3(0.,0.,-.001),vec3(.0095,.118,.0085),.005),IRON,.2);
  k=A(k,sdRBox(vec3(p.x,abs(p.y)-.128,p.z+.016),vec3(.0125,.013,.024),.004),IRON,.2);
  float gl=length(p.xz)-.0150-.0011*sin(p.y*330.);k=A(k,max(gl,abs(p.y)-.080)*.8,LEATHER,.3);
  // a belt to carry it by, its end torn; and the point of somebody's arrow
  float sx=p.x+.150,sz=shz(length(vec2(.150,p.y)))+.0135+.030*cos(clamp(p.y/.27,-1.57,1.57)*1.3);k=A(k,max(max(abs(sx)-.0145,abs(p.z-sz)-.0028),abs(p.y)-.19)*.7,LEATHER,.3);
  k=A(k,sdRBox(vec3(sx,p.y-.07,p.z-sz-.003),vec3(.019,.0135,.0035),.002),GOLD,.4);k=A(k,sdRBox(vec3(sx,p.y-.07,p.z-sz-.005),vec3(.011,.007,.004),.001),LEATHER,.6);
  vec3 ar=p-vec3(.175,.045,shz(.18)+.007);ar.xz=mat2(.94,.34,-.34,.94)*ar.xz;k=A(k,sdCaps(ar,vec3(0.,0.,-.16),vec3(0.,0.,.012),.0048),WOOD,.3);
  float hd=max(max(abs(ar.x)*2.6+abs(ar.y),0.)-.0135*(1.-(ar.z-.010)/.040),max(.010-ar.z,ar.z-.050));k=A(k,hd*.35,IRON,.3);
  return k;}
float onface(vec2 q){return shz(length(q))-.0100;}
// from grade 1: four iron straps from the boss to the rim, on the face
vec3 sh1(vec3 p){vec3 k=N3();float r=length(p.xy);vec2 q=abs(mat2(.7071,.7071,-.7071,.7071)*p.xy);float s=min(q.x,q.y),l=max(q.x,q.y);float bite=.6-abs(atan(p.x,p.y)-.785);
  k=A(k,max(max(s-.0125-.010*smoothstep(.09,.13,l)*0.,abs(p.z-shz(r)+.0095)-.0030),max(max(.098-r,r-SR+.010-.0*l),bite*step(.0,bite)*.02+bite*.3-.02))*.85,INLAY,.15);
  for(int i=0;i<2;i++){float t=.150+.085*float(i);k=A(k,max(length(vec3(s,l-t,p.z-shz(t)+.0125))-.0068,bite*.1),IRON,.0);}return k;}
// grade 2: a gold sun round the boss: sixteen rays, every second one longer
vec3 sh2(vec3 p){vec3 k=N3();float r=length(p.xy),a=atan(p.x,p.y),n=16.,st=6.2832/n,i=floor(a/st+.5),da=(a-i*st)*r,ln=mod(i,2.)<.5?.185:.150;float w=.0090*(1.-(r-.10)/(ln-.10));
  k=A(k,max(max(abs(da)-w,abs(p.z-shz(r)+.0125)-.0026-.004*max(1.-abs(da)/.008,0.)),max(.100-r,r-ln))*.8,GOLD,.1);k=A(k,max(abs(r-SR+.028)-.0036,max(abs(p.z-shz(r)+.0095)-.0030,.6-abs(a-.72)))*.8,GOLD,.15);return k;}
// grade 3: a live stone in the boss and embers in the cuts
vec3 sh3(vec3 p){vec3 k=N3();k=A(k,sdEll(p-vec3(0.,0.,shz(0.)-.064),vec3(.030,.030,.022)),GEM,0.);k=A(k,max(abs(length(p.xy)-.0320)-.0055,abs(p.z-shz(0.)+.056)-.0080)*.8,GOLD,.1);for(int i=0;i<4;i++){float t=.785+float(i)*1.5708;vec2 c=vec2(sin(t),cos(t))*.262;if(i!=0)k=A(k,sdEll(p-vec3(c,onface(c)-.004),vec3(.0115,.0115,.0080)),GEM,0.);}return k;}
vec3 all_(vec3 p){vec3 a=boards(p),b=irons(p);return a.x<b.x?a:b;}
