// The tall stones round her: over the sea pale stone in her own tones, every face one calm plane, its colour by the way it looks; under it alive: moss on what looks up, coral and lilac down its sides. Far behind they go into the air
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
#include "res://shaders/round.gdshaderinc"
uniform float clear_k = 0.0; uniform sampler2D plane_t : filter_nearest, repeat_disable;                  // one row a stone: its middle, its top's height, a number of its own; then its planes (tools/rocks.py)
const float STRATA = 0.045;      // wide soft layers in the stone
uniform float there[24];      // (only a building's set is told: how much of each stone is there, round.gd)
uniform bool some = false; varying vec3 wp; varying vec3 wn; varying vec4 k; varying vec4 st; varying vec2 ey; varying flat float is;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; k = COLOR; st = texelFetch(plane_t, ivec2(0, int(UV.x + 0.5)), 0); ey = vec2(dot(wp.xz, ex), dot(wp.xz, ev)); is = some ? there[int(UV.x + 0.5)] : aside(st.xyz); if (is <= 0.0) VERTEX = vec3(0.0, -99.0, 0.0); }
void fragment() {
	if (is < 1.0) { ivec2 o = ivec2(FRAGCOORD.xy) & ivec2(3); int a = o.x ^ o.y; if (is < (float(((a & 1) << 3) | ((o.x & 1) << 2) | (a & 2) | ((o.x & 2) >> 1)) + 0.5) / 16.0) discard; }
	float lv = level(wp.xz), kind = floor(k.a * 3.0 + 0.5), dn = st.z - wp.y; vec3 n = normalize(wn), c;
	float s = n.x * 0.86 - n.z * 0.42, up = smoothstep(0.22, 0.95, n.y);
	if (wp.y > lv) {
		if (kind < 0.5) {
			c = mix(vec3(0.73, 0.585, 0.68), vec3(0.88, 0.71, 0.715), smoothstep(-0.95, 0.15, s)); c = mix(c, vec3(0.99, 0.855, 0.765), smoothstep(0.05, 0.85, s)); c = mix(c, mix(vec3(0.95, 0.835, 0.82), vec3(0.99, 0.90, 0.82), smoothstep(-0.6, 0.6, s)), up);
			c *= mix(vec3(1.0), vec3(0.945, 0.84, 0.895), smoothstep(0.2, 7.0, dn)); c = mix(c * vec3(0.75, 0.61, 0.70), c, smoothstep(0.25, 0.95, k.r)); c *= mix(vec3(1.02, 1.01, 0.965), vec3(0.965, 0.965, 1.035), fract(st.w)); c *= 1.0 - STRATA * smoothstep(0.35, 0.65, n2(vec2(st.w * 77.0 + 0.10 * (wp.x - wp.z), wp.y * 0.85 + 0.22 * wp.x))) * (1.0 - up) * vec3(0.7, 1.2, 0.8);
		} else c = kind < 1.5 ? vec3(0.50, 0.82, 0.82) : kind < 2.5 ? leaf(k.rgb) : k.r < 0.01 && k.g < 0.01 ? HEART * k.b : petal(k.rgb);
		float by = 1.0 - smoothstep(0.0, 1.5, wp.y - lv); c = mix(c, c * vec3(0.93, 1.02, 1.03), 0.5 * by * (1.0 - 0.8 * smoothstep(0.0, 0.7, wet_y - wp.y)));
		if (kind < 0.5) c = wetted(c, n, wp, lv - 0.2 * up, wp.xz - st.xy, 11.0, 0.9, 0.8);
		float g = 1.0 - gone(ey.x, ey.y); g *= sqrt(g); float bh = smoothstep(-1.0, -6.0, ey.y); if (some) g *= 1.0 - smoothstep(mix(6.5, 0.3, bh), mix(15.0, 3.4, bh), wp.y - lv); c = mix(air(SCREEN_UV, VIEWPORT_SIZE), c, g);
	} else {
		float dw = lv - wp.y - 10.0 * clear_k; if (ey.y < -5.5 || dw > 5.7) discard;      // too deep or too far to be seen through the water: not there, so that nothing of it lies behind her outline
		if (!some && dw > 2.5 && abs(ey.x) < 4.5 && ey.y > 0.0) { vec2 o = mod(floor(FRAGCOORD.xy), 2.0), o2 = mod(floor(FRAGCOORD.xy * 0.5), 2.0); if ((dw - 2.5) / 2.0 > (4.0 * abs(o.x - o.y) + 2.0 * o.y - abs(o.x - o.y) + abs(o2.x - o2.y) + 0.5) / 5.0) discard; }      // deep down before her it is let go little by little, so that she shows through and not a hole in her (the sea's softness hides the grain)
		if (kind < 0.5) {
			float fam = floor(st.w), p = n2(vec2(wp.x - wp.z, wp.y * 0.6 + wp.x * 0.3) * 0.9 + st.w * 40.0), e = dn + 1.1 * (p - 0.5);
			c = mix(vec3(0.42, 0.68, 0.64), vec3(0.30, 0.55, 0.68), smoothstep(0.6, 4.5, dn)); c = mix(c, fam < 1.5 ? vec3(0.90, 0.60, 0.56) : vec3(0.70, 0.60, 0.80), (fam < 0.5 ? 0.0 : 0.75) * smoothstep(0.62, 0.80, p) * smoothstep(3.2, 1.2, dn));      // its sides: sea-green going over into the blue; here and there a small soft field of coral
			c = mix(c, mix(vec3(0.47, 0.73, 0.58), vec3(0.69, 0.83, 0.58), smoothstep(-0.3, 0.7, s)), max(up, 0.8 * smoothstep(0.9, 0.1, e)));      // moss on what looks up, hanging a little over the edge
			c *= mix(vec3(0.82, 0.86, 0.94), vec3(1.0), smoothstep(-0.9, 0.7, s + 0.7 * n.y)); c = mix(c * vec3(0.62, 0.68, 0.78), c, smoothstep(0.2, 0.9, k.r));
		} else c = kind < 1.5 ? vec3(0.45, 0.70, 0.52) : kind < 2.5 ? leaf(k.rgb) : petal(k.rgb);
		c = mix(c, air(SCREEN_UV, VIEWPORT_SIZE), max(smoothstep(-2.0, -5.5, ey.y), smoothstep(0.0, 0.12, gone(ey.x, ey.y + 1.732 * (lv - wp.y)))));
	}
	ALBEDO = c;
}
