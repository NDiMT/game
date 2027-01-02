shader_type spatial; render_mode unshaded, skip_vertex_transform, cull_back;
// PEN: everything solid. Flat colour in clear steps with a torn edge, spotted black. In the low bits of each colour lies whose pixel it is (pen.gdshaderinc mark()): ink.gdshader draws the line from that
#include "res://picture/pen.gdshaderinc"
global uniform vec3 g_lit; global uniform vec3 g_shd; global uniform vec3 g_haze; global uniform vec3 g_haze2; global uniform vec4 g_air; global uniform vec3 g_ink;
global uniform vec4 g_lamp0; global uniform vec4 g_lamp1; global uniform vec4 g_lamp2; global uniform vec4 g_lamp3; global uniform vec3 g_lampc0; global uniform vec3 g_lampc1; global uniform vec3 g_lampc2; global uniform vec3 g_lampc3;
uniform sampler2D brush : filter_linear_mipmap, repeat_enable; uniform sampler2D shade : filter_nearest, repeat_disable;
uniform float lifted = 0.0;      // for what is no figure; a figure brings its own (its row in `bones`). lift: how much light it keeps in the shade (crew .45, foes .25, things 0)
 uniform vec3 ground0 = vec3(.70, .75, .36); uniform vec3 ground1 = vec3(.80, .80, .43); uniform vec3 ground2 = vec3(.52, .67, .36); uniform vec3 bed = vec3(.76, .57, .50); uniform vec3 gold = vec3(.95, .73, .28); 
// INSTANCE_CUSTOM of a thing: x its own number, y flash 0..1, z > 0 burns, < 0 frozen, w row in `bones` + 1 (0 = no figure)
varying flat int who; varying flat float lives; varying vec3 w; varying vec3 n_; varying vec4 col; varying flat vec3 hue; varying vec2 kk; varying vec2 own; varying vec3 see_; varying flat float sunny; varying flat vec4 look;      // look: lift, -, flash, state
vec3 spin_(vec3 p, vec3 a, float r){ return p * cos(r) + cross(a, p) * sin(r) + a * dot(a, p) * (1. - cos(r)); }
// a piece: column 0 size, birth, life   1 speed   2 pull down, drag, floor   origin. Two hops, then it lies and goes away with the land. custom: x its own number, z stretch
bool flying(mat4 M, vec4 k, inout vec3 p, inout vec3 n){
	float s = M[0].x, t = g_time - M[0].y, life = M[0].z, g = M[2].x, d = M[2].y, f = M[2].z, i = k.x, q = t / life; vec3 o = M[3].xyz, v = M[1].xyz; if (q > -.1 && q < 0.) { t = 0.; q = 0.; } if (q < 0. || q >= 1.) return false;
	float e = d > .01 ? (1. - exp(-d * t)) / d : t; vec3 ax = normalize(vec3(sin(i * 50.), cos(i * 71.), sin(i * 23.) + .1)), c = o + v * e; float h = max(o.y - f, 0.), t1 = (v.y + sqrt(v.y * v.y + 2. * g * h)) / g, v2 = .38 * (g * t1 - v.y), t2 = 2. * v2 / g, lie = f < .5 ? g_speed : 0.;
	if (t < t1) c.y = o.y + v.y * t - .5 * g * t * t; else { float r = t - t1; c.xz = o.xz + v.xz * (t1 + min(r, t2) * .5); c.y = f + max(v2 * r - .5 * g * r * r, 0.) * step(r, t2); c.x -= lie * r; }
	float a = min(t, t1 + t2) * (9. + 12. * i); p.y *= k.z; p = c + spin_(p, ax, a) * s * (1. - smoothstep(.75, 1., q)); n = spin_(n, ax, a); return true; }
float sunlit(vec3 p){ vec3 r = normalize(cross(-g_sun, vec3(0., 1., 0.))), u = cross(r, -g_sun), d = p - g_box.xyz; vec3 q = vec3(dot(d, r) / g_box.w, dot(d, u) / g_box.w, dot(d, -g_sun) / 90. + .5);
	if (max(abs(q.x), abs(q.y)) > .98) return 1.; vec2 t = (q.xy * .5 + .5) * vec2(textureSize(shade, 0)) - .5, f = fract(t); ivec2 i = ivec2(floor(t)); const vec2 k = vec2(1., 1. / 255.);
	vec4 v = step(vec4(q.z - .0011), vec4(dot(texelFetch(shade, i, 0).rg, k), dot(texelFetch(shade, i + ivec2(1, 0), 0).rg, k), dot(texelFetch(shade, i + ivec2(0, 1), 0).rg, k), dot(texelFetch(shade, i + ivec2(1, 1), 0).rg, k)));
	return mix(mix(v.x, v.y, f.x), mix(v.z, v.w, f.x), f.y); }
