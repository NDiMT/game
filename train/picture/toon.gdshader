shader_type spatial; render_mode unshaded, skip_vertex_transform, cull_back;
// PEN: everything solid. Flat colour in clear steps, spotted black, hatching along the form in the shade only, ink hull whose line swells away from the sun
#include "res://picture/pen.gdshaderinc"
global uniform vec3 g_lit; global uniform vec3 g_shd; global uniform vec3 g_haze; global uniform vec3 g_haze2; global uniform vec4 g_air; global uniform vec3 g_ink;
global uniform vec4 g_lamp0; global uniform vec4 g_lamp1; global uniform vec4 g_lamp2; global uniform vec4 g_lamp3; global uniform vec3 g_lampc0; global uniform vec3 g_lampc1; global uniform vec3 g_lampc2; global uniform vec3 g_lampc3;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform sampler2D shade : filter_nearest, repeat_disable;
uniform float line = 1.0; uniform float hatching = 1.0; uniform float lifted = 0.0;      // for what is no figure; a figure brings its own (its row in `bones`). lift: how much light it keeps in the shade (crew .45, foes .25, things 0)
 uniform vec3 ground0 = vec3(.70, .75, .36); uniform vec3 ground1 = vec3(.80, .80, .43); uniform vec3 ground2 = vec3(.52, .67, .36); uniform vec3 bed = vec3(.76, .57, .50); uniform vec3 gold = vec3(.95, .73, .28); 
// INSTANCE_CUSTOM of a thing: x its own number, y flash 0..1, z > 0 burns, < 0 frozen, w row in `bones` + 1 (0 = no figure)
varying vec3 w; varying vec3 n_; varying vec4 col; varying vec2 kk; varying vec2 own; varying vec3 see_; varying flat vec4 look;      // look: lift, hatch, flash, state
vec3 spin_(vec3 p, vec3 a, float r){ return p * cos(r) + cross(a, p) * sin(r) + a * dot(a, p) * (1. - cos(r)); }
// a piece: column 0 size, birth, life   1 speed   2 pull down, drag, floor   origin. Two hops, then it lies and goes away with the land. custom: x its own number, z stretch
bool flying(mat4 M, vec4 k, inout vec3 p, inout vec3 n){
	float s = M[0].x, t = g_time - M[0].y, life = M[0].z, g = M[2].x, d = M[2].y, f = M[2].z, i = k.x, q = t / life; vec3 o = M[3].xyz, v = M[1].xyz; if (q > -.1 && q < 0.) { t = 0.; q = 0.; } if (q < 0. || q >= 1.) return false;
	float e = d > .01 ? (1. - exp(-d * t)) / d : t; vec3 ax = normalize(vec3(sin(i * 50.), cos(i * 71.), sin(i * 23.) + .1)), c = o + v * e; float h = max(o.y - f, 0.), t1 = (v.y + sqrt(v.y * v.y + 2. * g * h)) / g, v2 = .38 * (g * t1 - v.y), t2 = 2. * v2 / g, lie = f < .5 ? g_speed : 0.;
	if (t < t1) c.y = o.y + v.y * t - .5 * g * t * t; else { float r = t - t1; c.xz = o.xz + v.xz * (t1 + min(r, t2) * .5); c.y = f + max(v2 * r - .5 * g * r * r, 0.) * step(r, t2); c.x -= lie * r; }
	float a = min(t, t1 + t2) * (9. + 12. * i); p.y *= k.z; p = c + spin_(p, ax, a) * s * (1. - smoothstep(.75, 1., q)); n = spin_(n, ax, a); return true; }
void vertex(){
	vec3 p = VERTEX, n = NORMAL; vec4 k = INSTANCE_CUSTOM; float line_ = line; bool there = true; col = COLOR; kk = UV2; own = vec2(k.x, k.x * 7.31); look = vec4(lifted, hatching, 0., 0.);
	if (way == 0) { look.zw = k.yz; if (k.w > .5) { int r = int(k.w - .5); vec4 l = texelFetch(bones, ivec2(72, r), 0); look.x = l.x; look.y *= l.y; line_ *= l.z; limb(r, CUSTOM0 * 255., p, n); } w = (MODEL_MATRIX * vec4(p, 1.)).xyz; n_ = normalize(mat3(MODEL_MATRIX) * n + vec3(0., 1e-5, 0.)); }
	else if (way == 1) { w = passing(MODEL_MATRIX, p, k); n_ = normalize(mat3(MODEL_MATRIX) * n + vec3(0., 1e-5, 0.)); }
	else { there = flying(MODEL_MATRIX, k, p, n); w = p; n_ = n; }
	see_ = roll(w);
	vec4 c = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(see_, 1.));
	if (kk.x > 2.5 && kk.x < 3.5 && col.a > .002) {       // the hull
		vec3 v = mat3(VIEW_MATRIX) * n_; vec2 d = normalize(v.xy + vec2(1e-5));
		vec3 sv = mat3(VIEW_MATRIX) * g_sun; float away = .5 - .5 * dot(d, normalize(sv.xy));
		float hand = .5 + .5 * sin(dot(VERTEX, vec3(3.1, 4.7, 2.3)) + g_hand * 2.1 + own.x * 20.);
		float px = col.a * 2. * line_ * (.55 + 1.15 * away * away) * (.72 + .5 * hand) * 3.3 * clamp(24. / c.w, .42, 1.5);
		c.xy += d * px * (VIEWPORT_SIZE.y / 780.) * 2. / VIEWPORT_SIZE * c.w; c.z += .00016 * c.w; }
	POSITION = there ? c : vec4(9., 9., 9., 1.); }
