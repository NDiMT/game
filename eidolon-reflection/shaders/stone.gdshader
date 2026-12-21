// Marble and rock, painted as the game's levels are: each face's tone from how it meets the sun (top, lit, mid,
// dark), the shade of corners baked into the vertices, a cast shadow that only darkens what faces the sun, and the
// haze of distance. Under the water nothing is drawn for the reflection's eye (it is below the water).
shader_type spatial;
render_mode specular_disabled, cull_disabled, ambient_light_disabled;
uniform vec3 c_top : source_color = vec3(0.96, 0.91, 0.88);
uniform vec3 c_lit : source_color = vec3(0.87, 0.80, 0.82);
uniform vec3 c_mid : source_color = vec3(0.78, 0.69, 0.74);
uniform vec3 c_dark : source_color = vec3(0.62, 0.52, 0.60);
uniform vec3 shade_mul : source_color = vec3(0.80, 0.76, 0.90);
uniform float ao_k = 0.6;
uniform float veins = 0.0;
uniform float reveal_k = 0.0;      // (a thing of the other world that the still water brings out: the bridge)
uniform vec4 reveal_box = vec4(1e6, 1e6, -1e6, -1e6);      // (only within this box, in x and z)
uniform float haze_k = 1.0;
uniform float water_fade = 0.0;      // (how high above the water a thing's foot is lost in it: the old structures fade into the sea)
uniform vec3 water_tint : source_color = vec3(0.78, 0.72, 0.82);      // (as the sea's own shader has them: a thing lost in the water takes
uniform vec3 sky_top : source_color = vec3(0.55, 0.53, 0.76);         //  exactly the colour the still water shows there, so no line marks
uniform vec3 sky_mid : source_color = vec3(0.90, 0.74, 0.82);         //  where it goes in; in the reflection's eye, the sky's colour behind it)
uniform vec3 sky_hz : source_color = vec3(0.99, 0.87, 0.82);
uniform float glow = 0.0;
global uniform vec3 sun_dir;
global uniform float mirror_h;
global uniform vec3 haze_col;
global uniform vec3 haze_hi;
global uniform vec2 haze_d;
global uniform float reveal;
global uniform float t_game;
varying vec3 wp; varying vec3 wn;
float h3(vec3 p){ p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p){ vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment(){
	if (CAMERA_POSITION_WORLD.y < mirror_h - 0.001 && wp.y < mirror_h - 0.02) discard;
	if (reveal_k > 0.5 && wp.x > reveal_box.x && wp.z > reveal_box.y && wp.x < reveal_box.z && wp.z < reveal_box.w) {
		float th = vn(wp * 3.1) * 0.7 + h3(floor(wp * 22.0)) * 0.3;
		if (th > reveal * 1.05) discard;
	}
	vec3 n = normalize(wn); if (!FRONT_FACING) n = -n;
	vec3 sd = normalize(sun_dir);
	float l = dot(n, sd); float up = n.y;
	float t = clamp(l * 0.5 + 0.5, 0.0, 1.0);
	vec3 c = mix(c_dark, c_mid, smoothstep(0.12, 0.42, t));
	c = mix(c, c_lit, smoothstep(0.42, 0.7, t));
	c = mix(c, c_top, smoothstep(0.55, 0.92, up) * smoothstep(0.35, 0.7, t));
	if (veins > 0.0) { float v = abs(sin((wp.x * 1.3 + wp.y * 0.9 + wp.z * 0.7) * 2.6 + vn(wp * 1.7) * 6.0)); c = mix(c, c * vec3(0.9, 0.88, 0.93), (1.0 - smoothstep(0.0, 0.06, v)) * smoothstep(0.35, 0.6, vn(wp * 0.8 + 7.0)) * veins); }
	c *= 1.0 + (vn(wp * 0.9) - 0.5) * 0.06;
	float ao = max(pow(clamp(COLOR.r, 0.0, 1.0), 0.3), 0.22);
	c *= mix(1.0, ao, ao_k);
	float facing = smoothstep(-0.05, 0.3, l);
	vec3 cs = mix(c, c * shade_mul, facing);
	float d = length(wp - CAMERA_POSITION_WORLD);
	float f = smoothstep(haze_d.x, haze_d.y, d) * 0.92 * haze_k;
	f = max(f, (1.0 - smoothstep(-0.2, 1.4, wp.y)) * 0.12);      // (a breath of mist where it meets the water)
	vec3 hz = mix(haze_col, haze_hi, clamp(wp.y / 30.0, 0.0, 1.0));
	vec3 em = cs + vec3(1.0, 0.92, 0.8) * glow; vec3 al = max(c - cs, vec3(0.0));
	if (water_fade > 0.0) {
		vec3 dir = normalize(wp - CAMERA_POSITION_WORLD);
		float ay = abs(dir.y);
		vec3 sk = mix(sky_hz, sky_mid, smoothstep(0.0, 0.16, ay)); sk = mix(sk, sky_top, smoothstep(0.12, 0.7, ay));
		vec3 tgt = sk;
		if (CAMERA_POSITION_WORLD.y >= 0.0) { float fres = 0.55 + 0.45 * pow(1.0 - ay, 3.0); tgt = mix(water_tint, sk * vec3(0.9, 0.9, 0.95), fres * 0.95); }
		float nz = vn(vec3(wp.x * 0.6, wp.y * 0.3 - t_game * 0.06, wp.z * 0.6)) * 0.65 + vn(wp * 2.1) * 0.35;
		float wf = 1.0 - clamp((wp.y + (nz - 0.5) * water_fade * 0.7) / water_fade, 0.0, 1.0);
		wf = wf * wf * (3.0 - 2.0 * wf);
		em = mix(em, tgt, wf); al *= 1.0 - wf;
	}
	EMISSION = mix(em, hz, f);
	ALBEDO = al * (1.0 - f);
}
void light(){
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(ATTENUATION);
}
