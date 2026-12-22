// The still sea at any height. Under it she herself, only blurred, going softly into the water toward her foot; on the open water
// the marble's image and the sky; one soft white line where it meets her. Nothing of the reflection ever lies over her.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear_mipmap; uniform sampler2D dep_t : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D sky : repeat_disable, filter_linear; uniform sampler2D refl : repeat_disable, filter_linear;
uniform vec4 view = vec4(0.0, 0.0, 1536.0, 2752.0); uniform float clear_k = 0.0; uniform vec4 ring = vec4(0.0, 0.0, -1.0, 0.0);
varying vec3 wp;
const vec2 Z = vec2(1536.0, 2752.0);
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float srgb1(float x){ return x; }
void fragment(){
	vec2 su = SCREEN_UV, px = 1.0 / view.zw, X = view.xy + su * view.zw; float T = now, S = sea * 100.0; mat4 M = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX;
	#define UNDER(u) (M * vec4((u) * 2.0 - 1.0, textureLod(dep_t, (u), 0.0).r * 2.0 - 1.0, 1.0)).xyz
	float q = 1.0 + 0.5 * mv - 0.45 * clear_k, Yw = X.y + 36.0 * sin(X.x * 0.0041 + 0.6 + T * 0.05) + 15.0 * sin(X.x * 0.0107 - X.y * 0.003 + T * 0.07);      // (no ripple lies level across the whole picture: it would read as a horizon)
	float r1 = (fb(vec2(X.x * 0.0032 + T * 0.06, Yw * 0.0085 - T * 0.10)) - 0.5) * q, r2 = (fb(vec2(X.x * 0.0075 - T * 0.05, Yw * 0.021 + T * 0.08)) - 0.5) * q;
	vec3 se = texture(sky, mr((X + vec2(r2 * 22.0, r1 * 34.0 + r2 * 9.0)) / Z)).rgb; se += (r1 * 0.055 + r2 * 0.035) * smoothstep(700.0, 2500.0, X.y) * vec3(1.05, 0.95, 0.9);
	vec3 w = se, h = UNDER(su); float dep = (level(h.xz) - h.y) * 100.0, bot = -2.6; bool on = h.y > bot; float dx = on ? max(dep, 0.0) : 1e5, b = 0.0;
	for (int i = 0; i < 4; i++) { vec2 o = (i == 0 ? vec2(26.0, 0.0) : i == 1 ? vec2(-26.0, 0.0) : i == 2 ? vec2(0.0, 26.0) : vec2(0.0, -26.0)) * px; float y = UNDER(su + o).y; if (y > bot && y < sea) dx = min(dx, (sea - y) * 100.0 + (on ? 1e5 : 0.0)); }
	if (dx < 9e4) {
		float low = 1.0 - smoothstep(80.0, 330.0, S), rel = dx / (max(S, 0.0) + 14.0), d1 = smoothstep(0.0, 260.0, dx);
		float lod = mix(0.0, 2.75, smoothstep(0.0, mix(170.0, 45.0, low), dx)) + 0.75 * smoothstep(170.0, 1100.0, dx) + 2.2 * smoothstep(0.12, 0.90, rel); lod *= mix(1.0, smoothstep(180.0, 900.0, dx) * 0.8, clear_k);          // (as she wakes the water about her face clears)
		vec2 uc = su + vec2(r1 * 30.0 + r2 * 5.0, r2 * 20.0 + r1 * 16.0) * d1 * px; float e2 = exp2(lod) * 1.9, ls = max(0.0, lod + log2(1.42 * VIEWPORT_SIZE.x * px.x)); vec4 a = vec4(0.0); float sw = 0.0, lv = level(h.xz), full = max(S, 0.0) + 14.0;
		float an = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) * 6.2831853;
		for (int i = 0; i < 13; i++) {                                                        // she herself, soft: looks taken round about in a turning spiral
			float rr = sqrt(float(i) / 12.0), g = 1.0 - 0.72 * rr; vec2 u = uc + vec2(cos(an), sin(an)) * rr * e2 * px; an += 2.3999632; float y = UNDER(u).y; sw += g; if (y < bot || y > sea + 0.08) continue;
			float dd = (lv - y) * 100.0, fr = clamp(1.0 - dd / (full * mix(1.0, 0.9, low)), 0.0, 1.0), go = dd <= 0.0 ? 1.0 : mix(fr * sqrt(fr), fr * (2.0 - fr) * smoothstep(0.0, 0.35, fr), clear_k * smoothstep(0.45, 0.8, fr)) * (1.0 - 0.42 * low * smoothstep(0.0, 8.0, dd)); b += g * smoothstep(0.0, 0.24, go); g *= go; a += vec4(textureLod(scr, u, ls).rgb * g, g);
		}
		b /= sw; vec3 c = a.rgb / max(a.a, 1e-4); a.a /= sw;
		if (low > 0.01) {                                                                        // little of her is under: she thins toward her outline too, or her hem would end as if cut
			float cv = 0.0, an2 = an; for (int i = 0; i < 9; i++) { float y = UNDER(su + vec2(cos(an2), sin(an2)) * (34.0 + 46.0 * fract(float(i) * 0.618)) * px).y; an2 += 2.3999632; cv += y > bot ? 1.0 : 0.0; } a.a *= mix(1.0, smoothstep(0.42, 0.98, cv / 9.0), low * smoothstep(4.0, 60.0, dx));
		}
		float g0 = dot(c, vec3(0.3, 0.59, 0.11)); vec3 body = g0 + (c - g0) * 1.06; body = ((body - 0.5) * 1.05 + 0.492) * mix(vec3(1.0), vec3(0.955, 0.985, 1.035), smoothstep(0.0, 300.0, dx));
		w = mix(se, mix(body, se, (0.05 + 0.21 * (1.0 - exp(-max(dx - 20.0, 0.0) / 1000.0))) * (1.0 - 0.8 * clear_k)), clamp(a.a, 0.0, 1.0));
	}
	float open = 1.0 - b; vec4 rc = texture(refl, vec2(su.x, 1.0 - su.y) + vec2(r2 * 9.0 + r1 * 30.0, -(r1 * 60.0 + r2 * 12.0)) * px); w = mix(w, rc.rgb / max(rc.a, 0.02) * vec3(0.90, 0.91, 0.965), 0.68 * (1.0 - 0.75 * clear_k) * open * smoothstep(0.1, 0.9, rc.a));
	float rp = fb(vec2(X.x * 0.0036 + T * 0.05, Yw * 0.0135 - T * 0.11)) - 0.5; w += (1.0 - smoothstep(0.0, 0.05, abs(rp))) * (0.030 + 0.045 * mv) * smoothstep(500.0, 1300.0, X.y) * open; w += clamp(r1 + r2 * 0.4, 0.0, 1.0) * smoothstep(200.0, 1500.0, X.x) * smoothstep(700.0, 1500.0, X.y) * 0.10 * vec3(1.0, 0.88, 0.78) * open;
	// the white line
	float sl = length(vec2(dFdx(h.y), dFdy(h.y))) * 100.0 * VIEWPORT_SIZE.x * px.x, n3 = fb(vec2(X.x * 0.013 + 3.0, X.y * 0.017 + T * 0.22));
	if (on) { float di = max(dep, 0.0) * 0.96 / clamp(sl, 0.16, 1.0); float f = exp(-sq(max(di - 3.0 - 4.0 * n3, 0.0) / (3.9 + 4.4 * n3 + 8.0 * mv))) * (0.52 + 0.42 * smoothstep(0.25, 0.65, n3)); w = mix(w, vec3(0.985, 0.985, 1.0), exp(-di / 34.0) * 0.16); w = mix(w, vec3(0.985, 0.99, 1.0), clamp(f, 0.0, 1.0)); }
	if (ring.z >= 0.0) { float r = length((wp.xz - ring.xy) * vec2(1.0, 1.0)); float o = 0.0; for (int i = 0; i < 2; i++) { float a = ring.z * 2.6 - float(i) * 0.9; o += (1.0 - smoothstep(0.0, 0.06 + 0.05 * a, abs(r - a))) * step(0.0, a) * exp(-a * 0.9); } w = mix(w, vec3(1.0), clamp(o * ring.w, 0.0, 0.6) * open); }
	w += exp(-dot((X - vec2(1560.0, 430.0)) / vec2(620.0, 760.0), (X - vec2(1560.0, 430.0)) / vec2(620.0, 760.0))) * 0.045 * vec3(1.0, 0.86, 0.70); w += (h1(FRAGCOORD.xy + fract(T) * 61.0) - 0.5) / 255.0 * 1.3;
	ALBEDO = lin(w);
}