int kind_(float x){ return int(x + .5); }
float aa(float x){ return clamp(x / max(fwidth(x), .0006) + .5, 0., 1.); }
float sunlit(vec3 p){ vec3 r = normalize(cross(-g_sun, vec3(0., 1., 0.))), u = cross(r, -g_sun), d = p - g_box.xyz; vec3 q = vec3(dot(d, r) / g_box.w, dot(d, u) / g_box.w, dot(d, -g_sun) / 90. + .5);
	if (max(abs(q.x), abs(q.y)) > .98) return 1.; vec2 t = (q.xy * .5 + .5) * vec2(textureSize(shade, 0)) - .5, f = fract(t); ivec2 i = ivec2(floor(t)); const vec2 k = vec2(1., 1. / 255.);
	vec4 v = step(vec4(q.z - .0011), vec4(dot(texelFetch(shade, i, 0).rg, k), dot(texelFetch(shade, i + ivec2(1, 0), 0).rg, k), dot(texelFetch(shade, i + ivec2(0, 1), 0).rg, k), dot(texelFetch(shade, i + ivec2(1, 1), 0).rg, k)));
	return mix(mix(v.x, v.y, f.x), mix(v.z, v.w, f.x), f.y); }
// how much of the light of a lamp: two hard rings with a torn edge
float lamp(vec4 l, vec3 n, float b){ vec3 d = l.xyz - w; float r = length(d); if (r > l.w * 1.2) return 0.; float k = 1. - r / max(l.w, .01) + (b - .5) * .16 + .34 * (dot(n, d / max(r, .01)) - .35); return aa(k - .06) * .30 + aa(k - .44) * .55; }
void fragment(){
	vec3 n = normalize(n_), base = col.rgb, c; int kind = int(kk.x + .5); float black = kk.y, lift = look.x, hatch = look.y, far = distance(see_, CAMERA_POSITION_WORLD);
	vec3 t = texture(brush, (kind_(kk.x) == 6 ? vec2(UV.x + g_dist, UV.y) : UV) * .23 + own).rgb, t2 = texture(brush, (w.xy + vec2(kind_(kk.x) == 6 ? g_dist : 0., 0.)) * .21 + w.zx * vec2(.17, .17) + own).rgb;
	if (kind == 6) {                                       // the ground of the fields: everything on it runs along the line, so it may be one sheet
		float X = w.x + g_dist, z = w.z; vec3 a = texture(brush, vec2(X * .020, z * .085)).rgb, b = texture(brush, vec2(X * .055 + .3, z * .31)).rgb, e = texture(brush, vec2(X * .11, z * .16)).rgb; float j = (e.r - .5) * .9 + (b.g - .5) * .5;
		base = mix(ground0, ground1, aa(.5 - abs(fract(z * .27 + j * .22) - .5) * 2.)); base = mix(base, ground2, aa(a.r * .7 + b.b * .3 - .70));           // mown stripes, darker clover
		float rut = min(abs(z - 4.3 + j * .25), abs(z - 5.7 + j * .25)); base = mix(base, bed * 1.06, aa(.20 - rut + (b.g - .5) * .5) * .8);                         // where a cart went
		base = mix(base, gold, aa(-8.6 - z + j * 1.3)); base = mix(base, gold * vec3(.90, .74, .72), aa(-8.9 - z + j * 1.3) * aa(b.g - .62)); base = mix(base, gold, aa(z - 9.6 + j * 1.3));
		base = mix(base, bed, aa(2.15 - abs(z) + j * .55)); base = mix(base, bed * vec3(.84, .78, .86), aa(2.0 - abs(z) + j * .5) * aa(b.b - .60)); base = mix(base, bed * 1.14, aa(2.0 - abs(z) + j * .5) * aa(.24 - b.r));
		if (g_cut.z < 0.) { float in_ = min(X - g_cut.x, g_cut.y - X) - 1.5 + j * 1.6; base = mix(base, bed * vec3(.62, .55, .75), aa(in_)); base = mix(base, vec3(.20, .17, .42) + .10 * step(.62, b.g), aa(in_ - 1.3 - (e.b - .5) * 1.5)); } }
	float lum = dot(base, vec3(.3, .55, .15));
	if (kind == 3) c = mix(g_ink, base, step(.14, lum));
	else if (kind == 2) c = base;
	else {
		float d = dot(n, g_sun), tear = ((t2.r - .5) * .26 + (t2.g - .5) * .06) * (kind == 4 ? .35 : mix(.55, 1., hatch));
		float sh = kind == 4 ? 1. : aa(sunlit(w + n * .05) - .5 + tear * .5);
	float lit = aa(d - (kind == 4 ? .02 : .10) + tear) * sh;
		float cold = clamp((g_lit.b - g_lit.r) * 2.5, 0., 1.) * smoothstep(.25, .6, base.r - base.b);   // under a cold light the warm paint stays warm, or orange goes to mud
		vec3 gl = mix(g_lit, vec3(.90, .74, .74), cold), gs = mix(g_shd, vec3(.58, .31, .46), cold);
		vec3 li = base * gl, dk = mix(vec3(lum), base, 1.15) * gs;
		li = mix(li, li * vec3(1.05, 1.03, .96) + vec3(.07, .055, .02), aa(d - (kind == 6 ? 9. : .80) + tear));            // third step: full in the sun
		li *= 1. - .055 * aa(t.g - .74) * (kind == 1 || kind == 4 ? 0. : kind == 6 ? .6 : hatch);                          // a brush that ran dry
		dk = mix(dk, li * .88, lift); c = mix(dk, li, lit);
		float deep = clamp(black + max(-n.y - .35, 0.) * .75 - d * .10, 0., 1.);
		if (hatch > .01) {
		// hatching: strokes round the form, as dense on the glass everywhere, only in the shade
		float ppm = 1. / max(length(vec2(dFdx(UV.x), dFdy(UV.x))), 1e-5) * 780. / VIEWPORT_SIZE.y; float l2 = log2(7.5 / ppm / .05), lo = floor(l2), fr = l2 - lo, per = .05 * exp2(lo);
		float h = UV.x / per + (t2.b - .5) * .9, line_ = abs(fract(h) - .5) * 2., odd = mod(floor(h), 2.);
		float want = (1. - lit) * (.10 + .46 * smoothstep(.0, .8, -d) + .8 * deep) * hatch; want *= smoothstep(.30, .62, t.b + want * .45) * (1. - odd * fr) * clamp(2.1 - far / 22., 0., 1.);
		float hat = aa(want - line_) * step(.06, want) * (kind == 4 ? .5 : 1.);
		c = mix(c, mix(dk * .42, g_ink, .55), hat); }
		float spot = aa(deep * (1. - .75 * lit) - mix(.86, .60, hatch) - lift * .3 + tear * .8); c = mix(c, g_ink * 1.1, spot);      // spotted black
		if (kind == 1) { float g = aa(.13 - abs(d - .70 + tear * .25)) * sh; c = mix(c, vec3(1., .97, .84), g); float u = aa(.09 - abs(d + .30)); c = mix(c, base * 1.15 + .04, u * (1. - spot)); }
		float a0 = lamp(g_lamp0, n, t2.r), a1 = lamp(g_lamp1, n, t2.r), a2 = lamp(g_lamp2, n, t2.r), a3 = lamp(g_lamp3, n, t2.r);
		vec3 L = max(max(a0 * g_lampc0, a1 * g_lampc1), max(a2 * g_lampc2, a3 * g_lampc3)); float la = max(max(a0, a1), max(a2, a3)) * (1. - spot * .7);
		c = mix(c, max(c, (base * .85 + .13) * L), la); }
	if (look.w > .01 && kind != 2) c = mix(c, mix(c, vec3(1., .46, .12), .75), look.w * (.55 + .45 * step(.5, t2.g))); else if (look.w < -.01) c = mix(c, mix(vec3(.45, .72, 1.), vec3(.86, .97, 1.), step(.55, t.r)) * (.45 + .6 * lum), -look.w);
	c = mix(c, vec3(1., .96, .86), look.z * (kind == 3 ? 0. : 1.));
	float f = clamp((far - g_air.x) / (g_air.y - g_air.x), 0., 1.) * g_air.z * (kind == 2 || kind == 4 ? .25 : 1.);
	vec2 scr = SCREEN_UV; c = mix(c, mix(g_haze2, g_haze, smoothstep(.0, .40, scr.x + (t2.g - .5) * .08)), f);
	ALBEDO = c; }
