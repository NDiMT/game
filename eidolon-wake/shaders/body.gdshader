// The great one's body: marble in the air, she herself under the water, each as painted, parted exactly at the sea. Her arms throw their soft shade on her.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform sampler2D marble_t : repeat_disable, filter_linear_mipmap; uniform sampler2D alive_t : repeat_disable, filter_linear_mipmap;
uniform sampler2D half_t : repeat_disable, filter_linear; uniform sampler2D open_t : repeat_disable, filter_linear; uniform float wake = 0.0;
uniform vec4 cap_a[6]; uniform vec4 cap_b[6]; uniform vec3 sun = vec3(0.86, 0.45, 0.12); uniform vec3 mist = vec3(0.79, 0.76, 0.84);
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
float shade(vec3 ro, vec3 rd, vec3 a, vec3 b, float r){          // the soft shadow of a round limb
	vec3 ba = b - a, oa = ro - a; float oad = dot(oa, rd), dba = dot(rd, ba), bb = max(dot(ba, ba), 1e-4), ob = dot(oa, ba);
	vec2 th = vec2(-oad * bb + dba * ob, ob - oad * dba) / max(bb - dba * dba, 1e-4); th.x = max(th.x, 0.02); th.y = clamp(th.y, 0.0, 1.0);
	float d = length(a + ba * th.y - ro - rd * th.x) - r; float s = clamp(2.2 * d / (th.x + 0.35) + 0.5, 0.0, 1.0); return mix(s * s * (3.0 - 2.0 * s), 1.0, smoothstep(2.0, 9.0, th.x));
}
float near(vec3 p, vec3 n, vec3 a, vec3 b, float r){ vec3 ba = b - a, pa = p - a; vec3 d = pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0); float l = max(length(d), r * 0.9); return clamp(dot(-d, n) / l * 0.55 + 0.45, 0.0, 1.0) * r * r / (l * l); }
void fragment(){
	bool mir = INV_VIEW_MATRIX[2].y < 0.0; float s = level(wp.xz); if (mir && wp.y < sea - 0.05) discard;
	vec3 n = normalize(wn), c, l = normalize(sun); float up = (wp.y - s) * 100.0;
	if (mir) { c = mix(texture(marble_t, UV).rgb, mist, 1.0 - exp(-max(up, 0.0) / 1900.0)); }
	else {
		float sh = 1.0, ao = 0.0; for (int i = 0; i < 6; i++) { if (cap_a[i].w > 0.0) { sh = min(sh, shade(wp + n * 0.05, l, cap_a[i].xyz, cap_b[i].xyz, cap_a[i].w * 0.92)); ao += near(wp, n, cap_a[i].xyz, cap_b[i].xyz, cap_a[i].w); } }
		ao = 1.0 / (1.0 + 0.85 * ao);
		if (up > 0.0) {
			c = texture(marble_t, UV).rgb; c *= mix(vec3(0.80, 0.775, 0.89), vec3(1.0), sh) * mix(vec3(0.56, 0.53, 0.66), vec3(1.0), ao);
			c *= 1.0 - exp(-up / 90.0) * vec3(0.07, 0.06, 0.02); c += exp(-up / 26.0) * 0.11 + exp(-up / 420.0) * 0.035 * vec3(0.92, 0.85, 1.0);
		} else {
			c = texture(alive_t, UV).rgb; vec2 e = (UV * vec2(1536.0, 2752.0) - vec2(600.0, 560.0)) / 448.0;
			if (wake > 0.0 && all(greaterThan(e, vec2(0.0))) && all(lessThan(e, vec2(1.0)))) { vec2 q = smoothstep(vec2(0.0), vec2(0.22), e) * smoothstep(vec2(0.0), vec2(0.22), 1.0 - e); vec3 k = mix(c, textureLod(half_t, e, 0.0).rgb, clamp(wake, 0.0, 1.0)); k = mix(k, textureLod(open_t, e, 0.0).rgb, clamp(wake - 1.0, 0.0, 1.0)); c = mix(c, k, q.x * q.y); }
			c *= mix(vec3(0.74, 0.66, 0.74), vec3(1.0), sh) * mix(vec3(0.50, 0.42, 0.48), vec3(1.0), ao);
		}
	}
	ALBEDO = lin(c);
}
