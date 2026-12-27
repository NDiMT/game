shader_type spatial;
// the fire that stands off the Lantern Saint's eye, and the glare when it looks at you
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled,depth_draw_never;
#include "res://dark/surface.gdshaderinc"
uniform vec3 col=vec3(1.,.5,.2);
uniform float power=1.;
uniform float flame=1.;            // how far it stands off
uniform float glare=0.;            // the star, when it aims at whoever looks
uniform float shape=0.;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);MODELVIEW_MATRIX[3].z-=.09*(1.-glare);}                // behind the ball: the pupil stays black
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(d_h21(i),d_h21(i+vec2(1.,0.)),f.x),mix(d_h21(i+vec2(0.,1.)),d_h21(i+vec2(1.,1.)),f.x),f.y);}
void fragment(){vec2 u=(floor(UV*56.)+.5)/56.-.5;u.y=-u.y;float t=floor(d_time*14.)/14.;if(shape>.5)discard;                // 1 = the whole picture, the eye's radius is .155 of it
	float r=length(u),y=u.y+.02;float lick=n2(vec2(u.x*17.,u.y*9.-t*6.))*.62+n2(vec2(u.x*37.+5.,u.y*18.-t*10.))*.38;
	float w=.165+.02*flame,fl=lick*(.55+.45*flame)-abs(u.x)/(w*(1.05-.9*clamp(y*2.2,0.,1.)))*.42-max(y,0.)*(1.55/max(flame,.15))+.33-step(y,-.16)*1.;
	if(y<0.)fl=min(fl,(.19-r)*5.);fl-=step(.17-.22*max(y,0.),abs(u.x));
	float g=glare>0.?max(max(0.,1.-abs(u.y)*70.)*max(0.,1.-abs(u.x)*2.1),max(0.,1.-abs(u.x)*70.)*max(0.,1.-abs(u.y)*3.4))*glare:0.;g=max(g,glare*max(0.,1.-r*4.2));
	float k=max(step(.10,fl)*.45+step(.26,fl)*.35,floor(g*4.+.5)/4.);if(k<=.01)discard;
	ALBEDO=d_put((mix(col*vec3(.75,.36,.32),col*vec3(1.5,1.25,1.1),step(.26,fl))*(1.+g*2.)+vec3(1.)*step(.7,g))*power);ALPHA=min(k,1.);}
