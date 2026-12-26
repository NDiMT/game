// Buildings (tools/tower/kit.py): pale stone over the water, alive and whole under it. All a point needs is in its colour: r its material and flag (0 always, 1 only under the water,
// 2 only over it), g its soft shade in the stone world, b in the living one, a tone (to 0.6) or the gate's light on it
// (from there), for cloth and leaves how they sway. tower.gdshader draws nearly all of a building and never throws a point away, which phones like; tower_cut.gdshader the rest.
#include "res://shaders/common.gdshaderinc"
#include "res://shaders/wet.gdshaderinc"
#include "res://shaders/tower_pal.gdshaderinc"
uniform vec4 pool_box[4]; uniform vec4 pool_y = vec4(-99.0);      // up to four pools: each its box in the world (x0, z0, x1, z1), the height of its water (-99: none)
uniform vec4 pool_lo = vec4(-99.0); uniform vec4 pool_hi = vec4(99.0); uniform vec4 pool_round = vec4(0.0);      // its floor and the height up to which it counts (what stands under or over it is not in it), 1 if it is round
uniform float follow = 1.0;                          // 1: the light goes round with the eye, so a building is as well lit from every side (as the sky goes with it); 0: it stays in the world
uniform float lit = 1.0;                             // how strong the gate's light burns
uniform vec4 axis = vec4(0.0, 0.0, 60.0, 0.6);       // the water that runs down the wet stone: the building's middle (x, z), how many lines all round, how much of them
uniform vec4 fade = vec4(-4.0, 16.0, 0.0, 0.0);      // from where to where the building goes from its deeper foot to its paler top
uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.4);      // Ione's own soft shade
varying vec3 wp; varying vec3 wn; varying vec3 nv; varying vec2 sh; varying vec2 uv; varying float ton; varying flat vec4 ps; varying flat vec4 pa; varying flat int flag;

