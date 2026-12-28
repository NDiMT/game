shader_type spatial;
// it has heard something: a cold spark that opens like an eye above its head
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled,depth_draw_never;
uniform float age=0.;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){vec2 u=UV*21.-10.5;float o=clamp(age*5.,0.,1.),h=6.*o*(1.-pow(abs(u.x)/10.,2.));float a=abs(u.y);bool line=abs(u.x)<=9.4&&abs(a-h)<.8*(1.-pow(abs(u.x)/10.5,2.))+.15;bool pupil=length(vec2(u.x,a*.55))<=2.2*o;
	if(!line&&!pupil)discard;ALBEDO=pupil?vec3(.93,.95,1.):vec3(.62,.78,.90);}
