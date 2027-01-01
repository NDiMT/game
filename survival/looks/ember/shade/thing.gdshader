shader_type spatial;render_mode unshaded,cull_disabled;
// everything that stands, grows or walks. COLOR rgb (square root), a = lets light through; UV = occlusion, polish; UV2 = give in the wind, code + 8 x bone
#include "res://shade/light.gdshaderinc"
uniform vec4 bone[24];varying vec3 w;varying vec3 n;varying vec4 c;varying vec3 k;varying float lo;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;vec3 o=MODEL_MATRIX[3].xyz;float s=UV2.x,t=g_time;k=vec3(UV,mod(UV2.y,8.));
	if(k.z>5.5){w+=vec3(sin(t*7.+VERTEX.y*6.),.35*sin(t*9.1+VERTEX.x*9.),cos(t*6.1+VERTEX.y*5.))*s*.22;lo=VERTEX.y;}
	else w.xz+=vec2(sin(t*1.5+o.x*.32+o.z*.21+w.x*.25)+.35,sin(t*1.2+o.z*.33+w.z*.3)*.6)*s+vec2(sin(t*4.7+w.x*2.1+w.y*3.),cos(t*4.1+w.z*2.3))*s*.18;
	c=COLOR;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb,o;if(!FRONT_FACING&&k.z<4.5)m=-m;
	if(k.z>3.5&&k.z<4.5)o=a*a*(1.6+1.2*max(dot(m,v),0.));
	else if(k.z>5.5){float f=max(dot(m,v),0.),h=clamp(lo*1.1,0.,1.);o=mix(vec3(1.5,.16,.05),mix(vec3(3.,1.55,.34),vec3(1.9,.42,.08),h),smoothstep(.25,.95,f));}
	else{if(k.z>4.5)m=normalize(mix(m,vec3(0.,1.,0.),.45));o=lit(w,m,v,a,k.z>4.5?c.a*.62:c.a,k.x,k.y,k.z>4.5?0.:k.z,k.z>4.5?.62:.10,k.z>4.5?.68:0.)*(k.z>4.5?.98:1.);if(k.z>4.5)o=max(mix(vec3(dot(o,vec3(.33))),o,1.28),0.);}
	ALBEDO=put(air(o,w));}
