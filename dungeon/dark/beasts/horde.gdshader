shader_type spatial;
// Skin, rags and stolen gold of the horde (bloat, crawler, wretch, robber). Grown out of beast.gdshader: the same corners and bones, but material numbers may have quarters:
//   8.25 skin of the drowned   8.5 a wing's thin skin (light comes through)   8.75 wet dark inside a body   6.25 sackcloth   6.5 a second cloth   7.25 linen   7.5 teeth and nails
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
uniform vec4 bone[96];
uniform vec3 tint[16];
uniform vec3 skin[5];               // the painter's five for dead skin: deepest shadow .. highest light
uniform vec3 thin_=vec3(.24,.016,.020);   // what light becomes in a wing
uniform vec3 cloth2=vec3(1.);
uniform vec3 sack=vec3(1.);
uniform vec4 core=vec4(0.,0.,0.,0.);   // the light inside it: place at rest, reach (0 = none)
uniform vec3 core_light=vec3(.20,.70,.46);
uniform vec4 face=vec4(0.,9.,0.,0.);   // the middle of its face at rest, and how far around it skin is painted paler: at sword range one looks it in the eye (w 0 = none)
uniform float power=.35;            // how much of it burns
uniform float veins=1.;
uniform float hurt=0.;
uniform float die=0.;
uniform float angry=0.;
uniform float shape=0.;
uniform vec2 tear=vec2(0.,0.);        // how far it has torn open along x = tear.y (metres at rest)
uniform int marks=0;                // 1 burns 2 slow 4 frozen 8 rot 16 held
uniform vec3 chief=vec3(0.);         // an elite's own edge of light
uniform float twist=0.;              // wood is rope: how many turns it makes round the body
uniform float sewn=0.;               // elite "splitting": a seam that does not hold
varying vec3 lp;varying vec3 ln;varying float id;varying float ao;varying vec3 paint;
float vn(vec3 p){return d_vn3(p);}
void vertex(){lp=VERTEX;ln=NORMAL;id=floor(CUSTOM0.x*255./4.+.5)*.25;ao=CUSTOM0.y;paint=CUSTOM1.xyz;
	int a=int(CUSTOM0.z*255.+.5)*3,b=int(CUSTOM0.w*255.+.5)*3;float w=CUSTOM1.w;vec4 q=vec4(VERTEX,1.);
	vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
	VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=normalize(vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL))+1e-6);}
