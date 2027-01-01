shader_type spatial;render_mode unshaded;
// one flat square of 25 x 25 m per chunk, lifted here by the height picture: the ground costs the script nothing
#include "res://picture/light.gdshaderinc"
uniform vec3 soil[9];uniform vec3 path;varying vec3 w;
float h2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
#define H(o) fract(sin(dot(i+o,vec2(12.9,78.2)))*437.5)
	return mix(mix(H(vec2(0.)),H(vec2(1.,0.)),f.x),mix(H(vec2(0.,1.)),H(vec2(1.)),f.x),f.y);}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;w.y=land(w.xz);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec2 e=vec2(1.,0.);vec3 n=normalize(vec3(land(w.xz-e)-land(w.xz+e),2.,land(w.xz-e.yx)-land(w.xz+e.yx)));float a=h2(w.xz*.16),b=h2(w.xz*.9+7.);vec4 s=textureLod(g_soil,(w.xz+HALF)/SIDE,0.);s.rgb/=max(s.r+s.g+s.b,.001);
	float q=(a*.7+b*.3+w.y*.13)*6.,f=fract(q),u=fwidth(q)*1.2;f=mix(f*(1.-smoothstep(1.-u,1.,f)),.5,clamp(u*1.5-.2,0.,1.));float t=clamp(floor(q)/5.+.12*f,0.,1.);vec3 c=vec3(0.);
	for(int i=0;i<3;i++)c+=mix(mix(soil[i*3],soil[i*3+1],smoothstep(.15,.6,t)),soil[i*3+2],smoothstep(.7,1.15,t))*s[i];
	c*=.84+.30*f;float e_=smoothstep(.42,.66,s.a+(b-.5)*.35);c=mix(c*(1.-.3*smoothstep(.1,.4,s.a)*(1.-e_)),mix(c*1.25,path*(.86+.2*b),.62),e_*.92);c=mix(vec3(.80,.66,.44)*(.85+.2*b),c,smoothstep(.25,.75,w.y+(b-.5)*.25));c=mix(c,vec3(.30,.27,.34),smoothstep(.72,.58,n.y));
	c*=1.-.35*g_wet;c=mix(c,vec3(.78,.84,.95),g_snow*smoothstep(.6,.9,n.y+.15*b)*smoothstep(.2,.6,w.y));
	vec3 v=normalize(g_eye-w);ALBEDO=put(air(lit(w,n,v,c,.18*(1.-e_),.95,.12+.5*g_wet,1.),w));}
