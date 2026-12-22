shader_type canvas_item;
render_mode unshaded;
uniform sampler2D src : filter_nearest, repeat_disable; uniform vec2 ax = vec2(1.0, 0.0); uniform float n = 256.0; uniform float first = 1.0;
const int R = 20;
void fragment(){      // the distance to the nearest stone, across then down: exact as far as R texels
	float b = float(R);
	for (int i = -R; i <= R; i++) {
		vec2 q = UV + ax * float(i) / n; float v = texture(src, q).r; if (first > 0.5) v = min(v, min(texture(src, q + vec2(0.0, 1.0) / n).r, texture(src, q + vec2(1.0, 0.0) / n).r)); float g = first > 0.5 ? (v > 0.5 ? 0.0 : 1e3) : v * float(R);
		b = min(b, first > 0.5 ? g + abs(float(i)) : (v >= 0.999 ? 1e3 : sqrt(g * g + float(i * i))));
	}
	COLOR = vec4(vec3(b / float(R)), 1.0);
}
