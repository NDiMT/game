// The city's stone: on what faces up, pale marble paving in long slabs, wet after the rain (darker and glossy about
// the puddles); on what stands, ashlar in courses, going down into the mist under the hilltop. Lit as the game paints
// its levels: each face's tone from how it meets the sun, a cast shadow that only darkens what faces the sun, haze.
shader_type spatial;
render_mode specular_disabled, cull_back, ambient_light_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec3 c_top : source_color = vec3(0.96, 0.895, 0.82);
uniform vec3 c_lit : source_color = vec3(0.90, 0.815, 0.75);
uniform vec3 c_mid : source_color = vec3(0.77, 0.68, 0.71);
uniform vec3 c_dark : source_color = vec3(0.60, 0.51, 0.58);
uniform vec3 shade_mul : source_color = vec3(0.84, 0.78, 0.90);
uniform vec3 mist_col : source_color = vec3(0.93, 0.85, 0.80);
uniform vec4 puds[8];      // (x, z, radius across, radius along) of each puddle, as large as its water now
uniform float dissolve = 0.0;      // (the door's stone, going into light)
uniform float slab_w = 2.2;
uniform float slab_d = 1.45;
global uniform vec3 sun_dir;
global uniform vec3 haze_col;
global uniform vec3 haze_hi;
global uniform vec2 haze_d;
global uniform float t_game;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment(){
	if (under_mirror(CAMERA_POSITION_WORLD, wp)) discard;
	float glow_edge = 0.0;
	if (dissolve > 0.0) {
		float th = vn3(wp * 2.3) * 0.65 + vn3(wp * 7.0) * 0.35;
		if (th < dissolve * 1.15 - 0.1) discard;
		glow_edge = 1.0 - smoothstep(0.0, 0.12, th - (dissolve * 1.15 - 0.1));
		glow_edge *= step(0.001, dissolve);
	}
	vec3 n = normalize(wn);
	vec3 sd = normalize(sun_dir);
	float l = dot(n, sd); float up = n.y;
	float t = clamp(l * 0.5 + 0.5, 0.0, 1.0);
	vec3 c = mix(c_dark, c_mid, smoothstep(0.12, 0.42, t));
	c = mix(c, c_lit, smoothstep(0.42, 0.7, t));
	c = mix(c, c_top, smoothstep(0.55, 0.92, up) * smoothstep(0.35, 0.7, t));
	float wet = 0.0; float sheen = 0.0;
	if (up > 0.7) {
		// the paving: rows across her way, each slab its own length and tone
		float row = floor(wp.z / slab_d);
		float off = h2v(vec2(row, 3.1)) * slab_w;
		float xx = wp.x + off;
		float col = floor(xx / slab_w);
		float tone = h2v(vec2(col, row));
		c *= 1.0 + (tone - 0.5) * 0.09;
		c *= mix(vec3(1.015, 1.0, 0.975), vec3(0.975, 0.975, 1.01), h2v(vec2(col * 1.3, row * 2.1)));
		c = mix(c, c * vec3(1.0, 0.97, 0.96), step(0.8, h2v(vec2(row * 1.7, col * 0.7))));
		float fx = fract(xx / slab_w) * slab_w; float fz = fract(wp.z / slab_d) * slab_d;
		float e = min(min(fx, slab_w - fx), min(fz, slab_d - fz));
		float px = max(fwidth(wp.x), fwidth(wp.z));
		float jn = 1.0 - smoothstep(0.004, 0.004 + max(px * 1.1, 0.01), e);
		c = mix(c, c * vec3(0.86, 0.83, 0.88), jn * 0.6);
		c *= mix(0.965, 1.0, smoothstep(0.0, 0.12, e));
		float vv = abs(sin((wp.x * 0.9 + wp.z * 0.6) * 3.1 + vn3(vec3(wp.xz * 1.3, row)) * 5.0));
		c = mix(c, c * vec3(0.93, 0.91, 0.95), (1.0 - smoothstep(0.0, 0.05, vv)) * smoothstep(0.45, 0.7, vn3(vec3(wp.xz * 0.5, 2.0))) * 0.7);
		// wet about each puddle, and here and there after the rain
		for (int i = 0; i < 8; i++) {
			vec4 p = puds[i]; if (p.z <= 0.0) continue;
			vec2 q = (wp.xz - p.xy) / p.zw; float d = length(q);
			float rim = 0.55 / min(p.z, p.w);
			float nz = vn2v(wp.xz * 2.2 + float(i) * 7.0) * 0.5;
			wet = max(wet, 1.0 - smoothstep(1.0, 1.0 + rim * (0.6 + nz), d));
		}
		float patchy = smoothstep(0.55, 0.85, vn2v(wp.xz * 0.35 + 4.0)) * 0.45;
		wet = max(wet, patchy);
		wet = max(wet, jn * 0.5);
		c *= mix(1.0, 0.86, wet);
		vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
		sheen = pow(1.0 - clamp(v.y, 0.0, 1.0), 4.0) * wet;
	} else {
		// ashlar in courses on the walls and under the hilltop
		float along = abs(n.x) > abs(n.z) ? wp.z : wp.x;
		bool cliff = wp.y < -0.65;
		float ch = cliff ? 1.45 : 0.74;
		float course = floor(wp.y / ch);
		float bl = (cliff ? 2.6 : 1.6) + h2v(vec2(course, 9.0)) * (cliff ? 1.8 : 0.9);
		float xx = along + h2v(vec2(course, 1.0)) * bl;
		float bid = floor(xx / bl);
		c *= 1.0 + (h2v(vec2(bid, course)) - 0.5) * (cliff ? 0.14 : 0.11);
		float fx = fract(xx / bl) * bl; float fy = fract(wp.y / ch) * ch;
		float e = min(min(fx, bl - fx), min(fy, ch - fy));
		float jn = 1.0 - smoothstep(0.006, 0.02, e);
		c = mix(c, c * vec3(0.84, 0.80, 0.87), jn * 0.7);
		c *= mix(0.9, 1.0, smoothstep(0.0, 0.1, e));      // (each block's drafted margin)
		c *= 1.0 + (vn3(wp * (cliff ? 0.9 : 1.7)) - 0.5) * (cliff ? 0.16 : 0.07);
	}
	float facing = smoothstep(-0.05, 0.3, l);
	vec3 cs = mix(c, c * shade_mul, facing);
	float d = length(wp - CAMERA_POSITION_WORLD);
	float f = smoothstep(haze_d.x, haze_d.y, d) * 0.92;
	float deep = smoothstep(-0.4, -7.5, wp.y);      // (the hilltop's sides go down into the mist)
	vec3 hz = mix(haze_col, haze_hi, clamp(wp.y / 30.0, 0.0, 1.0));
	vec3 em = cs + vec3(1.0, 0.95, 0.88) * sheen * 0.22 + vec3(1.0, 0.86, 0.6) * glow_edge * 2.0;
	vec3 al = max(c - cs, vec3(0.0));
	em = mix(em, mist_col, deep * 0.94); al *= 1.0 - deep * 0.94;
	EMISSION = mix(em, hz, f);
	ALBEDO = al * (1.0 - f);
}
void light(){
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(ATTENUATION);
}
