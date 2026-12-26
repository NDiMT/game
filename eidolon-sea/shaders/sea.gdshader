// The sea: one still sheet of water that fills the picture and melts into the pale air far behind her, with no end to be seen. Under it she is seen as she
// is, alive, only softer, and lost in its colour little by little toward the deep, through rose and mauve. One soft white line where it meets her, and a
// glow of paler water about her there.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear; uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2; uniform float px_u = 0.02; uniform float clear_k = 0.0; uniform vec4 ring = vec4(0.0, 0.0, -1.0, 0.0);
uniform vec4 body = vec4(-0.78, -0.07, 2.4, 0.0);                             // where she stands and how wide she is at the water
uniform vec4 lostp = vec4(0.0);                                              // Ione lost in it: where, and how far gone
uniform vec3 hand_l = vec3(0.0, -99.0, 0.0); uniform vec3 hand_r = vec3(0.0, -99.0, 0.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wp.y = mix(level(wp.xz), sea, smoothstep(9.0, 16.0, length(wp.xz))) + 1.6 * px_u; VERTEX = wp - MODEL_MATRIX[3].xyz; NORMAL = vec3(0.0, 1.0, 0.0); }
float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float hand(vec3 h, vec2 p) { return length(p - h.xz) - 0.55 + (h.y > sea ? 1.6 : 4.0) * max(abs(h.y - sea) - 0.42, 0.0); }
float soft(float r) { return 1.0 - smoothstep(0.65, 1.1, r); }                // a look's weight, by how far out it is
void fragment() {
	vec2 u0 = SCREEN_UV, px = 1.0 / VIEWPORT_SIZE; mat4 M = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX; float T = now;
	#define UNDER(u) (M * vec4((u) * 2.0 - 1.0, textureLod(dep_t, (u), 0.0).r * 2.0 - 1.0, 1.0)).xyz
	float x = (wp.x - wp.z) * 0.70711, v = (wp.x + wp.z) * 0.70711, foot = (sea + 9.8) * 1.74;      // x along the screen, v toward the eye; at v = foot the look goes down to her foot
	// she, under it: soft, looks taken round about in a spiral (only where something of her can be)
	vec3 h = UNDER(u0), b = vec3(0.0); float dep = level(h.xz) - h.y, k = 0.0; bool on = h.y > -11.0 && dep > -4.0 * px_u;
	float lw = lostp.w * (1.0 - smoothstep(0.6, 1.0, length(vec2(x - (lostp.x - lostp.z) * 0.70711, (v - (lostp.x + lostp.z) * 0.70711 - (sea - lostp.y) * 1.74) * 0.5))));
	vec2 gd = vec2(dFdx(dep), dFdy(dep)) / px_u, od = fract(FRAGCOORD.xy * 0.5) * 2.0 - 0.5; float gr = length(gd), e = 0.0, four = 0.0; vec4 she = vec4(0.0);
	if (abs(x + 0.4) < 4.8 && v > -5.2 && v < 4.4 + foot) {
		float wide = 0.030 * (1.0 - 0.85 * clear_k), d0 = on ? max(dep, 0.0) : max((v + 1.0) * 0.577, 0.02), thin = 1.35 * px_u, into = on ? -0.9 : 0.9, lo = min(-5.0, sea - 0.6), dm = dep < 0.02 ? -5.0 * px_u : 0.0, a = 0.0, st = 0.0, sw = 0.0;
		e = max(0.012 + wide * min(d0, 8.0) + 0.10 * lw, thin); four = smoothstep(5.0, 6.5, e / px_u); float n = floor(od.x + 0.5) + 2.0 * floor(od.y + 0.5), s4 = smoothstep(6.0, 9.0, e / px_u), a0 = 0.7 + n * 1.76 * s4;      // where she is truly soft, four neighbours share their looks: each takes its own quarter of the spiral
		for (int i = 0; i < 13; i++) {
			float rr = sqrt((float(i) + mix(0.4, 0.25 * n + 0.125, s4)) / 13.0) * e, te = soft(rr / e); vec2 di = vec2(cos(a0), sin(a0)) * px, u = u0 + di * rr / px_u; a0 += 2.3999632; vec3 q = UNDER(u); float d = level(q.xz) - q.y;
			if (q.y < -11.0) { sw += te; continue; } if (d < dm) { if (!on) sw += te; continue; }
			float own = max(0.012 + wide * clamp(d, 0.0, 8.0) + 0.10 * lw, thin), t = soft(rr / own), f = (1.0 - smoothstep(0.0, mix(17.0, 30.0, clear_k), d)) * smoothstep(-9.95, lo, q.y) * (1.0 - lostp.w * (1.0 - smoothstep(0.70, 0.80, distance(q, lostp.xyz))));
			if (on) sw += t; else { t *= clamp(e * e / (own * own), 1.0, 3.0); sw += te; }            // beside her each look counts as far as she herself is soft there
			st += t; f *= t; a += f; b += mix(vec3(0.555, 0.085, 0.10), textureLod(scr, u + di * into, 0.0).rgb, smoothstep(0.20, 0.32, distance(q, vec3(-0.47, 0.28, 1.47)))) * f; }      // (a pale fleck in her robe's picture, under her sleeve, is laid over; the colour is taken a pixel further in on her, where her outline has none of the air's in it)
		if (a > 0.0) { b /= a; k = min(1.25 * st / sw, 1.0) * a / st; b = mix(b, b * 0.50 + vec3(0.54, 0.27, 0.53), smoothstep(0.0, 0.80, 1.0 - a / st) * (1.0 - 0.6 * clear_k)); she = vec4(b * k, k); }      // (red goes to rose and mauve, as light as the water: straight to it, it would go grey, or dark)
	}
	vec4 all = she + dFdx(she) * (0.5 - step(0.5, od.x)); all += dFdy(all) * (0.5 - step(0.5, od.y)); she = clamp(mix(she, all, four), 0.0, 1.0); k = she.a * smoothstep(0.0, 0.03, she.a); b = min(she.rgb / max(she.a, 0.004), vec3(1.0));      // (a browser may take these differences roughly, one for the four: never let that go under nothing or over white)
	float open = 1.0 - smoothstep(0.0, 0.35, k);                                // where she is not: no light of the water lies over her
	float hz = haze(x), y = v - 0.5 * hz;
	// its colour: pale far off, sea-green about her, a deep calm blue toward the eye
	vec3 w = mix(vec3(0.755, 0.91, 0.89), vec3(0.43, 0.795, 0.805), smoothstep(-15.0, 1.0, y)); w = mix(w, vec3(0.235, 0.68, 0.75), smoothstep(-3.0, 13.0, y)); w = mix(w, vec3(0.245, 0.575, 0.735), smoothstep(5.0, 36.0, y));
	float sx = (u0.x - sun.x) * VIEWPORT_SIZE.x * px_u; w = mix(w, vec3(1.0, 0.925, 0.82), 0.45 * exp(-sx * sx / 10.0) * smoothstep(1.0, -8.0, v));      // the sun's light lies on the far water
	// wide slow shafts of light, down at both sides of her
	float fan = (x + 0.4) / (10.0 + max(v, 0.0) * 0.5) + 0.02 * sin(T * 0.09 + x * 0.1); vec4 sf = (vec4(fan) - vec4(-0.29, 0.25, 0.62, -0.75)) / vec4(0.085, 0.065, 0.12, 0.13); sf = exp(-sf * sf);
	w += vec3(0.036, 0.048, 0.036) * (dot(sf, vec4(1.0, 0.9, 0.8, 0.7)) + 0.15 * sin(T * 0.13) * (sf.x - sf.y)) * smoothstep(2.0, 5.0, abs(x + 0.4)) * smoothstep(0.0, 16.0, v) * (1.0 - 0.5 * smoothstep(20.0, 40.0, v)) * open;
	// paler water about her: one soft glow that goes with the line where the water meets her, and two thin ripples going slowly out from it
	float rb = length(wp.xz - body.xy) - body.z, rh = min(hand(hand_l, wp.xz), hand(hand_r, wp.xz)), wob = 0.20 * sin(wp.x * 0.8 + T * 0.35) + 0.17 * sin(wp.z * 0.95 - T * 0.3 + 1.0), r = max(smin(rb, rh + 0.4, 2.4) + wob + 0.2, 0.0), o = 0.0;
	for (int i = 0; i < 2; i++) { float p = fract(T * 0.04 + 0.35 + 0.5 * float(i)), s = sin(x * 1.7 + 2.4 * float(i) + 0.9 * sin(v * 0.9 + T * 0.1)) + 0.6 * sin(v * 2.1 - x * 0.7 + 4.0 * float(i)); o += (1.0 - smoothstep(0.02, 0.13, abs(r - 0.3 - 3.2 * p))) * smoothstep(0.0, 0.45, p) * (1.0 - p) * smoothstep(-0.4, 1.1, s); }
	w = mix(w, vec3(0.86, 0.975, 0.945), (0.50 * exp(-r * r / 2.6) + 0.22 * o) * open);
	// a few long faint lights on the farther water, never before her nor at the picture's foot
	float row = floor(v / 3.7), h0 = textureLod(noise_t, vec2(row * 7.0 + 0.5, 60.5) / 256.0, 0.0).r, q0 = (x + T * (0.05 + 0.05 * h0)) / 10.0 + h0 * 7.0, id = floor(q0), h1 = textureLod(noise_t, vec2(id * 5.0 + 0.5, row * 11.0 + 0.5) / 256.0, 0.0).r, h2 = fract(h1 * 13.7), h3 = fract(h1 * 41.3), h4 = fract(h1 * 97.1);
	float len = mix(1.3, 3.4, h2), la = (q0 - id - 0.5) * 10.0 - (h3 - 0.5) * 2.0 * (5.0 - len), lb = (v / 3.7 - row - 0.5) * 3.7 - (h4 - 0.5) * 2.7; la /= len; la = max(1.0 - la * la, 0.0);
	w = mix(w, vec3(0.93, 1.0, 0.98), 0.17 * la * (1.0 - smoothstep(0.0, 0.05 + 0.15 * la, abs(lb - 0.14 * sin(x * 0.7 + T * 0.25)))) * smoothstep(0.45, 0.75, h1) * smoothstep(0.3, 1.6, abs(x + 0.4) - mix(body.z, 4.6, clamp(v / foot, 0.0, 1.0))) * smoothstep(0.4, 1.4, rh) * (1.0 - smoothstep(0.52, 0.64, u0.y)) * open);
	w = mix(w, b, k * 0.98);
	if (on && dep < 0.12 && distance(h, UNDER(u0 + vec2(0.0, 0.045 / px_u * px.y))) < 0.45) w = mix(w, vec3(0.96, 0.995, 1.0), 0.95 * (1.0 - clear_k) * smoothstep(0.10, 0.35, gr) * smoothstep(0.55, 0.90, k) * (1.0 - smoothstep(min(0.028, 1.9 * px_u), min(0.028, 1.9 * px_u) + 2.0 * px_u, max(length(h.xz - wp.xz) * 0.5, abs(dep) / max(gr, 0.05)) + 0.012 * sin(wp.x * 3.1 + T) + 0.010 * sin(wp.z * 2.3 - T * 0.8))));      // (as wide on a level place as on a wall: its breadth is measured on the screen; none where only a hair of her is under, as below her fingers)
	if (ring.z >= 0.0) { float rr = length(wp.xz - ring.xy), s = 0.0; for (int i = 0; i < 3; i++) { float q = ring.z * 2.4 - float(i) * 0.9; s += (1.0 - smoothstep(0.03, 0.16, abs(rr - q))) * step(0.0, q) * exp(-q * 0.5); } w = mix(w, vec3(1.0), clamp(s, 0.0, 0.6) * (1.0 - k)); }
	float far = clamp((-v - 0.5 + hz) / 20.0, 0.0, 1.0); far = far * far * (3.0 - 2.0 * far);
	vec2 sd = (u0 - sun) * vec2(1.0, VIEWPORT_SIZE.y * px.x) / sun_r; float se = 1.2 * px.x / sun_r;
	ALBEDO = w + (an(FRAGCOORD.xy + 7.0) - 0.5) / 255.0; ALPHA = 1.0 - mix(far, 1.0, 0.7 * (1.0 - smoothstep(1.0 - se, 1.0 + se, length(sd))) * (1.0 - smoothstep(-1.15, 0.45, sd.y)));      // (the sun is seen through the far mist)
}
