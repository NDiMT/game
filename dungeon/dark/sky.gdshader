shader_type spatial;render_mode unshaded,cull_front;
// Night over the ruin: a moon in torn clouds, a tower that still stands, dead trees
#include "res://dark/surface.gdshaderinc"
uniform vec3 moon=vec3(5.,27.5,1.);                             // where it stands in degrees (right of -z, up), and how big
varying vec3 d;
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(d_h21(i),d_h21(i+vec2(1,0)),f.x),mix(d_h21(i+vec2(0,1)),d_h21(i+vec2(1,1)),f.x),f.y);}
float fb(vec2 p){return vn(p)*.5+vn(p*2.1+3.)*.27+vn(p*4.3+9.)*.15+vn(p*9.+1.)*.08;}
void vertex(){d=VERTEX;POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*VERTEX,1.);}
void fragment(){vec3 r=normalize(d);vec2 a=vec2(atan(r.x,-r.z),asin(r.y))*57.3;a=(floor(a*4.6)+.5)/4.6;vec2 m=(a-moon.xy)/moon.z;float l=length(m*vec2(1.,1.05));
	float c=fb(a*vec2(.055,.13)+vec2(d_time*.006,3.)),c2=fb(a*vec2(.10,.24)-vec2(d_time*.011,7.));
	float v=.03+1.25*exp(-l*.095)+.8*exp(-l*.30);v*=mix(.42,1.28,smoothstep(.34,.70,c));v*=mix(.55,1.,smoothstep(.30,.55,c2));
	vec3 o=mix(vec3(.10,.19,.34),vec3(.50,.76,.98),clamp(v*1.1,0.,1.))*v*1.9;
	if(l<2.9){float s=fb(m*.6+5.);o=mix(o,vec3(3.2,3.9,4.1)*(s>.53?.62:1.),smoothstep(.72,.45,c2)*.75+.25);}
	float h=1.5+3.*fb(vec2(a.x*.12,1.))+1.2*vn(vec2(a.x*1.3,2.));float t=abs(a.x+7.2),tw=t<1.7+max(6.-a.y,0.)*.06?14.2+sin(a.x*3.)*1.4-abs(a.x+6.4)*1.3:0.;h=max(h,tw);t=abs(a.x+2.9);if(t<.8)h=max(h,9.5-t*1.5);
	if(a.y<h){bool eye=abs(a.x+7.2)<.35&&abs(a.y-10.4)<1.1;if(!eye)o*=vec3(.12,.15,.2)*(1.+max(4.-a.y,0.)*.3);}
	ALBEDO=d_put(o);}