void vertex(){
	vec3 p = VERTEX, n = NORMAL; vec4 k = INSTANCE_CUSTOM; bool there = true; lives = 0.; col = COLOR; hue = COLOR.rgb; kk = UV2; own = vec2(k.x, k.x * 7.31); look = vec4(lifted, 0., 0., 0.);
	mat4 M = MODEL_MATRIX;
	if (way == 0) { M = steady(M); look.zw = k.yz; if (k.w > .5) { int r = int(k.w - .5); vec4 l = texelFetch(bones, ivec2(72, r), 0); look.x = l.x; limb(r, CUSTOM0 * 255., p, n); } w = (M * vec4(p, 1.)).xyz; n_ = normalize(mat3(M) * n + vec3(0., 1e-5, 0.)); }
	else if (way == 1) { w = passing(MODEL_MATRIX, p, k); n_ = normalize(mat3(MODEL_MATRIX) * n + vec3(0., 1e-5, 0.)); }
	else { there = flying(MODEL_MATRIX, k, p, n); w = p; n_ = n; }
	see_ = roll(w);
	vec4 c = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(see_, 1.));
	sunny = 1.; if (way == 0 && k.w > .5) { vec3 o = MODEL_MATRIX[3].xyz; sunny = step(1.5, sunlit(o + vec3(-.35, 1.1, .35)) + sunlit(o + vec3(.35, 1.1, .35)) + sunlit(o + vec3(0., 1.9, .2))); }      // whoever lives stands in the sun or in the shade as a whole
	if (way == 0) { lives = step(.5, k.w) * step(.05, look.x); vec4 o = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(roll(MODEL_MATRIX[3].xyz), 1.)); vec2 a = o.xy / o.w * VIEWPORT_SIZE * .5; if (o.w > 1.) c.xy += (floor(a + .5) - a) * 2. / VIEWPORT_SIZE * c.w; }      // figures and things go in whole pixels, each as one piece
	int part = int(kk.x + .5) >> 3; kk.x -= float(part * 8); if (kk.x > 2.5 && kk.x < 3.5 && col.a > .002) there = false;      // a hull of the old kind
	if (part == 31) { part = 0; if (kk.x < 2.) kk.x = 2.; who = 112 + int(k.x * 61.) % 16; } else who = way == 1 ? (part == 0 ? 0 : 2 + (part + int(k.x * 97.)) % 30) : way == 2 ? 32 + int(k.x * 64.) % 64 : k.w > .5 && look.x > .05 ? 128 + (int(k.x * 8.) & 7) * 16 + (part > 0 ? 1 + (part - 1) % 15 : 0) : part == 0 ? (kk.x > 1.5 && kk.x < 2.5 ? 1 : 0) : 32 + (part + int(k.x * 61.)) % 32 + (abs(MODEL_MATRIX[3].z) > 2.2 ? 32 : 0);      // 32.. on the train, 64.. beside it
	POSITION = there ? c : vec4(9., 9., 9., 1.); }
