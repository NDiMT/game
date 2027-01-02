shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
// Rain round the one who looks: each streak falls in its own column of a box that goes with him. INSTANCE_CUSTOM: three numbers, how near (0 streak, 1 a splash on the ground)
#include "res://dark/surface.gdshaderinc"
uniform sampler2D roof:filter_nearest,repeat_disable;uniform vec4 area=vec4(0.,0.,1.,1.);       // 1 = the sky is open there, and how high the ground is; area: x z of its corner, 1 / size
varying flat vec3 col;varying vec2 u;
void vertex(){vec4 s=INSTANCE_CUSTOM;vec3 e=CAMERA_POSITION_WORLD;const float B=9.;vec2 p=e.xz+(fract(s.xy-e.xz/(2.*B)+vec2(d_time*.04,0.))-.5)*2.*B;float v=9.+4.*s.z,t=fract(d_time*v/9.+s.z*7.);vec2 g=textureLod(roof,(p-area.xy)*area.zw,0.).rg;float gy=g.g*8.-2.;vec4 c=vec4(2.,2.,2.,1.);u=UV;
	vec3 lit=vec3(.10,.14,.18);
	if(g.r>.5){if(s.w<.5){float y=gy+(1.-t)*9.;vec3 w=vec3(p.x-(y-gy)*.05,y,p.y);float d=distance(w,e);
			vec3 side=normalize(cross(vec3(.05,1.,0.),e-w))*(.0045+d*.0008);w+=side*VERTEX.x*2.+vec3(.05,1.,0.)*VERTEX.y*(.42+.2*s.z);for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 q=l.xyz-w;lit+=texelFetch(d_lamps,ivec2(i,1),0).rgb*.022/(.3+dot(q,q));}
			if(d>.7)c=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));lit*=smoothstep(.6,2.,d);}
		else{float k=fract(t*3.);vec3 w=vec3(p.x,gy+.02,p.y);float r=.03+.09*k;w+=(INV_VIEW_MATRIX[0].xyz*VERTEX.x*2.+vec3(0.,1.,0.)*(VERTEX.y+.5)*.7)*r;c=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));lit*=1.6*(1.-k);}}
	col=lit;POSITION=c;}
void fragment(){float a=(1.-abs(u.x*2.-1.));ALBEDO=sqrt(col/(1.+col))*a*.55;}
