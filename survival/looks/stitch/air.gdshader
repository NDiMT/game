shader_type spatial;
render_mode unshaded,cull_disabled,blend_premul_alpha,depth_draw_never;
#include "inc.gdshaderinc"
// soft cards that face the eye. INSTANCE_CUSTOM: x kind (0 wool mist, 1 glow, 2 lint, 3 spark), y seed, z size up, w strength. COLOR = colour
varying vec3 pw;varying flat vec4 own;varying vec3 col;
void vertex(){own=INSTANCE_CUSTOM;col=COLOR.rgb;vec3 c=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz),t=s_time;if(own.x>1.5){c+=vec3(sin(t*.31+own.y*40.)*1.2+t*.1,sin(t*.23+own.y*70.)*.5,cos(t*.27+own.y*55.)*1.2);}if(own.x>2.5){float q=fract(t*.45+own.y);c=MODEL_MATRIX[3].xyz+vec3(sin(own.y*50.+q*6.)*.35*q,q*2.3,cos(own.y*80.+q*5.)*.35*q);s*=1.-q;}if(own.x<.5)c.x+=sin(t*.07+own.y*9.)*.9;
	vec3 r=vec3(VIEW_MATRIX[0].x,VIEW_MATRIX[1].x,VIEW_MATRIX[2].x),u=own.x<.5?vec3(0.,1.,0.):vec3(VIEW_MATRIX[0].y,VIEW_MATRIX[1].y,VIEW_MATRIX[2].y);pw=c+r*VERTEX.x*s+u*VERTEX.y*s*own.z;POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(pw,1.);}
void fragment(){vec2 q=UV*2.-1.;float d=dot(q,q),a;vec3 c;
	if(own.x<.5){vec4 w=texture(s_cloth,vec3(UV*vec2(1.1,.34)+own.y*7.+s_time*.004,0.)),w2=texture(s_cloth,vec3(UV*vec2(2.3,.7)-own.y*3.,0.));a=smoothstep(1.,.0,d)*smoothstep(.30,.72,w.b*.62+w2.b*.45-d*.12)*own.w;vec3 L=s_lamp.xyz-pw;float r=length(L.xz);c=air(normalize(vec3(pw.x-s_eye.x,.0,pw.z-s_eye.z)))*.85+day(r)*.10*s_lamp.w;vec3 F=s_fire.xyz-pw;a*=smoothstep(2.,9.,distance(pw,s_eye));ALBEDO=bent(c)*a;ALPHA=a;}
	else if(own.x<1.5){a=pow(max(0.,1.-sqrt(d)),2.2)*own.w;ALBEDO=col*a;ALPHA=0.;}
	else{a=smoothstep(1.,.2,d)*own.w;vec3 L=s_lamp.xyz-pw;if(own.x<2.5)c=(day(length(L.xz))*s_lamp.w*.9+around(length(L.xz),1.)*.8);else c=vec3(5.,1.9,.4);ALBEDO=bent(c)*a;ALPHA=a;}}
