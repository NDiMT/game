shader_type spatial;
// the eye in the Lantern Saint's cage: a ball that burns from within, looks along +z
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform vec3 col=vec3(1.,.5,.2);
uniform float power=1.;
uniform float slit=.3;             // 0 the pupil is a hair .. 1 it fills the iris
uniform float sore=0.;             // 1: soft, red, hurt
uniform float shape=0.;uniform float die=0.;
varying vec3 q;
void vertex(){q=VERTEX;}
void fragment(){vec3 l=normalize(q);
	float r=acos(clamp(l.z,-1.,1.)),w=atan(l.x,l.y),s=d_vn3(l*16.+3.);
	float vein=abs(sin(w*7.+sin(r*9.)*1.3+s*.5));vec3 ball=mix(col*vec3(.55,.40,.34),col*vec3(.9,.10,.05),smoothstep(.42,.12,vein)*smoothstep(.58,.70,r)*(.6+sore*.4))*(1.-.55*smoothstep(1.1,1.4,r));
	vec3 v=ball*(.8+.4*s);float ir=.66,fib=.75+.5*d_vn(vec2(w*17.,r*5.));
	if(r<ir)v=mix(col*1.9,vec3(1.)*dot(col,vec3(.5))+col*1.6,smoothstep(.62,.36,r/ir))*fib;if(r<ir&&r>ir-.13)v=col*vec3(.30,.18,.16);
	float pu=mix(.10,.44,slit),py=mix(.58,.52,slit);float d=length(vec2(l.x/pu,l.y/py));if(l.z>0.){v=mix(v,col*2.6+.5,smoothstep(1.55,1.25,d));v=mix(v,vec3(.004),d_on(-1.,-d));}
	v=mix(v,v*vec3(1.1,.35,.3)+vec3(.10,.0,.0),sore*.7);float dark=1.-die;
	if(shape>.5)ALBEDO=vec3(0.);else ALBEDO=d_put(v*power*dark+.004);}
