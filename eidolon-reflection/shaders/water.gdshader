// The still sea: a mirror of the other world (the reflection eye's picture, rendered without her and with Ione and
// all that stands only beyond the glass). Her steps ring out over it and trouble the picture; standing still, it
// settles. Where the sea is deep (the strait) a wind ruffles it until the water is let be.
shader_type spatial;
render_mode unshaded, cull_disabled, specular_disabled;
uniform sampler2D refl_tex : source_color, filter_linear, repeat_disable;
uniform sampler2D sea_mask : filter_linear, repeat_disable;      // (shallow 1, deep 0, over the world's box)
uniform vec4 mask_box = vec4(-32.0, -82.0, 64.0, 92.0);      // (x0, z0, width, depth)
uniform vec3 tint_shallow : source_color = vec3(0.78, 0.72, 0.82);
uniform vec3 tint_deep : source_color = vec3(0.58, 0.56, 0.72);
uniform vec4 ripples[24];      // (x, z, the moment it began, strength; strength < 0: a ring of light (her step on the reflected bridge))
uniform vec4 chop_box = vec4(-30.0, -41.0, 30.0, -31.0);      // (where the wind ruffles the deep water: the strait)
global uniform float calm;      // (0 the strait ruffled, 1 still)
global uniform vec3 haze_col;
global uniform vec3 sun_dir;
global uniform vec2 haze_d;
global uniform float t_game;
varying vec3 wp;
float h2(vec2 p){ vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn2(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	vec2 muv = (wp.xz - mask_box.xy) / mask_box.zw;
	float shallow = texture(sea_mask, muv).r;
	if (muv.x < 0.0 || muv.y < 0.0 || muv.x > 1.0 || muv.y > 1.0) shallow = 0.0;
	vec2 g = vec2(0.0); float light_ring = 0.0;
	for (int i = 0; i < 24; i++) {
		vec4 r = ripples[i];
		float age = t_game - r.z; if (age < 0.0 || age > 4.0 || r.w == 0.0) continue;
		vec2 dd = wp.xz - r.xy; float dist = length(dd);
		float front = age * 0.9 + 0.05;
		float env = exp(-pow((dist - front) * 3.2, 2.0)) * (1.0 - age / 4.0) * (1.0 / (1.0 + dist * 1.5));
		float s = sin((dist - front) * 26.0);
		g += normalize(dd + 1e-4) * s * env * abs(r.w);
		if (r.w < 0.0) light_ring += exp(-pow((dist - front) * 9.0, 2.0)) * (1.0 - age / 4.0) * smoothstep(0.0, 0.3, age) * 0.55;
	}
	// the wind on the deep water, gone as she stands still
	float inside = step(chop_box.x, wp.x) * step(wp.x, chop_box.z) * step(chop_box.y, wp.z) * step(wp.z, chop_box.w);
	float chop = (1.0 - calm) * (1.0 - shallow) * smoothstep(0.0, 1.0, inside + 0.0);
	vec2 p = wp.xz * 3.4 + vec2(t_game * 0.6, t_game * 0.35);
	vec2 pq = wp.xz * 7.0 - vec2(t_game * 0.9, t_game * 0.4);
	g += (vec2(vn2(p) - vn2(p + vec2(0.6, 0.0)), vn2(p + vec2(0.0, 0.6)) - vn2(p)) * 1.6 + (vec2(vn2(pq) - 0.5, vn2(pq + 3.3) - 0.5)) * 0.5) * chop;
	vec2 p2 = wp.xz * 0.6 + vec2(t_game * 0.05, -t_game * 0.04);
	g += vec2(vn2(p2) - 0.5, vn2(p2 + 9.1) - 0.5) * 0.06;      // (never quite glass)
	float d = length(wp - CAMERA_POSITION_WORLD);
	vec2 uv = vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + g * 0.045 / (0.4 + d * 0.06);
	vec3 refl = texture(refl_tex, clamp(uv, vec2(0.002), vec2(0.998))).rgb;
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float fres = 0.55 + 0.45 * pow(1.0 - clamp(v.y, 0.0, 1.0), 3.0);
	vec3 tint = mix(tint_deep, tint_shallow, shallow);
	vec3 c = mix(tint, refl * vec3(0.9, 0.9, 0.95), fres * mix(0.9, 0.97, shallow));
	c = mix(c, mix(c, tint_deep, 0.35), chop * 0.5);
	c += vec3(1.0, 0.92, 0.82) * min(light_ring, 0.8) * 0.6;
	// the low sun's road of glints on the water, ahead of her
	vec2 gp = wp.xz * 3.0 + vec2(t_game * 0.7, t_game * 0.5);
	vec3 nrm = normalize(vec3(-g.x * 1.6 + (vn2(gp) - 0.5) * 0.5, 1.0, -g.y * 1.6 + (vn2(gp + 4.7) - 0.5) * 0.5));
	vec3 rr = reflect(-v, nrm);
	float gl = pow(max(dot(rr, normalize(sun_dir)), 0.0), 90.0);
	float tw = step(0.82, vn2(wp.xz * 9.0 + vec2(t_game * 1.3, -t_game)));
	c += vec3(1.0, 0.93, 0.8) * gl * (0.25 + tw * 1.4) * smoothstep(4.0, 30.0, d);
	float f = smoothstep(haze_d.x, haze_d.y, d) * 0.75;
	ALBEDO = mix(c, haze_col, f);
}
