shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
void fragment(){ ALBEDO = lin(texture(sky, mr((view.xy + SCREEN_UV * view.zw) / vec2(1536.0, 2752.0))).rgb); }
