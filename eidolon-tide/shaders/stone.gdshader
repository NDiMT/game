// The great one, and all that is built on her. Out of the water she is marble; in it she is alive. The line between them is
// the water's own, at every point: nothing of one shows through the other.
// UV: where a point lies on the picture she was painted in alive (from the front); COLOR.rgb her living
// colour in broad strokes, for where she turns from the picture; COLOR.a the shade of her folds. Built things stay stone (built_k).
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform sampler2D alive_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float built_k = 0.0; uniform vec3 front = vec3(0.0, 0.0, 1.0);     // (front: the side her picture was painted from)
uniform float sea = 0.0; uniform float now = 0.0; uniform float move = 0.0;
uniform float h1 = 44.0; uniform float cov[64];      // when the sea last stood over each of 64 heights
uniform vec3 milk : source_color = vec3(0.77, 0.75, 0.82);
uniform vec3 deep_c : source_color = vec3(0.56, 0.62, 0.78);
uniform float clear_d = 4.0; uniform float murk = 0.0;      // (murk 1: only what lies just under the water is seen)
uniform vec3 sun_dir = vec3(0.55, 0.62, 0.55);
uniform vec3 glow_at = vec3(0.0); uniform float glow_k = 0.0;
varying vec3 wp; varying vec3 wn; varying float trust;
const uint SLICE = 512u;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz; trust = smoothstep(0.08, 0.45, dot(NORMAL, front)); }
float hh(vec3 p){ p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p){ vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hh(i), hh(i + vec3(1,0,0)), f.x), mix(hh(i + vec3(0,1,0)), hh(i + vec3(1,1,0)), f.x), f.y), mix(mix(hh(i + vec3(0,0,1)), hh(i + vec3(1,0,1)), f.x), mix(hh(i + vec3(0,1,1)), hh(i + vec3(1,1,1)), f.x), f.y), f.z); }
float dry_t(float y){ float f = clamp(y / h1, 0.0, 1.0) * 63.0; int i = int(floor(f)); int j = min(i + 1, 63); return now - mix(cov[i], cov[j], fract(f)); }
void fragment(){
	if ((CAMERA_VISIBLE_LAYERS & SLICE) != 0u) {      // the camera at the water's height: a back face first means inside the stone
		if (wp.y > sea) discard;
		ALBEDO = vec3(0.0); EMISSION = FRONT_FACING ? vec3(0.0) : vec3(1.0);
	} else {
		vec3 n = normalize(wn); vec3 v = INV_VIEW_MATRIX[2].xyz; if (dot(n, v) < 0.0) n = -n;
		float ao = mix(COLOR.a, 1.0, built_k); vec3 sd = normalize(sun_dir); float l = dot(n, sd);
		if (wp.y < sea) {
			// alive, seen through the water: clear near its face, milk below
			vec3 pic = texture(alive_tex, UV).rgb;
			vec3 c = mix(COLOR.rgb * mix(0.74, 1.08, smoothstep(-0.5, 0.8, l)), pic * mix(0.94, 1.06, smoothstep(-0.4, 0.8, l)), trust * (1.0 - built_k));
			if (built_k > 0.5) c = mix(vec3(0.70, 0.68, 0.80), vec3(0.95, 0.92, 0.92), smoothstep(-0.3, 0.7, l));
			c *= mix(0.80, 1.0, ao);
			float dep = sea - wp.y;
			float cau = smoothstep(0.62, 0.86, vn(vec3(wp.xz * 0.9 + n.xz * 1.5, now * 0.55)));
			c += vec3(0.10, 0.10, 0.08) * cau * exp(-dep * 0.25) * max(n.y * 0.6 + 0.4, 0.0);
			c = mix(c, c * vec3(0.86, 0.93, 1.03), smoothstep(0.0, 4.0, dep));
			float k = 1.0 - exp(-max(dep - clear_d * (1.0 - murk), 0.0) / mix(30.0, 1.9, murk));
			c = mix(c, mix(milk, deep_c, smoothstep(5.0, 30.0, dep) * (1.0 - murk)), k * 0.97 + 0.03);
			ALBEDO = vec3(0.0); EMISSION = c;
		} else {
			// marble: a warm light, a lilac shade, a few veins, softly painted
			float tone = vn(wp * 0.45) * 0.6 + vn(wp * 1.7) * 0.4;
			vec3 lit = mix(vec3(0.890, 0.850, 0.865), vec3(0.945, 0.910, 0.905), tone);
			lit *= 1.0 - 0.05 * smoothstep(0.55, 0.85, vn(wp * vec3(0.5, 0.16, 0.5) + vec3(11.0)));
			ao = pow(ao, 1.6); vec3 shade = lit * vec3(0.735, 0.705, 0.835);
			float lt = smoothstep(-0.25, 0.75, l);
			vec3 cs = mix(shade * mix(0.62, 1.0, ao), lit * 0.80 * vec3(0.90, 0.87, 0.98) * mix(0.70, 1.0, ao), lt * 0.55); cs += vec3(0.030, 0.022, 0.035) * smoothstep(0.2, 1.0, n.y);
			vec3 cl = mix(cs, lit * mix(0.80, 1.05, ao) * vec3(1.04, 1.0, 0.965), lt);
			float rim = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0); cs += vec3(0.20, 0.13, 0.08) * rim * smoothstep(-0.2, 0.6, dot(n, normalize(vec3(1.0, 0.3, -0.2))));
			float t = dry_t(wp.y); float wet = exp(-max(t, 0.0) / 3.0) * step(0.0, t);
			vec3 wm = mix(vec3(1.0), vec3(0.80, 0.81, 0.90), wet * (0.5 + 0.5 * tone)); cs *= wm; cl *= wm;
			vec2 tg = normalize(vec2(-n.z, n.x) + vec2(1e-4, 0.0)); float sx = dot(wp.xz, tg) * 1.3; float hc = hh(vec3(floor(sx), 3.0, 7.0));
			float run = (1.0 - smoothstep(0.03, 0.16, abs(fract(sx) - 0.5))) * step(0.5, hc) * smoothstep(0.3, 0.85, vn(vec3(floor(sx), wp.y * 0.32 + now * (2.2 + hc), 1.0))) * (1.0 - smoothstep(0.5, 0.9, abs(n.y)));
			cs += vec3(0.75, 0.78, 0.86) * run * exp(-max(t, 0.0) / 1.2) * 0.26;
			cs += vec3(1.0, 0.95, 0.88) * exp(-(wp.y - sea) / 0.16) * (0.10 + 0.25 * move);
			float gd = length(wp - glow_at); cs += vec3(1.0, 0.66, 0.28) * glow_k * exp(-gd * gd / 9.0) * 0.55;
			EMISSION = cs; ALBEDO = max(cl - cs, vec3(0.0));
		}
	}
}
void light(){ if (LIGHT_IS_DIRECTIONAL) DIFFUSE_LIGHT += vec3(ATTENUATION); }
