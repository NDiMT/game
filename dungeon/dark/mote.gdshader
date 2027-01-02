shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
// Dust in the moon and sparks over the fires: one art pixel each. INSTANCE_CUSTOM: seed, seed, seed, spark (0 dust, else 1 + number of the fire)
#include "res://dark/surface.gdshaderinc"
uniform vec3 fires[4];uniform vec3 lo=vec3(-4.,.1,-16.);uniform vec3 hi=vec3(4.,9.,4.);uniform float ash=0.;       // the room; ash: it sinks everywhere, not only in the moon
uniform vec2 art=vec2(632.,292.);varying flat vec3 col;
void vertex(){vec4 s=INSTANCE_CUSTOM;vec3 p;col=vec3(0.);float sz=1.;
	if(s.w<.5){p=mix(lo,hi,s.xyz);p+=vec3(sin(d_time*.23+s.x*40.),sin(d_time*.17+s.y*50.)*.7-fract(d_time*.013+s.z)*1.5,cos(d_time*.19+s.z*60.))*.5;
		vec3 h=texelFetch(d_lamps,ivec2(1,2),0).rgb;col=h*d_moonray(p)*(.10+.22*fract(s.x*17.));
		for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 e=l.xyz-p;col+=texelFetch(d_lamps,ivec2(i,1),0).rgb*.012/(.25+dot(e,e));}}
	else{float t=fract(d_time*(.22+.2*s.x)+s.y);p=fires[int(s.w-.5)]+vec3(sin(t*7.+s.x*30.)*.25*(.4+t)+(s.z-.5)*.5,t*2.6+.3,cos(t*6.+s.y*30.)*.25*(.4+t));col=mix(vec3(3.5,1.6,.35),vec3(1.2,.16,.02),t)*step(t,.55+.45*s.z);}
	vec4 c=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.));if(c.w>0.){c.xy=(floor(c.xy/c.w*art*.5)+.5)/(art*.5)*c.w;c.xy+=VERTEX.xy*2./art*c.w*(s.w>.5||c.w<2.6?1.:1.)*sz;}if(max(col.r,col.b)<.03)c=vec4(2.,2.,2.,1.);POSITION=c;}
void fragment(){ALBEDO=sqrt(col/(1.+col))*.8;}
