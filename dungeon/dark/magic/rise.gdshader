shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// Light that stands up along a line on the floor: UV.x metres along it, UV.y 0 at the stone .. 1. kind 0 flames, 1 a still light with motes in it, 2 cold breath, 3 a wave of dust and embers, 4 a thin shock, 5 a still light in the colour `tint`
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform int kind=0;uniform float high=.4;uniform float a=1.;uniform float along=1.;uniform float heat=1.;uniform float seed=0.;uniform vec3 tint=vec3(1.);
varying float D;varying float H;
void vertex(){vec3 p=VERTEX;H=high;p.y*=high;vec4 v=MODELVIEW_MATRIX*vec4(p,1.);D=length(v.xyz);POSITION=PROJECTION_MATRIX*v;}
void fragment(){float s=.0357*exp2(clamp(floor(log2(max(D/274./.0357,1.))+.5),0.,3.));vec2 g=(floor(vec2(UV.x*along,UV.y*H)/s)+.5)*s;float x=g.x+seed*7.,y=g.y/H,t=floor(d_time*14.)/14.,f=0.;vec3 c=vec3(0.);
	if(kind==0){f=1.05-y*1.15-(d_vn(vec2(x*5.,g.y*4.-t*3.))*.75+d_vn(vec2(x*13.,g.y*9.-t*5.))*.45)*(.35+y);f*=heat;c=f>.90?vec3(2.4,1.0,.18):f>.62?vec3(1.3,.32,.04):f>.32?vec3(.50,.085,.014):f>.10?vec3(.15,.020,.006):vec3(0.);}
	else if(kind==1){f=pow(1.-y,2.)*(.5+.5*d_vn(vec2(x*3.,t*.3)))+step(.965,d_h21(floor(vec2(x/s*.5,g.y/s*.5-t*3.))))*.5*(1.-y);f=floor(f*5.+d_h21(g/s)*.5)/5.;c=mix(vec3(.035,.10,.04),vec3(.42,.27,.085),f)*f*.62;}
	else if(kind==5){f=pow(1.-y,1.6)*(.55+.45*d_vn(vec2(x*4.,t*.5)))+step(.975,d_h21(floor(vec2(x/s*.5,g.y/s*.5-t*2.))))*.4*(1.-y);f=floor(f*5.+d_h21(g/s)*.5)/5.;c=tint*f*f*.045;}
	else if(kind==2){f=(1.-y)*(1.1*d_vn(vec2(x*2.5,g.y*2.5-t*.35)));f=floor(max(f-.25,0.)*7.+d_h21(g/s)*.4)/7.;c=vec3(.030,.075,.125)*f*.9;}
	else if(kind==3){f=1.1-y*1.1-(d_vn(vec2(x*2.4,g.y*3.-t*2.))*.8+d_vn(vec2(x*8.,g.y*7.-t*4.))*.5)*(.3+y);f*=heat;c=f>.80?vec3(2.2,.80,.13):f>.50?vec3(.80,.18,.035):f>.20?vec3(.20,.080,.045):f>.05?vec3(.07,.045,.035):vec3(0.);}
	else{f=pow(1.-y,1.5)*(.6+.4*d_vn(vec2(x*9.,t*4.)));f=floor(f*5.+.3)/5.;c=vec3(.22,.62,1.2)*f*heat;}
	c*=a;if(c.r+c.g+c.b<.01)discard;ALBEDO=d_put(c)*.9;ALPHA=kind==0||kind==3?min(1.,a)*.88*step(.05,f):0.;}
