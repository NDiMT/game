shader_type spatial; render_mode unshaded, cull_disabled, skip_vertex_transform;
// Everything that has no body: smoke, fire, flashes, rings, sparks, lines of speed. One square each, painted shapes with hard edges, no blending.
// INSTANCE_CUSTOM: kind, seed, age 0..1, turn.  kinds 0 smoke  1 star of fire  2 ring  3 streak (along the local x)  4 glow lump (fire in layers)  5 dark storm  6 impact lines  7 wind stroke  8 beam of a lamp
#include "res://picture/pen.gdshaderinc"
global uniform vec3 g_lit; global uniform vec3 g_shd; global uniform vec3 g_haze; global uniform vec3 g_haze2; global uniform vec4 g_air; global uniform vec3 g_ink; uniform vec3 g_deep = vec3(.66, .54, .74);
uniform sampler2D wash : filter_linear_mipmap, repeat_enable;
global uniform vec4 g_lamp0; 
varying vec2 p; varying flat vec4 k; varying flat vec4 col; varying float fog; varying vec3 w0;
// COLOR.a > .5: posed anew every frame (picture.gd air() dab()): the matrix holds size and place.   COLOR.a < .5: born once (picture.gd born()), everything after that happens here, 12 times a second from its birth:
//   column 0 size, birth, life   1 speed   2 pull down, drag, how much of the wind of the train takes it   origin.   INSTANCE_CUSTOM: kind, seed, turn, and how late in its life it starts to be eaten.   kind 9: fire that becomes smoke
void vertex(){
	k = INSTANCE_CUSTOM; col = COLOR; p = VERTEX.xy * 2.; vec3 o = MODEL_MATRIX[3].xyz, X = MODEL_MATRIX[0].xyz, Y = MODEL_MATRIX[1].xyz; bool there = true;
	if (col.a < .5) {
		float s = X.x, t = g_time - X.y, life = X.z, q; vec3 v = Y, m = MODEL_MATRIX[2].xyz; there = t > -.1 && t < life; t = max(floor(t * 12. + .01) / 12., 0.); q = t / life; float e = m.y > .01 ? (1. - exp(-m.y * t)) / m.y : t; float age = k.w + q * (1.15 - k.w), b = 1. - pow(1. - min(q * 2.2, 1.), 3.); int kd = int(k.x + .5);
		o += v * e - vec3(g_speed * m.z * max(t - .08, 0.) * min(t * 1.6, 1.), .5 * m.x * t * t, 0.);
		if (kd == 9) { s *= .55 + .55 * b; age = q < .5 ? q * .95 : q * 1.2; k.x = q < .5 ? 4. : 0.; }
		else if (kd == 1) { s *= q < .30 ? 1. : q < .65 ? 1.25 : .72; k.z += floor(t * 12.) * .7; }
		else if (kd == 2) s *= .35 + .75 * b;
		else if (kd == 4) s *= .6 + .4 * b;
		else if (kd == 6) { s *= .7 + .5 * b; k.z += floor(t * 12.) * .4; }
		else s *= .45 + .55 * b + .35 * q;
		if (kd == 3 || kd == 7) { vec3 d = v * exp(-m.y * t) - vec3(0., m.x * t, 0.); float l = length(d); X = d / max(l, .01) * s * clamp(l * .22, .7, 7.) * (1. - q * .5); Y = vec3(0., s * .34 * (1. - q * .6), 0.); } else { X = vec3(s, 0., 0.); Y = vec3(0., s, 0.); }
		k.w = k.z; k.z = age; }
	o = roll(o); w0 = o; vec3 v = (VIEW_MATRIX * vec4(o, 1.)).xyz;
	if (k.x > 2.5 && k.x < 3.5 || k.x > 6.5) { vec3 a = (VIEW_MATRIX * vec4(X, 0.)).xyz; vec2 d = normalize(a.xy + vec2(1e-5)); v += a * VERTEX.x + vec3(-d.y, d.x, 0.) * length(Y) * VERTEX.y; }
	else { float c = cos(k.w), s = sin(k.w); vec2 q = VERTEX.xy * vec2(length(X), length(Y)); v.xy += vec2(c * q.x - s * q.y, s * q.x + c * q.y); v *= 1. - min(length(X) * (k.x > .5 && k.x < 2.5 || k.x > 5.5 ? .8 : .28), 3.) / length(v); }
	POSITION = there ? PROJECTION_MATRIX * vec4(v, 1.) : vec4(9., 9., 9., 1.); fog = clamp((length(v) - g_air.x) / (g_air.y - g_air.x), 0., 1.) * g_air.z; }
