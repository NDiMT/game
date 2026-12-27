shader_type spatial;
// The King Below, his roots, his crown and his seat: dark/beasts/beast.gdshader with more bones, a sewn robe, a mouth with its own light and candles that shine on him.
// Materials as in dark/surface.gdshaderinc, but: 1 a ring's stone, 6 the robe (its patches, seams, stitches and the faces in it are drawn here), 9 linen, 10 the robe's lining, 13 the heart, 14 a candle's flame, 15 the inside of the mouth
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
uniform vec4 bone[192];
uniform vec3 tint[16];
uniform float hurt=0.;
uniform float die=0.;
uniform float maw=.2;              // how much light comes up his throat
uniform float wick=1.;             // the candles on his head: 0 when the crown is gone
uniform vec3 candle=vec3(0.,3.98,.40);  // the middle of the candles, at rest
uniform float rim=1.2;
uniform float seat=0.;             // 1: his roots and his throne: 9 is wood, 10 moss, 6 old cloth, 1 wet stone, as everywhere
uniform float pulse=-1.;           // the height at which something red goes down through the roots; below 0: nothing
uniform vec4 heart=vec4(0.,1.98,.02,1.);    // where the light of the mouth is, at rest; w = its reach
uniform vec4 mark=vec4(0.);        // burns, slow, frozen, rot
uniform float shape=0.;            // 1: only the black shape
varying vec3 lp;varying vec3 ln;varying flat float id;varying float ao;varying vec3 paint;
float vn(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(d_h31(i),d_h31(i+vec3(1,0,0)),f.x),mix(d_h31(i+vec3(0,1,0)),d_h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(d_h31(i+vec3(0,0,1)),d_h31(i+vec3(1,0,1)),f.x),mix(d_h31(i+vec3(0,1,1)),d_h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float fl(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void vertex(){lp=VERTEX;ln=NORMAL;id=floor(CUSTOM0.x*255./16.+.5);ao=CUSTOM0.y;paint=CUSTOM1.xyz;
	int a=int(CUSTOM0.z*255.+.5)*3,b=int(CUSTOM0.w*255.+.5)*3;float w=CUSTOM1.w;vec4 q=vec4(VERTEX,1.);
	if(id==14.){float t=floor(d_time*12.),k=floor(atan(VERTEX.x,VERTEX.z)*1.4324);q.xz+=(vec2(fl(vec2(t,k)),fl(vec2(k,t+3.)))-.5)*.045*paint.x;q.y+=(fl(vec2(t+9.,k))-.5)*.05*paint.x;q.y-=(1.-wick)*.14*paint.x;}
	vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
	VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=normalize(vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL)));}
// a face without anybody in it, drawn flat on the hide: x = dark holes, y = light on brow, cheek and lip. u: -1..1 across, its chin at -1.2
vec2 mask(vec2 u,float h){vec2 e=vec2(abs(u.x)-.36,u.y-.22-.10*(h-.5)*sign(u.x));float o=length(e/vec2(.23,.15)),m=length((u-vec2(.06*(h-.5),-.52))/vec2(.19,.20+.22*h)),n=length((vec2(abs(u.x)-.07,u.y+.10))/vec2(.055,.05));float d=min(o,min(m,n));
	float in_=smoothstep(1.15,.95,length(u/vec2(.85,1.1)));return vec2(step(d,1.)*in_,(step(1.,d)*step(d,1.55)*step(0.,max(e.y,-(u.y+.60)))+step(abs(u.x),.07)*step(-.05,u.y)*step(u.y,.30)*.8)*in_);}
void fragment(){
	if(shape>.5){ALBEDO=vec3(0.);}else{
	vec3 l=normalize(ln),tp=dark_texel(lp,l),a,b;float r,m,g;int k=int(id+.5);
	float cell=dark_density*exp2(-d_level(lp)),lv=d_level(lp);vec3 q=floor(tp*cell+.01);float s1=d_h31(q+7.),s2=d_h31(floor(q*.5)+31.),s=s1*.35+s2*.65-.5;
	float w=clamp(paint.x*(k==7?.75:1.)+s*.50*step(.02,paint.x)*exp2(-lv*.7),0.,1.);
	bool body=seat<.5;if(body&&k==6&&dot(ln.xz,lp.xz+vec2(0.,.1))<-.12&&lp.y>.05&&lp.z>-2.)k=10;      // whatever looks inwards is lining, also where the coarse mesh has lost it
	int kind=k,src=k;float seam=0.,edge=0.,cut=1.;vec3 own=vec3(1.);                              // own: this patch's colour
	if(body&&k==6){                                                                       // the robe: cloth and hide of many, sewn together
		vec2 uv=tp.y<.45&&tp.z<-1.0?vec2(tp.x*1.15,tp.z*.95-4.):vec2(atan(tp.x,-(tp.z+.1))*1.25,tp.y);vec2 c=uv*2.35,i=floor(c),f=c-i,o1=vec2(0.),o2=vec2(0.),c1=vec2(0.);float d1=9.,d2=9.;
		for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 n=vec2(float(x),float(y)),h=vec2(fl(i+n),fl(i+n+17.3))*.72+.14,z=n+h-f;float e=dot(z,z);if(e<d1){d2=d1;o2=o1;d1=e;o1=z;c1=i+n;}else if(e<d2){d2=e;o2=z;}}
		vec2 ax=normalize(o2-o1);float bd=dot((o1+o2)*.5,ax)/2.35,al=dot(f,vec2(-ax.y,ax.x))/2.35;float h=fl(c1+3.1),h2=fl(c1+9.7),h3=fl(c1+5.3);
		src=h<.44?8:6;own=h<.22?mix(vec3(1.42,1.28,1.12),vec3(1.10,1.06,1.04),h2):h<.44?mix(vec3(1.05,1.10,1.12),vec3(.80,.86,.92),h2):h<.86?mix(vec3(1.62,1.56,1.42),vec3(1.12,1.16,1.18),h2):vec3(.34,.50,1.05);
		float px=max(1./cell,.0156);
		if(h<.44&&h3>.18){float an=(h2-.5)*1.1;vec2 u=-o1/2.35;u=mat2(vec2(cos(an),-sin(an)),vec2(sin(an),cos(an)))*u/(.150+.045*h2);vec2 z=mask(u,h3);cut*=mix(1.,.10,z.x);edge+=z.y*.38;}
		if(bd<px*.75)seam=1.;else if(bd<px*3.2&&fract(al*(lv>1.5?8.:16.)+h)<.36)seam=2.;else if(bd<px*2.2)cut*=.72;}
	else if(body&&k==9){src=6;own=vec3(1.45,1.36,1.16);}
	else if(body&&k==10){src=6;                                                 // the lining: a king's blue, a small gold sign woven in, most of it gone
		vec2 uv=lp.z>.05&&lp.y<1.25&&abs(lp.x)<.5?tp.xy:vec2(atan(tp.x,-(tp.z+.1))*1.1,tp.y);vec2 c=uv*5.2;c.x+=.5*mod(floor(c.y),2.);vec2 i=floor(c),u=(c-i-.5);float z=min(abs(length(u*vec2(1.,.72))-.20)-.045,max(abs(u.x)-.045,abs(u.y)-.34));if(z<0.&&fl(i)>.35&&s2>.22&&lv<1.6)seam=3.;}
	else if(body&&k==1)src=2;
	else if(k==15)src=8;
	else if(k==14)src=14;
	dark_material(float(src),tp,l,a,b,r,m,g);
	float far=clamp(lv*.38,0.,.72),v0=dot(a,vec3(.35,.5,.15));
	if(src==2||src==3){a=mix(mix(vec3(.105,.112,.128),vec3(.125,.062,.034),float(src==3)),a,.42);b=normalize(mix(l,b,.55));r=max(r,.47);}
	if(body&&(k==6||k==9||k==10)){float t=k==10?.085:.165;a=vec3(mix(v0*t/.085,t,src==8?.62:.40));a=mix(a,vec3(t)*.95,far*.6);if(src==8)b=normalize(mix(l,b,.35));r=max(r,.8);
		a*=k==10?vec3(.34,.80,2.5):own*mix(vec3(1.08,1.02,.90),vec3(.92,.98,1.02),s2);}
	else if(k==8){float vv=clamp((v0-.075)*1.5+.115,.02,.4);a=mix(vec3(vv),a,.16)*vec3(1.02,1.06,1.10)+vec3(.050,.054,.060);r=max(r,.60);b=normalize(mix(l,b,.6));}
	else if(k==15){a=a*a*2.4*vec3(.85,.26,.25)+vec3(.022,.004,.004);a*=mix(1.,.30,smoothstep(.36,-.10,tp.z));r=.30;m=0.;}
	else if(k==7)a=a*vec3(1.05,1.02,.95);
	else if(body&&k==0){a=vec3(.006,.005,.006);r=1.;m=0.;b=l;}
	else if(body&&k==1){a=vec3(.02,.05,.16)+.05*s1;r=.12;m=0.;g=.6;}
	else if(k==14){float y=paint.x;a=y<.22?vec3(.10,.22,.9):y<.62?vec3(1.,.80,.36):vec3(1.,.42,.08);g=(y<.22?1.2:3.6)*step(.05,wick);}
	{float y=dot(a,vec3(.35,.5,.15));a=mix(a,mix(vec3(y),a,.9)*(k==0?1.:clamp(.085/max(y,.01),.55,1.7)),k==14||k==13||k==15||k==6||k==9||k==10?0.:far*.7);}
	a*=tint[k];float lum=dot(a,vec3(.3,.6,.1));
	float d=clamp(paint.y*.85*(k==7?.5:1.)+(1.-ao)*.35+s*(k==6||k==9||k==10?.09:.22)*exp2(-lv*.7),0.,1.);d=floor(d*3.+.5)/3.;if(k==13||k==14)d=0.;a=mix(a,mix(vec3(lum),vec3(.034,.034,.040),.55)*vec3(.62,.60,.58),d*.72);r=mix(r,1.,d*.5);
	if(seam==1.){a*=.16;r=1.;}else if(seam==2.){a=vec3(.030,.024,.022);b=l;}else if(seam==3.){a=vec3(.36,.24,.075)*(.55+.6*s1);r=.45;m=.6;}
	a*=cut;a*=1.+edge;
	float hush=body&&k==10?mix(1.,.22,clamp(lv*.6,0.,1.)):1.;                                    // from afar the lining is only a dark behind him
	a*=hush;
	float e=paint.z-.5+s*.10;
	if(k!=14&&k!=13){if(k==2||k==3||k==4){a=mix(a,vec3(.42,.42,.44)*(k==4?vec3(1.5,1.15,.6):vec3(1.)),step(.13,e)*.55*(1.-d));r=mix(r,.42,step(.13,e));}
	else if(k==7||k==0||k==9)a*=1.+.38*step(.12,e);
	else a*=1.+.22*step(.12,e);
	a*=1.-.42*step(e,-.10)-.25*step(e,-.24);}
	if(k!=14&&k!=13&&k!=12&&k!=15){float o=step(.32,w),i=step(.60,w);vec3 red=mix(vec3(.050,.012,.010),vec3(.175,.016,.012),i);
		if(k==8){if(w>.52){a=vec3(.060,.010,.008)+a*vec3(.30,.05,.045);r=.34;}else if(w>.30)a*=vec3(.66,.42,.38);}else if(k==7){a*=mix(vec3(1.),vec3(.62,.36,.26),o*.8);a=mix(a,red,i*.8);r=mix(r,.3,i);}else{a=mix(a,red+a*.10,o*.72);r=mix(r,.24,i*.9);m*=1.-o*.7;}}
	if(die>0.){float f=vn(tp*7.)*.62+s2*.30+s1*.08;if(f<die*1.1-.05)discard;if(f<die*1.1-.012){a=vec3(.55,.11,.02);g=1.1;}}
	if(k!=14)a=mix(a,vec3(.62,.30,.20)*(.25+dot(a,vec3(.4,.4,.2))*3.),hurt*.26);
	if(k!=14){a=mix(a,vec3(.30,.44,.58)*(.35+lum*3.),mark.z*.75);a=mix(a,a*vec3(.62,.86,1.25),mark.y*.6);a=mix(a,a*vec3(.75,1.10,.45)+vec3(.004,.012,.0),mark.w*.7*step(.45,vn(tp*5.)));if(mark.x>0.&&vn(tp*6.+vec3(0.,-floor(d_time*10.)*.35,0.))>.66){a=vec3(1.,.36,.06);g=1.3*mark.x;}}
	vec3 n=dark_turn(l,b,normalize(NORMAL)),wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz,vw=normalize(CAMERA_POSITION_WORLD-wp);float f=1.-max(dot(wn,vw),0.);
	vec3 more=vec3(0.);
	if(maw+wick>0.&&k!=14){float beat=.85+.15*sin(floor(d_time*12.)*.9);
		vec3 h=heart.xyz-tp;float z=dot(h,h),i=maw*beat*max(dot(b,h*inversesqrt(z))*.85+.15,0.)*max(1.-z/(heart.w*heart.w),0.)/(k==15?.09+z*4.6:.10+z*2.2);if(k==15)i+=maw*.16*smoothstep(.40,-.20,tp.z);more+=vec3(1.,.20,.055)*d_step(min(i*.42,4.),5.)*(k==15||k==7||k==8||k==9&&!body?1.:.0);
		h=candle-tp;z=dot(h,h);i=wick*max(dot(b,h*inversesqrt(z)),0.)*max(1.-z/3.4,0.)/(.45+z*1.4);more+=vec3(1.,.50,.17)*d_step(min(i*.50,4.),5.);}
	if(pulse>-.5&&(k==9||k==7||k==15)){float u=(tp.y-pulse)*3.6+.35*sin(atan(tp.x,tp.z)*5.+tp.y*5.);more+=vec3(1.,.16,.04)*d_step(4.5*exp(-u*u),4.);}
	if(k==13){g=.5+maw*2.2;}
	ALBEDO=d_put(dark_shade(wp,wn,vw,a,r,m,g,(ao*ao*.55+ao*.45)*(body&&k==10?mix(.75,.15,clamp(lv*.8,0.,1.)):1.))+a*more*(.4+.6*ao)+vec3(.15,.27,.46)*d_step(pow(f,4.)*(.25+.75*max(wn.y,0.)),3.)*(.35+.65*ao)*rim*hush*hush*step(float(k),13.5));}
}
