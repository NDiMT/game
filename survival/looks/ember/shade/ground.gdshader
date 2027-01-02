shader_type spatial;render_mode unshaded;
#include "res://shade/light.gdshaderinc"
uniform sampler2D mask:filter_linear,repeat_disable;varying vec3 w;varying vec3 n;
vec3 s(vec3 c){return c*c;}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=NORMAL;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec4 m=texture(mask,UV);if(max(abs(UV.x-.5),abs(UV.y-.5))>.497)m=vec4(0.,.5,0.,.5);float e=smoothstep(.30,.72,m.r+(m.a-.5)*.22);
	vec3 a=mix(s(vec3(.38,.66,.60)),s(vec3(.70,.84,.50)),smoothstep(.25,.8,m.g));a=mix(a,s(vec3(.36,.78,.52)),m.b*.55);
	float q=m.g*7.,f=fract(q),u=fwidth(q)*1.2;f=mix(f*(1.-smoothstep(1.-u,1.,f)),.5,clamp(u*1.5-.2,0.,1.));a*=.74+.50*f;a=mix(a,a*vec3(1.15,.92,1.1),step(.5,fract(floor(q)*.5)));
	vec3 p=mix(s(vec3(.70,.54,.56)),s(vec3(.95,.80,.66)),smoothstep(.55,1.,m.r)*.75+m.a*.25);p=mix(p,s(vec3(.45,.72,.60)),m.b*.5);a=mix(a,p,e);
	float rim=smoothstep(.10,.38,m.r)*(1.-e);a*=1.-.35*rim;                                                                            // the sward's edge has a little height
	vec3 v=normalize(g_eye-w),o=lit(w,normalize(n+vec3((m.g-.5)*.35,0.,(m.a-.5)*.3)),v,a,.30*(1.-e),mix(.62,1.,e)*(1.-.3*rim),.16+.16*e,1.,mix(.80,.34,e),mix(.75,.705,e));
	o+=s(vec3(.30,.95,.72))*m.b*m.b*g_night*.55*(.7+.3*sin(g_time*.7+w.x+w.z));ALBEDO=put(air(o,w));}
