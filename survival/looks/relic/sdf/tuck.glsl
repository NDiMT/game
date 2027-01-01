//@ fn=body box=-.60,-.02,-.72,.60,1.02,.62 cell=.021 tris=980 aoh=.05 crease=.75
//@ fn=head box=-.48,.82,-.34,.48,1.78,.66 cell=.015 tris=1030 aoh=.04 crease=.75 dust=20
//@ fn=pins box=-.48,1.24,-.34,.48,1.84,.50 cell=.012 tris=230 aoh=.02 crease=.7 dust=8
//@ fn=arms box=-.84,.36,-.20,.84,1.28,.66 cell=.017 tris=860 aoh=.04 crease=.75
//@ fn=blanket box=-1.10,-.02,-.22,-.10,.92,.98 cell=.019 tris=560 aoh=.06 crease=.7
//@ fn=shears box=.10,.86,.10,1.00,1.72,.70 cell=.014 tris=330 aoh=.03 crease=.8 dust=20
// TUCK, tailor's runaway: kneels, looks to +z. A sharp little crow of sleeves and steel.
vec3 body(vec3 p){vec3 r=vec3(9.);float y=p.y;vec3 q=p-vec3(0.,0.,-.06);float an=atan(q.x,q.z);
 float skirt=(length(q.xz)-mix(.43,.17,pow(clamp(y/.52,0.,1.),.62)))*.72;skirt=max(skirt,y-.56);skirt=min(skirt,min(sdEll(p-vec3(.16,.15,.24),vec3(.14,.16,.25)),sdEll(p-vec3(-.16,.15,.24),vec3(.14,.16,.25)))+.01);
 skirt-=.032*fold(an*5.5+sin(y*7.)*.5)*(1.-y*1.3);skirt=max(skirt,.018+.05*tri_(an*2.4)-y);
 float tor=sdCone(p,vec3(0.,.42,-.05),vec3(0.,.86,.03),.185,.135);float d=smin(skirt,tor,.07)+chis(p,7.)*.010;
 float lap=smoothstep(.020,.0,abs(p.x-.03*sin(y*9.)))*step(.0,p.z);r=vec3(d+lap*.010,ID(2),vnoise(p*9.)*.7+.5*sst(.3,.0,y));
 float hem=sst(.09,.03,y-.03*tri_(an*2.4));if(hem>.5&&d<.05)r.yz=vec2(ID(3),vnoise(p*20.));
 // belt with a pouch, needles in it
 float be=max(abs(y-.50-.03*p.x)-.030,abs(length((p.xz-vec2(0.,-.035))*vec2(1.,1.))-.19)-.018);r=M3(r,vec3(be,ID(6),.4));r=M3(r,vec3(sdRBox(p-vec3(.03,.50,.165),vec3(.045,.045,.02),.008),ID(4),0.));
 // crow's collar: two high points
 vec3 c=p-vec3(0.,.86,.02);float ca=atan(c.x,c.z);float R=.13+c.y*.55;float cl=abs(length(c.xz)-R)*.8-.014;cl=max(cl,max(-c.y-.02,c.y-.15-.10*pow(abs(sin(ca*.5+.0)),2.)*(.6+.4*tri_(ca*1.9))));cl=max(cl,-(abs(ca)-.45)*.15);r=M3(r,vec3(cl,length(c.xz)<R?ID(3):ID(2),vnoise(p*13.)));
 // the tape round the neck
 float tp=max(abs(length(c.xz*vec2(1.,1.05))-.175)-.008,abs(c.y-.02)-.026);for(float s=-1.;s<2.;s+=2.){float x=p.x-s*(.095+.02*sin(y*12.+s));float zz=p.z-(.155+.045*sst(.86,.5,y)+.05*sst(.5,.3,y));float l=max(max(abs(x)-.026,abs(zz)-.010),max(y-.90,(s>0.?.36:.56)-y));tp=min(tp,l);}
 r=M3(r,vec3(tp*.9,ID(29),step(.55,tri_(y*22.)*.7+.3*step(.0,p.x))));
 // her boots, toes in the grass
 for(float s=-1.;s<2.;s+=2.){vec3 b=p-vec3(s*.17,.10,-.50);b=ry(b,s*.25);float bo=smin(sdEll(b-vec3(0.,.0,-.02),vec3(.085,.10,.15)),sdCone(b,vec3(0.,.02,.10),vec3(0.,.04,.30),.08,.08),.05);float so=sdRBox(b-vec3(0.,.02,-.155),vec3(.088,.125,.022),.012);r=M3(r,vec3(bo+chis(p,10.)*.008,ID(6),vnoise(p*16.)));r=M3(r,vec3(so,ID(32),.2));}
 return r;}
