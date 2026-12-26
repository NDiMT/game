shader_type spatial;
// Dust, smoke and broken rings of art/fx.gd: light over the picture. INSTANCE_CUSTOM as in bits.gdshader; kinds 3 and 8 only.
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
varying vec4 k;varying float dist;varying vec2 q;
void vertex(){k=INSTANCE_CUSTOM;vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;float s=length(mat3(MODEL_MATRIX)*vec3(0.,1.,0.));dist=distance(CAMERA_POSITION_WORLD,o);q=VERTEX.xy;
	VERTEX=o+(INV_VIEW_MATRIX[0].xyz*VERTEX.x+INV_VIEW_MATRIX[1].xyz*VERTEX.y)*s;POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(VERTEX,1.);if(abs(k.x-3.)>.5&&abs(k.x-8.)>.5)POSITION=vec4(2.,2.,2.,1.);}
void fragment(){float a=k.y,l=length(q),v;
	if(k.x<5.){float n=vnoise(vec3(q*2.4+k.z*9.,k.z*31.+a*1.2)),m=vnoise(vec3(q*6.+k.z*5.,a*2.));v=smoothstep(1.,.25,l+.7*(n-.5)+.3*(m-.5))*(.42+.42*m+.16*q.y)*(1.-a)*min(1.,a*9.+.4);}
	else{float an=atan(q.y,q.x),n=vnoise(vec3(cos(an)*2.6,sin(an)*2.6,k.z*40.)),r=.35+.55*(1.-(1.-a)*(1.-a))+.10*(n-.5);v=smoothstep(.09*(1.-a)*n*1.7+.012,0.,abs(l-r))*step(.42,n)*1.3;}
	ALBEDO=to_linear(vec3(clamp(v*fog(dist),0.,1.),0.,0.));}
