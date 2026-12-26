// The stones and ruins round her: over the sea her own pale stone, every face one calm plane, its colour by the way it looks; under it alive: moss on what looks up, jade and coral down the sides, going softly into the deep. They stand near her, never far behind: no haze of the air is needed on them
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
#include "res://shaders/round.gdshaderinc"
#include "res://shaders/light.gdshaderinc"
varying vec3 wp; varying vec3 wn; varying vec4 k; varying vec2 u;               // k: shade, what it is painted, -, 0 stone, 1/3 ruin, 2/3 the floor's steps; u: its number (whole: what lives on it; the rest its own), how far under its own top
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; k = COLOR; u = UV; }
void fragment() {
	float lv = level(wp.xz), dn = max(u.y, 0.0), own = fract(u.x); vec3 n = normalize(wn), c; float s = dot(n.xz, key) * 0.96; s += moon_k * 0.9 * smoothstep(-0.30, -1.0, s); float up = smoothstep(0.22, 0.95, n.y);
	if (wp.y > lv) {
		c = mix(vec3(0.745, 0.61, 0.70), vec3(0.885, 0.73, 0.735), smoothstep(-0.95, 0.15, s)); c = mix(c, vec3(0.985, 0.865, 0.785), smoothstep(0.05, 0.85, s)); c = mix(c, mix(vec3(0.955, 0.85, 0.825), vec3(0.99, 0.91, 0.84), smoothstep(-0.6, 0.6, s)), up);
		c *= mix(vec3(1.0), vec3(0.95, 0.86, 0.91), smoothstep(0.2, 8.0, dn)); c = mix(c * vec3(0.82, 0.72, 0.80), c, smoothstep(0.10, 0.95, k.r)); c *= mix(vec3(1.015, 1.01, 0.975), vec3(0.975, 0.975, 1.025), own); c *= cast(n);
		float by = 1.0 - smoothstep(0.0, 1.5, wp.y - lv); c = mix(c, c * vec3(0.93, 1.02, 1.03), 0.5 * by * (1.0 - 0.8 * smoothstep(0.0, 0.7, wet_y - wp.y)));
		c = wetted(c, n, wp, lv - 0.2 * up, wp.xz, 40.0, 0.0, 0.8);
	} else {
		float dw = lv - wp.y;
		vec3 a = k.a < 0.2 ? mix(vec3(0.45, 0.73, 0.66), vec3(0.34, 0.58, 0.70), smoothstep(0.6, 5.0, dn)) : mix(vec3(0.97, 0.62, 0.48), vec3(0.86, 0.51, 0.52), smoothstep(0.6, 7.0, dn)); a = mix(a, k.g < 0.4 ? vec3(0.96, 0.76, 0.50) : k.g < 0.53 ? vec3(0.90, 0.48, 0.42) : vec3(0.97, 0.80, 0.50), step(0.1, k.g)); if (k.a > 0.5) a = mix(vec3(1.0, 0.95, 0.88), vec3(0.80, 0.72, 0.80), smoothstep(0.02, 0.25, dn));      // (the hall's round floor: pale, its steps' sides in a little shade)
		if (k.a > 0.5 && n.y > 0.9) { float r = length(wp.xz), w = atan(wp.z, wp.x) * 16.0 / TAU + (r < 3.55 ? 0.5 : 0.0), j = min(abs(fract(w) - 0.5) * TAU / 16.0 * r, abs(r - 3.55)); a = mix(a * vec3(1.0, 0.93, 0.86), vec3(0.60, 0.52, 0.62), 1.0 - smoothstep(0.02, 0.085, j)); }      // (paved: its joints turn with the world)
		c = k.a < 0.2 ? mix(a, vec3(0.66, 0.83, 0.60), max(up, 0.75 * smoothstep(0.55, 0.05, dn))) : mix(a, mix(a, vec3(1.0, 0.92, 0.80), 0.35), up);
		c *= mix(vec3(0.80, 0.83, 0.93), vec3(1.02), smoothstep(-0.9, 0.7, s + 0.7 * n.y)); c = mix(c * vec3(0.72, 0.68, 0.78), c, smoothstep(0.1, 0.9, k.r));
		c = mix(c, deep_c(wp, dw), 0.72 * (1.0 - clear_k) * smoothstep(2.5, 13.0, dw)); if (k.a > 0.5) c = mix(c, deep_c(wp, dw + 6.0), 0.75 * smoothstep(-7.62, -8.1, wp.y));      // (it goes on down, softening as she does, before her robe as before the water)
	}
	ALBEDO = c;
}
