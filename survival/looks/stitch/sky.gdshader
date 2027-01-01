shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
#include "inc.gdshaderinc"
varying vec3 d;
void vertex(){d=VERTEX;POSITION=PROJECTION_MATRIX*vec4((VIEW_MATRIX*vec4(VERTEX,0.)).xyz*200.,1.);}
void fragment(){vec3 v=normalize(d);vec3 c=air(v);float az=atan(v.x,-v.z),el=asin(clamp(v.y,-1.,1.));
	vec2 ub=vec2(az*.22+el*.25+s_time*.0008,el*.95);float w=textureLod(s_cloth,vec3(ub,0.),4.).b*.6+textureLod(s_cloth,vec3(ub*2.7+.3,0.),3.5).b*.4+(textureLod(s_cloth,vec3(az*.9+el*.6,el*3.4,0.),1.).b-.5)*.22;float cl=smoothstep(.47,.60,w)*smoothstep(.02,.12,el)*(1.-smoothstep(.35,.8,el));     // carded wool, pulled thin
	vec4 t=texture(s_cloth,vec3(az*9.,el*9.,7.));c*=.94+.12*t.b;c=mix(c,c*1.15+air(vec3(v.x,.0,v.z))*.22,cl*.55);
	float night=1.-smoothstep(.15,1.25,dot(c,vec3(1.4)));vec2 q=vec2(az,el)*15.;vec2 i=floor(q);float h=fract(sin(dot(i,vec2(12.9,78.2)))*43758.5);vec2 f=fract(q)-.5-.28*vec2(sin(h*40.),cos(h*70.));float a=h*6.;f=vec2(f.x*cos(a)-f.y*sin(a),f.x*sin(a)+f.y*cos(a));float s=.05+.075*fract(h*9.);
	float st=(smoothstep(.020,.006,abs(f.x))*smoothstep(s,s*.55,abs(f.y))+smoothstep(.020,.006,abs(f.y))*smoothstep(s,s*.55,abs(f.x)))*step(.52,h);                                 // stars are small crosses of thread
	c+=vec3(1.,.90,.68)*st*(.35+.65*fract(h*23.))*night*1.15*smoothstep(.02,.16,el);ALBEDO=bent(c);}
