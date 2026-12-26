shader_type spatial;
// The ball of an explosion: rolling, torn, bright where it is thick, open in the middle as it ends. k 0..1
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float k=0.0;uniform float seed=0.0;
varying vec3 wp;varying vec3 op;varying vec3 no;
void vertex(){op=VERTEX;float n=vnoise(VERTEX*2.6+seed)+.5*vnoise(VERTEX*5.5-seed);VERTEX*=.72+.42*n;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;no=normalize(mat3(MODEL_MATRIX)*NORMAL);}
void fragment(){float n=vnoise(op*3.2+vec3(seed,-k*2.5,0.)),m=vnoise(op*8.+vec3(0.,-k*3.,seed)),f=.65*n+.35*m;if(f<k*1.05-.12)discard;float d=distance(wp,CAMERA_POSITION_WORLD),e=clamp(dot(no,normalize(CAMERA_POSITION_WORLD-wp)),0.,1.);
	float v=.25+1.1*smoothstep(.38-.1*(1.-k),.62,f+.25*(e-.5))-.45*k;ALBEDO=put(max(v,.12)*mix(fog(d),1.,.6),d,1./255.);}
