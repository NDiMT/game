shader_type spatial; render_mode unshaded, skip_vertex_transform;
// The paint: own colour in three steps (light, shadow, deep) whose borders are torn by the brush, a hard gleam, hatching at the border, lamps in two rings
#include "world.gdshaderinc"
global uniform sampler2D g_shade : filter_nearest, repeat_disable; global uniform vec4 g_box;
global uniform vec4 g_lamp0; global uniform vec4 g_lamp1; global uniform vec4 g_lamp2; global uniform vec4 g_lamp3; global uniform vec4 g_lamp4; global uniform vec4 g_lamp5; global uniform vec3 g_lampc;
uniform vec2 run = vec2(0.);                     // how the brush runs along (speed)
varying vec3 w; varying vec3 n_; varying vec4 col; varying vec4 m;
void vertex(){
	vec3 p = VERTEX, n = NORMAL; if (rig) { p = skin(CUSTOM0, vec4(VERTEX, 1.)); n = skin(CUSTOM0, vec4(NORMAL, 0.)); }
	w = (MODEL_MATRIX * vec4(p, 1.)).xyz; n_ = mat3(MODEL_MATRIX) * n; col = vec4(COLOR.rgb * INSTANCE_CUSTOM.y, COLOR.a); m = vec4(UV2, INSTANCE_CUSTOM.xz);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(lens(w), 1.)); }
float aa(float x){ return smoothstep(-.5, .5, x / max(fwidth(x), .0008)); }
float shade(vec3 p){ vec3 r = normalize(cross(-g_sun, vec3(0., 1., 0.))), u = cross(r, -g_sun), d = p - g_box.xyz; vec3 q = vec3(dot(d, r) / g_box.w, dot(d, u) / g_box.w, dot(d, -g_sun) / 80. + .5);
	if (max(abs(q.x), abs(q.y)) > .98) return 1.; vec2 t = (q.xy * .5 + .5) * vec2(textureSize(g_shade, 0)) - .5, f = fract(t); ivec2 i = ivec2(floor(t)); const vec2 k = vec2(1., 1. / 255.);
	vec4 v = step(vec4(q.z - .0016), vec4(dot(texelFetch(g_shade, i, 0).rg, k), dot(texelFetch(g_shade, i + ivec2(1, 0), 0).rg, k), dot(texelFetch(g_shade, i + ivec2(0, 1), 0).rg, k), dot(texelFetch(g_shade, i + ivec2(1, 1), 0).rg, k)));
	return mix(mix(v.x, v.y, f.x), mix(v.z, v.w, f.x), f.y); }
float lamp(vec4 l, vec3 p, vec3 n, float b){ vec3 d = l.xyz - p; float r = length(d); if (r > l.w * 1.3) return 0.; float k = 1. - r / max(l.w, .01) + (b - .5) * .22 + .25 * (dot(n, d / max(r, .01)) - .4); return step(.02, k) * .5 + step(.42, k) * .5; }
void fragment(){
	vec3 n = normalize(n_); int code = int(m.x + .5); vec3 base = col.rgb;
	vec4 t = texture(g_brush, UV * .31 + run * g_time);
	float edge = (t.r - .5) * .34 * col.a + (t.g - .5) * .16;
	vec3 c;
	if (code == 3) c = base;                                  // ink
	else if (code == 2) c = base * 1.06;                       // shines
	else {
		base *= 1. + ((t.g - .5) * .16 + step(.80, t.r) * .07 - step(t.r, .14) * .09) * col.a;
		float d = dot(n, g_sun); float s = aa(shade(w + n * .06) - .5 + edge * .25);
		float lit = aa(d - .16 + edge * .8) * s, deep = aa(m.y + edge * .9 - .5 + clamp(-n.y - .5, 0., .5) * .8 - d * .12);
		float y = dot(base, vec3(.3, .55, .15));
		vec3 sh = mix(vec3(y), base, 1.18) * g_shd + g_deep * .10; vec3 li = base * g_lit;
		if (code == 4) { lit = mix(1., lit, .35); deep = 0.; }
		c = mix(sh, li, lit); c = mix(c, c * g_deep, deep);
		// hatching in the shadow, next to its border
		float hz = aa(.15 - texture(g_brush, UV.yx * .55 + .3).b) * step(0., .18 - abs(d + .10)) * (1. - lit) * s * col.a; c = mix(c, c * .72, hz * step(float(code), 3.));
		if (code == 1) { float g = aa(.16 - abs(d - .62 + edge * .3)) * s; c = mix(c, c * .45 + g_hi * .62, g); float h = aa(.05 - abs(d + .25)); c = mix(c, c * 1.5 + .05, h * .6); }
		else { float g = aa(d - .90 + edge * .3) * s; c = mix(c, c * .78 + g_hi * .26, g * step(.02, col.a)); }
		float L = max(max(max(lamp(g_lamp0, w, n, t.r), lamp(g_lamp1, w, n, t.r)), max(lamp(g_lamp2, w, n, t.r), lamp(g_lamp3, w, n, t.r))), max(lamp(g_lamp4, w, n, t.r), lamp(g_lamp5, w, n, t.r)));
		c = mix(c, max(c, base * g_lampc), L);
	}
	float f = clamp((distance(lens(w), g_eye) - g_air.x) / (g_air.y - g_air.x), 0., 1.); f = f * g_air.z * (code == 2 ? .4 : 1.);
	c = mix(c, mix(g_haze2, g_haze, smoothstep(-26., 14., w.x + (t.g - .5) * 9.)), f);
	ALBEDO = to_s(c); }
