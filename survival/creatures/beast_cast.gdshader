shader_type spatial;render_mode unshaded,cull_disabled;
// the same figures in the sun's picture (picture/cast.gdshader with bones; it must not declare the sun's picture, so no include)
global uniform vec3 g_sun;global uniform vec4 g_box;
uniform sampler2D bones:filter_nearest,repeat_disable;
vec3 in_sun(vec3 p){vec3 r=normalize(cross(-g_sun,vec3(0.,1.,0.))),u=cross(r,-g_sun),d=p-g_box.xyz;return vec3(dot(d,r)/g_box.w,dot(d,u)/g_box.w,dot(d,-g_sun)/120.+.5);}
varying float z;
void vertex(){int r=int(INSTANCE_CUSTOM.x+.5),a=int(UV2.y/8.)*3,b=int(UV2.x)*3;float q=fract(UV2.x)/.98;vec4 v=vec4(VERTEX,1.);vec3 p=vec3(dot(texelFetch(bones,ivec2(a,r),0),v),dot(texelFetch(bones,ivec2(a+1,r),0),v),dot(texelFetch(bones,ivec2(a+2,r),0),v));
	if(q>.01)p=mix(p,vec3(dot(texelFetch(bones,ivec2(b,r),0),v),dot(texelFetch(bones,ivec2(b+1,r),0),v),dot(texelFetch(bones,ivec2(b+2,r),0),v)),q);
	vec3 s=in_sun((MODEL_MATRIX*vec4(p,1.)).xyz);z=s.z;POSITION=vec4(s.xy,1.-clamp(s.z,0.,1.),1.);}
void fragment(){float v=clamp(z,0.,.999)*255.;ALBEDO=vec3(floor(v)/255.,fract(v),0.);}
