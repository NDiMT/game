shader_type spatial;
// breath in the cold: a few puffs that drift from the mouth and come apart, in whole pixels of their own
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled,depth_draw_never;
#include "res://dark/surface.gdshaderinc"
uniform float phase=0.;            // 0..1 through one breath
uniform float force=1.;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){vec2 u=(floor(UV*44.)+.5)/44.-.5;float v=0.;float z=d_h21(floor(UV*44.));
	for(int i=0;i<9;i++){float f=float(i),h=fract(sin(f*12.9)*43758.5),h2=fract(sin(f*78.2)*24634.6),t=clamp((phase-.030*f)/(.42+.25*h),0.,1.);if(t<=0.||t>=1.)continue;                  // nine small balls, each on its way
		vec2 c=vec2((h-.5)*.55*t+.05*sin(phase*9.+f),-(.30*t*t+.05*t)*(.5+h2)+.10*t*(1.-t)+.02);float r=(.045+.15*sqrt(t))*(.55+.6*h2),l=length(u-c)/r;v+=(1.-t)*max(1.-l*l,0.)*.9;}
	v*=force;v+=(z-.5)*.16*step(.04,v);if(v<.12)discard;vec3 w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,d=normalize(CAMERA_POSITION_WORLD-w);
	ALBEDO=dark_light(w,normalize(d*.6+vec3(0.,.8,0.)),d,vec3(.30,.34,.40),1.,0.,.02,1.);ALPHA=v>.62?.40:v>.32?.25:.12;}
