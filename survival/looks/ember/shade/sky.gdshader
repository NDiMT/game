shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never;
#include "res://shade/light.gdshaderinc"
varying vec3 w;
void vertex(){w=VERTEX;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(VERTEX*200.+g_eye,1.));}
float hill(float a,float k,vec4 q){return q.x+q.y*sin(a*q.z+q.w)+q.y*.45*sin(a*q.z*2.3+q.w*2.)+k;}
void fragment(){vec3 d=normalize(w);float e=d.y/max(length(d.xz),.01),a=atan(d.x,-d.z),q=fwidth(e)*1.2+.0008;vec3 c=skylight(d),h=horizon(d),z=ramp(.5,5.);
	float u=acos(clamp(dot(normalize(d.xz),g_side.xz),-1.,1.))/3.14159265;
	float dark=max(smoothstep(.22,.6,u),g_night)*smoothstep(.06,.14,e);vec2 g=vec2(a*10.,d.y*15.),i=floor(g),o=fract(g)-.5;vec2 r=fract(sin(vec2(dot(i,vec2(127.1,311.7)),dot(i,vec2(269.5,183.3))))*43758.5453);
	float y=length((o-(r-.5)*.6)*vec2(1.,.72)),sz=.018+.05*pow(r.x,6.);c+=vec3(.85,.95,1.)*step(.40,r.y)*(smoothstep(sz+.014,sz,y)*(.5+.9*r.x)+.10*exp(-y*16.)*r.x)*dark*(.85+.15*sin(g_time*1.3+r.x*40.));
	vec3 deep=mix(ramp(u,4.),z,.35);
	for(int k=0;k<3;k++){float f=float(k),t=hill(a,0.,k==0?vec4(.092,.034,2.1,.6):k==1?vec4(.060,.024,2.9,2.4):vec4(.030,.015,4.3,4.1));float m=smoothstep(q,-q,e-t);vec3 b=mix(h,deep,.20+.20*f);b=mix(b,h,smoothstep(.11,.0,t-e)*.0+smoothstep(.0,.085,t-e)*.75);b+=h*.30*smoothstep(.010,.0,t-e)*(1.-g_night*.6)*smoothstep(.45,.05,u);c=mix(c,b,m);}      // flat hills: dark along the top, mist at the foot
	ALBEDO=put(c);}
