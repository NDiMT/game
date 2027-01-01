shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never;
#include "res://picture/light.gdshaderinc"
varying vec3 w;void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec2 q=w.xz;float d=-land(q)+.03*sin(g_time*.9+q.x*.5+q.y*.3);if(d<-.05)discard;vec3 n=normalize(vec3(sin(q.x*1.1+g_time)+sin(q.y*1.9-g_time*1.3),10.,sin(q.y*1.3+g_time*.8)+sin(q.x*2.1+q.y+g_time))),v=normalize(g_eye-w),r=reflect(-v,n);
	float fr=.03+.97*pow(1.-max(dot(n,v),0.),5.);vec3 l=g_sky+g_dn*.3+g_sunc*.35,c=mix(vec3(.13,.55,.46),vec3(.012,.07,.15),smoothstep(0.,2.6,d))*l;c=mix(c,g_sky,fr)+g_sunc*pow(max(dot(r,g_sun),0.),120.)*.8;
	float foam=smoothstep(.10,.03,abs(d-.10-.07*sin(g_time*.6+q.x*.3+q.y*.2)))+.5*smoothstep(.06,.0,abs(d-.45-.12*sin(g_time*.5+q.y*.4)));c=mix(c,l*.85,foam*.6);ALBEDO=put(air(c,w));ALPHA=clamp(d*1.4+foam*.6+.18,0.,.96);}
