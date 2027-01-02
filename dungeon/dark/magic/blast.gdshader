shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// (close before the eye a ball stays small and thin: one must see whom it burns)
// A burst: several balls of fire that open one after the other, white for one picture only, then red, then smoke lit from below. INSTANCE_CUSTOM: seed, when it opens (0..1), cold
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform float k=0.;varying flat vec4 ic;varying vec2 q;varying flat float px;varying flat vec3 lit;varying flat float by_;
void vertex(){ic=INSTANCE_CUSTOM;vec3 p=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz);q=VERTEX.xy*2.;vec4 v=VIEW_MATRIX*vec4(p,1.);by_=mix(.35,1.,smoothstep(.8,1.2+1.4*s,-v.z));s=min(s,max(-v.z*.40,.05));px=-v.z*2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y)/s;lit=vec3(.10,.06,.05);POSITION=PROJECTION_MATRIX*(v+vec4(q*s,0.,0.));}
void fragment(){float s=max(px,.018),u=clamp((k-ic.y)/(1.-ic.y),0.,1.);if(k<ic.y)discard;vec2 g=q;float L=length(g),R=.35+.6*(1.-(1.-u)*(1.-u));float ro=ic.x*6.28;mat2 M=mat2(vec2(cos(ro),sin(ro)),vec2(-sin(ro),cos(ro))),M2=mat2(vec2(.80,.60),vec2(-.60,.80));vec2 e=M*g;e+=(vec2(d_vn(e*3.+ic.x*9.),d_vn(e*3.+20.))-.5)*.42;float n=d_vn(e*2.6+ic.x*30.-u*1.4)*.42+d_vn(M2*e*6.1+ic.x*70.-u*2.)*.33+d_vn(M*e*13.)*.25;float f=1.-L/R+(n-.5)*1.25;f-=u*u*(1.25-n);if(f<.0)discard;
	float h=f*.75+(n-.3)*.9+clamp(-g.y*.22,-.10,.10)-u*1.75+.60;vec3 c;float al=1.;
	if(ic.z>.5)c=d_heat(h,vec3(.03,.06,.10),vec3(.06,.35,1.2),vec3(.35,1.5,4.),vec3(1.9,4.4,7.),vec3(5.,6.6,7.6),vec3(5.,6.6,7.6),.05,.35,.74,1.18,3.,.13);
	else c=d_heat(h,vec3(.035,.028,.027)*(1.+n),vec3(.11,.026,.016),vec3(.42,.075,.014),vec3(1.15,.27,.035),vec3(2.5,.95,.15),vec3(5.,3.1,1.1),.08,.36,.62,.88,1.30,.11);
	al=mix(.72*(1.-smoothstep(.55,1.,u)),1.-smoothstep(.85,1.,u),smoothstep(-.05,.2,h))*smoothstep(0.,.16,f);if(al<=.02)discard;al*=by_;ALBEDO=d_put(c)*al;ALPHA=al;}
