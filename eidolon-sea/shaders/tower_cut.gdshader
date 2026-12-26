// What of a building is drawn only under the water, or only over it, and chains (surface 1 of what kit.py makes): see tower.gdshaderinc. Seen from above into a thing cut by the water,
// its far inner side is painted flat, so it reads as solid
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/tower.gdshaderinc"
void fragment() {
	float lv = pool(wp, level(wp.xz)); if (flag == 1 ? wp.y > lv : flag == 2 && wp.y < lv) discard; if (pa.a > 4.5 && pa.a < 5.5 && wp.y > uv.x) discard;
	vec3 c; paint(c, VIEW, FRAGCOORD.xy); if (!FRONT_FACING && flag == 1 && pa.a < 2.5) c = pa.rgb * vec3(0.90, 0.82, 0.88); ALBEDO = clamp(c, 0.0, 1.0);
}
