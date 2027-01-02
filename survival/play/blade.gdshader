shader_type spatial;render_mode unshaded,cull_disabled,blend_add,depth_draw_never,shadows_disabled,fog_disabled;
// the swoosh of a blade (play/show.gd): a ribbon; its colour and how much of it there is stand in the corners
varying vec4 c;
void vertex(){c=COLOR;}
void fragment(){float k=c.a*c.a;ALBEDO=c.rgb*(1.+k)*k*1.15;ALPHA=1.;}
