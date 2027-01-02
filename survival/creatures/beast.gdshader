shader_type spatial;render_mode unshaded,cull_disabled;
// everything that walks by itself. Corners: creatures/bake/rig.mjs (UV2 x = second bone + weight, y = code + 8 * first bone). bones: a row per figure, 3 texels a bone (the three rows of its matrix).
// INSTANCE_CUSTOM: x row, y glow of a hit, z how much code 5 shines (belly, mouth, claws: the sign before a blow), w wet or burnt: 0 none .. 1
#include "res://picture/light.gdshaderinc"
uniform sampler2D bones:filter_nearest,repeat_disable;
varying vec3 w;varying vec3 n;varying vec4 c;varying vec4 k;varying float wet;
void vertex(){int r=int(INSTANCE_CUSTOM.x+.5),a=int(UV2.y/8.)*3,b=int(UV2.x)*3;float q=fract(UV2.x)/.98;vec4 x=texelFetch(bones,ivec2(a,r),0),y=texelFetch(bones,ivec2(a+1,r),0),z=texelFetch(bones,ivec2(a+2,r),0);
	if(q>.01){x=mix(x,texelFetch(bones,ivec2(b,r),0),q);y=mix(y,texelFetch(bones,ivec2(b+1,r),0),q);z=mix(z,texelFetch(bones,ivec2(b+2,r),0),q);}
	vec4 v=vec4(VERTEX,1.);vec3 p=vec3(dot(x,v),dot(y,v),dot(z,v)),m=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));
	w=(MODEL_MATRIX*vec4(p,1.)).xyz;n=(MODEL_MATRIX*vec4(m,0.)).xyz;c=COLOR;k=vec4(UV,mod(UV2.y,8.),INSTANCE_CUSTOM.z);wet=INSTANCE_CUSTOM.w;c.rgb+=vec3(.45,.30,.20)*INSTANCE_CUSTOM.y;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb,o;if(!FRONT_FACING)m=-m;float f=1.-clamp(dot(m,v),0.,1.);
	if(k.z>3.5&&k.z<4.5)o=a*(1.5+1.3*(1.-f));
	else{a*=1.-wet*.45;o=lit(w,m,v,a,c.a,k.x,min(k.y+wet*.5,1.),k.z>4.5?0.:k.z);
		// an edge of light round everything alive, so that it can be read at night and before its own colour
		o+=mix(a,vec3(.5),.35)*mix(g_sky,g_sunc,.35)*f*f*f*(.5+.9*g_night)*mix(.4,1.,k.x);
		float dim=w.x>200.?.8:g_night;
		// at night, and below, the living are a little lighter than the ground they stand on, and what shines on them shines by itself
		o+=(a*.75+vec3(.05))*vec3(.14,.24,.34)*dim*mix(.35,1.,k.x)*(.55+.45*m.y);
		if(k.z>4.5)o+=a*a*(3.2*k.w+.55*dim);}
	ALBEDO=put(air(o,w));}
