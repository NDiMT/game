shader_type spatial;
// Small fires and motes on a weapon (dark/hands/glow.gd). UV corner -1..1; UV2.x 0 flame, 1 star, 2..3 a mote and how old it is; UV2.y its size in metres; COLOR.r a seed. Hard squares, no smooth edge.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform float near=0.;uniform vec3 tone=vec3(1.,.42,.1);uniform int elem=0;
varying flat vec3 k;varying vec2 q;
float vn(vec2 p){return d_vn(p);}
void vertex(){k=vec3(UV2,COLOR.r);q=UV;vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float s=UV2.y;vec3 up=vec3(0.,1.,0.);
	if(UV2.x>=2.){float a=UV2.x-2.;float r=COLOR.r*6.283;vec3 side=vec3(sin(r+a*4.),0.,cos(r*3.+a*3.))*.035;
		w+=side*a;w.y+=elem==2?-.10*a:elem==4?-.16*a*a:.20*a;if(elem==3)w+=vec3(sin(floor(a*7.)*9.+r),cos(floor(a*7.)*5.+r),sin(floor(a*7.)*7.))*.03;s*=.36*(1.-a*a*.7);}
	vec4 v=VIEW_MATRIX*vec4(w,1.);vec2 u=normalize((VIEW_MATRIX*vec4(up,0.)).xy+vec2(0.,.001)),x=vec2(u.y,-u.x);
	v.xy+=UV2.x<.5?(x*UV.x*.62+u*(UV.y+.75))*s:UV*s;v.z+=near>.5?0.:.02;POSITION=PROJECTION_MATRIX*v;if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.925);}
void fragment(){float t=d_time+k.z*7.;vec3 hot=mix(vec3(1.9,1.75,1.5),tone*2.6+.25,.62);
	if(k.x<.5){vec2 n=k.y>.07?vec2(19.,29.):vec2(11.,17.),u=q*.5+.5;float x=(u.x-.5)*2.,y=u.y;
		x+=(vn(vec2(u.x*3.+k.z*13.,y*3.-t*3.4))-.5)*.9*y;float w=.80*pow(max(sin(pow(y,.66)*3.1416),0.),.78)*(1.-.30*y),d=abs(x)/max(w,.001)+(vn(vec2(u.x*6.,y*6.-t*5.)+9.)-.5)*.55*y;if(d>1.)discard;
		float g=d+y*.55+(vn(vec2(u.x*9.,y*9.-t*4.)+3.)-.5)*.5;ALBEDO=d_put(d_heat(1.4-g,tone*.2,tone*.46,tone*.95,tone*1.75+.07,hot,hot,.18,.42,.74,.98,1.4,.12));}
	else if(k.x<1.5){vec2 u=q;float r=max(abs(u.x),abs(u.y)),c=min(abs(u.x),abs(u.y)),a=abs(u.x)+abs(u.y);float p=.86+.14*sin(d_time*7.+k.z*9.);float v=1.-a/p;if(v<.0&&(c>.05||r>p*.98))discard;ALBEDO=d_put(mix(mix(tone*.6,tone*1.7,smoothstep(.10,.38,v)),hot,smoothstep(.38,.68,v)));}
	else{float a=fract(k.x);if(elem==3&&d_h21(vec2(floor(d_time*15.),k.z*99.))<.4)discard;ALBEDO=d_put(tone*mix(2.1,.45,a)+(1.-a)*.04);}}
