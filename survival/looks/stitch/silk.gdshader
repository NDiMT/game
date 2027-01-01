shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_opaque;
#include "inc.gdshaderinc"
// cut shadows (thin silk with a lit hem) and the flames, which are silk too. CUSTOM0.w: 0 cloth, .5 flame, 1 hem. INSTANCE_CUSTOM = flutter, thickness, hem light, wag
varying vec3 pw;varying vec3 nw;varying vec4 x;varying flat vec4 own;
void vertex(){vec3 p=VERTEX;own=INSTANCE_CUSTOM;x=CUSTOM0;float t=s_time;
	if(own.w>0.&&p.x>.5){float k=(p.x-.5)*1.5*sin(t*9.);p.xy+=vec2(-k*.35*abs(k),k*.55)*own.w;}
	vec4 w=MODEL_MATRIX*vec4(p,1.);float q=x.z;
	if(x.w>.3&&x.w<.7){w.x+=(sin(t*7.+w.y*5.+w.z*9.)*.10+sin(t*11.+w.y*8.)*.05)*q*q;w.z+=cos(t*6.+w.y*6.+w.x*7.)*.08*q*q;w.y*=1.+.12*sin(t*8.+w.x*20.)*q;}
	else w.xyz+=(MODEL_MATRIX*vec4(0.,0.,1.,0.)).xyz*(sin(t*4.2+w.x*2.6+w.y*1.7)*.16+sin(t*9.1+w.x*6.+w.y*3.)*.04)*q*own.x+vec3(sin(t*2.1+w.y)*.05*q,0.,0.)*own.x;
	pw=w.xyz;nw=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;POSITION=PROJECTION_MATRIX*VIEW_MATRIX*w;}
float t0(){return s_time;}
vec3 D0(float r){return day(r)*s_lamp.w;}
void fragment(){vec3 g=COLOR.rgb;g=g*g*(g*.305+.695);vec3 v=normalize(s_eye-pw),n=normalize(nw);if(dot(n,v)<0.)n=-n;vec3 L=s_lamp.xyz-pw;float r=length(L.xz);vec3 l=normalize(L);
	if(x.w>.3&&x.w<.7){float h=UV.y,s=1.-abs(UV.x*2.-1.);float w=sin(h*8.-t0()*7.+UV.x*4.)*.08;vec3 c=g*mix(2.9,1.35,smoothstep(.0,.9,h+w));c+=g*vec3(.5,.45,.3)*smoothstep(.2,.9,s)*(1.-h);ALBEDO=bent(c*mix(s_fire.w,1.,.75));ALPHA=smoothstep(.0,.16,s+.02)*.96;}
	else if(x.w>.7){ALBEDO=bent(misty(vec3(.95,.50,.13)*own.z*(.35+.65*clamp(dot(D0(r),vec3(.4)),0.,1.)+.35*(1.-min(s_mood.x,1.))),pw));ALPHA=1.;}
	else{vec4 t=texture(s_cloth,vec3(UV/.55,7.));float fold=dot(n,l);vec3 D=day(r)*s_lamp.w;float k=min(s_mood.x,1.);
		vec3 deep=pow(g,vec3(.90))*vec3(1.0,1.2,1.25);float sh=mix(shade(pw,.5,2.),1.,s_from.w);vec3 c=deep*mix(vec3(dot(D,vec3(.34))),D,.5)*(.30+.45*fold*fold)*sh;
		c+=g*around(r,.8)*1.9+deep*.05*around(r,1.);vec3 F=s_fire.xyz-pw;c+=deep*vec3(1.,.42,.14)*s_fire.w*2.2/(2.+dot(F,F))*(.4+.6*abs(dot(n,normalize(F))));
		c+=deep*pow(1.-abs(dot(n,v)),3.)*(D*.25+around(r,1.))*.9;c*=(.82+.36*t.b)*(1.-.5*own.w);ALBEDO=bent(misty(c,pw));ALPHA=own.y+(1.-own.y)*pow(1.-abs(dot(n,v)),2.)*.6;}}
