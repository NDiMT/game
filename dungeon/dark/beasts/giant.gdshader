shader_type spatial;
// The same as beast.gdshader for the two large ones (giant.gd): a second cloth, what was done to it (marks) and what an elite is (chief).
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
uniform vec4 bone[96];
uniform vec3 tint[15];
uniform float pale=0.;             // 0 tanned hide .. 1 the skin of something long dead
uniform float dead=0.;             // 1: flesh is skin without life, its veins show
uniform float hurt=0.;
uniform float die=0.;
uniform float angry=0.;
uniform float grey=0.;             // how much of its own colour everything but blood has lost
uniform float rim=.7;              // the cold light along its back edge
uniform float silk=0.;             // 1: material 5 is not leather but a second cloth (its dye is tint[5])
uniform int marks=0;               // 1 burns 2 slow 4 frozen 8 rot
uniform int chief=0;               // 1 armoured 2 splitting 3 thieving 4 loud, as in game/table.gd RULES
uniform float flayed=0.;              // 1: blood on flesh means there is no skin (the Penitent's hands), not a stain
uniform int slabs=-1;              // number of the first bone of seven plates (sdf/penitent.glsl): their stones are carved, texel by texel
uniform float shape=0.;            // 1: only the black shape, for the test against the light
varying vec3 lp;varying vec3 ln;varying float id;varying float ao;varying vec3 paint;varying float who;
float vn(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(d_h31(i),d_h31(i+vec3(1,0,0)),f.x),mix(d_h31(i+vec3(0,1,0)),d_h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(d_h31(i+vec3(0,0,1)),d_h31(i+vec3(1,0,1)),f.x),mix(d_h31(i+vec3(0,1,1)),d_h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float mourner(vec2 u){                    // low relief: a hooded one, hands folded, a long skirt; 0 the ground .. 1
	float h=1.-length((u-vec2(0.,.150))/vec2(.056,.070));h=max(h,.95*(1.-length((u-vec2(0.,.050))/vec2(.095,.080))));h=max(h,.85*(1.-max(abs(u.x)/(.058+.20*max(.05-u.y,0.)),abs(u.y+.080)/.150)));float f=smoothstep(0.,.30,h);
	f*=1.-.85*step(length((u-vec2(0.,.138))/vec2(.030,.040)),1.)*step(.01,h);f+=.5*step(abs(abs(u.x)-.026+.5*(u.y-.05)),.010)*step(abs(u.y-.040),.035);f-=.45*step(u.y,.0)*step(.5,fract(u.x*26.+u.y*2.))*step(.02,h);return f;}
float carve(vec3 p,float nr){              // height of the carving on a plate, in texels: >0 stands out, <0 cut in
	vec3 q=p-vec3(0.,.85,0.);float rho=length(q.yz),r=length(q);if(r<.822)return 0.;float v=asin(clamp(q.x/r,-1.,1.)),Z=atan(q.z,q.y)*rho,a0=-.40+.10*sin(nr*2.4),a1=.40+.10*sin(nr*3.7+1.);int j=v<a0?0:v<a1?1:2;float J=float(j),lo=j==0?-1.12:j==1?a0:a1,hi=j==0?a0:j==1?a1:1.12;
	float hx=(hi-lo)*.4,X=(v-(lo+hi)*.5)*.8+.03*Z*sin(nr*1.7+J*2.1),h=0.,hz=.5*rho;int t=int(nr+.5);
	if(t==0||t==3||t==5){float y=Z-.05*sin(v*3.+nr*2.)-.01,x=v*.8/.092,c=floor(x);x=(x-c-.5)*.092;bool flat_=mod(c,2.)<.5;                                                                       // the chain that lies along it: rings and links on edge, and their shadow
		if(flat_){float g=length(vec2(max(abs(x)-.026,0.),y));if(g<.040&&g>.021)return 4.;if(g<=.021)return abs(x)>.030&&abs(y)<.010?4.:-1.9;if(g<.058&&y<0.)return -1.7;}else{if(abs(y)<.013)return 4.;if(y<0.&&y>-.032)return -1.7;}}
	for(int i=0;i<2;i++){float y=Z-(i==0?1.:-1.)*.300*rho;if(i==1&&t%3==1)continue;if(abs(y)<.030&&abs(v)<1.06){float x=(fract(v/.23)-.5)*.184;return length(vec2(x,y))<.016?5.:3.;}}      // iron holds it together; nails
	float cr=abs(X-.06*sin(nr*3.+J)-.07*sin(Z*9.+nr)-.022*sin(Z*31.));if((t+j)%3!=0&&cr<.010&&Z*(j==1?-1.:1.)>.02)return -2.2;                                                              // cracks
	if(j==1){float up=hz-(t%2==0?.62*X*X/max(hx,.1):.0),pan=max(abs(X)-hx+.050,max(Z-up+.075,-Z-hz+.075));float fr=step(abs(pan),.010);
		if(t%3==0)h=pan<0.?-1.4+2.6*mourner(vec2(X,Z)*.95):fr;
		else if(t%3==1){float row=floor((Z+.4)/.092),y=(Z+.4)/.092-row,c=floor((X+.4)/.064),m=(X+.4)/.064-c,z=d_h21(vec2(c+.5,row+nr*7.+.5));bool on=(m<.30&&z>.25)||(y<.24&&fract(z*37.7)<.7)||(m>.55&&m<.85&&fract(z*91.3)>.45)||(y>.36&&y<.56&&fract(z*17.)>.5);h=pan<-.012&&y<.80&&m<.86&&z>.14&&on?-.9:-.7*fr;}
		else{float g=abs(length(vec2(abs(X)+.05,Z+.04))-.18);g=min(g,abs(length(vec2(X,Z-.115))-.060));g=min(g,abs(X)+step(.055,Z)*.2);g=min(g,abs(Z+.12)+step(.13,abs(X))*.2);h=pan<0.?(g<.016?.7:-1.7):.3;}}
	else{float e=max(abs(X)-hx+.045,abs(Z)-hz+.070);h=abs(e)<.012?-1.1:0.;if((t+j)%2==0&&e<-.03){float g=abs(length(vec2(X,Z*1.))-.085);h=g<.013?-1.5:(abs(X)<.010||abs(Z)<.010)&&length(vec2(X,Z))<.085?-1.5:h;}}
	return h;}
float furrow(vec3 p){                      // a millstone: eight fields of furrows, and a crack
	vec2 q=p.yz-vec2(.85,0.);float r=length(q),t=atan(q.y,q.x);if(r<.13||r>.40)return 0.;float f=t-(floor(t/.7854)+.5)*.7854;vec2 w=r*vec2(cos(f),sin(f));if(abs(t-1.1-.10*sin(r*24.)-.03*sin(r*60.))*r<.008)return -2.2;
	return abs(.3927-abs(f))*r<.012?-1.7:abs(mod(w.y+w.x*.10,.054)-.027)<.009?-1.2:0.;}
void vertex(){who=floor(CUSTOM0.z*255.+.5);lp=VERTEX;ln=NORMAL;id=floor(CUSTOM0.x*255./16.+.5);ao=CUSTOM0.y;paint=CUSTOM1.xyz;
	int a=int(CUSTOM0.z*255.+.5)*3,b=int(CUSTOM0.w*255.+.5)*3;float w=CUSTOM1.w;vec4 q=vec4(VERTEX,1.);
	vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
	VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=normalize(vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL)));}
void fragment(){
	if(shape>.5){ALBEDO=vec3(0.);}else{
	vec3 l=normalize(ln),tp=dark_texel(lp,l),a,b;float r,m,g;int k=int(id+.5);
	float cell=dark_density*exp2(-d_level(lp));vec3 q=floor(tp*cell+.01);float s1=d_h31(q+7.),s2=d_h31(floor(q*.5)+31.),s=s1*.35+s2*.65-.5;       // one die per texel, one per four
	float head_=k==7?.45:1.,w=clamp(paint.x*head_+s*.50*step(.02,paint.x)*exp2(-d_level(lp)*.7),0.,1.);float raw=0.;
	if(k==5&&pale>0.&&w>.50){k=8;raw=1.;}                                       // the hide is gone here
	if(k==3&&vn(tp*4.6+3.)+s*.16>.50)k=2;                                       // rust eats the iron in patches
	float cut=0.;vec3 l0=l;                                                      // stones laid on him: smooth where they are smooth, whatever the mesh says
	if(slabs>=0&&k==0){vec3 cq=tp-vec3(0.,.85,0.);if(who>=float(slabs)-.1){vec3 n0=normalize(cq);if(dot(l,n0)>.74){l=n0;cut=1.;}float c0=cut>.5?carve(tp,who-float(slabs)):0.;if(c0>2.5)k=c0==4.?2:3;else if(vn(tp*3.7+who*3.)+s*.05+l0.y*.05>.80)k=10;}else if(who>float(slabs)-1.1&&abs(l.x)>.70&&length(cq.yz)>.10){l=vec3(sign(l.x),0.,0.);cut=2.;}}
	int dye=k;if(silk>.5&&k==5)k=6;
	bool mail=k==15;if(mail)k=2;
	dark_material(float(k),tp,l,a,b,r,m,g);
	if(slabs>=0&&k==0){float v=dot(a,vec3(.35,.5,.15));a=mix(vec3(v),a,.30)*.45+.044;b=normalize(mix(l,b,.20));}
	if(cut>0.){float i_=who-float(slabs),z=1./dark_density*exp2(d_level(lp)),c;vec3 tx,tz;float dx,dz;
		if(cut<1.5){tx=normalize(vec3(1.,0.,0.)-l*l.x);tz=normalize(cross(tx,l));c=carve(tp,i_);dx=carve(tp+tx*z,i_)-carve(tp-tx*z,i_);dz=carve(tp+tz*z,i_)-carve(tp-tz*z,i_);}
		else{tx=vec3(0.,1.,0.);tz=vec3(0.,0.,1.);c=furrow(tp);dx=furrow(tp+tx*z)-furrow(tp-tx*z);dz=furrow(tp+tz*z)-furrow(tp-tz*z);}
		b=normalize(b-(tx*clamp(dx,-1.8,1.8)+tz*clamp(dz,-1.8,1.8))*(c>2.5?.16:.27));a*=c>2.5?1.:c<-1.5?.24:c<-.5?.50:c>.6?1.35:1.;}
	if(mail){vec3 x=abs(l);ivec2 u=ivec2(x.y>max(x.x,x.z)?q.xz:x.x>x.z?q.zy:q.xy);int i=(u.x+(u.y>>1&1)*2)&3,j=u.y&1;                     // rows of rings: light above, a dark hole below
		float v=dot(a,vec3(.3,.5,.2));a=mix(vec3(v),a,.35)*.8+.02;a*=j==1?(i==1?1.45:i==2?1.0:.52):(i==0||i==3?.70:.32);r=.42;m=.75;}
	if(k==2||k==3){float v=dot(a,vec3(.35,.5,.15));a=mix(mix(vec3(.105,.112,.128),vec3(.112,.064,.038),float(k==3)),a,.42);b=normalize(mix(l,b,.55));r=max(r,.47);}   // quieter than on a wall: the forms speak
	if(k==6){b=normalize(mix(l,b,.22));float v=dot(a,vec3(.35,.5,.15));a*=mix(1.,.115/max(v,.02),.45);if(silk>.5)a=mix(a,vec3(dot(a,vec3(.35,.5,.15))),.85);}                                  // the weave is not to shine in stripes
	if(k==5){float v=dot(a,vec3(.35,.5,.15));a=mix(a,v*vec3(1.42,1.30,1.32)+.010,pale);}
	if(k==8&&dead>.5&&w<=(flayed>.5?.36:.50)){float v=dot(a,vec3(.45,.45,.10));a=mix(vec3(v),a,.16)*vec3(1.05,1.02,.98)+vec3(.030,.030,.032);r=max(r,.62);b=normalize(mix(l,b,.6));}
	{float y=dot(a,vec3(.35,.5,.15)),far=clamp(d_level(lp)*.38,0.,.72);a=mix(a,mix(vec3(y),a,.9)*(k==0?1.:clamp(.085/max(y,.01),.35,2.2)),k==14||k==13||raw>.5?0.:far*.8);a=mix(a,vec3(dot(a,vec3(.35,.5,.15))),k==4||k==14||k==13||raw>.5?0.:grey);}      // far off: quieter, the big forms speak
	a*=tint[mail?2:dye];
	float lum=dot(a,vec3(.3,.6,.1));
	// dirt: cold, dull, lies in the hollows
	float d=clamp(paint.y*.8*head_+(1.-ao)*.35+s*.22*exp2(-d_level(lp)*.7),0.,1.);d=floor(d*3.+.5)/3.;a=mix(a,mix(vec3(lum),vec3(.034,.034,.040),.55)*vec3(.62,.60,.58),d*.72);r=mix(r,1.,d*.5);
	// worn edges and dark seams
	float e=paint.z-.5+s*.10;
	if(k==2||k==3||k==4){a=mix(a,vec3(.42,.42,.44),step(.13,e)*.55*(1.-d));r=mix(r,.42,step(.13,e));}
	else if(k==7||k==0||k==9)a*=1.+.38*step(.12,e);
	else if(k!=14&&k!=13)a*=1.+.24*step(.12,e);
	a*=1.-.42*step(e,-.10)-.25*step(e,-.24);
	// blood: old and black at the rim, red and wet in the middle
	
	if(k!=14&&k!=13&&k!=12){float o=step(.32,w),i=step(.60,w);vec3 red=mix(vec3(.050,.014,.012),vec3(.150,.016,.012),i);if(k==8&&dead>.5){if(flayed>.5&&w>.36){a=a*a*4.2*vec3(1.15,.50,.44)+vec3(.030,.008,.007);if(w>.62)a*=vec3(1.0,.62,.60);r=.30;}else if(w>.5){a=vec3(.050,.010,.008)+a*vec3(.16,.035,.03);r=.34;}else if(w>.3)a*=vec3(.62,.44,.40);}
		else if(k==8){a=a*a*3.4*vec3(.60,.32,.30)+vec3(.012,.005,.005);a*=mix(vec3(1.),vec3(.62,.34,.32),o*(1.-i)*(1.-raw));r=mix(r,.38,.8);}else{a=mix(a,red+a*.10,o*.72);r=mix(r,.24,i*.9);m*=1.-o*.7;}}
	if(die>0.){float f=vn(tp*9.)*.62+s2*.30+s1*.08;if(f<die*1.1-.05)discard;if(f<die*1.1-.015){a=vec3(.55,.11,.02);g=1.1;}}
	{float hv=dot(a,vec3(.4,.4,.2));a=mix(a,vec3(.62,.30,.20)*(.25+hv*3.),hurt*.34);g+=hurt*.05;}      // struck: lit up from within, the wounds first
	float up=l.y;                                                                // marks: painted on, texel by texel
	if((marks&8)>0){float f=vn(tp*5.+9.)+s*.25;if(f>.46){a=mix(a,vec3(.030,.052,.016)+a*vec3(.25,.42,.12),.80);r=.30;m=0.;if(f>.72)a=vec3(.13,.17,.03);}}
	if((marks&6)>0){float ice=(marks&4)>0?.75:.40,f=vn(tp*8.)+up*.35+s*.35;if(f>.95-ice*.85){a=mix(a,vec3(.075,.21,.42)*(.7+.7*s1)*(.55+3.*dot(a,vec3(.35,.5,.15))),.50+ice*.35);if(f>1.25-ice*.5)a=vec3(.30,.52,.74);r=.22;m=0.;g+=.05*ice;}}
	if((marks&1)>0){float f=vn(vec3(tp.x*6.,tp.y*3.-floor(d_time*12.)*.16,tp.z*6.))+s*.22;if(f>.65){a=f>.84?vec3(1.,.62,.18):f>.73?vec3(.90,.24,.03):vec3(.30,.045,.012);g+=f>.82?1.5:f>.73?.85:.45;m=0.;}else a*=f>.56?.30:.75;}
	if(chief==1){vec3 u=tp*vec3(3.4,3.0,3.4)+vec3(.5,.5*mod(floor(tp.x*3.4+.5),2.),.5),c=abs(fract(u)-.5);float ed=max(c.y,abs(l.x)>.6?c.z:c.x),on=d_h31(floor(u)+3.);                                     // black plates nailed over everything soft, bright at the edge
		if((k==0||k==5||k==6||k==8)&&on>.34&&ed<.46&&w<.5){vec2 h=vec2(abs(l.x)>.6?c.z:c.x,c.y);bool rv=length(h-.34)<.075;a=rv?vec3(.60,.64,.70):ed>.415?vec3(.40,.45,.52):vec3(.075,.092,.125)*(.8+.5*s1);m=.30;r=.36;b=normalize(mix(l,b,.3));}}
	else if(chief==2){float f=abs(vn(tp*3.4+5.)-.5)+abs(vn(tp*7.3)-.5)*.35;float be=.75+.25*sin(floor(d_time*8.)*.55);if(f<.060){a=f<.026?vec3(1.,.42,.12):vec3(.75,.06,.03);g+=(f<.026?3.4:1.5)*be;m=0.;}else if(f<.085)a*=.25;}       // it is about to come apart
	else if(chief==3){vec3 u=tp*11.;float f=d_h31(floor(u)+3.);vec3 c=fract(u)-.5;c-=l*dot(c,l);float h=length(c);if(f>.66&&h<.36&&k!=14){a=h<.14?vec3(.30,.16,.03):h>.27?vec3(1.,.78,.30):vec3(.72,.46,.10);m=.6;r=.22;g+=h>.27?.30:.10;}else if(f>.66&&h<.46)a*=.35;}      // other people's coins, sewn on
	else if(chief==4){float w_=fract(length(lp-vec3(0.,1.5,.2))*1.6-d_time*1.4),t=abs(w_-.5);if(t<.030&&s>-.22){a=vec3(.62,.36,.10);g+=.35;}else if(t<.075)a*=.5;}                                   // the sound runs through it in rings
	vec3 n=dark_turn(l,b,normalize(NORMAL));if(k==14){g*=angry*2.2+.35;}
	vec3 wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	vec3 vw=normalize(CAMERA_POSITION_WORLD-wp);float f=1.-max(dot(wn,vw),0.);
	float off_=smoothstep(4.,11.,length(VERTEX));          // far off the edge of light is broader: nobody is lost against the dark
	ALBEDO=d_put(dark_shade(wp,wn,vw,a,r,m,g,ao*ao*.55+ao*.45)+vec3(.15,.27,.46)*d_step(pow(f,mix(4.,2.9,off_))*(.25+.75*max(wn.y,0.)),3.)*(.35+.65*ao)*rim*(1.+.3*off_)+a*vec3(.34,.31,.35)*off_*(.35+.65*ao));}
}
