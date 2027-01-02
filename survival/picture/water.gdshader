shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never;
#include "res://picture/light.gdshaderinc"
varying vec3 w;void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec2 q=w.xz;float t=g_time,d=-land(q)+.03*sin(t*.9+q.x*.5+q.y*.3);if(d<-.05)discard;vec3 n=normalize(vec3(sin(q.x*1.1+t)+sin(q.y*1.9-t*1.3),9.,sin(q.y*1.3+t*.8)+sin(q.x*2.1+q.y+t))),v=normalize(g_eye-w),r=reflect(-v,n);float e=side(q);vec3 S=mix(g_sunc2,g_sunc,e),K=mix(g_sky2,g_sky,e);
	float fr=.03+.97*pow(1.-max(dot(n,v),0.),5.);vec3 l=K+g_dn*.3+S*.35,c=mix(vec3(.16,.62,.52),vec3(.014,.095,.19),smoothstep(0.,2.4,d))*l;c=mix(c,K,fr)+S*pow(max(dot(r,g_sun),0.),90.)*.9;
	vec2 a=q*1.5+vec2(sin(q.y*1.3+t*.7),cos(q.x*1.2-t*.6))*.5;c+=vec3(.45,.9,.75)*l*pow(1.-abs(sin(a.x+sin(a.y)*.6))*abs(sin(a.y*1.1-sin(a.x)*.5)),16.)*.22*smoothstep(1.9,.2,d);                 // the net of light in the shallows
	float foam=smoothstep(.10,.03,abs(d-.10-.07*sin(t*.6+q.x*.3+q.y*.2)))+.5*smoothstep(.06,.0,abs(d-.45-.12*sin(t*.5+q.y*.4)));c=mix(c,l*.9,foam*.55);if(g_poolbox.z>0.)c+=pool(vec3(q.x,g_poolbox.w,q.y),vec3(0.,1.,0.),v,vec3(.25,.3,.28),0.,1.);ALBEDO=put(air(c,w));ALPHA=clamp(d*1.3+foam*.6+.16,0.,.95);}
