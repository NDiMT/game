// everything that stands, lies, grows or walks: see core/mesh.gd for the corners. Instance colour: tint. INSTANCE_CUSTOM: x its own number 0..1, y glow (a hit, a thing in reach), z burning 0..1 (black with embers), below 0 cold (rime), w leaves turned to gold 0..1 or to blue-green -1..0
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying vec4 c;varying vec4 k;varying vec3 lo;
#ifdef CUT
varying flat vec3 me;
#endif
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;float s=UV2.x,t=g_time;k=vec4(UV,mod(UV2.y,8.),INSTANCE_CUSTOM.y);c=COLOR;lo=vec3(VERTEX.y,INSTANCE_CUSTOM.z,0.);
	float turn=INSTANCE_CUSTOM.w*smoothstep(.12,.45,c.a);c.rgb*=mix(vec3(1.),turn>0.?vec3(1.34,.88,.62):vec3(.72,.98,1.12),abs(turn));
	if(k.z>5.5)w+=vec3(sin(t*7.+VERTEX.y*6.+o.x),.35*sin(t*9.1+VERTEX.x*9.),cos(t*6.1+VERTEX.y*5.))*s*.22;
	else if(s>0.){w.xz+=(vec2(sin(t*1.5+o.x*.32+o.z*.21+w.x*.25)+.35,sin(t*1.2+o.z*.33+w.z*.3)*.6)*s+vec2(sin(t*4.7+w.x*2.1+w.y*3.),cos(t*4.1+w.z*2.3))*s*.16)*(.5+g_wind);
		vec2 d=w.xz-g_feet.xz;float l=length(d),q=smoothstep(g_feet.w,.1,l)*step(abs(w.y-g_feet.y-.5),1.1)*min(s*4.,.34);w.xz+=d/max(l,.05)*q;w.y-=q*.45;}
	lo.z=mist(w);vec4 h=VIEW_MATRIX*vec4(w,1.);POSITION=PROJECTION_MATRIX*h;
#ifdef CUT
	vec4 g=VIEW_MATRIX*vec4(g_feet.xyz+vec3(0.,.95,0.),1.),j=PROJECTION_MATRIX*g;me=vec3(j.xy/j.w,-g.z);
#endif
}
void fragment(){
#ifdef CUT
	{vec2 q=(SCREEN_UV*2.-1.-vec2(me.x,me.y))*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.)*me.z*.344;vec2 f=mod(floor(FRAGCOORD.xy),4.);float b=mod(f.x*2.+f.y*3.+mod(f.x+f.y,2.)*5.+f.x*f.y,8.)/8.+.06;if((.20+.80*smoothstep(.70,1.55,length(q*vec2(1.,.80))))*.94+.03<b)discard;}
#endif
	vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb,o;if(!FRONT_FACING)m=-m;
	if(k.z>5.5){float f=max(dot(m,v),0.),h=clamp(lo.x*1.1,0.,1.);o=mix(vec3(1.5,.16,.05),mix(vec3(3.,1.55,.34),vec3(1.9,.42,.08),h),smoothstep(.25,.95,f));}
	else if(k.z>3.5&&k.z<4.5)o=a*a*(1.6+1.2*max(dot(m,v),0.));
	else{if(k.z>4.5)m=normalize(mix(m,vec3(0.,1.,0.),.45));
		float z=lo.y;if(z!=0.){if(z>0.)a=mix(a,vec3(.045,.026,.030),min(z*1.35,1.));else a=mix(a,vec3(.62,.78,.92),-z*smoothstep(-.3,.6,m.y));}
		a=mix(a,vec3(.78,.84,.95),g_snow*smoothstep(.35,.8,m.y)*.9);o=lit(w,m,v,a,c.a*(1.-max(z,0.)),k.x,min(k.y+g_wet*.3,1.),k.z);
#ifndef WEAK
		if(z>0.){float q=sin(w.x*5.+2.*sin(w.y*3.1-g_time*.8))+sin(w.y*6.3-g_time*1.3+2.*sin(w.z*4.))+sin(w.z*5.7+2.*sin(w.x*3.7+g_time*.5));o+=vec3(2.6,.50,.06)*z*(pow(1.-min(abs(q),1.),5.)+.35*pow(1.-max(dot(m,v),0.),2.));}      // black, with fire running through the cracks and along the edges
#endif
	}
	o+=(a+.04)*vec3(1.,.86,.62)*k.w*1.2;ALBEDO=put(mix(o,airc(w.xz),lo.z));}
