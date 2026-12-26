// A building's own mass (surface 0 of what kit.py makes): see tower.gdshaderinc
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/tower.gdshaderinc"
void fragment() { vec3 c; paint(c, VIEW, FRAGCOORD.xy); ALBEDO = clamp(c, 0.0, 1.0); }