vec3 hd(vec3 p){p-=vec3(0.,1.09,.12);p=ry(p,-.10);p=rz(p,.10);p=rx(p,-.10);return p;}
float pin(vec3 p,vec3 a,vec3 b,float r){return sdCaps(p,a,b,r);}
vec3 head(vec3 p){vec3 q=hd(p);vec3 r;vec3 s=vec3(abs(q.x),q.yz);
 float f=sdEll(q,vec3(.158,.20,.165));f=smin(f,sdCone(q,vec3(0.,-.08,.05),vec3(0.,-.235,.115),.085,.030),.05);
 f=smin(f,sdCone(s,vec3(.085,-.015,.115),vec3(.125,-.03,.07),.035,.03),.03);                   // cheekbones
 f=smax(f,-sdEll(s-vec3(.135,-.115,.125),vec3(.055,.075,.06)),.03);                            // hollow cheeks
 f=smax(f,-sdEll(s-vec3(.068,.030,.172),vec3(.050,.042,.045)),.02);                            // sockets
 f=smin(f,stick(q,vec3(0.,.03,.14),vec3(0.,.0,.30),vec3(0.01,-.11,.43),.040,.014),.03);           // a beak of a nose
 f+=chis(q,11.)*.011;float mo=length(vec2(q.y+.125-.05*abs(q.x)*3.-.02*q.x*6.,max(abs(q.x)-.068,0.)));f=max(f,-(mo-.012)*1.);r=vec3(f,ID(0),.25+.6*vnoise(q*vec3(28.,5.,28.))+.5*sst(.06,.0,mo));
 if(length(s-vec3(.068,.030,.150))<.056)r.yz=vec2(ID(32),0.);
 r=M3(r,vec3(sdSphere(s-vec3(.068,.027,.138),.031),ID(10),0.));
 // straw that will not stay in
 for(float i=0.;i<15.;i++){float a=1.15+(i/14.)*4.0+hsh(i)*.15;vec3 d=vec3(sin(a),-.55-.7*hsh(i+3.),cos(a));vec3 o=vec3(sin(a)*.13,.10,cos(a)*.13);r=M3(r,vec3(sdCone(q,o,o+d*(.16+.12*hsh(i+7.)),.032,.007),ID(1),hsh(i)));}
 // the hat: a brim that has seen rain, a pincushion for a crown
 vec3 h=rz(q-vec3(0.,.125,-.01),-.16);h=rx(h,.13);float an=atan(h.x,h.z),l=length(h.xz);float by=h.y-.055*sin(an*2.+.9)*l/.3+.35*max(l-.20,0.)*max(l-.2,0.)*4.-.02*sin(an*5.)*l;float br=max(abs(by)-.013,l-.345-.022*sin(an*3.+1.)-.014*tri_(an*2.1))*.72;
 if(sin(an*1.+2.2)>.93&&l>.25)br+=.03;r=M3(r,vec3(br+chis(h,9.)*.004,ID(2),.3+.5*vnoise(h*14.)));
 vec3 c=h-vec3(.01,.125,-.01);float ca=atan(c.x,c.z);float gr=pow(abs(cos(ca*4.)),9.);float cu=sdEll(c,vec3(.205,.155,.195))+.020*gr;cu=max(cu,-c.y-.11);r=M3(r,vec3(cu,ID(27),gr*.9+.3*vnoise(c*20.)));
 r=M3(r,vec3(max(abs(length(h.xz)-.196)-.014,abs(h.y-.035)-.022),ID(3),.2));r=M3(r,vec3(sdSphere(c-vec3(0.,.15,0.),.032),ID(4),0.));
 return r;}
vec3 pins(vec3 p){vec3 q=hd(p),r=vec3(9.);vec3 h=rz(q-vec3(0.,.125,-.01),-.16);h=rx(h,.13);vec3 c=h-vec3(.01,.125,-.01);
 vec3 A[6];A[0]=vec3(.10,.10,.10);A[1]=vec3(-.12,.09,.06);A[2]=vec3(-.02,.13,-.06);A[3]=vec3(.15,.05,-.04);A[4]=vec3(-.05,.11,.13);A[5]=vec3(.05,.13,.02);
 for(int i=0;i<6;i++){vec3 a=A[i],d=normalize(a*vec3(1.,1.5,1.)+vec3(hsh(float(i))-.5,.2,hsh(float(i)+4.)-.5)*.14);float L=.20+.12*hsh(float(i)+2.);r=M3(r,vec3(sdCaps(c,a*.9,a+d*L,(.0115)),ID(5),0.));r=M3(r,vec3(sdSphere(c-a-d*L,.036),i==0||i==4?ID(29):i==2||i==3?ID(18):ID(3),0.));}
 return r;}
