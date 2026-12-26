// Drops falling from what hangs over the sea while it is still wet (her cuffs, fingers and the heels of her hands, the balcony, her veil's hem), and the small ring where each lands. All by the clock: nothing is kept
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest; uniform vec3 em[10];      // where they fall from
varying vec2 q; varying vec3 at; varying flat vec3 st;                        // st: how much it shows, how wide the ring is, whether it is one
void vertex() {
	int e = INSTANCE_ID / 4; float two = float((INSTANCE_ID / 2) % 2), rg = float(INSTANCE_ID % 2); vec4 h; h.x = textureLod(noise_t, vec2(float(e) * 5.0 + two * 2.0 + 0.5, 91.5) / 256.0, 0.0).r;
	float T = 2.8 + 0.7 * h.x, u = now / T + h.x * 7.0 + 0.5 * two, n = floor(u); u = (u - n) * T; h.y = textureLod(noise_t, (vec2(float(e) * 9.0 + two * 4.0, mod(n, 256.0)) + 0.5) / 256.0, 0.0).r; h.zw = fract(h.y * vec2(9.7, 31.3));
	vec3 p = em[e]; float over = p.y - sea, d = wet_y - sea, w = smoothstep(-2.4, 0.4, sea - p.y + (d + 0.556) * exp(0.45 * u) - 0.556) * smoothstep(0.0, 0.5, d) * smoothstep(0.10, 0.22, over); w = smoothstep(0.75 * h.y, 0.75 * h.y + 0.15, w);      // as wet as its place was when it set out (main.gd: how wet_y sinks)
	float hang = 0.5, t = max(u - hang, 0.0), tl = sqrt(2.0 * max(over, 0.0) / 9.0), age = t - tl; p.xz += (h.zw - 0.5) * 0.10; q = VERTEX.xy; st = vec3(w, 1.0, rg);
	if (rg > 0.5) { float r = 0.07 + 0.40 * (1.0 - exp(-2.4 * max(age, 0.0))); st.x *= step(0.0, age) * pow(clamp(1.0 - age / 1.05, 0.0, 1.0), 1.5) * (0.6 + 0.4 * h.z) * smoothstep(0.0, 0.2, age); st.y = r; p.y = level(p.xz) + 0.03; p += vec3(q.x, 0.0, q.y) * (r + 0.08) * step(0.001, st.x); q *= r + 0.08; }
	else { float s = (0.042 + 0.022 * h.w) * smoothstep(0.0, hang, u) * w * step(age, 0.0), v = 9.0 * t; p.y -= 0.5 * 9.0 * t * t + 0.05 * smoothstep(0.0, hang, u); p += vec3(0.612, 0.5, 0.612) * 0.15 + (vec3(0.7071, 0.0, -0.7071) * q.x + vec3(-0.3536, 0.866, -0.3536) * q.y * (1.25 + 0.05 * v)) * s; }
	at = p; VERTEX = p;
}
#define PLACE(u) (INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4((u) * 2.0 - 1.0, textureLod(dep_t, u, 0.0).r * 2.0 - 1.0, 1.0)).y      // how high what stands there is (open water: far under the sea)
void fragment() {
	if (st.z > 0.5) {
		float a = 0.0; for (int i = 0; i < 4; i++) { vec2 u = SCREEN_UV + vec2(cos(float(i) * 1.571 + 0.6), sin(float(i) * 1.571 + 0.6)) * 0.004 * vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0); a += 0.25 * smoothstep(6.0, 9.0, sea - PLACE(u)); }      // (never over her, under the water)
		float x = (length(q) - st.y) / 0.06; ALBEDO = vec3(0.95, 1.0, 0.995); ALPHA = 0.38 * exp(-x * x) * st.x * a;
	} else {
		float r = length(vec2(q.x / (1.0 - 0.6 * max(q.y, 0.0)), q.y)), k = sea - PLACE(SCREEN_UV); ALBEDO = mix(vec3(0.62, 0.87, 0.90), vec3(1.0), 1.0 - smoothstep(0.1, 0.7, length(q - vec2(0.22, 0.05)))); ALPHA = 0.92 * (1.0 - smoothstep(0.72, 1.0, r)) * step(0.01, st.x) * (1.0 - smoothstep(0.0, 0.3, k) * (1.0 - smoothstep(6.0, 9.0, k)));
	}
}
