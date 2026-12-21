// Shared by the reflection prototype's shaders: hashes without sin (a phone takes sin of large numbers loosely),
// value noise, the water's mirror (what lies below the water is not drawn for the reflection's eye), the haze.
global uniform float mirror_h;
float h1v(vec3 p){ p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float h2v(vec2 p){ vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn3(vec3 p){ vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h1v(i), h1v(i + vec3(1, 0, 0)), f.x), mix(h1v(i + vec3(0, 1, 0)), h1v(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1v(i + vec3(0, 0, 1)), h1v(i + vec3(1, 0, 1)), f.x), mix(h1v(i + vec3(0, 1, 1)), h1v(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float vn2v(vec2 p){ vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2v(i), h2v(i + vec2(1, 0)), f.x), mix(h2v(i + vec2(0, 1)), h2v(i + vec2(1, 1)), f.x), f.y); }
bool under_mirror(vec3 cam, vec3 w){ return cam.y < mirror_h - 0.001 && w.y < mirror_h - 0.02; }
