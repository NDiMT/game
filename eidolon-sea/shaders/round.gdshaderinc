// What stands and floats round her (after common.gdshaderinc): shared by the stones, their foam and the lilies
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2; uniform float warm = 0.0; uniform float far_v = 0.6; uniform float u_h = 22.6; uniform vec2 far_l = vec2(-0.5, 15.0); uniform vec2 mid = vec2(-0.6, -0.07);      // the sky's own and the sea's, given to these too (round.gd)
uniform float clear_k = 0.0;                                                  // at the end the water clears
float gone(float x, float v) { float f = clamp((far_l.x + 0.474 + dot(mid, ev) - v + 0.55 * haze(x)) / (far_l.y + far_l.x), 0.0, 1.0); return f * f * (3.0 - 2.0 * f); }      // how far a place on the sea is lost in the pale air, as sea.gdshaderinc has it (x along the picture, v toward the eye)
#include "res://shaders/sky.gdshaderinc"
vec3 leaf(vec3 k) {                                                           // k: which green, how near its rim, its shade
	vec3 c = mix(vec3(0.31, 0.64, 0.56), vec3(0.45, 0.735, 0.575), smoothstep(0.15, 0.55, k.x)); c = mix(c, vec3(0.64, 0.82, 0.62), smoothstep(0.62, 0.95, k.x)); return mix(c * vec3(0.90, 0.95, 0.98), mix(c, vec3(0.80, 0.93, 0.78), 0.30), smoothstep(0.35, 1.0, k.y)) * mix(vec3(0.62, 0.72, 0.80), vec3(1.0), k.z);
}
vec3 petal(vec3 k) {                                                          // k: white, cream, rose; from its heart to its tip; its shade
	vec3 t = k.x < 0.35 ? vec3(1.0, 0.985, 0.975) : k.x < 0.75 ? vec3(1.0, 0.955, 0.87) : vec3(0.985, 0.72, 0.755), h = k.x < 0.35 ? vec3(0.985, 0.86, 0.885) : k.x < 0.75 ? vec3(0.99, 0.84, 0.72) : vec3(1.0, 0.93, 0.91); return mix(h, t, smoothstep(0.05, 0.95, k.y)) * mix(vec3(0.76, 0.66, 0.80), vec3(1.0), k.z);
}
const vec3 HEART = vec3(0.985, 0.78, 0.40);
// the lilies' floating, the same for each and for what lies in the water under it
uniform sampler2D way_t : filter_nearest, repeat_disable; uniform vec4 way = vec4(-6.0, 14.6, 40.0, 0.0); uniform float px_u = 0.02;      // where each floats at each height of the sea: the lowest, how many metres, how many heights
vec3 float_on(vec3 p, int i, out float h, out float al, inout vec3 n) {        // p round its own middle -> in the world; h: how high over the water it is; al: how much of it is there
	float l = clamp((sea - way.x) / way.y, 0.0, 1.0) * (way.z - 1.0), f = min(floor(l), way.z - 2.0); vec2 c = mix(texelFetch(way_t, ivec2(i, int(f)), 0).rg, texelFetch(way_t, ivec2(i, int(f) + 1), 0).rg, l - f); float far = smoothstep(7.0, 8.0, length(c));
	float q = fract(float(i) * 0.618 + 0.11), a = q * 6.2831853 + 0.16 * sin(now * (0.10 + 0.05 * q) + q * 40.0) + 0.05 * mv * sin(now * 0.9 + q * 20.0), s = sin(a), o = cos(a); c += vec2(sin(now * 0.17 + q * 31.0), cos(now * 0.14 + q * 53.0)) * mix(0.03, 0.12, far);      // a slow drift
	p = vec3(o * p.x - s * p.z, p.y, s * p.x + o * p.z); n = vec3(o * n.x - s * n.z, n.y, s * n.x + o * n.z); vec2 t = (0.012 + 0.030 * mv) * vec2(sin(now * 0.83 + q * 17.0), cos(now * 0.71 + q * 29.0));      // and it rocks a hair, more as the sea moves
	h = p.y + dot(t, p.xz) * sign(p.y + 1.0); al = mix(1.0, smoothstep(-6.8, -5.2, dot(c, ev)), far) * (1.0 - smoothstep(0.0, 0.5, clear_k) * step(0.0, dot(c, ev))); p.xz += c; p.y = level(p.xz) + 1.6 * px_u + h; return al > 0.0 ? p : vec3(0.0, -99.0, 0.0);      // (those that lie far out are outside the picture before they come behind her, where the water goes into the air)
}
#ifdef LILY
uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest;
// before a drowned wall a lily seems to hang on it, whatever the water shows round it: where something stands not deep under it, it is not there (mc: its middle on the screen, and how large it is; the engine lets this picture be read only in fragment() itself)
uniform vec2 open_d = vec2(7.0, 9.2);      // how deep under a lily a wall may be and still show: beyond this the water is open
#define OPEN_WATER float there = 0.0; { mat4 mm = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX; vec2 pm = 1.0 / (px_u * VIEWPORT_SIZE); for (int j = 0; j < 9; j++) { vec2 uu = mc.xy + pm * vec2((0.85 * mc.z + 0.06) * float(j % 3 - 1), (0.45 * mc.z + 0.06) * float(j / 3 - 1)); vec3 qq = (mm * vec4(uu * 2.0 - 1.0, textureLod(dep_t, uu, 0.0).r * 2.0 - 1.0, 1.0)).xyz; float dd = level(qq.xz) - qq.y; there += smoothstep(0.0, 0.5, dd) * (1.0 - smoothstep(open_d.x, open_d.y, dd)); } there = 1.0 - smoothstep(0.6, 1.8, there); }
#endif
uniform vec4 body = vec4(5.7, -9.8, -11.0, 1.0);      // the same as the sea's: y, where what stands in it ends
vec3 deep_c(vec3 p, float dw) {                                               // what a stone's colour comes to, deep down, so that the sea, which makes rose and mauve of what lies deep in it, shows only its own water there: near sea.gdshaderinc's colour where the look goes in
	float v = dot(p.xz, ev) + 1.732 * dw, m = smoothstep(0.0, 0.80, 1.0 - (1.0 - smoothstep(0.0, 17.0, dw)) * smoothstep(body.y - 0.15, min(body.y + 4.8, sea - 0.6), p.y)); vec3 w = mix(mix(vec3(0.40, 0.78, 0.80), vec3(0.235, 0.68, 0.75), smoothstep(-2.0, 13.0, v)), vec3(0.245, 0.575, 0.735), smoothstep(5.0, 36.0, v)); return clamp((w - vec3(0.54, 0.27, 0.53) * m) / (1.0 - 0.5 * m), vec3(0.0), vec3(1.0));
}
