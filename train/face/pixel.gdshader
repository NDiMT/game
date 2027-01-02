shader_type canvas_item;
// The painted pictures and frames of the interface in the pixels of the picture behind them: each cell of `px` window pixels takes one colour from the atlas, hard edged. Letters (any other texture) stay sharp.
uniform float px = 3.0;
uniform vec2 one = vec2(0.001);   // 1 / size of the atlas
uniform vec2 two = vec2(0.001);   // 1 / size of the map
varying vec2 pos;
varying vec4 paint;
void vertex() { pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; paint = COLOR; }
void fragment() {
	vec2 d = (floor(pos / px) + 0.5) * px - pos;
	vec2 ux = dFdx(UV), uy = dFdy(UV);
	float sy = dFdy(pos.y) < 0.0 ? -1.0 : 1.0;
	vec2 s = TEXTURE_PIXEL_SIZE;
	if (abs(s.x - one.x) + abs(s.y - one.y) < 1e-6 || abs(s.x - two.x) + abs(s.y - two.y) < 1e-6) {
		vec2 q = UV + ux * d.x + uy * d.y * sy;
		vec2 w = max(abs(ux), abs(uy)) * px / s;
		float l = log2(max(max(w.x, w.y), 0.01)); vec4 c = textureLod(TEXTURE, q, max(0.0, l - 1.0)), b = textureLod(TEXTURE, q, l + 0.8);
		c.rgb = clamp(c.rgb + (c.rgb - b.rgb) * 0.55 * b.a, 0.0, 1.0); c.rgb = floor(c.rgb * 15.0 + 0.5) / 15.0;
		c.a = smoothstep(0.42, 0.50, c.a);
		COLOR = c * paint;
	}
}
