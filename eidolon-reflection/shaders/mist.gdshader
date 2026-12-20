// A soft bank of mist standing on the water, always turned to the eye: drifting billows that thin to nothing at its
// edges and at its top, so the feet of the old structures are lost in it.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_mix;
uniform vec3 col : source_color = vec3(1.0, 0.94, 0.93);
uniform float k = 0.6;
uniform float seed = 0.0;
global uniform float t_game;
varying vec2 uv;
float h2(vec2 p){ vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn2(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex(){
	uv = UV;
	// turned about the up to face the eye, standing on its foot
	vec3 c = MODEL_MATRIX[3].xyz; vec3 to = CAMERA_POSITION_WORLD - c; to.y = 0.0; to = normalize(to);
	vec3 r = vec3(to.z, 0.0, -to.x);
	float sx = length(MODEL_MATRIX[0].xyz); float sy = length(MODEL_MATRIX[1].xyz);
	vec3 w = c + r * VERTEX.x * sx + vec3(0.0, 1.0, 0.0) * (VERTEX.y + 0.5) * sy;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment(){
	vec2 p = uv * vec2(3.0, 1.2) + vec2(t_game * 0.012 + seed, seed * 0.7);
	float n = vn2(p * 2.0) * 0.5 + vn2(p * 4.3 + 1.7) * 0.3 + vn2(p * 9.1 - t_game * 0.02) * 0.2;
	float edge = smoothstep(0.0, 0.3, uv.x) * smoothstep(0.0, 0.3, 1.0 - uv.x);
	float hgt = 1.0 - smoothstep(0.15, 1.0, 1.0 - uv.y);      // (thick at the water, thinning upward)
	ALBEDO = col;
	ALPHA = clamp((n - 0.25) * 1.6, 0.0, 1.0) * edge * hgt * k;
}
