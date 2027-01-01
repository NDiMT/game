shader_type spatial;render_mode unshaded;
#include "light.gdshaderinc"
global uniform sampler2D g_land:filter_linear,repeat_disable;global uniform sampler2D g_mask:filter_linear,repeat_disable;
varying vec3 w_;
vec2 uv_(vec2 p){return (p+vec2(50.,75.))/100.;}
void vertex(){w_=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float spark(vec2 u){vec2 i=floor(u),f=fract(u);vec2 h=fract(sin(vec2(dot(i,vec2(127.1,311.7)),dot(i,vec2(269.5,183.3))))*43758.5);return smoothstep(.15,.02,length(f-.2-.6*h))*step(.70,fract(h.x*57.))*(1.2+1.4*sin(g_time*2.+h.y*40.));}
// the sky as a wet place shows it: a few brush strokes of it
vec3 pool(vec3 r,float j){float a=toward(r);vec3 c=mix(mist(r)*.34,mix(mix(vec3(.075,.16,.27),vec3(.155,.125,.235),smoothstep(.55,.95,a)),vec3(.085,.16,.28),g_night),smoothstep(.0,.22,r.y));
	vec3 l=normalize(g_lamp.xyz-g_eye);float x=(atan(r.x,-r.z)-atan(l.x,-l.z));c+=vec3(2.3,1.25,.40)*g_lamp.w*(1.-g_night)*smoothstep(.34,.66,exp(-x*x*420.)*(.47+j*1.2));c+=vec3(1.5,.75,.28)*exp(-x*x*40.)*.22*g_lamp.w*(1.-g_night);return c;}
void fragment(){vec2 u=uv_(w_.xz);vec4 m=texture(g_mask,u);float e=.11;vec2 h=vec2(texture(g_land,uv_(w_.xz-vec2(e,0.))).r-texture(g_land,uv_(w_.xz+vec2(e,0.))).r,texture(g_land,uv_(w_.xz-vec2(0.,e))).r-texture(g_land,uv_(w_.xz+vec2(0.,e))).r)/(2.*e);
	vec2 q=w_.xz;vec4 b=texture(g_brush,q.yx*.11),b2=texture(g_brush,q*.37+b.b*.2),b3=texture(g_brush,q*.05);
	float st=b.r*.5+b2.g*.5-.5;vec2 bump=(vec2(b2.r,b2.g)-.5)*mix(.55,.95,m.r);vec3 n=normalize(vec3(h.x*1.5+bump.x*.55,1.,h.y*1.5+bump.y*.55));
	vec3 gr=mix(vec3(.070,.098,.036),vec3(.190,.215,.060),clamp(b3.b*1.5-.25+st*.9,0.,1.));gr=mix(gr,vec3(.20,.105,.050),smoothstep(.52,.80,texture(g_brush,q*.083+.4).b)*.55);
	vec3 mo=vec3(.085,.165,.095);gr=mix(gr,mo,smoothstep(.60,.75,texture(g_brush,q*.031+.7).b)*.7);
	float cob=smoothstep(.10,.55,b2.a)*smoothstep(.45,.62,b.b);vec3 mud=mix(vec3(.105,.062,.050),vec3(.27,.165,.110),clamp(.45+st*1.2+cob*.35,0.,1.));
	float pa=smoothstep(.20,.62,m.r+st*.55);vec3 a=mix(gr,mud,pa);
	float ao=mix(1.,.72+cob*.3,pa)*clamp(1.+b2.g*.5-.25,.6,1.2);
	float fr=smoothstep(.25,.75,m.b+st*.5);float cr=texture(g_brush,q*.42).a;a=mix(a,mix(vec3(.020,.036,.090),vec3(.12,.23,.40),smoothstep(.16,.0,cr)*.8+b2.g*b2.g*.25),fr);
	float s=shade(w_+vec3(0.,.05,0.),FRAGCOORD.xy);vec2 cu=(q-vec2(-.20,2.12))*mat2(vec2(.96,.28),vec2(-.28,.96))/vec2(1.05,.60);float cl=length(cu),can=atan(cu.y,cu.x);cl+=.07*sin(can*3.+1.)+.04*sin(can*5.);float line=smoothstep(.055,.025,abs(cl-1.))*step(.38,fract(can*4.6))*smoothstep(1.,.2,g_night);a=mix(a,a*1.35+.02,smoothstep(1.,.9,cl)*.5);   // where the boulder's shadow lay until a minute ago
	float wet=max(pa*.20,fr*.35);vec3 c=lit(w_,n,a,st,ao,wet,s);
	c+=vec3(2.,.85,.22)*line*.55;c+=vec3(.50,.85,1.3)*spark(q*3.2)*fr;
	c+=vec3(.16,.46,.34)*max(smoothstep(.58,.74,texture(g_brush,q*.031+.7).b),smoothstep(.60,.72,texture(g_brush,q*.13+.2).b)*.8)*smoothstep(.35,.9,b2.g)*g_night*.55*(1.-pa)*(1.-fr);                                   // moss that glows at night
	float wa=smoothstep(.34,.60,m.g+st*.10);if(wa>.01){vec3 v=normalize(w_-g_eye);vec2 ld=normalize(g_lamp.xz-g_eye.xz);float rp=(texture(g_brush,vec2(dot(q,vec2(-ld.y,ld.x))*.30,dot(q,ld)*.42+b2.b*.10+g_time*.02)).b-.5)*1.6;vec3 wn=normalize(vec3(rp*.05,1.,rp*.13+(b2.g-.5)*.05));vec3 r=reflect(v,wn);r.y=abs(r.y);float F=.20+.62*pow(1.-max(-v.y,0.),2.6);
		vec3 wc=pool(r,rp)*F*mix(.38,1.,smoothstep(.15,.5,rp)*(1.-g_night)+g_night*.35)+vec3(.006,.008,.016);float ds=1.;wc*=mix(.50,1.,s*.5+.5);vec3 f=g_fire.xyz-w_;wc+=vec3(2.9,1.1,.3)*g_fire.w*.10/(1.+dot(f,f)*.3);c=mix(c,wc,wa*.94*(1.-fr*.5));c*=1.-.45*smoothstep(.5,.0,abs(wa-.45))*step(.02,wa)*(1.-wa);}
	ALBEDO=put(air(c,w_));}
