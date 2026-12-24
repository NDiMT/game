// The sea: a block of water cut square, so its height is seen at a glance. Through its cut sides and through its top she is seen as she is,
// alive, only softer, and lost in its colour little by little toward the deep. One white line where it meets her, one along its edge.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear; uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 t_far = vec3(0.545, 0.835, 0.82); uniform vec3 t_near = vec3(0.25, 0.745, 0.78); uniform vec3 d_1 = vec3(0.045, 0.69, 0.735); uniform vec3 d_2 = vec3(0.075, 0.585, 0.665); uniform vec3 d_3 = vec3(0.145, 0.40, 0.585);
uniform float half_w = 6.4; uniform vec2 sun = vec2(0.5, 0.17); uniform float px_u = 0.02; uniform float clear_k = 0.0; uniform vec4 ring = vec4(0.0, 0.0, -1.0, 0.0);
varying vec3 wp; varying float side;
void vertex() { side = step(NORMAL.y, 0.5); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; if (VERTEX.y > -0.001) wp.y = level(wp.xz); VERTEX = wp - MODEL_MATRIX[3].xyz; NORMAL = vec3(0.0, 1.0, 0.0); }
void fragment() {
	vec2 u0 = SCREEN_UV, px = 1.0 / VIEWPORT_SIZE; mat4 M = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX; float T = now;
	#define UNDER(u) (M * vec4((u) * 2.0 - 1.0, textureLod(dep_t, (u), 0.0).r * 2.0 - 1.0, 1.0)).xyz
	float lt = level(wp.xz), dn = lt - wp.y, nz = clamp(((wp.x + wp.z) / half_w + 2.0) * 0.25, 0.0, 1.0);
	vec3 deep = mix(mix(d_1, d_2, smoothstep(0.0, 4.5, dn)), d_3, smoothstep(2.5, 10.5, dn)); vec3 top = mix(t_far, t_near, smoothstep(0.05, 0.95, nz)); top = mix(top, vec3(1.0, 0.90, 0.80), 0.42 * exp(-pow((u0.x - sun.x) / 0.20, 2.0)) * (1.0 - smoothstep(0.0, 0.62, nz)));                 // the sun's own light lies on the far water
	float xs = (wp.x - wp.z) * 0.7071, ry = n2(vec2((xs + dn * 0.36) * 0.85 + T * 0.05, 3.0)) * 0.6 + n2(vec2((xs + dn * 0.36) * 2.1 - T * 0.08, 9.0)) * 0.4; float shaft = smoothstep(0.50, 0.86, ry) * exp(-dn * 0.16) * smoothstep(0.0, 0.8, dn); deep += vec3(0.16, 0.24, 0.20) * shaft;      // light falls slanting into the deep
	vec3 w = mix(top, deep, side);
	vec3 h = UNDER(u0); float dep = level(h.xz) - h.y; bool on = h.y > -11.0; 
	// she, soft: looks taken round about in a turning spiral
	float a0 = an(FRAGCOORD.xy) * 6.2831853, a = 0.0, sw = 0.0; vec3 c = vec3(0.0); float d0 = on ? max(dep, 0.0) : 3.0, e = (0.012 + 0.030 * min(d0, 8.0) * (1.0 - 0.9 * clear_k)) / px_u;
	for (int i = 0; i < 13; i++) { float rr = sqrt((float(i) + 0.15) / 13.0); vec2 u = u0 + vec2(cos(a0), sin(a0)) * rr * e * px; a0 += 2.3999632; vec3 q = UNDER(u); float d = level(q.xz) - q.y; sw += 1.0; if (q.y < -11.0 || d < -0.03) continue; float f = clamp(1.0 - d / 16.5, 0.0, 1.0); f = f * f * (3.0 - 2.0 * f); c += textureLod(scr, u, 0.0).rgb * f; a += f; }
	if (a > 0.0) {
		vec3 b = c / a; float k = a / sw; float path = length(h - wp), v = mix(0.90 - 0.22 * smoothstep(0.0, 5.0, path), 0.97, max(side, clear_k)) * k;
		b = mix(b, b * vec3(0.60, 0.42, 0.62) + vec3(0.03, 0.04, 0.20), smoothstep(0.5, 8.5, d0) * (1.0 - 0.45 * clear_k)); w = mix(w, b, clamp(v, 0.0, 1.0));      // (red goes to wine, then to the blue: straight to it, it would go grey)
	}
	float open = 1.0 - clamp(a / max(sw, 1.0), 0.0, 1.0);
	if (side < 0.5) {
		float l = n2(vec2((wp.x - wp.z) * 0.42 + T * 0.05, (wp.x + wp.z) * 2.1 + 0.8 * sin((wp.x - wp.z) * 0.7 + T * 0.2))); w = mix(w, vec3(0.93, 1.0, 0.99), smoothstep(0.87, 0.92, l) * 0.30 * open);
		if (on && dep > -0.05) { float s = clamp(length(vec2(dFdx(h.y), dFdy(h.y))) / px_u, 0.09, 1.3), di = max(dep, 0.0) / s, wv = 0.035 * sin(wp.x * 3.1 + T) + 0.03 * sin(wp.z * 2.3 - T * 0.8); w = mix(w, vec3(0.93, 0.985, 1.0), 0.92 * (1.0 - smoothstep(0.055 + wv * 0.6, 0.085 + wv * 0.6, di))); }
		if (ring.z >= 0.0) { float r = length(wp.xz - ring.xy), o = 0.0; for (int i = 0; i < 3; i++) { float q = ring.z * 2.4 - float(i) * 0.8; o += (1.0 - smoothstep(0.02, 0.05, abs(r - q))) * step(0.0, q) * exp(-q * 0.55); } w = mix(w, vec3(1.0), clamp(o, 0.0, 0.7)); }
	}
	float ed = side > 0.5 ? dn : min(half_w - wp.x, half_w - wp.z) * 0.5; w = mix(w, vec3(0.90, 0.985, 1.0), 0.92 * (1.0 - smoothstep(0.045, 0.045 + 1.6 * px_u, ed)));
	if (side > 0.5) for (int i = 0; i < 1; i++) { float fi = float(i), sc = 1.15; vec2 q = vec2(xs, wp.y - T * (0.22 + 0.10 * fi)) * sc, id = floor(q), f = fract(q) - 0.5; float r1 = textureLod(noise_t, (id + 0.5 + fi * 37.0) / 256.0, 0.0).r, r2 = textureLod(noise_t, (id + 90.5 + fi * 11.0) / 256.0, 0.0).r; if (r1 > 0.86) { float r = length(f - vec2(sin(T * 0.8 + r2 * 20.0) * 0.12, (r2 - 0.5) * 0.5)) / sc; w += vec3(0.30, 0.36, 0.34) * (1.0 - smoothstep(0.012 + 0.03 * r2, 0.012 + 0.03 * r2 + 1.5 * px_u, r)) * smoothstep(0.1, 1.5, dn) * exp(-dn * 0.12); } }      // a few bubbles
	w += (an(FRAGCOORD.xy + 7.0) - 0.5) / 255.0; ALBEDO = w;
}
