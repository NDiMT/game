shader_type spatial;render_mode unshaded,cull_disabled;
#include "light.gdshaderinc"
// painted flats behind the stage: COLOR r = how dark against the mist, a = 0 at the foot, 1 on top
varying vec3 w_;
void vertex(){w_=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){vec3 v=normalize(w_-g_eye);vec3 m=mist(v);float b=texture(g_brush,w_.yx*.06).r-.5;float k=COLOR.r*smoothstep(0.,1.,COLOR.a*1.6+b*.5);vec3 c=mix(m,m*vec3(.36,.40,.54)+vec3(.012,.020,.040),k);float a=toward(v);c+=vec3(1.1,.55,.18)*COLOR.g*smoothstep(.75,1.,a)*.35*(1.-g_night);
	c+=vec3(1.,.55,.20)*halo(g_eye,v,60.,g_lamp.xyz,1.3)*.24*g_lamp.w*(1.-g_night);ALBEDO=put(c);}
