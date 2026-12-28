shader_type spatial;
// what the Lantern Saint's eye throws: a blade of light that turns with it. x -1..1 across, z 0..1 along; it always shows us its broad side
render_mode unshaded,blend_add,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled,depth_draw_never,skip_vertex_transform;
#include "res://dark/surface.gdshaderinc"
uniform vec3 col=vec3(.6,.85,1.);
uniform float power=0.;            // 0 nothing, under .3 a thread that tells where it will start, 1 the blade
uniform float far=11.;
uniform float shape=0.;
varying vec2 q;varying vec3 wp;
void vertex(){q=vec2(VERTEX.x,VERTEX.z);vec3 a=MODEL_MATRIX[3].xyz,d=normalize(MODEL_MATRIX[2].xyz),p=a+d*(q.y*far+.12),s=normalize(cross(d,CAMERA_POSITION_WORLD-p));float w=mix(.012,mix(.07,.26,q.y),smoothstep(.25,1.,power));
	p+=s*q.x*w;wp=p;VERTEX=(VIEW_MATRIX*vec4(p,1.)).xyz;}
void fragment(){if(power<=.001||shape>.5)discard;float s=d_vn3(wp*30.+vec3(0.,-d_time*9.,0.)),x=abs(q.x),f=1.-q.y;
	float v=power<.3?step(.35,fract(q.y*far*2.5-d_time*3.))*power*2.2:(smoothstep(.52,.16,x)*1.1+smoothstep(.98,.45,x)*.40+.18*smoothstep(.4,.6,s))*power;v*=.35+.65*f;v*=.75+.5*s;
	ALBEDO=sqrt(max(col*v*.55,0.));ALPHA=1.;}
