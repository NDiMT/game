// the air behind everything: see sky.gdshaderinc. The sun, and the moon, are always whole and clear of the sea (world.gd _far): they go up before it
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2; uniform float px_u = 0.02; uniform float warm = 0.0; uniform float far_v = 0.6; uniform float u_h = 22.6;
#include "res://shaders/sky.gdshaderinc"
void fragment() { ALBEDO = air(SCREEN_UV, VIEWPORT_SIZE) + (an(FRAGCOORD.xy) - 0.5) / 255.0; }
