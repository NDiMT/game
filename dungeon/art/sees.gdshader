shader_type spatial;
// Over the head of one that has heard something and does not know what: an eye that looks left and right.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
varying float dist;varying float s;
void vertex(){vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;s=o.x+o.z;dist=distance(CAMERA_POSITION_WORLD,o);float g=max(1.,dist*.17);
	VERTEX=o+(INV_VIEW_MATRIX[0].xyz*VERTEX.x+vec3(0.,1.,0.)*(VERTEX.y+.1))*g;POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(VERTEX,1.);}
void fragment(){vec2 q=(UV*2.-1.)*vec2(1.,.68);float b=step(.96,fract(g_time*.37+s)),y=.62*(1.-q.x*q.x)*(1.-.85*b);float d=abs(q.y)-y;if(d>0.)discard;
	float l=length(q-vec2(.42*sin(g_time*3.+s),0.));float v=d>-.13?1.25:l<.24?1.25:l<.42?0.:.62;if(d>-.13&&d<-.0)v=1.25;ALBEDO=put(v,dist-.2,2./255.);}
