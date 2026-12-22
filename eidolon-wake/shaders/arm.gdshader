// Her arms: true 3D, lit with the light of the paintings themselves (for each way a surface faces, the colour the painting gives it there): marble in the air, skin under the water.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D cap_m : repeat_disable, filter_linear; uniform sampler2D cap_s : repeat_disable, filter_linear;
uniform vec4 den = vec4(0.0, -99.0, 0.0, 1.0); uniform vec4 foot = vec4(0.0, -99.0, 0.0, 0.3); uniform float from = 0.9; uniform float out_z = 99.0; uniform float glow = 0.0; uniform vec3 mist = vec3(0.79, 0.76, 0.84);
varying vec3 wp; varying vec3 wn; varying vec3 rest; varying float al;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = mat3(MODEL_MATRIX) * NORMAL; rest = vec3(UV, UV2.x); al = UV2.y; }
void fragment(){
	bool mir = INV_VIEW_MATRIX[2].y < 0.0; if (al < from || (mir && wp.y < sea - 0.05)) discard;
	float s = level(wp.xz), up = (wp.y - s) * 100.0; vec3 n = normalize(wn); vec3 e = vec3(n.x, n.y * TC - n.z * TS, n.y * TS + n.z * TC); vec2 m = e.xy * vec2(0.5, -0.5) * 0.985 + 0.5;
	float ao = COLOR.r; float k = smoothstep(0.25, 1.0, distance(wp, den.xyz) / den.w); k = mix(k, 1.0, smoothstep(out_z - 1.0, out_z, wp.z)); float ft = 1.0 - 0.5 * exp(-dot((wp - foot.xyz) * vec3(1.0, 1.6, 1.0), (wp - foot.xyz) * vec3(1.0, 1.6, 1.0)) / sq(foot.w)); vec3 c;
	if (up > 0.0 || mir) {
		c = texture(cap_m, m).rgb; c = mix(vec3(0.875, 0.835, 0.865), c, 1.35);
		float ra = dot(rest, vec3(0.636, -0.696, 0.332)), rb = dot(rest, vec3(-0.738, -0.675, 0.000)), rc = dot(rest, vec3(0.224, -0.245, -0.943)); vec2 q = vec2(ra * 0.55 + rb * 0.5 - rc * 0.35, rb * 1.25 + rc * 1.05 - ra * 0.42) * 1.0, w = vec2(fb(q * 1.1 + 3.0), fb(q * 1.1 + 17.0)) - 0.5;      // the marble's own veins, broad and broken, and its clouds
		float v = 1.0 - abs(2.0 * fb(q * vec2(0.62, 1.0) + w * 1.5 + 5.0) - 1.0), v2 = 1.0 - abs(2.0 * fb(q * 2.1 + w * 1.4 + 29.0) - 1.0), br = smoothstep(0.32, 0.62, n2(q * 1.3 + 11.0));
		c *= 1.0 - smoothstep(0.90, 1.0, v) * br * vec3(0.105, 0.135, 0.125) - smoothstep(0.90, 1.0, v2) * (1.0 - br * 0.6) * vec3(0.05, 0.06, 0.055); c += (fb(q * 0.9 + 50.0) - 0.5) * vec3(0.075, 0.062, 0.035);
		float sp = max(dot(e, normalize(vec3(0.52, 0.62, 0.72))), 0.0); c += pow(sp, 70.0) * vec3(0.20, 0.18, 0.16) + pow(sp, 14.0) * 0.045;
		c *= mix(vec3(0.60, 0.565, 0.70), vec3(1.0), smoothstep(0.1, 1.0, ao)) * mix(vec3(0.46, 0.43, 0.56), vec3(1.0), k) * mix(vec3(0.8, 0.78, 0.92), vec3(1.0), ft);
		if (mir) c = mix(c, mist, 1.0 - exp(-max(up, 0.0) / 1900.0));
		else { c *= 1.0 - exp(-up / 90.0) * vec3(0.07, 0.06, 0.02); c += exp(-up / 26.0) * 0.09; c = mix(c, vec3(1.0, 0.985, 0.95), glow * (0.30 + 0.30 * COLOR.g)); }
	} else {
		c = texture(cap_s, m).rgb; c *= mix(vec3(1.0), vec3(1.05, 0.95, 0.93), COLOR.g); float sp = max(dot(e, normalize(vec3(0.52, 0.62, 0.72))), 0.0); c += pow(sp, 22.0) * vec3(0.10, 0.08, 0.06);
		c *= mix(vec3(0.62, 0.42, 0.40), vec3(1.0), smoothstep(0.05, 1.0, ao)) * mix(vec3(0.42, 0.28, 0.30), vec3(1.0), k);
	}
	ALBEDO = lin(c);
}
