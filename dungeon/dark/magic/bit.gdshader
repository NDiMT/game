shader_type spatial;render_mode unshaded,cull_disabled,shadows_disabled,depth_draw_opaque;
// Something small and solid in the air: a chip, a drop of blood, a splinter of ice. The first axis of the copy = where it was a moment ago, the second one's length = its size. INSTANCE_CUSTOM: colour, a = its own light
#include "res://dark/surface.gdshaderinc"
varying flat vec3 lit;varying flat float sd;varying flat float lg;
void vertex(){vec3 p=MODEL_MATRIX[3].xyz,q=p-MODEL_MATRIX[0].xyz;float s=length(MODEL_MATRIX[1].xyz);sd=fract(float(INSTANCE_ID)*.618);
	vec3 e=texelFetch(d_lamps,ivec2(2,2),0).rgb*2.;for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-p;float k=dot(d,d),f=1.-k/(l.w*l.w);if(f>0.)e+=texelFetch(d_lamps,ivec2(i,1),0).rgb*f*f*.6/(.35+k);}
	e+=texelFetch(d_lamps,ivec2(1,2),0).rgb*d_moonray(p)*.7;lit=INSTANCE_CUSTOM.rgb*(e*.55+INSTANCE_CUSTOM.a);
	vec4 a=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.)),b=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(q,1.));
	if(a.w<.12||b.w<.12)POSITION=vec4(2.,2.,2.,1.);else{vec2 art=VIEWPORT_SIZE,u=a.xy/a.w*art*.5,v=b.xy/b.w*art*.5,d=v-u;float l=length(d),w=max(s*abs(PROJECTION_MATRIX[1][1])*art.y*.5/a.w,.62);lg=l>1.5?1.:0.;d=l>.5?d/l:vec2(1.,0.);
		vec2 g=u+d*mix(-w,l+w,VERTEX.x+.5)+vec2(-d.y,d.x)*VERTEX.y*2.*w;POSITION=vec4(g/(art*.5)*a.w,a.z,a.w);}}
void fragment(){vec2 q=UV*2.-1.;if(lg>.5){if(abs(q.x)+abs(q.y)*.5>1.1)discard;ALBEDO=d_put(min(lit,vec3(1.6))*(q.y>.1?1.45:.7));}      // a drop, drawn out
	else{float b=sd*40.+floor(d_time*18.)*(sd-.5)*1.3,m=-9.,w=0.;for(int i=0;i<4;i++){float a=b+float(i)*1.5708+(d_h21(vec2(sd*90.,float(i)))-.5)*1.1,d=dot(q,vec2(cos(a),sin(a)))-(.32+.62*d_h21(vec2(float(i),sd*70.)));if(d>m){m=d;w=float(i);}}if(m>0.)discard;     // a splinter of four broken sides that turns
		ALBEDO=d_put(min(lit,vec3(1.4))*(w<.5?1.6:w<1.5?.85:w<2.5?.45:.62));}}
