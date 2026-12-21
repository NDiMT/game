// The dawn sky (seen by both eyes: in the water it is the upper sky): lilac above, rose and peach at the haze, the
// low sun's glow, soft bands of cloud.
shader_type spatial;
render_mode unshaded, cull_front, fog_disabled;
uniform vec3 top : source_color = vec3(0.55, 0.53, 0.76);
uniform vec3 mid : source_color = vec3(0.90, 0.74, 0.82);
uniform vec3 hz : source_color = vec3(0.99, 0.87, 0.82);
uniform vec3 sun_c : source_color = vec3(1.0, 0.93, 0.78);
uniform vec3 below : source_color = vec3(0.99, 0.87, 0.82);
uniform float cloud_k = 0.35;
global uniform vec3 sun_dir;
global uniform float t_game;
varying vec3 wp;
float h2(vec2 p){ vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn2(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment(){
	vec3 dir = normalize(wp - CAMERA_POSITION_WORLD);
	float y = dir.y;
	vec3 c = mix(hz, mid, smoothstep(0.0, 0.16, y));
	c = mix(c, top, smoothstep(0.12, 0.7, y));
	c = mix(c, below, 1.0 - smoothstep(-0.08, 0.02, y));
	vec3 sd = normalize(sun_dir);
	float s = max(dot(dir, sd), 0.0);
	c += sun_c * (pow(s, 900.0) * 1.0 + pow(s, 60.0) * 0.22 + pow(s, 8.0) * 0.1);
	vec2 cp = dir.xz / max(y + 0.12, 0.05);
	float cl = vn2(cp * 0.9 + vec2(t_game * 0.006, 0.0)) * 0.6 + vn2(cp * 2.3) * 0.4;
	float band = smoothstep(0.55, 0.8, cl) * smoothstep(0.02, 0.1, y) * (1.0 - smoothstep(0.25, 0.5, y));
	c = mix(c, mix(vec3(1.0, 0.92, 0.9), sun_c, pow(s, 4.0)), band * cloud_k);
	ALBEDO = c;
}
