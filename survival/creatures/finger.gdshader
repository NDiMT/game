shader_type spatial;render_mode unshaded,blend_mix,depth_draw_never,cull_back;
// The thing in the dark: a pale finger, see-through like a petal, that is there only near its light. VERTEX = along (y 0 at the light .. 1 far up), round (x z, unit circle); the curve and the thickness come from INSTANCE_CUSTOM and the uniforms.
// INSTANCE_CUSTOM: x number of the finger, y its light 0..1, z how much of it can be seen, w how far it is curled
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying float l;varying vec4 k;
vec3 way(float t,float c){return vec3(0.,t*t*7.5+t*1.3,-t*(4.2+1.8*t)*(1.-.35*c)-sin(t*3.1)*.9*c);}      // from the tip upwards and back into the dark
void vertex(){float t=VERTEX.y;k=INSTANCE_CUSTOM;vec3 a=way(t,k.w),b=normalize(way(t+.02,k.w)-a+vec3(0.,.0001,0.)),x=normalize(cross(b,vec3(0.,0.,1.))+vec3(.0001,0.,0.)),y=cross(x,b);
	float knuckle=exp(-pow((t-.20)*16.,2.))*.07+exp(-pow((t-.48)*13.,2.))*.09,r=mix(.23,.85,smoothstep(0.,.8,t))*sqrt(smoothstep(-.005,.05,t))+knuckle*1.5+.012*sin(t*40.+g_time*1.5);
	vec3 q=x*VERTEX.x+y*VERTEX.z;a+=q*r;a.x+=sin(g_time*.8+k.x*1.7+t*2.)*.10*t;w=(MODEL_MATRIX*vec4(a,1.)).xyz;n=normalize(mat3(MODEL_MATRIX)*q);l=t;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 v=normalize(g_eye-w);float e=1.-abs(dot(normalize(n),v)),near=exp(-l*2.3),vein=.5+.5*sin(l*34.+sin(atan(n.x,n.z)*3.)*1.2);
	vec3 c=mix(vec3(.30,.48,.62),vec3(.95,.78,.80),near*(.45+.55*k.y))*(.42+.95*e)+vec3(1.,.72,.42)*k.y*exp(-l*13.)*1.5+vec3(.9,.6,.62)*vein*.05*near;
	ALBEDO=put(c*(.35+.65*near));ALPHA=clamp((.50+.55*e*e)*mix(.26,1.,near)*smoothstep(1.,.35,l)*k.z,0.,.95);}
