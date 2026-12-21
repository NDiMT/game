// Her: white marble and terracotta bands, as the game paints her (the colours held in her vertices: COLOR.a the
// bands, COLOR.r and .g their own light, COLOR.b the shade of her folds). Ione in the reflection is the same body
// in crimson, a little light about her edges.
shader_type spatial;
render_mode specular_disabled, cull_disabled, ambient_light_disabled;
uniform vec3 marble : source_color = vec3(0.975, 0.965, 0.955);
uniform vec3 bands : source_color = vec3(0.76, 0.32, 0.235);
uniform vec3 shade_mul : source_color = vec3(0.74, 0.70, 0.86);
uniform vec3 rim_col : source_color = vec3(1.0, 0.86, 0.7);
uniform float rim_k = 0.35;
uniform float glow = 0.0;
uniform vec3 glow_col : source_color = vec3(1.0, 0.5, 0.45);
uniform float fade = 1.0;
global uniform vec3 sun_dir;
global uniform float mirror_h;
global uniform vec3 haze_col;
global uniform vec2 haze_d;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment(){
	if (CAMERA_POSITION_WORLD.y < mirror_h - 0.001 && wp.y < mirror_h - 0.02) discard;
	if (fade < 0.999) { vec2 q = floor(FRAGCOORD.xy); if (fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453) > fade) discard; }
	vec3 n = normalize(wn); if (!FRONT_FACING) n = -n;
	float w = clamp(fwidth(COLOR.a) * 0.8, 0.003, 0.2);
	float rw = smoothstep(0.5 - w, 0.5 + w, COLOR.a);
	vec3 mb = marble * clamp(COLOR.g * 1.824, 0.86, 1.03);
	vec3 cb = bands * clamp(COLOR.r * 2.0, 0.72, 1.14);
	float ao = COLOR.b;
	vec3 c = mix(mb * mix(0.84, 1.0, ao), cb * mix(0.78, 1.0, smoothstep(0.0, 0.6, ao)), rw);
	vec3 sd = normalize(sun_dir); float l = dot(n, sd);
	float t = clamp(l * 0.5 + 0.5, 0.0, 1.0);
	c *= mix(0.72, 1.04, smoothstep(0.1, 0.85, t));
	c = mix(c * shade_mul, c, smoothstep(0.0, 0.7, t));
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float rim = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);
	float facing = smoothstep(-0.05, 0.3, l);
	vec3 cs = mix(c, c * shade_mul, facing);
	float d = length(wp - CAMERA_POSITION_WORLD); float f = smoothstep(haze_d.x, haze_d.y, d) * 0.9;
	EMISSION = mix(cs + rim_col * rim * rim_k + glow_col * glow * (0.35 + rim), haze_col, f);
	ALBEDO = max(c - cs, vec3(0.0)) * (1.0 - f);
}
void light(){
	if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(ATTENUATION);
}
