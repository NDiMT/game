shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
// Old Tide: for one breath there is water where there is none. The net (folk/rites.gd wave_mesh): x across 0..1, z round 0..1. INSTANCE_CUSTOM: x seconds since it came, y how far it goes (m)
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying vec4 k;
float hi(float r,float f,float a){float c=r-f;return exp(-c*c*(c>0.?2.6:.55))*(1.+.16*sin(a*9.+f*2.)+.10*sin(a*23.-f*3.));}
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;float t=INSTANCE_CUSTOM.x,R=INSTANCE_CUSTOM.y,a=VERTEX.z*6.2831853,g=1.-pow(1.-clamp(t/1.1,0.,1.),2.2),f=.2+g*R,r=VERTEX.x*(f+1.1),z=smoothstep(2.5,1.1,t),H=2.5*smoothstep(0.,.25,t)*pow(max(0.,1.-t/1.9),.6)+.02;
	vec2 d=vec2(cos(a),sin(a));float h=hi(r,f,a)*H+.22*z+.06*sin(r*5.-t*12.)*z,e=(hi(r+.1,f,a)-h/max(H,.01)*1.+.10*z/max(H,.01))*H*10.;vec2 q=o.xz+d*r;w=vec3(q.x,land(q)+h,q.y);
	float s=(hi(r+.06,f,a)-hi(r-.06,f,a))*H/.12;n=normalize(vec3(-d.x*s,1.,-d.y*s));k=vec4(r/max(f,.01),h/max(H,.05),z*smoothstep(0.,.1,t),a);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 m=normalize(n),v=normalize(g_eye-w);if(dot(m,v)<0.)m=-m;float fr=pow(1.-clamp(dot(m,v),0.,1.),3.),foam=smoothstep(.60,.98,k.y+.10*sin(w.x*7.+w.z*4.)*sin(w.z*9.-g_time*3.));
	vec3 deep=vec3(.015,.17,.27),shal=vec3(.06,.46,.52),c=mix(deep,shal,k.y)*(g_sunc*.55+g_sky*1.0+.10)+g_sky*fr*.9;vec3 h=normalize(g_sun+v);c+=g_sunc*pow(max(dot(m,h),0.),90.)*1.4;c=mix(c,vec3(.86,.94,.92)*(g_sunc*.6+g_sky*.9+.08),foam*.85);
	ALBEDO=put(air(c,w));ALPHA=clamp((.80+.20*fr+.5*foam)*k.z*smoothstep(1.08,.98,k.x*.97),0.,.96);}
