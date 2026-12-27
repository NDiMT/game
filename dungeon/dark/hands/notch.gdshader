shader_type spatial;
// The five notches in the rim of the shield (dark/hands/notches.gd). COLOR.r 0 cold iron .. 1 burning; COLOR.g how fresh the light is; COLOR.a how lately it went out; COLOR.b 1 a flame on the rim, .g its seed; UV.y 0 in .. 1 out.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform float near=0.;varying flat vec4 k;varying vec2 u;
void vertex(){k=COLOR;u=UV;POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.922);else POSITION.z+=POSITION.w*.0004;}
void fragment(){
	if(k.z>.5){vec2 p=(floor(u*vec2(12.,18.))+.5)/vec2(12.,18.);float bend=.22*p.y*sin(d_time*9.+k.y*40.+p.y*3.),x=abs(p.x-.5-bend)*2.,w=pow(1.-p.y,.7)*.80;if(x>w)discard;float heat=1.-smoothstep(0.,1.,p.y*.75+x/max(w,.05)*.45);ALBEDO=d_put(mix(vec3(1.0,.09,.01),mix(vec3(1.7,.42,.04),vec3(2.6,1.6,.55),smoothstep(.55,.95,heat)),smoothstep(.05,.45,heat))*k.x);}
	else{vec2 q=floor(u*vec2(4.,8.)+.001)/vec2(4.,8.);float f=.90+.10*sin(d_time*11.+q.y*9.+k.y*3.),mid=1.-abs(u.x-.5)*2.;
	vec3 hot=mix(vec3(1.3,.22,.02),vec3(2.2,.95,.20),step(.45,mid)*step(.12,u.y))*f;hot=mix(hot,vec3(3.2,2.4,1.5),k.y*.7);
	vec3 cold=mix(vec3(.016,.014,.014)*(u.y>.85?2.6:1.),vec3(1.5,.10,.02)*f,k.w*k.w);ALBEDO=d_put(mix(cold,mix(hot,vec3(3.4,2.8,2.2),smoothstep(.75,1.,k.w)),max(k.x,smoothstep(.75,1.,k.w))));}}