float lobes(float a, float n, float s){ float q = a / 6.2832 * n + s; float i = floor(q), f = fract(q) - .5; float h = fract(sin(mod(i, n) * 12.9 + s * 78.2) * 43758.5); return sqrt(max(1. - f * f * 3.6, 0.)) * (.55 + .45 * h); }
void fragment(){
	float a = atan(p.y, p.x), r = length(p); vec4 t = texture(wash, p * .30 + k.y * vec2(3.7, 1.9)); float e = (t.r - .5); vec3 c = col.rgb; float cw = cos(k.w), sw = sin(k.w); vec2 S = vec2(cw * .72 + sw * .69, -sw * .72 + cw * .69); int kind = int(k.x + .5);
	if (kind == 0 || kind == 5) {
		float R = .70 + .25 * lobes(a, 7. + floor(k.y * 3.), k.y * 5.) - .05; float d = R + e * .05 - r; d -= step(.35, k.z) * max(k.z - .35, 0.) * (t.g * 1.35 - .1); if (d < 0.) discard;
		vec2 dir = p / max(r, .001); float side = -dot(dir, S); float wd = .035 + .075 * smoothstep(-.5, .9, side); wd *= step(.16, texture(wash, vec2(a * .16 + k.y, k.y * 3.)).g);
		vec2 q = p - S * .30; float aq = atan(q.y, q.x); float in1 = .50 + .20 * lobes(aq, 6., k.y * 9. + .3) + e * .10 - length(q); vec2 q2 = p - S * .50; float in2 = .22 + .13 * lobes(atan(q2.y, q2.x), 5., k.y * 4.) + e * .12 - length(q2);
		vec3 sh = c * mix(vec3(1.), g_shd, .95) , de = sh * g_deep; vec3 li = mix(c, vec3(1., .93, .78), .25) * g_lit; if (kind == 5) { li = c * 1.0; sh = c * .72; de = c * .50; }
		vec3 o = mix(sh, de, step(.30, side * r + e * .3)); o = mix(o, li, step(0., in1)); if (kind == 0) o = mix(o, mix(li, vec3(1., .97, .86), .55), step(0., in2));
		float hook = abs(length(p + S * .10 - vec2(.10, -.05)) - .34 - .05 * sin(a * 3. + k.y * 20.)); float arc = step(hook, .022 + .018 * sin(a * 2. + k.y * 9.)) * step(.35, sin(a + k.y * 31.)) * step(k.z, .6); o = mix(o, mix(g_ink, de, .35), arc * (kind == 5 ? .5 : 1.));
		float L = 1. - distance(w0, g_lamp0.xyz) / max(g_lamp0.w * 1.15, .01); if (kind == 0) o = mix(o, max(o, vec3(1., .66, .34) * (.55 + .45 * c)), step(0., L + e * .3 + .25 * (-p.y)) * step(.01, g_lamp0.w));
		if (d < wd) o = kind == 5 ? c * .42 : g_ink; c = mix(o, mix(g_haze2, g_haze, smoothstep(-20., 2., w0.x)), fog * (kind == 5 ? .35 : 1.)); }
	else if (kind == 1) {                                                                   // star: uneven rays, five paints
		float n = 11.; float q = a / 6.2832 * n + k.y * 7.; float i = floor(q), f = abs(fract(q) - .5) * 2.; float h = fract(sin(mod(i, n) * 51.3 + k.y * 91.) * 4375.5); float R = mix(.34, .58 + .42 * h, pow(1. - f, 1.5)) + e * .07; float d = R - r; if (d < 0.) discard; float z = r / R;
		c = vec3(.86, .20, .30); c = mix(c, vec3(1., .50, .16), step(z, .86 + e * .1)); c = mix(c, vec3(1., .79, .24), step(z, .66 + e * .14)); c = mix(c, vec3(1., .97, .80), step(z, .44 + e * .2)); if (d < .035 * (1. + 1.4 * step(.5, h)) * step(.28, f + h * .3)) c = g_ink; }
	else if (kind == 2) {                                                                   // ring of smoke, seen askew
		vec2 q = p * vec2(1., 1.); float R = .74 + .05 * lobes(a, 9., k.y * 5.); float W = mix(.24, .12, k.z) * (.75 + .5 * lobes(a, 9., k.y * 5.)); float d = W - abs(length(q) - R) + e * .05 - step(.55, k.z) * (k.z - .55) * t.g * .8; if (d < 0.) discard; float in_ = length(q) - R; c = mix(c * g_shd, mix(c, vec3(1., .95, .82), .5), step(-.02 + e * .1, in_ * 2.2 * sign(dot(p, S)) + .03)); if (d < .045) c = g_ink; }
	else if (kind == 3) { float y = abs(p.y) / max(.05, (1. - pow(abs(p.x * .5 + .5 - .78) / .78, 1.6))); if (y > 1. + e * .5) discard; c = mix(c, vec3(1., .97, .82), step(y, .5) * step(.1, p.x)); }
	else if (kind == 4) { float R = .78 + .20 * lobes(a, 8., k.y * 5.) + e * .07; float d = R - r; d -= k.z * t.g * .8; if (d < 0.) discard; vec2 q = p + S * .12; float z = length(q) / R; vec3 o = vec3(.50, .16, .38); o = mix(o, vec3(.90, .27, .26), step(z, .92 + e * .2 - k.z * .3)); o = mix(o, vec3(1., .55, .18), step(z, .82 + e * .3 - k.z * .6)); o = mix(o, vec3(1., .84, .34), step(z, .66 + e * .35 - k.z * .9)); o = mix(o, vec3(1., .98, .84), step(z, .42 + e * .3 - k.z * 1.1)); c = o; if (d < .05 + .05 * max(0., -dot(p, S))) c = g_ink; }
	else if (kind == 6) { float n = 9.; float q = a / 6.2832 * n + k.y; float f = abs(fract(q) - .5) * 2.; float h = fract(sin(mod(floor(q), n) * 51.3 + k.y * 9.) * 4375.5); float y = step(f, .42 * smoothstep(.95, .45, r)) * step(.42 + .1 * h, r) * step(r, .7 + .28 * h); if (y < .5) discard; c = mix(g_ink, vec3(1., .95, .75), step(f, .24 * smoothstep(.95, .45, r))); }
	else if (kind == 8) { float x = p.x * .5 + .5; float y = p.y / mix(.10, 1., x); if (abs(y) > 1. || texture(wash, vec2(x * .10 - g_time * .5, y * .17 + k.y)).r < .10 + .35 * x + .30 * y * y || x > .35 + 1.1 * texture(wash, vec2(.3, y * .33 + k.y)).a) discard; c = mix(vec3(1., .98, .84), c, smoothstep(0., .5, x)); }          // the beam of the lamp: dry strokes
	else { float x = p.x * .5 + .5; float y = abs(p.y + .25 * sin(x * 5. + k.y * 9.)) / max(.02, .62 * sin(3.1416 * pow(x, .6))); if (y > 1. || texture(wash, vec2(p.x * .16 + k.y * 7., p.y * .10 + k.y)).r < .22 + .42 * x * x) discard; }
	ALBEDO = c; }
