// Water lilies: they lie IN the water: a leaf's rim at its very line, here a hair under it and taking its tint, there curled up a little; where each floats at every height of the sea is made ready (tools/rocks.py). What is under and round them on the water: lily_touch.gdshader
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_always;
#include "res://shaders/common.gdshaderinc"
#define LILY
#include "res://shaders/round.gdshaderinc"
varying vec4 k; varying vec3 wn; varying vec4 q; varying float r; varying flat vec3 mc;               // q: its place on the leaf (its notch toward +x), how high over the water, how much of it is there
void vertex() { wn = NORMAL; k = COLOR; r = UV.y; q.xy = VERTEX.xz / UV.y; float h, al; vec3 z = vec3(0.0); vec3 spot_ = float_on(vec3(0.0), int(UV.x + 0.5), h, al, z); VERTEX = float_on(VERTEX, int(UV.x + 0.5), h, al, wn); q.zw = vec2(h, al); vec4 c = PROJECTION_MATRIX * VIEW_MATRIX * vec4(spot_, 1.0); mc = vec3(c.xy / c.w * 0.5 + 0.5, UV.y); }
void fragment() {
	OPEN_WATER
	vec3 n = normalize(wn), c; float s = n.x * 0.5 + n.y * 0.6 - n.z * 0.3;
	if (k.a < 0.7) {
		float d = length(q.xy), an_ = atan(q.y, q.x), v = abs(fract(an_ * 1.7507 + 0.5) - 0.5) / 1.7507 * d * r; c = leaf(k.rgb);
		c *= 1.0 - 0.085 * (1.0 - smoothstep(0.0, 0.012 + 0.03 * r * (1.0 - d) + px_u, v)) * smoothstep(0.10, 0.25, d) * smoothstep(1.0, 0.75, d) * smoothstep(0.25, 0.6, r);      // its veins, faint, from where the stalk holds it
		c = mix(c, vec3(0.86, 0.60, 0.60), 0.55 * smoothstep(0.035, 0.10, q.z) * step(0.0, 1.0));                  // where its rim curls up, the rose of its underside
		float w = smoothstep(0.004, -0.030, q.z); c = mix(c, vec3(0.17, 0.60, 0.68), 0.72 * w); c = mix(c, vec3(0.90, 1.0, 0.97), 0.50 * exp(-q.z * q.z / (0.00002 + px_u * px_u * 0.05)) * smoothstep(0.80, 0.90, d));      // what of it lies under the water; the thin light line where the water stands on it
	} else c = k.a < 0.9 ? petal(k.rgb) : HEART * k.b;
	c *= mix(vec3(0.82, 0.82, 0.92), vec3(1.03, 1.02, 1.0), smoothstep(-0.3, 0.75, s)); if (k.a > 0.7) c = mix(c, vec3(0.45, 0.78, 0.82), 0.45 * smoothstep(0.035, 0.0, q.z)); ALBEDO = c; ALPHA = q.w * there;
}
