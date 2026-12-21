// The far painting, ahead of her over the sea of mist: the hills, the temples, the mountain and its pillar of light.
// Its sides and top go softly into the sky's own colours.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_mix;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
void fragment(){
	vec4 c = texture(tex, UV);
	float a = smoothstep(0.0, 0.14, UV.x) * smoothstep(0.0, 0.14, 1.0 - UV.x) * smoothstep(0.0, 0.2, UV.y);
	ALBEDO = c.rgb;
	ALPHA = a;
}
