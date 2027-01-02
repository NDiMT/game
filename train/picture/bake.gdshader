shader_type canvas_item; render_mode unshaded, blend_disabled;
// For every colour the 3D picture can have (32 x 32 x 32: red runs along x, then blue; green down; one below the other for land and train, for figures, and for signs and fire): which of the 64 it becomes, which neighbour it is mixed with, and how much of it
uniform vec3 tone[64]; const float STEP = .075;       // the 64 as they look (paint.gd lab()); two that are further apart than STEP are never mixed
vec3 lab(vec3 c){ c = mix(c / 12.92, pow((c + .055) / 1.055, vec3(2.4)), step(.04045, c)); vec3 m = pow(vec3(dot(c, vec3(.4122214708, .5363325363, .0514459929)), dot(c, vec3(.2119034982, .6806995451, .1073969566)), dot(c, vec3(.0883024619, .2817188376, .6299787005))), vec3(1. / 3.));
	return vec3(dot(m, vec3(.2104542553, .7936177850, -.0040720468)), 1.25 * dot(m, vec3(1.9779984951, -2.4285922050, .4505937099)), 1.25 * dot(m, vec3(.0259040371, .7827717662, -.8086757660))); }
void fragment(){
	ivec2 p = ivec2(FRAGCOORD.xy); vec3 c = lab(vec3(float(p.x & 31), float(p.y & 31), float(p.x >> 5)) / 31.); int n = p.y < 32 ? 55 : p.y < 64 ? 58 : 64, a = 0; float best = 9.;
	// whoever lives gets no grass colours, but the strong yellow of the signs for what is bright and yellow on him
	bool own = n == 58; if (own) n = 63;
	for (int i = 0; i < n; i++) { if (own && (i > 46 && i < 52 || i > 57 && i < 62)) continue; vec3 d = tone[i] - c; float q = dot(d, d); if (q < best) { best = q; a = i; } }
	int b = a; float t = 0.; best *= .999;
	for (int i = 0; i < n; i++) { if (own && (i > 46 && i < 52 || i > 57 && i < 62)) continue; vec3 e = tone[i] - tone[a]; float l = dot(e, e); if (l < 1e-7 || l > STEP * STEP) continue; float q = clamp(dot(c - tone[a], e) / l, 0., .5); vec3 d = tone[a] + e * q - c; float m = dot(d, d); if (m < best && q > .2) { best = m; b = i; t = q; } }
	COLOR = vec4(float(a) / 255., float(b) / 255., t, 1.); }
