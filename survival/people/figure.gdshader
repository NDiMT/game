shader_type spatial;render_mode unshaded,cull_disabled;
// the people. Corners and bones as creatures/beast.gdshader (UV2 x = second bone + weight, y = code + 8 * first bone; bones: a row per figure, 3 texels a bone, matrices of the world).
// INSTANCE_CUSTOM: x row, y glow of a hit, z low mind 0..1 (the light of deep water on him), w 1 = on a page: light of its own, no land. Instance colour: tint, alpha how wet
#include "res://picture/light.gdshaderinc"
uniform sampler2D bones:filter_nearest,repeat_disable;
varying vec3 w;varying vec3 n;varying vec4 c;varying vec4 k;varying vec3 q;
void vertex(){int r=int(INSTANCE_CUSTOM.x+.5),a=int(UV2.y/8.)*3,b=int(UV2.x)*3;float h=fract(UV2.x)/.98;vec4 x=texelFetch(bones,ivec2(a,r),0),y=texelFetch(bones,ivec2(a+1,r),0),z=texelFetch(bones,ivec2(a+2,r),0);
	if(h>.01){x=mix(x,texelFetch(bones,ivec2(b,r),0),h);y=mix(y,texelFetch(bones,ivec2(b+1,r),0),h);z=mix(z,texelFetch(bones,ivec2(b+2,r),0),h);}
	vec4 v=vec4(VERTEX,1.);w=vec3(dot(x,v),dot(y,v),dot(z,v));n=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));
	c=vec4(COLOR.rgb,COLOR.a);k=vec4(UV,mod(UV2.y,8.),INSTANCE_CUSTOM.y);q=vec3(INSTANCE_CUSTOM.zw,0.);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 m=normalize(n),a=c.rgb*c.rgb,o,v=q.y>.5?normalize((INV_VIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz-w):normalize(g_eye-w);if(!FRONT_FACING)m=-m;float f=1.-clamp(dot(m,v),0.,1.);
	if(k.z>3.5&&k.z<4.5)o=a*a*(1.6+1.2*(1.-f));
	else if(q.y>.5){vec3 s=normalize(vec3(-.55,.75,.62)),h=normalize(s+v);float e=dot(m,s);
		o=a*(vec3(2.5,2.2,1.85)*clamp((e+.25+c.a*.5)/(1.25+c.a*.5),0.,1.)+mix(vec3(.50,.36,.50),vec3(.78,.88,1.12),m.y*.5+.5)*mix(.35,1.,k.x))+mix(a,vec3(1.,.8,.6),.4)*f*f*f*clamp(.4-m.x*.9,0.,1.)*1.1+vec3(1.)*pow(max(dot(m,h),0.),mix(14.,160.,k.y*k.y))*k.y*k.y*.9;}
	else{o=lit(w,m,v,a,c.a,k.x,min(k.y+g_wet*.3,1.),k.z);o+=mix(a,vec3(.5),.35)*mix(g_sky,g_sunc,.35)*f*f*f*(.5+.9*g_night)*mix(.4,1.,k.x);}
	if(q.x>.01){vec2 p=w.xz*3.1+vec2(w.y*1.3,-w.y);float t=g_time*.9,l=abs(sin(p.x+sin(p.y*1.3+t))+sin(p.y*1.1-sin(p.x*.9-t*.8)));o=mix(o,dot(o,vec3(.35,.5,.15))*vec3(.72,1.02,1.06),q.x*.42)+vec3(.35,.85,.80)*q.x*pow(max(0.,1.-l*1.6),2.)*clamp(m.y*.8+.35,0.,1.)*.55;}
	o+=(a+.04)*vec3(1.,.72,.55)*k.w*1.3;ALBEDO=put(q.y>.5?o:air(o,w));}
