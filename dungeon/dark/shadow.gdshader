shader_type spatial;render_mode unshaded,cull_disabled;
// Draws simple bodies as seen from each lamp, all into one picture (see "shadows" in surface.gdshaderinc). Copy number = square; the last one is the moon's.
global uniform sampler2D d_lamps:filter_nearest,repeat_disable;
uniform int squares=18;                                        // lamps with shadows * 6
varying vec3 at;varying vec2 in_;varying float dd;varying float is_moon;
vec3 d_linear(vec3 c){return mix(c/12.92,pow((c+.055)/1.055,vec3(2.4)),step(vec3(.04045),c));}
void vertex(){vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;int n=INSTANCE_ID%(squares+1);is_moon=0.;
	if(n==squares){vec4 md=texelFetch(d_lamps,ivec2(0,2),0),mc=texelFetch(d_lamps,ivec2(4,2),0);vec3 f=md.xyz,r=normalize(cross(f,vec3(0.,1.,0.))),u=cross(r,f),d=w-mc.xyz;
		in_=vec2(dot(d,r),dot(d,u))/mc.w;dd=dot(d,f)/60.+.5;is_moon=1.;POSITION=vec4(in_*vec2(.5,.5)+vec2(.5,-.5),1.-clamp(dd,0.,1.),1.);}
	else{vec4 l=texelFetch(d_lamps,ivec2(n/6,3),0);vec3 d=w-l.xyz;int f=n%6;float m=f==0?d.x:f==1?-d.x:f==2?d.y:f==3?-d.y:f==4?d.z:-d.z;vec2 q=f<2?vec2(d.z,d.y):f<4?vec2(d.x,d.z):vec2(d.x,d.y);
		at=d/max(l.w,.01);vec2 o=(vec2(float(n%8),4.+float(n/8))+.5)/8.*2.-1.;in_=q;dd=m;POSITION=vec4(q/8.+o*m,.04,m);if(l.w<=0.)POSITION=vec4(2.,2.,2.,1.);}
}
void fragment(){float v;if(is_moon>.5){if(max(abs(in_.x),abs(in_.y))>1.)discard;v=dd;}else{if(max(abs(in_.x),abs(in_.y))>dd)discard;v=length(at);}
	v=clamp(v,0.,.999)*31.;ALBEDO=vec3(floor(v)/31.,fract(v)*.9+.05,0.);}