float pool(vec3 p, float lv) {                       // the water's height at a place: the sea, or a pool that holds it higher
	for (int i = 0; i < 4; i++) { float h = pool_y[i]; if (h <= lv || p.y < pool_lo[i] - 0.05 || p.y > pool_hi[i]) continue; vec4 a = pool_box[i]; vec2 q = abs(p.xz - 0.5 * (a.xy + a.zw)) / max(0.5 * (a.zw - a.xy), vec2(0.01)); if ((pool_round[i] > 0.5 ? length(q) : max(q.x, q.y)) < 1.015) lv = h; }
	return lv;
}
void vertex() {
	int m = int(COLOR.r * 255.0 + 0.5); flag = m >> 6; m = min(m & 63, MATS - 1); ps = PS[m]; pa = PA[m]; sh = COLOR.gb; ton = COLOR.a; uv = UV;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	if (pa.a > 2.5 && pa.a < 4.5) {                  // cloth and leaves: they move softly, more in the water's world than out of it
		float k = COLOR.a * (flag == 1 ? 1.0 : 0.25) * (pa.a > 3.5 ? 0.22 : 0.42); vec3 d = vec3(sin(now * 1.7 + wp.x * 1.3 + wp.y * 0.9), 0.35 * sin(now * 1.3 + wp.z), cos(now * 1.45 + wp.z * 1.2 + wp.y * 0.7)) * k; wp += d; VERTEX += inverse(mat3(MODEL_MATRIX)) * d; ton = 0.3;
	}
	vec2 r = normalize(mix(vec2(0.70711, -0.70711), INV_VIEW_MATRIX[0].xz, follow) + vec2(1e-5, 0.0)); nv = vec3(dot(wn.xz, r), wn.y, dot(wn.xz, vec2(-r.y, r.x)));      // the way it looks, as seen from the eye: right, up, toward
}
// the pale stone: cream where it looks up or to the right, rose toward the eye, mauve to the left, the deepest under
vec3 pale(vec3 n) {
	float s = n.x + 0.10 * n.y; vec3 c = mix(vec3(0.610, 0.478, 0.640), vec3(0.880, 0.668, 0.680), smoothstep(-0.85, 0.12, s)); c = mix(c, vec3(1.0, 0.905, 0.780), smoothstep(0.02, 0.70, s)); c = mix(c, vec3(0.735, 0.600, 0.735), 0.55 * smoothstep(-0.80, -1.0, s));      // (a breath of light come back at the far edge of a round thing)
	c = mix(c, vec3(1.0, 0.945, 0.850), smoothstep(0.25, 0.85, n.y)); return mix(c, vec3(0.535, 0.415, 0.590), smoothstep(-0.25, -0.80, n.y));
}
void paint(out vec3 c, vec3 vw, vec2 frag) {
	vec3 n = normalize(nv); float lv = pool(wp, level(wp.xz)), y = wp.y - lv; int kind = int(pa.a + 0.5);
	if (kind == 2) { vec2 q = vec2(uv.x, uv.y * 1.35 - 0.55); c = mix(vec3(1.0, 0.985, 0.91), vec3(1.0, 0.85, 0.58), smoothstep(0.45, 1.45, length(q))); c = mix(vec3(0.45, 0.32, 0.46), c, clamp(lit, 0.0, 1.0)); return; }
	if (kind == 6) { float w = 0.5 + 0.5 * sin(wp.y * 9.0 + now * 7.0 + wp.x * 5.0); c = mix(vec3(0.66, 0.88, 0.88), vec3(0.96, 1.0, 0.99), 0.35 + 0.65 * w * smoothstep(-0.6, 0.7, n.x)); return; }
	float t = 0.5 + 0.5 * (n.x * 0.86 + n.y * 0.42); if (y > 0.0) {
		vec3 p = pale(n); float s = sh.x; float l = dot(p, vec3(0.35, 0.5, 0.15));
		c = mix(p * mix(vec3(1.0), ps.rgb, 1.0 - ps.a), ps.rgb * mix(vec3(0.66, 0.56, 0.72), vec3(1.08, 1.06, 1.02), smoothstep(0.50, 0.90, l)), ps.a);
		if (kind == 1) { c = mix(c * 0.80, c * vec3(1.35, 1.25, 1.30), smoothstep(0.1, 1.1, uv.y)); vec3 fd = (wp - foot.xyz - vec3(0.0, 0.7, 0.0)) * vec3(1.0, 0.8, 1.0); c = mix(c, mix(vec3(1.0, 0.70, 0.36), vec3(1.0, 0.92, 0.70), smoothstep(1.0, 0.2, length(vec2(uv.x * 0.8, uv.y * 1.2 - 0.35)))), 0.95 * smoothstep(1.35, 0.75, length(fd))); if (length(fd) < 1.0) return; }      // a dark window, a little lighter upward
		float deep = 1.0 - smoothstep(fade.x, fade.y, wp.y); c *= mix(vec3(1.0), vec3(0.975, 0.925, 0.935), deep);
		c = mix(c * vec3(0.56, 0.42, 0.60), c * mix(vec3(0.92, 0.83, 0.88), vec3(1.0), smoothstep(0.38, 0.72, s)), smoothstep(0.08, 0.55, s)); c *= 0.92 + 0.27 * min(ton, 0.6);
		float up = 1.0 - smoothstep(0.0, 1.5, y); c = mix(c, c * vec3(0.93, 1.02, 1.03), 0.5 * up * (1.0 - 0.8 * smoothstep(0.0, 0.7, wet_y - wp.y)));      // the sea's light on what stands just over it
		c = wetted(c, normalize(wn), wp, lv, wp.xz - axis.xy, axis.z, axis.w * (1.0 - ps.a), 0.35);
		float d = length((wp - foot.xyz) * vec3(1.0, 1.6, 1.0)); c *= mix(vec3(0.80, 0.74, 0.84), vec3(1.0), smoothstep(foot.w * 0.35, foot.w * 1.3, d));
	} else {
		float s = sh.y; c = pa.rgb; if (kind == 1) { c = mix(vec3(1.0, 0.62, 0.24), vec3(1.0, 0.90, 0.60), smoothstep(1.05, 0.10, length(vec2(uv.x * 0.8, uv.y * 1.2 - 0.35)))); return; }
		c *= mix(vec3(0.62, 0.50, 0.66), vec3(1.06, 1.04, 1.00), smoothstep(0.10, 0.88, t)); c = mix(c * vec3(0.52, 0.38, 0.56), c * mix(vec3(0.88, 0.80, 0.90), vec3(1.0), smoothstep(0.42, 0.80, s)), smoothstep(0.08, 0.55, s)); c *= 0.92 + 0.27 * min(ton, 0.6);
	}
	c = mix(c, mix(vec3(1.0, 0.80, 0.55), vec3(1.0, 0.93, 0.76), smoothstep(0.80, 1.0, ton)), 0.85 * lit * smoothstep(0.60, 0.95, ton));      // the gate's light on the stone about it
}
