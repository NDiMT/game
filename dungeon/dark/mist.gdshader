shader_type spatial;render_mode unshaded,depth_draw_never,cull_disabled,blend_mix;
// Mist that lies on the ground of an outside place, one sheet as high as `top`: how much of it a glance goes through is worked out, not stacked. The moon lights it; it drifts.
#include "res://dark/surface.gdshaderinc"
uniform sampler2D dep:hint_depth_texture,filter_nearest,repeat_disable;
uniform vec3 colour=vec3(.10,.15,.23);uniform float top=.9;uniform float low=-.9;uniform float thick=.30;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){vec3 eye=CAMERA_POSITION_WORLD,rd=normalize(wp-eye);float z=textureLod(dep,SCREEN_UV,0.).x;vec4 q=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,z*2.-1.,1.);float far=z<=0.?70.:min(length(q.xyz/q.w),70.),t0=distance(wp,eye);
	if(eye.y<top){discard;}float t1=min(far,(low-eye.y)/min(rd.y,-.001));if(t1<=t0)discard;
	vec3 a=wp,b=eye+rd*t1;float len=t1-t0,y=clamp((top-b.y)/(top-low),0.,1.),n=d_vn(a.xz*.16+vec2(d_time*.045,3.))*.6+d_vn(b.xz*.42-vec2(d_time*.06,d_time*.03))*.4;
	float f=1.-exp(-len*thick*smoothstep(.30,.72,n)*(.35+.65*y));f*=smoothstep(.6,3.5,t0)*.80;vec3 c=colour;
	for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 e=l.xyz-mix(a,b,.4);float k=1.-dot(e,e)/(l.w*l.w);if(k>0.)c+=texelFetch(d_lamps,ivec2(i,1),0).rgb*k*k*.016;}
	ALBEDO=d_put(c);ALPHA=floor(f*24.+d_h21(FRAGCOORD.xy)*.9)/24.;}
