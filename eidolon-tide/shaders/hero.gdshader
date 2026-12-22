// The small one: alive in the air, marble and terracotta; under the water her red goes out and she is stone, and out of it the
// colour comes back from her head down (stone_k: 0 alive, 1 stone). Her own light and folds are held in her vertices.
shader_type spatial;
render_mode specular_disabled, cull_disabled, ambient_light_disabled;
uniform vec3 marble : source_color = vec3(0.975, 0.965, 0.955); uniform vec3 bands : source_color = vec3(0.735, 0.415, 0.335);
uniform vec3 shade_mul : source_color = vec3(0.76, 0.70, 0.84); uniform vec3 sun_dir = vec3(0.55, 0.62, 0.55);
uniform float sea = 0.0; uniform float stone_k = 0.0; uniform float foot_y = 0.0; uniform float tall = 2.0; uniform float fade = 1.0;
uniform vec3 milk : source_color = vec3(0.77, 0.75, 0.82);
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment(){
	if (fade < 0.999) { vec2 q = floor(FRAGCOORD.xy); if (fract(sin(dot(q, vec2(12.9898, 78.233))) * 43.7585) > fade) discard; }
	vec3 n = normalize(wn); if (!FRONT_FACING) n = -n;
	float w = clamp(fwidth(COLOR.a) * 0.8, 0.003, 0.2); float rw = smoothstep(0.5 - w, 0.5 + w, COLOR.a);
	vec3 mb = marble * clamp(COLOR.g * 1.824, 0.86, 1.03); vec3 cb = bands * clamp(COLOR.r * 2.0, 0.72, 1.14); float ao = COLOR.b;
	vec3 c = mix(mb * mix(0.84, 1.0, ao), cb * mix(0.78, 1.0, smoothstep(0.0, 0.6, ao)), rw);
	vec3 st = marble * mix(0.80, 0.94, clamp(COLOR.r * 2.0, 0.0, 1.0)) * mix(0.8, 1.0, ao) * vec3(0.96, 0.95, 1.0);
	float hy = clamp((wp.y - foot_y) / tall, 0.0, 1.0); c = mix(c, st, smoothstep(0.0, 0.18, stone_k * 1.18 - (1.0 - hy) * 0.0 - hy * step(stone_k, 0.999)));
	float l = dot(n, normalize(sun_dir)); float t = clamp(l * 0.5 + 0.5, 0.0, 1.0);
	c *= mix(0.78, 1.05, smoothstep(0.1, 0.85, t)); c = mix(c * shade_mul, c, smoothstep(0.0, 0.7, t));
	vec3 cs = mix(c, c * shade_mul, smoothstep(-0.05, 0.3, l) * 0.8);
	if (wp.y < sea) { float dep = sea - wp.y; float k = 1.0 - exp(-max(dep - 4.0, 0.0) / 34.0); c = mix(c * vec3(0.9, 0.95, 1.02), milk, k); EMISSION = c; ALBEDO = vec3(0.0); }
	else { EMISSION = cs; ALBEDO = max(c - cs, vec3(0.0)); }
}
void light(){ if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(ATTENUATION); }
