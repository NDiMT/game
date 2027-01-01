// everything with a body: train, crew, foes, shells, and (material "land", moving = 1) what stands beside the line.
// Corners: core/mesh.gd. Instance colour: tint. INSTANCE_CUSTOM: x its own number 0..1, y glow (a hit: 1 = white), z burning 0..1 / below 0 cold, w on the land: 1 = stands at a distance of the line (x counted from g_dist 0), 0 = comes round again every LAP metres
#include "res://picture/light.gdshaderinc"
#include "res://picture/way.gdshaderinc"
uniform float moving=0.;
varying vec3 w;varying vec3 n;varying vec4 c;varying vec4 k;varying vec3 lo;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;float s=UV2.x,t=g_time;k=vec4(UV,mod(UV2.y,8.),INSTANCE_CUSTOM.y);c=COLOR;
	if(moving>.5)w=way(w,o,INSTANCE_CUSTOM.w);
	if(k.z>5.5)w+=vec3(sin(t*7.+VERTEX.y*6.+o.x),.35*sin(t*9.1+VERTEX.x*9.),cos(t*6.1+VERTEX.y*5.))*s*.22;
	else if(s>0.)w.xz+=(vec2(sin(t*1.5+o.x*.32+o.z*.21+w.y*.25)+.35,sin(t*1.2+o.z*.33+w.y*.3)*.6)*s+vec2(sin(t*4.7+w.y*3.),cos(t*4.1+w.y*2.3))*s*.16)*(.5+g_wind);
	w=bend(w);lo=vec3(VERTEX.y,INSTANCE_CUSTOM.z,mist(w));POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){
	vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb,o;if(!FRONT_FACING)m=-m;
	if(k.z>5.5){float f=max(dot(m,v),0.),h=clamp(lo.x*1.1,0.,1.);o=mix(vec3(1.5,.16,.05),mix(vec3(3.,1.55,.34),vec3(1.9,.42,.08),h),smoothstep(.25,.95,f));}
	else if(k.z>3.5&&k.z<4.5)o=a*a*(1.6+1.2*max(dot(m,v),0.));
	else{float z=lo.y;if(z!=0.){if(z>0.)a=mix(a,vec3(.045,.026,.030),min(z*1.35,1.));else a=mix(a,vec3(.62,.78,.92),-z*smoothstep(-.3,.6,m.y));}
		o=lit(w,m,v,a,c.a*(1.-max(z,0.)),k.x,min(k.y,1.),k.z);
#ifndef WEAK
		if(z>0.){float q=sin(w.x*5.+2.*sin(w.y*3.1-g_time*.8))+sin(w.y*6.3-g_time*1.3+2.*sin(w.z*4.))+sin(w.z*5.7+2.*sin(w.x*3.7+g_time*.5));o+=vec3(2.6,.50,.06)*z*(pow(1.-min(abs(q),1.),5.)+.35*pow(1.-max(dot(m,v),0.),2.));}
#endif
	}
	o=mix(o,vec3(3.4,3.1,2.6),clamp(k.w,0.,1.)*.92);ALBEDO=put(mix(o,airc(w.xz),lo.z));}