float hand(vec3 p,vec3 dir,vec3 side,float s){float d=sdEll(p,vec3(.062,.055,.062));for(float i=0.;i<4.;i++){vec3 o=side*(i-1.5)*.034;d=smin(d,stick(p,o+dir*.02,o*1.25+dir*(.11),o*1.2+dir*.13-vec3(0.,.055,0.)*s,.022,.014),.012);}return smin(d,stick(p,vec3(0.),side*.07+dir*.03,side*.06+dir*.10,.022,.014),.015);}
// one enormous sleeve: a = shoulder, b = elbow, c = wrist; hangs by its own weight
vec3 sleeve(vec3 p,vec3 a,vec3 b,vec3 c,vec3 sag){vec3 r;float up=sdCone(p,a,b,.088,.125);vec3 ax=normalize(c-b);float t=dot(p-b,ax),L=length(c-b);float h=clamp(t/L,0.,1.15);vec3 o=b+ax*clamp(t,-.02,L*1.02)+sag*h*h;vec3 q=p-o;q-=ax*dot(q,ax)*.0;
 float R=mix(.115,.215,h);float e=length(q-ax*(t-clamp(t,-.02,L*1.02))*.0)-R;vec3 nn=normalize(cross(ax,vec3(0.,1.,.01)));float an=atan(dot(q,nn),dot(q,cross(nn,ax)));e-=.018*fold(an*4.+h*2.)*h;float mouth=max(length(p-(c+ax*.05+sag*1.15))-.0-R*.93,0.);
 float out_=max(e,t-L*1.03-.02*sin(an*3.));float in_=max(length(q)-R+.030,-(t-L*.45));float d=smin(up,out_,.06);d=max(d,-in_);bool li=length(q)<R-.012&&t>L*.4;bool cu=t>L*.90;r=vec3(d*.82+chis(p,8.)*.007,li?ID(3):cu?ID(3):ID(2),.25+.6*vnoise(p*10.)+(li?.5:0.));return r;}
vec3 arms(vec3 p){vec3 r=sleeve(p,vec3(-.15,.80,.02),vec3(-.42,.69,.10),vec3(-.62,.73,.28),vec3(-.02,-.11,0.));r=M3(r,sleeve(p,vec3(.15,.80,.02),vec3(.40,.64,.12),vec3(.47,.86,.30),vec3(.0,-.02,-.09)));
 r=M3(r,vec3(hand(p-vec3(-.70,.735,.37),normalize(vec3(-.45,.1,.8)),normalize(vec3(.8,.0,.45)),1.)+chis(p,16.)*.005,ID(0),.3+.5*vnoise(p*25.)));r=M3(r,vec3(hand(p-vec3(.49,.97,.37),normalize(vec3(.1,.9,.25)),normalize(vec3(.9,-.1,-.2)),.3)+chis(p,16.)*.005,ID(0),.3+.5*vnoise(p*25.)));return r;}
vec3 blanket(vec3 p){vec3 q=p-vec3(-.60,0.,.30);q=ry(q,.55);float y=q.y,k=sst(.78,.0,y);                         // a boulder's shadow: heavier than it looks
 float hw=.215+.085*k,ht=.050+.085*k;float fo=.030*sin(q.x*31.+1.+y*3.)*(.35+.65*k)+.012*sin(q.x*13.+q.z*6.);vec3 b=vec3(max(abs(q.x)-hw+.04,0.),max(y-.74,0.)*.9,max(abs(q.z+fo)-ht+.045,0.));float d=length(b)-.045;
 float an=atan(q.x,q.z),pr=length(q.xz*vec2(.86,1.));float R=.40+.055*sin(an*3.+1.)+.03*sin(an*7.);float h=.055+.045*fold(an*3.5+pr*8.)*sst(.0,.3,pr)+.10*sst(.34,.1,pr);float po=max(max(y-h,pr-R),-.02-y)*.7;d=max(d,-max(max(abs(q.z+fo)-ht+.035,y-.70),abs(q.x)-.6));d=smin(d,po,.07)+chis(p,6.)*.006;
 float e=max(pr>.2&&y<.16?sst(R-.042,R-.030,pr):0.,y>.14?sst(hw-.030,hw-.020,abs(q.x)):0.);return vec3(d,e>.5?ID(9):ID(8),clamp(.5+fo*14.,0.,1.)*.7+.3*vnoise(p*8.));}
vec3 shears(vec3 p){vec3 q=p-vec3(.50,1.06,.40);q=ry(q,-.35);q=rx(q,-.15);q=rz(q,-.30);vec3 r=vec3(9.);
 for(float s=-1.;s<2.;s+=2.){vec3 k=rz(q,s*.30);float L=.56,t=clamp(k.y/L,0.,1.);float w=mix(.042,.004,t*t);float bl=max(max(abs(k.x-s*(w*.3-.02*t*(1.-t)*3.))-w,abs(k.z-s*.011)-.010),max(-k.y-.03,k.y-L))*.9;r=M3(r,vec3(bl,ID(5),sst(.3,.9,s*k.x/.04)*.8));
  vec3 l=rz(q,-s*.0)-vec3(-s*.075,-.155,s*.010);float lo=length(vec2(length(l.xy*vec2(1.,.72))-.055,l.z))-.016;float ar=sdCaps(q,vec3(0.,0.,s*.01),vec3(-s*.045,-.085,s*.01),.019);r=M3(r,vec3(min(lo,ar),ID(13),.3));}
 r=M3(r,vec3(sdSphere(q,.028),ID(4),0.));return r;}
