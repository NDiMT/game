shader_type canvas_item; render_mode unshaded, blend_disabled;
// The small glass as it came from the 3D picture -> the picture the player sees: the line, then the palette. One pixel in, one pixel out.
uniform sampler2D src : filter_nearest, repeat_disable; uniform sampler2D wash : filter_linear_mipmap, repeat_enable; uniform vec3 ink = vec3(.10, .05, .165); uniform sampler2D lut : filter_nearest, repeat_disable; uniform vec3 paint[64]; uniform ivec2 eye; uniform float hurt = 0.; uniform float fade = 0.;
ivec3 at(ivec2 p, ivec2 top){ return ivec3(texelFetch(src, clamp(p, ivec2(0), top), 0).rgb * 255. + .5); }
int who(ivec3 v){ return (v.r & 7) << 5 | (v.g & 3) << 3 | v.b & 7; }
vec3 raw(ivec3 v){ return vec3(v / ivec3(8, 4, 8)) / vec3(31., 63., 31.); }
// who lies over whom: ground, land, smoke, things, figures, fire
int rank(int w){ return w < 32 ? w : w < 96 ? w + 64 : w < 112 ? w : w < 128 ? w + 256 : w + 64; }
void fragment(){
	ivec2 p = ivec2(FRAGCOORD.xy), top = textureSize(src, 0) - 1; ivec3 v = at(p, top); int me = who(v); vec3 c = raw(v);
	if (me != 1) { int best = rank(me); ivec3 b = v; int whose = me; const ivec2 D[4] = {ivec2(1, 0), ivec2(-1, 0), ivec2(0, 1), ivec2(0, -1)};
		for (int i = 0; i < 4; i++) { ivec3 o = at(p + D[i], top); int w = who(o); if (w == 1 || w == me) continue; int r = rank(w); if (r > best) { best = r; b = o; whose = w; } }
		if (whose != me) { bool one = whose >= 128 && me >= 128 && whose >> 4 == me >> 4; if (!(one && (me & 15) == 0 || whose < 2)) { vec3 theirs = raw(b);
			// round a whole thing: ink. Between two parts of one body, between two things of the train, round what belongs to the land: a darker tone of its own, or the small ones would be nothing but ink
			// Inside a body and among the things of the train a line stands only where the two colours are about as light as each other: light against dark needs none, and faces stay whole
			const vec3 L = vec3(.3, .55, .15); float apart = abs(dot(theirs, L) - dot(c, L)); bool train = whose > 31 && whose < 96 && me > 31 && me < 96;
			if (one) { if (apart < .13) c = theirs * .60; } else if (train) { if (apart < .17) c = mix(theirs * .50, ink, .35); } else c = whose < 32 ? mix(theirs * .62, ink, .15) : ink; } } }
	if (hurt > .01) { vec2 q = (vec2(p) + .5) / vec2(top + 1) * 2. - 1.; float e = dot(q * q, vec2(.62, .5)) + (texture(wash, (vec2(p) + .5) / vec2(top + 1) * vec2(1.6, .8)).g - .5) * .5; if (e > 1.22 - .55 * hurt) { c = mix(c, vec3(.95, .12, .12), .8); me = 1; } }
	// the palette. A pattern of two tones lies only on the train and on smoke and sticks to them: on the land that flies past and on whoever moves it would crawl
	ivec3 k = ivec3(c * 31. + .5); int row = me == 1 || me > 95 && me < 128 ? 64 : me > 127 ? 32 : 0; vec3 q = texelFetch(lut, ivec2(k.r + 32 * k.b, k.g + row), 0).rgb; ivec2 m = ivec2((p.x + eye.x) & 1, (p.y + eye.y) & 1); float t = q.z;
	if ((me > 31 && me < 64 || me > 95 && me < 112) && (t > .40 && (m.x ^ m.y) == 1 || t > .28 && m.x == 1 && m.y == 1)) q.x = q.y;
	COLOR = vec4(paint[int(q.x * 255. + .5)] * (1. - fade), 1.); }