vec3 five(float v){v=clamp(v,0.,.999)*5.;return skin[int(v)];}
void fragment(){
	if(shape>.5){ALBEDO=vec3(shape-1.);}else{
	vec3 l=normalize(ln),tp=dark_texel(lp,l),a,b;float r,m,g;int k=int(id+.01);float kind=id-float(k);float lev=d_level(lp),soft=exp2(-lev*.7);
	float cell=dark_density*exp2(-lev);vec4 dice=d_dice(tp,l);float s1=dice.x,s2=dice.y,s=s1*.35+s2*.65-.5;       // one die per texel, one per four
	bool dead=k==8&&kind>.2&&kind<.3,wing=k==8&&kind>.4&&kind<.6,hollow=k==8&&kind>.6,tooth=k==7&&kind>.4,linen=k==7&&kind>.2&&kind<.3,sacky=k==6&&kind>.2&&kind<.3,other=k==6&&kind>.4;
	float near_=face.w>0.?smoothstep(1.,.35,length(lp-face.xyz)/face.w):0.,ao_=mix(ao,1.,near_*.7);
	float torn=0.;
	if(tear.x>0.&&!hollow){float x=abs(lp.x-tear.y-(vn(tp*vec3(1.,5.,5.))-.5)*.22-(vn(tp*13.)-.5)*.06);float w=tear.x*(.35+.65*smoothstep(1.5,.2,lp.y));if(x<w)discard;torn=step(x,w+.035);}
	float w=clamp(paint.x+s*.50*d_on(.02,paint.x)*soft,0.,1.);
	dark_material(linen||sacky?6.:float(k),tp,l,a,b,r,m,g);
	float lum0=dot(a,vec3(.35,.5,.15)),far=clamp(lev*.38,0.,.72);
	if(dead){                                                                          // painted by hand: value first, then bruises, then veins
		float n1=vn(tp*3.3+5.),n2=vn(tp*8.5),v=.80+(ao-.80)*1.15+(n1-.5)*.62+(n2-.5)*.40+s*.16*soft+(paint.z-.5)*.9-paint.y*.35;
		if(face.w>0.)v+=.60*near_;
		a=five(v)*mix(.33,1.,near_);                                                   // the face is what one looks for: the rest of the pale flesh stays in the dark and lives from its edge
		float bruise=smoothstep(.56,.70,vn(tp*2.1+vec3(9.,2.,4.))+s*.10);a=mix(a,a*vec3(.80,.40,.62),bruise*.9);                           // livid
		vec3 vq=tp*vec3(4.6,3.4,4.6)+(vn(tp*7.)-.5)*.9;float ve=abs(vn(vq)-.5),ve2=abs(vn(tp*11.+3.)-.5);float where_=smoothstep(.30,.50,vn(tp*1.9+1.));
		if(veins>0.&&lev<1.5)a=mix(a,vec3(.022,.022,.060),(step(ve,.030+.016*soft)*where_+step(ve2,.040)*.60*where_*step(.45,n1))*.62*veins);
		r=mix(.36,.62,n2);b=normalize(mix(l,b,.8));m=0.;}
	else if(wing){float n1=vn(tp*5.);float ve=abs(vn(tp*vec3(7.,5.,7.)+(vn(tp*9.)-.5)*.8)-.5);a=mix(vec3(.034,.0035,.010),vec3(.070,.0055,.017),d_on(.5,n1+s*.25));a=mix(a,vec3(.010,.003,.006),max(step(ve,.050),step(abs(vn(tp*vec3(15.,11.,15.))-.5),.045)*.7)*step(lev,2.5));r=.62;m=0.;b=normalize(mix(l,b,.5));}
	else if(hollow){a=mix(vec3(.012,.004,.006),vec3(.052,.010,.010),d_on(.55,vn(tp*14.)+s*.3));r=.30;m=0.;b=normalize(mix(l,b,.6));}
	else if(tooth){a=mix(vec3(.30,.25,.16),vec3(.52,.46,.33),d_on(.5,s1));a*=mix(.35,1.,d_on(.35,paint.z+s*.3));r=.40;m=0.;}
	else if(linen){a=mix(vec3(lum0),a,.35)*vec3(2.5,2.30,1.85)+.02;}
	else if(sacky){a=mix(vec3(lum0),a,.3)*sack*1.6+.01*sack;}
	else{if(k==3&&vn(tp*4.6+3.)+s*.16>.50){dark_material(2.,tp,l,a,b,r,m,g);k=2;}
		if(k==2||k==3){float v=dot(a,vec3(.35,.5,.15));a=mix(mix(vec3(.105,.112,.128),vec3(.112,.064,.038),float(k==3)),a,.45);b=normalize(mix(l,b,.55));r=max(r,.45);}
		if(other)a=vec3(dot(a,vec3(.35,.5,.15)))*cloth2;else a*=tint[k];
		if(twist>0.&&k==9){float u=fract(atan(lp.x,lp.z)*twist*.159+lp.y*5.5+dot(lp.xz,vec2(1.3,.7)));a=vec3(dot(a,vec3(.35,.5,.15)))*vec3(1.55,1.12,.66);a*=u<.16?.22:u<.34?.65:u>.80?.70:1.15+.4*step(.62,u);b=normalize(l+vec3(0.,(u-.5)*.9,0.));r=.8;}}
	if(!dead&&!wing){float y=dot(a,vec3(.35,.5,.15));if(k!=14&&k!=13)a=mix(a,vec3(y)*.6+a*.4,far*.4);}
	float lum=dot(a,vec3(.3,.6,.1));
	float d=clamp(paint.y*.8+(1.-ao)*.35+s*.22*soft,0.,1.);if(k!=14&&k!=13&&!dead&&!hollow)a=mix(a,mix(vec3(lum),vec3(.030,.034,.030),.55)*vec3(.58,.60,.55),d*.72);if(!dead)r=mix(r,1.,d*.5);
	if(dead)a=mix(a,vec3(.030,.036,.020),d_on(.62,paint.y+s*.3)*.75);                      // weed and mud
	float e=paint.z-.5+s*.10;
	if(k==2||k==3||k==4){a=mix(a,k==4?vec3(.70,.52,.24):vec3(.42,.42,.44),d_on(.13,e)*.55*(1.-d));r=mix(r,.38,d_on(.13,e));}
	else if(k!=14&&k!=13)a*=1.+.30*d_on(.12,e);
	a*=1.-.42*(1.-d_on(-.10,e))-.25*(1.-d_on(-.24,e));
	if(k!=14&&k!=13){float o=d_on(.34,w),i=d_on(.60,w);a=mix(a,mix(vec3(.050,.012,.012),vec3(.165,.018,.014),i)+a*.12,o*(k==12?.4:.80));r=mix(r,.24,i);m*=1.-o*.7;}
	if(torn>0.){a=mix(vec3(.10,.012,.010),vec3(.26,.03,.02),d_on(.5,s2));r=.25;m=0.;}
	if(sewn>0.){float x=lp.x+(vn(tp*5.)-.5)*.10;float y=fract(lp.y*9.);if(abs(x)<.018)a=vec3(.02,.004,.004);else if(abs(x)<.060&&abs(y-.5)<.10)a=vec3(.17,.15,.11);}
	if(marks>0){
		if((marks&4)>0){float v=dot(a,vec3(.4,.4,.2));a=mix(vec3(.018,.060,.13),vec3(.20,.42,.66),clamp(v*2.4+step(.62,vn(tp*6.))*.35,0.,1.));r=.18;m=0.;}
		else if((marks&2)>0)a=mix(a,mix(vec3(.10,.17,.23),vec3(.55,.70,.76),d_on(.45,l.y+s*.8)),.30+.55*d_on(.35,l.y+s*.9));
		if((marks&8)>0)a=mix(a,vec3(.060,.085,.018),.75*d_on(.46,vn(tp*4.+vec3(0.,-d_time*.12,0.))+s*.2));
		if((marks&1)>0){float f=vn(tp*6.-vec3(0.,d_time*1.6,0.))+s*.25;if(f>.64){a=mix(vec3(.60,.10,.012),vec3(1.,.46,.08),step(.74,f));g+=1.1;}}}
	if(die>0.){float f=vn(tp*9.)*.62+s2*.30+s1*.08;if(f<die*1.1-.05)discard;if(f<die*1.1-.015){a=vec3(.30,.34,.16);g=.9;}}
	{float hv=dot(a,vec3(.4,.4,.2));a=mix(a,vec3(.52,.10,.07)*(.25+hv*2.6),hurt*(.30+.35*step(.5,vn(tp*6.))));g+=hurt*.04;}      // struck: the blood shoots into it, in patches
	vec3 n=dark_turn(l,b,normalize(NORMAL));if(k==14){g*=1.+angry*1.6;}
	vec3 wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz,vw=normalize(CAMERA_POSITION_WORLD-wp);float f=1.-max(dot(wn,vw),0.);
	if(wing)wn=normalize(wn+vw*.55);
	vec3 c=vec3(0.),bk=vec3(0.),P_=wp,N_=wn,V_=vw,A_=a;vec4 q_=vec4(r,m,g,ao_*ao_*.55+ao_*.45);          // a wing is lit twice, the other time from behind: once in the text
	for(int i=wing?0:1;i<2;i++){if(i==0){P_=wp-vw*.02;N_=-normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);V_=-vw;A_=vec3(.5);q_=vec4(1.,0.,0.,1.);}else{P_=wp;N_=wn;V_=vw;A_=a;q_=vec4(r,m,g,ao_*ao_*.55+ao_*.45);}
		bk=c;c=dark_shade(P_,N_,V_,A_,q_.x,q_.y,q_.z,q_.w);}
	if(wing){float y=dot(bk,vec3(.4,.4,.2));c+=thin_*y*(.55+.85*step(.45,vn(tp*3.7)))*dot(a,vec3(10.));}                          // the light behind it comes through as blood
	if(wing)c+=a*vec3(9.,4.,5.)*smoothstep(2.,8.,length(VERTEX));                                      // a flat skin has no edge that turns away: far off it is found by its red, veins dark in it
	if(core.w>0.&&(hollow||tooth||k==8&&!dead)){vec3 o=core.xyz-lp;float x=length(o);float ph=pow(max(1.-x/core.w,0.),1.6)*max(dot(l,o/max(x,.001))*.7+.3,0.);c+=(a+.030*float(hollow))*core_light*d_step(ph*power*26.,3.);}
	c+=chief*d_step(pow(f,2.5),3.)*(.4+.6*ao);
	ALBEDO=d_put(c);}
}
