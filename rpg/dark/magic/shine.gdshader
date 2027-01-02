shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// The light that leaves the lantern: a fan that turns to the eye about its own middle line, from the glass (UV.y 0) to where it ends (1). far in metres, wide = half its width there, a how much of it
#include "res://dark/surface.gdshaderinc"
uniform vec3 tint=vec3(.2,.6,1.);uniform float far=6.;uniform float wide=2.5;uniform float a=1.;
void vertex(){vec3 o=(MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz,u=normalize((MODELVIEW_MATRIX*vec4(0.,0.,-1.,0.)).xyz),m=o+u*far*.5,s=cross(u,normalize(-m));s/=max(length(s),.05);vec3 p=o+u*UV.y*far+s*(UV.x*2.-1.)*mix(.03,wide,UV.y);POSITION=PROJECTION_MATRIX*vec4(p,1.);if(p.z>-.12)POSITION.z=POSITION.w*.0;}
void fragment(){float x=UV.x*2.-1.,y=UV.y,t=d_time,e=1.-smoothstep(.55,1.,abs(x));
	float ray=.55+.9*pow(d_vn(vec2(x*5.+t*.25,t*.6)),1.5)*d_vn(vec2(x*13.-t*.4,4.)),mist=.65+.6*d_vn(vec2(x*y*7.+t*.3,y*5.-t*1.6));
	float f=e*ray*mist*(.10+.30*exp(-y*3.2)*(1.-abs(x)*.5))*(1.-smoothstep(.55,1.,y))*smoothstep(0.,.03,y);
	vec2 g=floor(vec2(x*y*wide*16.,(y*far+t*1.4)*9.));f+=step(.986,d_h21(g))*.7*e*(1.-y)*smoothstep(.05,.2,y);
	vec3 c=mix(tint,vec3(1.),.12*exp(-y*9.))*f*a;if(c.r+c.g+c.b<.006)discard;ALBEDO=d_put(c)*.9;ALPHA=0.;}
