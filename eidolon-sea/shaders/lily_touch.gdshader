// What the water shows of a lily, so that it lies in it: right round its rim a soft deep tone where the water stands against it, a thin light line there, now and then a ring that leaves it as the sea moves; and under a flower its own soft image
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://shaders/common.gdshaderinc"
#define LILY
#include "res://shaders/round.gdshaderinc"
uniform vec4 rip_t = vec4(-9.0); uniform vec4 rip_k = vec4(0.0);              // the same as the sea's
varying vec4 k; varying vec3 q; varying vec3 wn; varying vec3 a; varying flat vec3 mc;
void vertex() { wn = NORMAL; k = COLOR; a = vec3(VERTEX.xz, UV.y); float h, al; int i = int(UV.x + 0.5); vec3 z = vec3(0.0); vec4 c = PROJECTION_MATRIX * VIEW_MATRIX * vec4(float_on(vec3(0.0), i, h, al, z), 1.0); mc = vec3(c.xy / c.w * 0.5 + 0.5, UV.y); VERTEX = float_on(VERTEX, i, h, al, wn); q = vec3(h, al, fract(float(i) * 0.618) * 6.2831853); }
void fragment() {
	OPEN_WATER
	if (k.a > 0.2) { ALBEDO = mix(petal(k.rgb), vec3(0.24, 0.66, 0.74), 0.45); ALPHA = 0.50 * smoothstep(-0.34, -0.02, q.x) * q.y * there; }
	else {
		float l = length(a.xy), d = l - a.z, th = atan(a.y, a.x) + q.z, rg = 0.0; for (int i = 0; i < 4; i++) { float t = now - rip_t[i] - 0.12 * q.z, z = (d - 0.05 - 0.30 * t) / (0.030 + 0.02 * t + px_u * 0.5); rg += rip_k[i] * smoothstep(0.0, 0.25, t) * pow(max(1.0 - t / 1.7, 0.0), 1.3) * smoothstep(-1.1, 0.6, sin(th * 2.0 + float(i) * 2.1)) * exp(-z * z); }
		float nt = k.g * 0.5 - abs(atan(a.y, a.x)), e = l * sin(max(nt, 0.0)), deep = d < 0.0 ? (k.g > 0.0 && nt > 0.0 ? 0.20 + 0.42 * exp(-e / 0.035) : 0.62) : 0.62 * exp(-d / 0.055) + 0.16 * exp(-d / 0.20) - 0.16 * exp(-0.62 / 0.20), line = 0.55 * exp(-pow((d - 0.030) / (0.014 + 0.6 * px_u), 2.0)) * (0.55 + 0.45 * sin(th * 3.0 + now * 0.3)) * min(0.03 / px_u, 1.0) * (nt > 0.0 && k.g > 0.0 ? 0.3 : 1.0), w = max(line, min(0.42 * rg, 0.4));
		ALBEDO = mix(vec3(0.075, 0.40, 0.50), vec3(0.90, 1.0, 0.98), w / max(w + deep * (1.0 - w), 0.001)); ALPHA = (1.0 - (1.0 - max(deep, 0.0)) * (1.0 - w)) * q.y * there;
	}
}
