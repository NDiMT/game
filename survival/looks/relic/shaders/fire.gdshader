shader_type spatial;render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
#include "light.gdshaderinc"
// kind by custom.x: 0 flame, .5 spark, 1 bank of mist
varying vec2 u_;varying flat vec4 k_;varying vec3 w_;varying float life;
void vertex(){k_=INSTANCE_CUSTOM;u_=UV;vec3 o=MODEL_MATRIX[3].xyz;vec2 s=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));vec3 r=INV_VIEW_MATRIX[0].xyz,up=vec3(0.,1.,0.);life=1.;
	if(k_.w>.5){life=.6+.4*pow(.5+.5*sin(g_time*1.7+k_.y*6.28),3.);up=INV_VIEW_MATRIX[1].xyz;o+=INV_VIEW_MATRIX[2].xyz*.35;s*=.55+.45*life;}
	else if(k_.x>.25&&k_.x<.75){float t=fract(g_time*.16*(.6+k_.y)+k_.z);o+=vec3(sin(k_.y*40.+t*5.)*.5*t+.9*t*t,t*4.6,cos(k_.z*40.+t*4.)*.5*t-.2*t);life=smoothstep(0.,.05,t)*(1.-t);up=INV_VIEW_MATRIX[1].xyz;s*=.55+.45*life;}
	if(k_.x>.75){o.x+=sin(g_time*.06+k_.y*6.)*1.5;}
	w_=o+r*VERTEX.x*s.x+up*VERTEX.y*s.y;VERTEX=(inverse(MODEL_MATRIX)*vec4(w_,1.)).xyz;}
void fragment(){vec2 u=u_;if(k_.x<.25){float y=1.-u.y,x=(u.x-.5)*2.;float t=g_time*1.25+k_.y*7.;vec2 q=vec2(x*.16+k_.y,y*.22-t*.30);float n=texture(g_brush,q).b*.55+texture(g_brush,q*2.1+.3).b*.3+texture(g_brush,vec2(q.y,q.x)*2.6).r*.15;x+=(n-.5)*y*1.7+sin(t*3.+y*4.)*.07*y;
		float w=mix(.62,.0,pow(y,1.25))*(1.-smoothstep(.14,.0,y)*.35);float f=(w-abs(x))/.62+(n-.5)*.95*smoothstep(.1,.9,y)*1.3;float al=smoothstep(.0,.10,f)*smoothstep(0.,.04,y);if(al<.02)discard;
		float h=f*1.35+.32-y*.62;vec3 c=mix(vec3(1.5,.16,.03),vec3(3.2,.85,.11),smoothstep(.12,.48,h));c=mix(c,vec3(5.,2.9,.95),smoothstep(.50,.86,h));ALBEDO=put(c);ALPHA=al*.96;}
	else if(k_.w>.5){vec2 q=abs(u-.5)*2.;float a=(smoothstep(.055,.0,q.x*(.25+q.y))*smoothstep(1.,.1,q.y)+smoothstep(.055,.0,q.y*(.25+q.x))*smoothstep(1.,.1,q.x))*life;ALBEDO=put(vec3(5.,3.9,2.1));ALPHA=clamp(a,0.,1.);}
	else if(k_.x<.75){float d=length(u-.5)*2.;float a=smoothstep(1.,.15,d)*life;ALBEDO=put(vec3(5.,1.9,.45));ALPHA=clamp(a*1.6,0.,1.);}
	else{vec3 v=normalize(w_-g_eye);vec2 q=vec2(u.x*1.3+k_.y*3.+g_time*.006,u.y*.33+k_.y);float n=texture(g_brush,q*.55).b*.7+texture(g_brush,q*1.6+.2).b*.3;float e=(1.-pow(abs(u.x-.5)*2.,2.2))*smoothstep(1.,.62,u.y)*smoothstep(0.,.55,u.y);float a=e*smoothstep(.26,.72,n)*k_.z;
		vec3 c=mist(v)*1.25;c+=vec3(1.,.55,.20)*halo(g_eye,v,distance(w_,g_eye),g_lamp.xyz,1.3)*.22*g_lamp.w*(1.-g_night);ALBEDO=put(c);ALPHA=clamp(a,0.,.92);}}
