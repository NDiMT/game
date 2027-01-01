shader_type spatial;render_mode unshaded,cull_disabled;
// everything that stands, lies, grows or walks: see core/mesh.gd for the corners. INSTANCE_CUSTOM: x its own number 0..1, y glow (a hit, a thing in reach), z burning or cold by sign, w 1 = undergrowth: the copies of one 50 m square come round with the eye; the shader sets them on the ground and lets them grow where the land wants it
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying vec4 c;varying vec4 k;varying float lo;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;float s=UV2.x,t=g_time;k=vec4(UV,mod(UV2.y,8.),INSTANCE_CUSTOM.y);c=COLOR;
	if(INSTANCE_CUSTOM.w>.5){vec2 b=g_box.xz,e=b+mod(o.xz-b+25.,50.)-25.;w.xz+=e-o.xz;o.xz=e;vec4 q=textureLod(g_soil,(o.xz+HALF)/SIDE,0.);float h=land(o.xz),m=(q.r*.95+q.g*.45+q.b*.16)*(1.-smoothstep(.2,.6,q.a))*smoothstep(.45,.8,h);m=smoothstep(INSTANCE_CUSTOM.x,INSTANCE_CUSTOM.x+.12,m)*smoothstep(44.,36.,distance(o,g_eye));w=mix(vec3(o.x,h-.1,o.z),w+vec3(0.,h,0.),m);
		c.rgb=mix(c.rgb,vec3(.55,.72,.50),q.g*.6);c.rgb=mix(c.rgb,vec3(.80,.62,.50),q.b*.5);}
	if(k.z>5.5){w+=vec3(sin(t*7.+VERTEX.y*6.),.35*sin(t*9.1+VERTEX.x*9.),cos(t*6.1+VERTEX.y*5.))*s*.22;lo=VERTEX.y;}
	else w.xz+=(vec2(sin(t*1.5+o.x*.32+o.z*.21+w.x*.25)+.35,sin(t*1.2+o.z*.33+w.z*.3)*.6)*s+vec2(sin(t*4.7+w.x*2.1+w.y*3.),cos(t*4.1+w.z*2.3))*s*.18)*(.5+g_wind);
	POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb,o;if(!FRONT_FACING)m=-m;
	if(k.z>5.5){float f=max(dot(m,v),0.),h=clamp(lo*1.1,0.,1.);o=mix(vec3(1.5,.16,.05),mix(vec3(3.,1.55,.34),vec3(1.9,.42,.08),h),smoothstep(.25,.95,f));}
	else if(k.z>3.5&&k.z<4.5)o=a*a*(1.6+1.2*max(dot(m,v),0.));
	else{if(k.z>4.5)m=normalize(mix(m,vec3(0.,1.,0.),.55));a=mix(a,vec3(.78,.84,.95),g_snow*smoothstep(.35,.8,m.y)*.9);o=lit(w,m,v,a,c.a,k.x,min(k.y+g_wet*.3,1.),k.z);}
	o+=(a+.04)*vec3(1.,.86,.62)*k.w*1.2;ALBEDO=put(air(o,w));}
