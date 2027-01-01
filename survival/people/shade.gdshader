shader_type spatial;render_mode unshaded,blend_mix,cull_back,depth_draw_always;
// an Absent: the same bones as figure.gdshader, pale, one sees the land through him, brightest at his edge, gone towards the feet. INSTANCE_CUSTOM: x row, y how much of him is there
#include "res://picture/light.gdshaderinc"
uniform sampler2D bones:filter_nearest,repeat_disable;
varying vec3 w;varying vec3 n;varying vec4 c;varying vec3 q;
void vertex(){int r=int(INSTANCE_CUSTOM.x+.5),a=int(UV2.y/8.)*3,b=int(UV2.x)*3;float h=fract(UV2.x)/.98;vec4 x=texelFetch(bones,ivec2(a,r),0),y=texelFetch(bones,ivec2(a+1,r),0),z=texelFetch(bones,ivec2(a+2,r),0);
	if(h>.01){x=mix(x,texelFetch(bones,ivec2(b,r),0),h);y=mix(y,texelFetch(bones,ivec2(b+1,r),0),h);z=mix(z,texelFetch(bones,ivec2(b+2,r),0),h);}
	vec4 v=vec4(VERTEX,1.);w=vec3(dot(x,v),dot(y,v),dot(z,v));n=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));c=COLOR;q=vec3(INSTANCE_CUSTOM.y,VERTEX.y,UV2.y/8.);
	w.xz+=vec2(sin(g_time*1.7+w.y*5.),cos(g_time*1.4+w.y*4.))*.012*clamp(1.2-VERTEX.y,0.,1.);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb;float f=pow(1.-clamp(dot(m,v),0.,1.),1.6),y=dot(a,vec3(.35,.5,.15)),ey=step(16.5,q.z)*step(q.z,18.5);vec3 b=mix(vec3(y),a,.35)*.9+vec3(.26,.40,.46);
	ALBEDO=put(mix(b*(.55+.35*m.y)+vec3(.55,.85,.95)*f*1.1,a*.5,ey));ALPHA=clamp((.40+.5*f+ey*.5)*smoothstep(-.05,.55,q.y)*q.x,0.,1.);}
