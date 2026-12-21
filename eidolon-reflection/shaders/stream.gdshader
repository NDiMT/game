// The water poured from the amphora: a thin falling thread, bright where the light takes it.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;
uniform float k = 0.0;
global uniform float t_game;
void fragment(){
	float x = abs(UV.x - 0.5) * 2.0;
	float body = 1.0 - smoothstep(0.35, 1.0, x);
	float flow = 0.75 + 0.25 * sin(UV.y * 40.0 - t_game * 22.0);
	ALBEDO = mix(vec3(0.78, 0.84, 0.92), vec3(1.0, 0.97, 0.92), (1.0 - x) * flow);
	ALPHA = body * k * 0.85;
}