int kind_(float x){ return int(x + .5); }
float aa(float x){ return step(0., x); }
// how much of the light of a lamp: two hard rings with a torn edge
float lamp(vec4 l, vec3 n, float b){ vec3 d = l.xyz - w; float r = length(d); if (r > l.w * 1.2) return 0.; float k = 1. - r / max(l.w, .01) + (b - .5) * .16 + .34 * (dot(n, d / max(r, .01)) - .35); return aa(k - .06) * .30 + aa(k - .44) * .55; }
void fragment(){
	vec3 W = w; vec2 uv = UV; if (kk.x > 5.5) { float e = pixel(see_); W.x = floor((w.x + g_dist) / e + .5) * e - g_dist; uv.x += W.x - w.x; }      // the ground: its paint is always looked up at the same places, or it would boil
	vec3 n = normalize(n_), base = lives > .5 ? hue : col.rgb, c;      // who lives: one tone for each face of the model, no sleeve that fades into a glove
	 int kind = int(kk.x + .5); float black = kk.y, lift = look.x, far = distance(see_, CAMERA_POSITION_WORLD);
	vec3 t = texture(brush, (kind_(kk.x) == 6 ? vec2(uv.x + g_dist, uv.y) : UV) * .23 + own).rgb, t2 = texture(brush, (W.xy + vec2(kind_(kk.x) == 6 ? g_dist : 0., 0.)) * .21 + W.zx * vec2(.17, .17) + own).rgb;
	if (kind == 6) {                                       // the ground of the fields: everything on it runs along the line, so it may be one sheet
		float X = W.x + g_dist, z = W.z; vec3 a = texture(brush, vec2(X * .020, z * .085)).rgb, b = texture(brush, vec2(X * .055 + .3, z * .31)).rgb, e = texture(brush, vec2(X * .11, z * .16)).rgb; float j = (e.r - .5) * .9 + (b.g - .5) * .5;
		base = mix(ground0, ground1, aa(.5 - abs(fract(z * .27 + j * .22) - .5) * 2.)); base = mix(base, ground2, aa(a.r * .7 + b.b * .3 - .70));           // mown stripes, darker clover
		float rut = min(abs(z - 4.3 + j * .25), abs(z - 5.7 + j * .25)); base = mix(base, bed * 1.06, aa(.20 - rut + (b.g - .5) * .5) * .8);                         // where a cart went
		base = mix(base, gold, aa(-8.6 - z + j * 1.3)); base = mix(base, gold * vec3(.90, .74, .72), aa(-8.9 - z + j * 1.3) * aa(b.g - .62)); base = mix(base, gold, aa(z - 9.6 + j * 1.3));
		base = mix(base, bed, aa(2.15 - abs(z) + j * .55)); base = mix(base, bed * vec3(.84, .78, .86), aa(2.0 - abs(z) + j * .5) * aa(b.b - .60)); base = mix(base, bed * 1.14, aa(2.0 - abs(z) + j * .5) * aa(.24 - b.r));
		if (g_cut.z < 0.) { float in_ = min(X - g_cut.x, g_cut.y - X) - 1.5 + j * 1.6; base = mix(base, bed * vec3(.62, .55, .75), aa(in_)); base = mix(base, vec3(.20, .17, .42) + .10 * step(.62, b.g), aa(in_ - 1.3 - (e.b - .5) * 1.5)); } }
	float lum = dot(base, vec3(.3, .55, .15));
	if (kind == 3) c = lum > .14 ? base : way == 1 ? mix(g_ink, g_shd * vec3(.62, .52, .42), .62) : g_ink;      // what is drawn on the land is drawn softly
	else if (kind == 2) c = base;
	else {
		float d = dot(n, g_sun), tear = .3 * ((t2.r - .5) * .26 + (t2.g - .5) * .06) * (kind == 4 ? .35 : .55);
		bool whole = lives > .5; if (whole) tear = 0.;
		float sh = kind == 4 ? 1. : whole ? sunny : aa(sunlit(w + n * .05) - .5 + tear * .5);
	float lit = aa(d - (kind == 4 ? .02 : whole ? -.12 : .10) + tear) * sh;
		float cold = clamp((g_lit.b - g_lit.r) * 2.5, 0., 1.) * smoothstep(.25, .6, base.r - base.b);   // under a cold light the warm paint stays warm, or orange goes to mud
		vec3 gl = mix(g_lit, vec3(.90, .74, .74), cold), gs = mix(g_shd, vec3(.58, .31, .46), cold); float dark = clamp((g_lit.b - g_lit.r) * 2.5, 0., 1.) * lives; gl = mix(gl, vec3(.96, .90, .90), dark * .62); gs = mix(gs, vec3(.60, .46, .66), dark * .62);      // whoever lives keeps his own colours at night
		vec3 li = base * gl, dk = mix(vec3(lum), base, 1.15) * gs;
		li = mix(li, li * vec3(1.05, 1.03, .96) + vec3(.07, .055, .02), aa(d - (kind == 6 ? 9. : .80) + tear));            // third step: full in the sun
		li *= 1. - .055 * aa(t.g - .74) * (kind == 6 ? .6 : 0.); if (whole && sh < .5) { lit = aa(d + .12); li *= mix(vec3(.90, .84, .92), vec3(1.), .25); }                          // a brush that ran dry
		dk = mix(dk, li * .88, lift); c = mix(dk, li, lit);
		float deep = clamp(black + max(-n.y - .35, 0.) * .75 - d * .10, 0., 1.);
		float spot = whole ? 0. : aa(deep * (1. - .75 * lit) - .86 - lift * .3 + tear * .8); c = mix(c, g_ink * 1.1, spot);      // spotted black
		if (kind == 1) { float g = aa(.13 - abs(d - .70 + tear * .25)) * sh; c = mix(c, vec3(1., .97, .84), g); float u = aa(.09 - abs(d + .30)); c = mix(c, base * 1.15 + .04, u * (1. - spot)); }
		float a0 = lamp(g_lamp0, n, t2.r), a1 = lamp(g_lamp1, n, t2.r), a2 = lamp(g_lamp2, n, t2.r), a3 = lamp(g_lamp3, n, t2.r);
		vec3 L = max(max(a0 * g_lampc0, a1 * g_lampc1), max(a2 * g_lampc2, a3 * g_lampc3)); float la = max(max(a0, a1), max(a2, a3)) * (1. - spot * .7);
		c = mix(c, max(c, (base * .85 + .13) * L), la); }
	if (look.w > .01 && kind != 2) c = mix(c, mix(c, vec3(1., .46, .12), .75), look.w * (.55 + .45 * step(.5, t2.g))); else if (look.w < -.01) c = mix(c, mix(vec3(.45, .72, 1.), vec3(.86, .97, 1.), step(.55, t.r)) * (.45 + .6 * lum), -look.w);
	c = mix(c, vec3(1., .96, .86), look.z * (kind == 3 ? 0. : 1.));
	float f = clamp((far - g_air.x) / (g_air.y - g_air.x), 0., 1.) * g_air.z * (kind == 2 || kind == 4 ? .25 : 1.);
	vec2 scr = SCREEN_UV; c = mix(c, mix(g_haze2, g_haze, smoothstep(.0, .40, scr.x + (t2.g - .5) * .08)), f);
	ALBEDO = mark(c, who); }
