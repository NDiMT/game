// Stone that stands in the sea and has just come out of it (after common.gdshaderinc): deeper and warmer in tone where it is wet, a soft gloss on it, thin lines of water still running down it, each shorter as it dries; and always a narrow wet lip where the sea touches it
uniform float flow = 0.0;      // how far the water on her has run
vec3 lip(vec3 c, vec3 p, float lv) { return c * mix(vec3(0.80, 0.68, 0.72), vec3(1.0), smoothstep(0.02, 0.16 + 0.04 * sin(p.x * 2.3 + p.z * 1.7), p.y - lv)); }
vec3 wetted(vec3 c, vec3 n, vec3 p, float lv, vec2 q, float lanes, float k, float gloss) {      // gloss: how much light lies on the wet stone; q: from the axis the water runs round to this place; lanes: how many lines may run there, all round; k: how much of them is seen
	float y = p.y, d = wet_y - sea, on = smoothstep(0.30, 0.75, c.r), core = 0.0, halo = 0.0, shine = 0.0; if (y > wet_y + 0.7) return c;
	float r = length(q), s = (atan(q.y, q.x) / 6.2831853 + 0.5) * lanes, i = floor(s); vec4 h; h.x = textureLod(noise_t, vec2(i * 9.0 + 0.5, 227.5) / 256.0, 0.0).r; h.yzw = fract(h.x * vec3(7.3, 23.1, 61.7));
	if (d > 0.02) {
		float g = smoothstep(0.0, 2.2, sea + d * mix(0.35, 1.05, h.y) - y) * smoothstep(0.0, 0.8, d) * step(0.5, fract(i * 0.5) * 2.0) * smoothstep(0.30, 0.46, h.z + 0.08 * min(r, 2.5)) * k * on * smoothstep(0.92, 0.60, n.y), b = smoothstep(0.30, 0.72, n2(vec2(i * 3.7, y * 0.75 + flow))); g *= b;      // from its tail, which sinks as she dries, it grows downward; b: the water in it, running
		float x = (s - i - mix(0.17, 0.83, h.x) - 0.06 * sin(y * 1.1 + 30.0 * h.x)) * 6.2831853 * r / lanes / mix(0.012, (0.022 + 0.026 * h.w) * (0.6 + 0.7 * b) * (1.0 + max(-run, 0.0) * (1.0 - smoothstep(0.0, 0.9, y - sea))), g); g *= 0.45 + 0.55 * h.w; halo = exp(-x * x / 6.0) * g; core = exp(-x * x * 0.7) * g * (0.45 + 0.55 * b); x = 1.9 * (x - 0.30); shine = exp(-x * x) * g * b;
	}
	float a = n2(vec2(s * 0.9 + 3.0, y * 0.55)) - 0.5, w = smoothstep(0.0, 0.45 + 0.42 * d, wet_y - y + a * min(d, 1.6) * 0.5 + 0.5 * halo * min(d, 1.0)) * smoothstep(0.0, 0.5, d);
	c = mix(c, c * mix(c, vec3(1.0), 0.55) * vec3(0.885, 0.88, 0.94), 0.9 * w);
	float e = max(dot(n, vec3(dot(key, vec2(0.493, -0.630)), 0.598, dot(key, vec2(0.630, 0.493)))), 0.0), f = 1.0 - max(dot(n, EYE), 0.0); e *= e; e *= e; e *= e; e *= e;
	c = mix(c, vec3(1.0, 0.985, 0.95), w * (0.20 * e + 0.38 * e * e) * on * gloss); c = mix(c, vec3(0.86, 0.93, 0.95), w * 0.40 * f * f * f * on);
	c *= 1.0 - 0.13 * halo; c = mix(c, vec3(0.80, 0.92, 0.93), 0.30 * core); c = mix(c, vec3(0.985, 1.0, 0.995), 0.36 * shine);      // a line of water: the sea's own tint in it, a thin light along it
	return lip(c, p, lv);
}
