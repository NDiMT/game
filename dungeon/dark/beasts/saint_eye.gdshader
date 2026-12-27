shader_type spatial;
// the eye in the Lantern Saint's cage: a ball that burns from within, drawn in texels of its own; looks along +z
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform vec3 col=vec3(1.,.5,.2);
uniform float power=1.;
uniform float slit=.3;             // 0 the pupil is a hair .. 1 it fills the iris
uniform float sore=0.;             // 1: soft, red, hurt
uniform float shape=0.;uniform float die=0.;
varying vec3 q;
void vertex(){q=VERTEX;}
void fragment(){vec3 l=normalize(q);float n=13.;vec3 a=abs(l);vec3 c=l/max(a.x,max(a.y,a.z));c=(floor(c*n)+.5)/n;l=normalize(c);
	float r=acos(clamp(l.z,-1.,1.)),w=atan(l.x,l.y),s=d_h31(floor(c*n)+3.);
	float vein=abs(sin(w*7.+sin(r*9.)*1.3+s*.5));vec3 ball=mix(col*vec3(.55,.40,.34),col*vec3(.9,.10,.05),step(vein,.30)*step(.62,r)*(.6+sore*.4))*(1.-.55*step(1.25,r));
	vec3 v=ball*(.8+.4*s);float ir=.66,fib=.75+.5*fract(sin(floor(w*13.)*7.1)*43.7);
	if(r<ir)v=mix(col*1.9,vec3(1.)*dot(col,vec3(.5))+col*1.6,step(r,ir*.62))*fib;if(r<ir&&r>ir-.13)v=col*vec3(.30,.18,.16);
	float pu=mix(.10,.44,slit),py=mix(.58,.52,slit);float d=length(vec2(l.x/pu,l.y/py));if(l.z>0.&&d<1.35)v=col*2.6+.5;if(l.z>0.&&d<1.)v=vec3(.004);
	v=mix(v,v*vec3(1.1,.35,.3)+vec3(.10,.0,.0),sore*.7);float dark=1.-die;
	if(shape>.5)ALBEDO=vec3(0.);else ALBEDO=d_put(v*power*dark+.004);}
