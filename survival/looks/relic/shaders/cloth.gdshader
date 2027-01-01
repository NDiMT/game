shader_type spatial;render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "light.gdshaderinc"
// a cut shadow: velvet with a burning hem. custom: which (0 goose 1 key 2 oak 3 dog), phase, 1 = lies on the ground, night glow
uniform sampler2D shapes:filter_linear,repeat_disable;
varying vec3 w_;varying flat vec4 k_;varying vec2 u_;varying float fo;
void vertex(){k_=INSTANCE_CUSTOM;u_=UV;vec3 p=VERTEX;float t=g_time,i=floor(k_.x*4.+.5);float h=1.-UV.y;float hang=k_.z<.5?(1.-h):0.;
	float wv=sin(t*2.2+p.x*2.6+k_.y*7.+p.y*1.7)*.09+sin(t*3.7+p.x*5.+p.y*3.)*.035;if(k_.z<.5)p.z+=wv*hang*1.9+hang*.10;fo=cos(t*2.2+p.x*2.6+k_.y*7.+p.y*1.7)*.5+cos(p.x*11.+p.y*2.+sin(p.y*3.)+k_.y*9.)*.5;
	w_=(MODEL_MATRIX*vec4(p,1.)).xyz;VERTEX=p;}
void fragment(){float i=floor(k_.x*4.+.5);vec2 u=u_;float t=g_time;
	if(i<.5){float w=smoothstep(.45,.10,u.y);u.y+=w*sin(t*7.)*.05*(.5-u.y)*2.;u.x+=w*sin(t*7.+.6)*.03;}                    // the goose still flaps
	if(i>2.5){float w=smoothstep(.76,.95,u.x)*smoothstep(.55,.2,u.y);u.x+=w*sin(t*9.)*.055;u.y+=w*(1.-cos(t*9.))*.01;}       // the tail
	if(u.x<.004||u.x>.996||u.y<.004||u.y>.996)discard;vec4 b=texture(g_brush,u_*vec2(1.1,1.6)+i*.37),b2=texture(g_brush,u_*3.1);
	float d=(textureLod(shapes,vec2((u.x+i)*.25,u.y),0.).r-.5)*48.;d+=(b2.g-.5)*1.1;float al=smoothstep(-.7,.5,d);if(al<.02)discard;
	vec3 deep=i<.5?vec3(.27,.045,.13):i<1.5?vec3(.045,.13,.33):i<2.5?vec3(.20,.045,.24):vec3(.016,.125,.185);vec3 li=i<.5?vec3(.95,.085,.13):i<1.5?vec3(.05,.30,.95):i<2.5?vec3(.62,.085,.50):vec3(.045,.30,.38);
	float dl=length((g_lamp.xyz-w_).xz);vec3 z=zone(dl);float lum=dot(z,vec3(.4,.45,.15));float nap=b.r*.34+b2.g*.22+.10+fo*.34;
	vec3 c=deep*(.34+nap*.55)*(.85+.5*g_night);if(k_.z<.5)c=c*.62+li*lum*(.07+.95*pow(clamp(nap+.10,0.,1.),2.))*mix(vec3(1.),vec3(1.25,.95,.75),.6);else c=c*.85+li*(.02+.16*max(nap,0.)*max(nap,0.))*(.5+lum*.8);
	vec3 f=g_fire.xyz-w_;c+=li*vec3(1.5,.7,.4)*g_fire.w*.5*nap/(1.+dot(f,f)*.35);
	float hw=k_.z>.25?.62:1.;float hem=smoothstep(4.2*hw,1.6*hw,d)*(.65+.5*b2.g);float pw=mix(.35+lum*.75,.50,g_night);c=mix(c,vec3(2.3,.86,.16)*pw,hem*.92);float in_=smoothstep(7.2,6.2,d)*smoothstep(4.8,5.6,d)*step(.5,fract((u_.x+u_.y)*40.));c=mix(c,c*.45,in_*.6);   // stitches along the hem
	ALBEDO=put(air(c,w_));ALPHA=al*(k_.z<.5?mix(.88,.97,hem):mix(.84,.95,hem));}
