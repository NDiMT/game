shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// The light that stands over what is found: a quad that turns to the eye about its own height. UV.x 0..1 across, UV.y 0 at the stone .. 1 at its end. high wide in metres, a how much of it, rays 1 = the few that matter most
#include "res://dark/surface.gdshaderinc"
uniform vec3 tint=vec3(1.);uniform float high=2.;uniform float wide=.5;uniform float a=1.;uniform float rays=0.;uniform float seed=0.;varying flat float by_;
void vertex(){vec3 o=(MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz,u=normalize((MODELVIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz),s=normalize(cross(u,-o));by_=mix(.3,1.,smoothstep(.8,3.,length(o.xz)));vec3 p=o+u*VERTEX.y*high+s*VERTEX.x*wide;POSITION=PROJECTION_MATRIX*vec4(p,1.);}
void fragment(){float x=UV.x*2.-1.,y=UV.y,t=d_time;float foot=smoothstep(0.,.05,y),end=pow(1.-y,1.5);
	float n=d_vn(vec2(x*2.5+seed,y*high*1.6-t*.7)),core=exp(-x*x*110.)*smoothstep(.0,.9,y*high),body=exp(-x*x*11.)*(.5+.6*n)*(1.-smoothstep(.75,1.,abs(x))),f=(core*.55+body*.20)*end*foot;
	f+=rays*exp(-x*x*6.)*(1.-smoothstep(.7,1.,abs(x)))*pow(max(0.,sin(x*13.+t*.9+seed)*sin(x*7.-t*.6)),3.)*.9*pow(1.-y,2.2)*foot;
	f+=step(.988,d_h21(floor(vec2(x*wide*22.,(y*high-t*.45)*22.))))*smoothstep(.5,1.,by_)*.7*exp(-x*x*5.)*(1.-y)*foot;
	vec3 c=mix(tint,vec3(1.),core*.10*end)*f*a*by_;if(c.r+c.g+c.b<.008)discard;ALBEDO=d_put(c)*.9;ALPHA=clamp((body*.55+core*.5)*end*foot*a*by_*.8,0.,.6);}      // it covers a little of what is behind it, or a blue one is grey before a brown wall
