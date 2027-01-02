shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, skip_vertex_transform;
// The sky: a few strong washes laid over each other with a wide brush; on the left something turns, and all the strokes run into it
#include "res://picture/pen.gdshaderinc"
uniform sampler2D wash : filter_linear_mipmap, repeat_enable; uniform float span = .17;      // span: how much of the picture is sky (share of its height)
uniform vec3 c0; uniform vec3 c1; uniform vec3 c2; uniform vec3 c3; uniform vec3 d0; uniform vec3 d1; uniform vec3 d2; uniform vec3 sunc; uniform vec4 sun = vec4(.80, .075, .060, 1.); uniform vec2 mouth = vec2(.02, .17); uniform float storm = 0.;
void vertex(){ POSITION = vec4(VERTEX.xy * 2., -.99999, 1.); }
float B(vec2 p){ return texture(wash, p).g; }
void fragment(){
	vec2 u = SCREEN_UV; float k = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y; vec2 p = vec2(u.x * k, u.y); vec2 me = vec2(mouth.x * k, mouth.y); vec2 r = p - me; float L = length(r * vec2(.72, 1.)); float an = atan(r.y, r.x);
	float drift = g_time * .012; vec4 t = texture(wash, vec2(p.x * .8 + drift, p.y * 1.9)); float e = (t.r - .5) * .05 + (t.g - .5) * .06;
	// washes
	float h = u.y + e * span * 4. + .25 * span * sin(p.x * 2.1 + 1.);
	vec3 c = c3; c = mix(c, c2, step(.20 * span, h)); c = mix(c, c1, step(.50 * span, h)); c = mix(c, c0, step(.80 * span, h));
	// sun, three rings of it
	float s = length((p - vec2(sun.x * k, sun.y)) * vec2(1., 1.06)) + e * .35; c = mix(c, mix(c, sunc, .45), step(s, sun.z * 2.9) * sun.w); c = mix(c, mix(c, sunc, .6), step(s, sun.z * 1.75) * sun.w); c = mix(c, sunc * 1.05, step(s, sun.z) * sun.w);
	// clouds: long bellies, lit from the right
	vec2 q = vec2(p.x * .55 + drift * 1.6, p.y * 1.55 - p.x * .06); float cl = B(q * vec2(.55, 1.15)) * .72 + B(q * 1.9 + .37) * .28; float cu = B(q * vec2(.55, 1.15) + vec2(.012, -.030)) * .72 + B(q * 1.9 + .37 + vec2(.02, -.045)) * .28; cl += e * .8; cu += e * .8;
	float m = smoothstep(.645, .652, cl - .10 * storm * -1.); float lit = step(cu, .635 - .05 * storm);
	vec3 cc = mix(c2 * .90, mix(c0, vec3(1., .96, .84), .62), lit); cc = mix(cc, c3 * .8, step(.78, cl) * (1. - lit)); c = mix(c, cc, m * step(sun.z * 1.2, s + (1. - sun.w)));
	// the turning dark
	float sw = an * .42 + log(L + .04) * 1.15 + g_time * .05; vec2 w = vec2(sw, L * .9); float f = texture(wash, vec2(w.x * .32, w.y * .55 + w.x * .1)).g * .6 + texture(wash, vec2(w.x * .7, w.y * 2.2)).r * .4;
	float R = .50 + .26 * (f - .5) + storm * .12; float inn = R - L;
	c = mix(c, d2, step(0., inn) ); c = mix(c, d1, step(.085 + .16 * (f - .5), inn)); c = mix(c, d0, step(.22 + .34 * (f - .5), inn)); c = mix(c, d0 * .62, step(.36 + .10 * (f - .5), inn));
	c = mix(c, mix(c2, d2, .2), step(.0, inn) * step(inn, .018 + .02 * (t.r - .3)) * .8);
	c *= 1. + (t.r - .5) * .07; ALBEDO = mark(c, 0); }
