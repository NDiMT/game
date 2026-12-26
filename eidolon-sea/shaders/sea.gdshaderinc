// the sea, for every level: sea.gdshader is the great woman's, sea_tower.gdshader any building's (tools/shore.py makes the map each reads)
#include "res://shaders/common.gdshaderinc"
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear; uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2;
#define SEA
#include "res://shaders/sky.gdshaderinc"
uniform vec3 sea_c = vec3(1.0);      // the water's tone from this side
uniform float px_u = 0.02; uniform float clear_k = 0.0; uniform vec4 ring = vec4(0.0, 0.0, -1.0, 0.0);
uniform sampler2D shore_t : repeat_disable, filter_linear;                    // how far each place on the sea is from her, for every height of it (tools/shore.py): x from her very outline, y from a tight band about her and her hands
uniform sampler2D water_t : repeat_enable, filter_linear;                      // the water's own pattern, a piece of 21 metres without a seam (tools/water.py): red the net of light on it, green its large soft tones
uniform vec4 rip_t = vec4(-9.0); uniform vec4 rip_k = vec4(0.0);              // the rings that go out from her: when each left the line, how strong
uniform float stir = 0.0; uniform vec4 bare = vec4(0.0);   // how lively the foam still is; a small thing just coming through the water (its place, how near)
uniform vec2 far_l = vec2(-0.5, 15.0);                                          // where behind her the sea begins to be lost in the air, and where it is lost
uniform vec4 body = vec4(4.8, -9.8, -11.0, 1.0);      // what stands in it: half its breadth, the height of its foot, below which nothing is, how broad it is beside her
uniform vec4 map = vec4(-6.0, 4.31507, 63.0, 8.0);                              // the map: its lowest height, sheets a metre, the last sheet, sheets in a row
uniform vec2 mid = vec2(-0.6, -0.07);                                    // the axis of what stands in the sea
uniform float sunk = 0.0;                                                     // awake, her hand no longer floats: then the water meets only the round steps of the gate (the map has the hand at the water)
uniform vec4 raft[6];                                                         // what floats: its middle (x, z), half its breadth (under half a metre: a round float; none after a 0), how far the water has left it: its foam closes in on it
#ifdef WOMAN
#define SEEN mix(vec3(0.555, 0.085, 0.10), textureLod(scr, u + di * into, 0.0).rgb, smoothstep(0.20, 0.32, distance(q, vec3(-0.47, 0.28, 1.47))))
#define BESIDE max(smoothstep(-0.04, 0.05, max(abs(wp.x - 1.17) - 0.36, abs(wp.z + 0.13) - 0.46)), smoothstep(0.78, 0.95, sea))
#else
#define SEEN textureLod(scr, u + di * into, 0.0).rgb
#define BESIDE 1.0
#endif
uniform vec4 lostp = vec4(0.0);                                              // Ione lost in it: where, and how far gone
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wp.y = mix(level(wp.xz), sea, smoothstep(9.0, 16.0, length(wp.xz))) + 1.6 * px_u; VERTEX.y = wp.y - MODEL_MATRIX[3].y; NORMAL = vec3(0.0, 1.0, 0.0); }
vec2 tile(float i, vec2 q) { ivec2 o = ivec2(vec2(mod(i, map.w), floor(i / map.w)) * 96.0), a = ivec2(floor(q)), b = min(a + 1, ivec2(95)); vec2 f = fract(q); return mix(mix(texelFetch(shore_t, o + a, 0).rg, texelFetch(shore_t, o + ivec2(b.x, a.y), 0).rg, f.x), mix(texelFetch(shore_t, o + ivec2(a.x, b.y), 0).rg, texelFetch(shore_t, o + b, 0).rg, f.x), f.y); }
vec2 shore(vec3 p) { vec2 q = p.xz / 0.15 + 47.5, c = clamp(q, vec2(0.0), vec2(95.0)); float l = clamp((p.y - map.x) * map.y, 0.0, map.z - 0.001), i = floor(l); vec2 g = mix(tile(i, c), tile(i + 1.0, c), l - i); return (1.8 * g - 0.3) / (1.0 - g) + 0.15 * length(q - c); }
float soft(float r) { return 1.0 - smoothstep(0.65, 1.1, r); }                // a look's weight, by how far out it is
void fragment() {
	vec2 u0 = SCREEN_UV, px = 1.0 / VIEWPORT_SIZE; mat4 M = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX; float T = now;
	#define UNDER(u) (M * vec4((u) * 2.0 - 1.0, textureLod(dep_t, (u), 0.0).r * 2.0 - 1.0, 1.0)).xyz
	float x = dot(wp.xz, ex), v = dot(wp.xz, ev), hx = x - dot(mid, ex), hv = v - dot(mid, ev) - 0.474, foot = (sea - max(body.y, sea - 20.0 - 22.0 * clear_k)) * 1.74;      // x along the screen, v toward the eye; at v = foot the look goes down to her foot
	float hz = haze(x), y = v - 0.5 * hz, far = clamp((-hv + far_l.x + 0.55 * hz) / (far_l.y + far_l.x), 0.0, 1.0); far = far * far * (3.0 - 2.0 * far); ALBEDO = vec3(1.0); ALPHA = 0.0;
	if (far < 0.999) {      // (where the sea is lost in the air, a third of the picture, there is nothing to work out)
	// she, under it: soft, looks taken round about in a spiral (only where something of her can be)
	vec2 dd = shore(wp);
#ifdef WOMAN
	dd = mix(dd, vec2(length(wp.xz - vec2(-0.90, -0.06)) - (sea > 8.22 ? 1.013 : 1.07)), sunk);
#else
	for (int i = 0; i < 6; i++) { vec4 b = raft[i]; if (b.z <= 0.0) break; vec2 e = wp.xz - b.xy, o = normalize(b.xy), q = abs(vec2(dot(e, o), dot(e, vec2(-o.y, o.x)))) - b.z + 0.16; dd = min(dd, vec2((b.z < 0.5 ? length(e) - b.z : length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 0.16) + 3.0 * b.w)); }      // (a raft lies square to the house's middle, its corners round; a float is round)
#endif
	float d = dd.x, th = atan(wp.z - mid.y, wp.x - mid.x), bend = smoothstep(0.0, 1.6, d);
	vec2 us = u0 + vec2(bend * (0.012 + 0.014 * mv) * sin(v * 0.8 - T * 0.7), 0.055 * clamp(d, 0.0, 4.0)) / px_u * px;      // as things under water are seen: a little raised, swaying slowly, nothing of it at the line
	vec3 h = UNDER(us), b = vec3(0.0), h0 = UNDER(u0);
	if (level(h.xz) - h.y < 0.0 && level(h0.xz) - h0.y > 0.0) { us = u0; h = h0; }
	float dep = level(h.xz) - h.y, k = 0.0; bool on = h.y > body.z && dep > -4.0 * px_u;
	float lw = lostp.w * (1.0 - smoothstep(0.6, 1.0, length(vec2(x - dot(lostp.xz, ex), (v - dot(lostp.xz, ev) - (sea - lostp.y) * 1.74) * 0.5))));
	float dep0 = level(h0.xz) - h0.y; vec2 gd = vec2(dFdx(dep0), dFdy(dep0)) / px_u, od = fract(FRAGCOORD.xy * 0.5) * 2.0 - 0.5; float gr = length(gd), e = 0.0, four = 0.0; vec4 she = vec4(0.0);
	bool hers = abs(hx) < body.x && hv > -0.4 - body.x && hv < body.x - 0.4 + foot;
	if (hers) {
		int looks = 13; float wide = 0.030 * (1.0 - 0.85 * clear_k), d0 = on ? max(dep, 0.0) : max((hv + 1.0) * 0.577, 0.02), thin = 1.35 * px_u, into = on ? -0.9 : 0.9, lo = min(body.y + 4.8, sea - 0.6), dm = dep < 0.02 ? -5.0 * px_u : 0.0, a = 0.0, st = 0.0, sw = 0.0;
		e = max(0.012 + wide * min(d0, 6.0) + 0.10 * lw, thin); four = smoothstep(5.0, 6.5, e / px_u); float n = floor(od.x + 0.5) + 2.0 * floor(od.y + 0.5), s4 = smoothstep(6.0, 9.0, e / px_u), a0 = 0.7 + n * 1.76 * s4;      // where she is truly soft, four neighbours share their looks: each takes its own quarter of the spiral
		for (int i = 0; i < looks; i++) {
			float rr = sqrt((float(i) + mix(0.4, 0.25 * n + 0.125, s4)) / float(looks)) * e, te = soft(rr / e); vec2 di = vec2(cos(a0), sin(a0)) * px, u = us + di * rr / px_u; a0 += 2.3999632; vec3 q = UNDER(u); float g = level(q.xz) - q.y;
			if (q.y < body.z) { sw += te; continue; } if (g < dm) { if (!on) sw += te; continue; }
			float own = max(0.012 + wide * clamp(g, 0.0, 6.0) + 0.10 * lw, thin), t = soft(rr / own), f = (1.0 - smoothstep(0.0, mix(17.0, 34.0, clear_k), g)) * smoothstep(body.y - 0.15, lo, q.y) * (1.0 - lostp.w * (1.0 - smoothstep(0.70, 0.80, distance(q, lostp.xyz))));
			if (on) sw += t; else { t *= clamp(e * e / (own * own), 1.0, 3.0); sw += te; }            // beside her each look counts as far as she herself is soft there
			st += t; f *= t; a += f; b += SEEN * f; }      // (a pale fleck in her robe's picture, under her sleeve, is laid over; the colour is taken a pixel further in on her, where her outline has none of the air's in it)
		if (a > 0.0) { b /= a; k = min(1.25 * st / sw, 1.0) * a / st; b = mix(b, b * 0.50 + vec3(0.54, 0.27, 0.53), smoothstep(0.0, 0.80, 1.0 - a / st) * (1.0 - 0.6 * clear_k)); she = vec4(b * k, k); }      // (red goes to rose and mauve, as light as the water: straight to it, it would go grey, or dark)
	}
	vec4 all = she + dFdx(she) * (0.5 - step(0.5, od.x)); all += dFdy(all) * (0.5 - step(0.5, od.y)); she = clamp(mix(she, all, four), 0.0, 1.0); k = she.a * smoothstep(0.0, 0.03, she.a); b = min(she.rgb / max(she.a, 0.004), vec3(1.0));      // (a browser may take these differences roughly, one for the four: never let that go under nothing or over white)
	float open = 1.0 - smoothstep(0.0, 0.35, k);                                // where she is not: no light of the water lies over her
	// its colour: pale far off, sea-green about her, a deep calm blue toward the eye
	vec3 w = mix(vec3(0.755, 0.91, 0.89), vec3(0.43, 0.795, 0.805), smoothstep(-15.0, 1.0, y)); w = mix(w, vec3(0.235, 0.68, 0.75), smoothstep(-3.0, 13.0, y)); w = mix(w, vec3(0.245, 0.575, 0.735), smoothstep(5.0, 36.0, y)); vec3 sk = round_sky(x, 0.5); w = mix(w * sea_c, sk * vec3(0.90, 1.0, 0.99), 0.40 * smoothstep(1.0, -14.0, y));
	float sx = (u0.x - sun.x) * VIEWPORT_SIZE.x * px_u; w = mix(w, orb_l, 1.9 * orb.a * exp(-sx * sx / 10.0) * smoothstep(1.0, -8.0, v));      // the sun's light lies on the far water
	// the sun's sheen, or the moon's: one calm broad light on the water below it, wider toward the eye. It goes with it as the eye goes round, and never breaks into bits
	float mist = smoothstep(-16.0, -5.0, y); w = mix(w, mix(orb.rgb, vec3(1.0), 0.2), 0.40 * exp(-sx * sx / (3.0 + 0.30 * max(v + 14.0, 0.0))) * smoothstep(17.0, -6.0, v) * open * mist);
	if (open > 0.004 && y > -16.0) {
		// THE WATER'S PATTERN is of the world, never of the look: a wide net of light, as a still clear sea has it, over large soft tones. All ways alike (tools/water.py), so from every side the same shapes lie there, only turned; it drifts a few centimetres a second and sways a little
		vec2 q = wp.xz + vec2(sin(wp.z * 0.31 + T * 0.23), sin(wp.x * 0.27 - T * 0.19 + 1.0)) * 0.16 + T * vec2(0.030, 0.018); float net = textureLod(water_t, q / 21.0, 0.0).r, tone = textureLod(water_t, wp.xz / 34.0 + T * 0.0006 + 0.37, 0.0).g - 0.5, calm = smoothstep(0.2, 2.2, d) * mist * (1.0 - smoothstep(0.0, 0.15, k));
		w += vec3(0.10, 0.13, 0.10) * tone * calm; w = mix(w, vec3(0.87, 0.97, 0.945), 0.09 * (net - 0.24) * calm * (0.35 + 0.85 * smoothstep(-0.18, 0.20, tone)));
	}
	// about her: the water a little deeper where she goes into it, and the rings that leave her as the sea moves, broken into long arcs
	w = mix(w, vec3(0.30, 0.715, 0.77), 0.55 * exp(-d * d / 1.3) * open);
	if (dot(rip_k, vec4(1.0)) > 0.004 && open > 0.004 && dd.y < 3.6) {      // (none while the sea is still)
		float wob = 0.06 * sin(wp.x * 0.9 + T * 0.4) + 0.05 * sin(wp.z * 1.1 - T * 0.3 + 1.0), up1 = 0.0, dn1 = 0.0;
		for (int i = 0; i < 4; i++) { float a = T - rip_t[i], R = 0.10 + 1.20 * a - 0.10 * a * a, z = (dd.y + wob - R) / (0.16 + 0.11 * a), q = rip_k[i] * smoothstep(0.0, 0.5, a) * pow(max(1.0 - a / 3.0, 0.0), 1.3) * smoothstep(-1.4, 0.5, sin(th * 2.0 + float(i) * 2.1) + 0.5 * sin(th * 3.0 - float(i))); up1 += q * exp(-z * z); z += 1.9; dn1 += q * exp(-z * z * 0.7); }
		w = mix(w, w * vec3(0.78, 0.92, 0.95), min(0.45 * dn1, 0.5) * open); w = mix(w, vec3(0.93, 1.0, 0.98), min(0.62 * up1, 0.58) * open);
	}
	w = mix(w, b, k * 0.98);
	// the foam where the water meets her: a soft white hem with a scalloped edge, lying flat, so it is broad at her sides and thin before her; it breathes, and spreads while the sea moves
	if (d < 1.35) {
	vec3 ha = UNDER(u0 + vec2(4.0 * px.x, 0.0)), hb = UNDER(u0 + vec2(0.0, 4.0 * px.y)); float g3 = length(vec2(level(ha.xz) - ha.y - dep0, level(hb.xz) - hb.y - dep0)) / (4.0 * px_u);
	float inn = smoothstep(-0.28, -0.04, dd.y), sc = abs(sin(wp.x * 2.3 + 0.8 * sin(wp.z * 1.3 + T * 0.23) + T * 0.10) * sin(wp.z * 2.3 + 0.8 * sin(wp.x * 1.1 - T * 0.19) + 1.0)), fw = (0.105 + 0.12 * stir) * mix(0.55 + 1.5 * sqrt(sc), 0.72, 0.6 * k) * (1.0 + 0.12 * sin(T * 0.5 + th)) * mix(0.32, 1.0, inn) * (1.0 - bare.w * (1.0 - smoothstep(0.7, 1.3, distance(wp.xz, bare.xz)))), fe = 0.030 + 0.02 * stir + px_u, wall = (on ? max(smoothstep(0.10, 0.35, g3), smoothstep(1.2, 2.0, dep0)) : 1.0) * BESIDE, fo = fw * 1.7 + 0.10 + 0.075 * sin(wp.x * 1.9 - T * 0.3) * sin(wp.z * 1.3 + 0.9 * sin(wp.x * 0.7) + T * 0.2);
	w = mix(w, vec3(0.86, 0.985, 0.965), (0.30 + 0.22 * stir) * (1.0 - clear_k) * (1.0 - smoothstep(fo - 0.13, fo + 0.13, d)) * open * wall);
	w = mix(w, vec3(0.97, 1.0, 1.0), (1.0 - 0.6 * clear_k) * 0.95 * wall * (1.0 - smoothstep(fw - fe, fw + fe, d)));      // (never over a floor just under the water (one far down is no matter), nor within her balcony's rails; thinner where she stands close about it: between her and her hand)
	}
	if (h0.y > body.z && dep0 < 0.12 && distance(h0, UNDER(u0 + vec2(0.0, 0.045 / px_u * px.y))) < 0.45) w = mix(w, vec3(0.97, 1.0, 1.0), 0.95 * (1.0 - clear_k) * smoothstep(0.10, 0.35, gr) * smoothstep(0.55, 0.90, k) * (1.0 - smoothstep(min(0.028, 1.9 * px_u), min(0.028, 1.9 * px_u) + 2.0 * px_u, max(length(h0.xz - wp.xz) * 0.5, abs(dep0) / max(gr, 0.05)))));      // (never without a fine line, measured on the screen, wherever she truly meets it: under the balcony, at a fold of her robe)
	if (ring.z >= 0.0) { float rr = length(wp.xz - ring.xy), s = 0.0; for (int i = 0; i < 3; i++) { float q = ring.z * 2.4 - float(i) * 0.9; s += (1.0 - smoothstep(0.03, 0.16, abs(rr - q))) * step(0.0, q) * exp(-q * 0.5); } w = mix(w, vec3(1.0), clamp(s, 0.0, 0.6) * min(2.0 * ring.w, 1.0) * (1.0 - k)); }
	ALBEDO = w + (an(FRAGCOORD.xy + 7.0) - 0.5) / 255.0; ALPHA = (1.0 - far) * smoothstep(0.98, 1.5, length((u0 - sun) * vec2(1.0, VIEWPORT_SIZE.y * px.x) / sun_r));      // (no wave ever lies over the sun)
	}
}
