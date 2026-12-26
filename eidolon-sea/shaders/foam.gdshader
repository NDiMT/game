// The foam where the sea meets each stone: a soft band lying on the water round it, found anew at every height of the sea from the stone's own planes (rocks.bin), drawn as sea.gdshader draws hers: a white hem, a paler lace beside it, rings that leave it as the sea moves
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/round.gdshaderinc"
uniform sampler2D plane_t : filter_nearest, repeat_disable; uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest; uniform int planes = 13; uniform float there[24]; uniform bool some = false; uniform float px_u = 0.02;
uniform vec4 rip_t = vec4(-9.0); uniform vec4 rip_k = vec4(0.0); uniform float stir = 0.0; uniform float clear_k = 0.0;      // the same as the sea's
varying vec3 wp; varying vec4 q; varying vec2 ey;                            // q: how far from the stone, the way round, how much it shows, a number of its own
void vertex() {
	vec4 s = texelFetch(plane_t, ivec2(0, INSTANCE_ID), 0); float y = min(sea, s.z - 0.10), show = (1.0 - smoothstep(-0.05, 0.22, sea - s.z)) * (some ? there[INSTANCE_ID] : aside(s.xyz)), a = VERTEX.x, r = 9.0; vec2 d = vec2(cos(a), sin(a)), nn = d;
	if (show > 0.0) for (int i = 1; i < planes; i++) { vec4 p = texelFetch(plane_t, ivec2(i, INSTANCE_ID), 0); float c = dot(p.xy, d); if (c > 0.05) { float g = max(p.w - p.z * y, 0.0) / c; if (g < r) { r = g; nn = p.xy; } } }
	nn = normalize(nn + d * 1.2); wp = vec3(s.x, 0.0, s.y); wp.xz += d * r + nn * VERTEX.y / max(dot(nn, normalize(nn)), 0.5); wp.y = level(wp.xz) + 1.6 * px_u; q = vec4(VERTEX.y, a, show, s.w * 6.2831853);
	ey = vec2(dot(wp.xz, ex), dot(wp.xz, ev)); VERTEX = show > 0.0 ? wp : vec3(0.0, -99.0, 0.0);
}
void fragment() {
	float d = q.x, T = now, th = q.y + q.w; float g = wp.y - (INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(dep_t, SCREEN_UV, 0.0).r * 2.0 - 1.0, 1.0)).y, open = smoothstep(1.5, 5.0, g);      // open: nothing stands close under it
	float sc = abs(sin(wp.x * 2.3 + 0.8 * sin(wp.z * 1.3 + T * 0.23) + T * 0.10) * sin(wp.z * 2.3 + 0.8 * sin(wp.x * 1.1 - T * 0.19) + 1.0)), fw = (0.085 + 0.10 * stir) * mix(0.55 + 1.5 * sqrt(sc), 0.72, 0.6 * (1.0 - open)) * (1.0 + 0.22 * sin(T * 0.8 + th) * (0.6 + 0.4 * sin(T * 0.31 + 2.0 * th))), fe = 0.030 + 0.02 * stir + px_u, fo = fw * 1.7 + 0.09 + 0.06 * sin(wp.x * 1.9 - T * 0.3) * sin(wp.z * 1.3 + 0.9 * sin(wp.x * 0.7) + T * 0.2), up1 = 0.0;
	for (int i = 0; i < 4; i++) { float a = T - rip_t[i] - 0.25 * sin(q.w), R = 0.08 + 0.62 * a - 0.06 * a * a, z = (d + 0.05 * sin(th * 2.0 + T * 0.4) - R) / (0.07 + 0.05 * a); up1 += rip_k[i] * smoothstep(0.0, 0.3, a) * pow(max(1.0 - a / 2.0, 0.0), 1.3) * smoothstep(-1.2, 0.6, sin(th * 2.0 + float(i) * 2.1 + a * 0.3)) * exp(-z * z); }
	float hem = 0.95 * (1.0 - smoothstep(fw - fe, fw + fe, d)), lace = (0.30 + 0.22 * stir) * (1.0 - smoothstep(fo - 0.11, fo + 0.11, d)) * open, rg = min(0.55 * up1, 0.5) * open, deep = 0.30 * exp(-d * d / 0.30) * open * smoothstep(1.15, 0.8, d);
	vec3 c = vec3(0.30, 0.70, 0.77); float a = deep; c = mix(c, vec3(0.90, 1.0, 0.98), max(rg, lace) / max(a + (1.0 - a) * max(rg, lace), 0.001)); a = 1.0 - (1.0 - a) * (1.0 - max(rg, lace)); c = mix(c, vec3(0.97, 1.0, 1.0), hem / max(1.0 - (1.0 - a) * (1.0 - hem), 0.001)); a = 1.0 - (1.0 - a) * (1.0 - hem);
	ALBEDO = c; float g1 = 1.0 - gone(ey.x, ey.y); ALPHA = a * q.z * g1 * g1 * g1 * smoothstep(1.2, 0.85, d) * (1.0 - 0.6 * clear_k);
}
