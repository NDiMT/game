// What stands and floats round her (after common.gdshaderinc): shared by the stones, their foam and the lilies
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2; uniform float warm = 0.0; uniform float far_v = 0.6; uniform float u_h = 22.6; uniform vec2 far_l = vec2(-0.5, 15.0); uniform vec2 mid = vec2(-0.6, -0.07);      // the sky's own and the sea's, given to these too (round.gd)
float aside(vec3 s) { float x = abs(dot(s.xy, ex)), v = dot(s.xy, ev); return max(smoothstep(2.3, 3.6, x), max(1.0 - smoothstep(0.0, 1.5, v), 1.0 - smoothstep(-2.6, -1.0, s.z - sea))); }      // between two corners a tall stone would pass before her as the eye turns: it is away (s: its middle, its top)
float gone(float x, float v) { float f = clamp((far_l.x + 0.474 + dot(mid, ev) - v + 0.55 * haze(x)) / (far_l.y + far_l.x), 0.0, 1.0); return f * f * (3.0 - 2.0 * f); }      // how far a place on the sea is lost in the pale air, as sea.gdshaderinc has it (x along the picture, v toward the eye)
vec3 air(vec2 u, vec2 vp) {                                                   // the sky behind this very point, as back.gdshader paints it: what is far goes into it (KEEP THE TWO THE SAME)
	float asp = vp.x / vp.y, up = (far_v - u.y) * u_h - 0.4 * haze((u.x - 0.5) * u_h * asp);
	vec3 a = mix(vec3(1.0, 0.82, 0.715), vec3(0.835, 0.745, 0.915), smoothstep(0.0, 1.0, u.x)), b = mix(vec3(0.985, 0.90, 0.83), vec3(0.875, 0.845, 0.925), smoothstep(0.0, 1.0, u.x)), g = mix(vec3(0.88, 0.925, 0.885), vec3(0.80, 0.885, 0.915), u.x);
	vec3 c = mix(b, a, smoothstep(0.0, 13.0, up)); c = mix(c, g, smoothstep(6.0, -4.0, up));
	vec2 d = (u - sun) * vec2(1.0, 1.0 / asp) / sun_r; float r = length(d), e = 1.2 / (vp.x * sun_r);
	c = mix(c, vec3(1.0, 0.925, 0.83), 0.24 * exp(-r * r * 0.32)); c = mix(c, vec3(1.0, 0.95, 0.865), (1.0 - smoothstep(1.0 - e, 1.0 + e, r)) * mix(0.92, 0.62, smoothstep(-1.0, 1.0, d.y)));
	c = mix(c, vec3(1.0, 0.93, 0.84), 0.35 * warm); return mix(c, mix(vec3(0.46, 0.80, 0.81), vec3(0.24, 0.62, 0.73), smoothstep(-3.0, -11.0, up)), smoothstep(-1.2, -5.0, up));
}
vec3 leaf(vec3 k) {                                                           // k: which green, how near its rim, its shade
	vec3 c = mix(vec3(0.45, 0.75, 0.58), vec3(0.36, 0.70, 0.68), smoothstep(0.2, 0.8, k.x)); c = mix(c, vec3(0.68, 0.83, 0.58), 0.6 * smoothstep(0.75, 1.0, k.x)); c = mix(c, vec3(0.80, 0.93, 0.76), 0.62 * smoothstep(0.80, 1.0, k.y)); return c * mix(vec3(0.62, 0.72, 0.80), vec3(1.0), k.z);
}
vec3 petal(vec3 k) {                                                          // k: white, cream, rose; from its heart to its tip; its shade
	vec3 t = k.x < 0.35 ? vec3(1.0, 0.975, 0.965) : k.x < 0.75 ? vec3(1.0, 0.945, 0.84) : vec3(0.985, 0.735, 0.755), h = k.x < 0.35 ? vec3(0.985, 0.85, 0.87) : k.x < 0.75 ? vec3(0.99, 0.82, 0.68) : vec3(1.0, 0.90, 0.88); return mix(h, t, smoothstep(0.0, 0.8, k.y)) * mix(vec3(0.76, 0.66, 0.80), vec3(1.0), k.z);
}
const vec3 HEART = vec3(0.985, 0.78, 0.40);
