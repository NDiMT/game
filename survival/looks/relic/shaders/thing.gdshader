shader_type spatial;render_mode unshaded,cull_disabled;
#include "light.gdshaderinc"
// everything that was carved: COLOR paint, UV occlusion and edge, UV2 gloss and own light; custom: frost, seed, sway, size of the strokes
float spark(vec2 u){vec2 i=floor(u),f=fract(u);vec2 h=fract(sin(vec2(dot(i,vec2(127.1,311.7)),dot(i,vec2(269.5,183.3))))*43758.5);return smoothstep(.17,.02,length(f-.2-.6*h))*step(.72,fract(h.x*57.))*(1.2+1.4*sin(g_time*2.+h.y*40.));}
varying vec3 w_;varying vec3 o_;varying vec4 k_;varying vec3 on_;
void vertex(){k_=INSTANCE_CUSTOM;vec3 o=MODEL_MATRIX[3].xyz;vec3 p=VERTEX;float t=g_time;p.x+=sin(t*1.7+k_.y*9.)*p.y*.02*k_.z;p.z+=sin(t*1.3+k_.y*5.)*p.y*.014*k_.z;
	float f=COLOR.a;p+=vec3(sin(t*2.1+p.x*.9+p.z),0.,cos(t*1.7+p.x*1.3))*f*.16;w_=(MODEL_MATRIX*vec4(p,1.)).xyz;o_=VERTEX;on_=NORMAL;VERTEX=p;NORMAL=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);}
void fragment(){vec3 n=normalize(NORMAL);vec3 wn=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz);
	vec3 fn=normalize(cross(dFdy(w_),dFdx(w_)));if(dot(fn,g_eye-w_)<0.)fn=-fn;if(dot(wn,g_eye-w_)<-.25*length(g_eye-w_))wn=-wn;wn=normalize(mix(wn,fn,.42));
	vec3 a=pow(COLOR.rgb,vec3(2.2));vec3 b=abs(on_);float sc=k_.w;vec2 u=b.x>max(b.y,b.z)?o_.zy:b.y>b.z?o_.xz:o_.xy;u=u.yx*sc;
	vec4 t=texture(g_brush,u*.55),t2=texture(g_brush,u*1.7+.3);float st=t.r*.62+t2.g*.38-.5;
	float ed=UV.y-.5;a*=1.+st*.75+clamp(ed,-.5,.0)*1.5;a=mix(a,a*1.35+vec3(.055,.045,.03),smoothstep(.10,.42,ed)*(.6+t2.g*.8));
	float fr=0.;vec3 L=normalize(g_lamp.xyz-w_);if(k_.x>0.){float cold=smoothstep(.40,.02,dot(wn,normalize(vec3(-.9,.25,-.10)))+st*.40)*k_.x;vec3 bl=vec3(.62,.56,.47)*(.75+st*.9);a=mix(a,mix(a,bl,.72),k_.x*smoothstep(-.1,.45,dot(wn,normalize(vec3(-.9,.25,.05)))));
		float cr=texture(g_brush,u*.9).a;a=mix(a,mix(vec3(.022,.040,.098),vec3(.10,.19,.34),t2.b*t2.b*.40+smoothstep(.22,.0,cr)*.35),cold);fr=cold;}
	float s=shade(w_+wn*.12,FRAGCOORD.xy);
	vec3 c=lit(w_,wn,a,st,mix(.30,1.,UV.x),clamp(UV2.x*(.55+t2.g*.9)+fr*.30,0.,1.),s*mix(.55,1.,UV.x));
	if(fr>.1)c+=vec3(.50,.85,1.3)*spark(u*9.)*fr;
	c+=pow(COLOR.rgb,vec3(2.2))*UV2.y*8.;ALBEDO=put(air(c,w_));}
