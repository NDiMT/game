// The sea at any height: the painting's own sky and haze on it, a thin line of foam that follows whatever stands in it (from
// `dist`, the distance to the nearest stone at the water's height), soft glints, and rings where something great moves below.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D sky : source_color, filter_linear, repeat_disable;
uniform sampler2D dist : filter_linear, repeat_disable; uniform vec4 rect; uniform float reach = 1.6;
uniform float now = 0.0; uniform float move = 0.0; uniform float sea = 0.0;
uniform vec4 ring = vec4(0.0); uniform float asp = 0.46;      // (ring: x, z, age, strength)
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h2(vec2 p){ vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1,0)), f.x), mix(h2(i + vec2(0,1)), h2(i + vec2(1,1)), f.x), f.y); }
void fragment(){
	vec2 s = SCREEN_UV; vec2 q = vec2((s.x - 0.5) * asp / 0.558 + 0.5, s.y);
	vec2 wob = vec2(n2(wp.xz * 0.35 + now * 0.12), n2(wp.xz * 0.31 - now * 0.1 + 9.0)) - 0.5;
	float near = smoothstep(0.10, 0.85, s.y);
	vec3 c = texture(sky, clamp(q + wob * vec2(0.05, 0.03) * near, vec2(0.003), vec2(0.997))).rgb;
	c = mix(c, c * vec3(0.83, 0.90, 1.05), near * 0.85);
	float gl = smoothstep(0.62, 0.82, n2(vec2(wp.x + wp.z, (wp.z - wp.x) * 0.16) * vec2(0.9, 0.9) + now * 0.10)); c += gl * near * vec3(0.05, 0.045, 0.05);
	vec2 u = (wp.xz - rect.xy) * rect.zw; float inb = step(0.0, u.x) * step(u.x, 1.0) * step(0.0, u.y) * step(u.y, 1.0);
	float d = mix(reach, texture(dist, clamp(u, vec2(0.002), vec2(0.998))).r * reach, inb);
	float lace = n2(wp.xz * 3.1 + now * 0.25) * 0.6 + n2(wp.xz * 7.0 - now * 0.2) * 0.4; float dd = d + (lace - 0.5) * 0.16;
	float lip = (1.0 - smoothstep(0.02, 0.09 + 0.45 * move, dd)) * (0.55 + 0.45 * smoothstep(0.3, 0.6, lace));
	float l2 = 0.42 + 0.10 * sin(wp.x * 1.3 + wp.z + now * 0.8); float wv = (1.0 - smoothstep(0.0, 0.05, abs(dd - l2))) * smoothstep(0.42, 0.6, n2(wp.xz * 0.9 + now * 0.05));
	float r = length(wp.xz - ring.xy); float rr = 0.0; for (int i = 0; i < 3; i++) { float a = ring.z * 5.0 - float(i) * 1.7; rr += (1.0 - smoothstep(0.0, 0.12 + 0.06 * a, abs(r - a))) * step(0.0, a) * exp(-a * 0.22); }
	float fo = clamp((lip * 0.95 + wv * 0.7) * step(d, reach * 0.97) + rr * ring.w * 0.6, 0.0, 1.0);
	ALBEDO = mix(c, vec3(1.0, 0.985, 0.98), fo); ALPHA = max(0.20, fo);
}
