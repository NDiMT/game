shader_type spatial;render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
// a cut shadow: tinted silk, clear, brighter in its folds, with a warm hem. UV2 = what moves, distance to the edge. Custom x: 0 hangs, 1 flaps, 2 lies on the grass and wags
#include "res://shade/light.gdshaderinc"
varying vec3 w;varying vec3 c;varying vec2 k;varying vec3 f;
void vertex(){vec3 p=VERTEX;float t=g_time,i=INSTANCE_CUSTOM.x;float fold=0.;
	if(i<1.5){float b=-p.y;fold=sin(p.x*8.+t*1.6+sin(p.y*3.+t)*.9);p.z+=(fold*.045+.16*sin(t*1.1+p.x*1.3))*b;if(i>.5){float a=sin(t*5.2)*.5+.25;p.y+=UV2.x*a*.42;p.z+=UV2.x*(.25-.35*a);}}
	else{float a=sin(t*9.)*UV2.x;p.x+=a*.13;p.y+=-a*.05;fold=sin(p.x*5.+p.y*3.+t*1.3);p.z+=fold*.012;}
	w=(MODEL_MATRIX*vec4(p,1.)).xyz;c=COLOR.rgb*COLOR.rgb;k=vec2(UV2.y,i);f=vec3(fold,VERTEX.xy);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){float d=k.x,q=fwidth(d)+1e-4,g;vec3 l=g_lamp.xyz-w;float r=length(l);vec3 C=ramp(r/48.,0.)*g_lamp.w;C=mix(C,vec3(dot(C,vec3(.45,.4,.15))),.42);vec3 v=normalize(g_eye-w);float s=k.y>1.5?1.:shade(w,vec3(0.),g);
	vec3 a=c*1.45+.008;float h=.5+.5*f.x;h=mix(h*h*h,h,.25);float b=pow(max(dot(-v,l/r),0.),2.);vec3 up=ramp(r/48.,1.);
	vec3 o=a*C*(k.y>1.5?.9:(.5+1.7*b)*(.55+1.5*h))*s+a*up*(1.3+.5*h)+a*.06*(1.+h)*(1.+g_night*3.);
	vec3 u=g_fire.xyz-w;float z=dot(u,u);o+=a*vec3(1.,.55,.3)*g_fire.w/(1.+z*.3)*.7;
	float m=smoothstep(.006,.006+q,d)*(1.-smoothstep(.024,.024+q,d)),m2=exp(-max(d-.03,0.)*16.);vec3 hem=vec3(1.,.72,.34)*(.85+.2*sin(g_time*2.+f.y*5.));
	o=mix(o,hem*1.35,m)+hem*m2*.13;ALBEDO=put(air(o,w));ALPHA=smoothstep(0.,q,d)*max(mix(k.y>1.5?.86:.74,.92,h*.5),m);}
