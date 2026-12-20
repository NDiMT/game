// The plate that is only in the water: a square of soft light on the water's face, a ring within it; it flares when
// her image stands on it.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float on = 0.0;
global uniform float t_game;
void fragment(){
	vec2 q = abs(UV - 0.5) * 2.0;
	float sq = max(q.x, q.y);
	float frame = exp(-pow((sq - 0.78) * 22.0, 2.0));
	float ring = exp(-pow((length(UV - 0.5) * 2.0 - 0.42) * 26.0, 2.0));
	float fill = (1.0 - smoothstep(0.7, 0.8, sq)) * 0.12;
	float pulse = 0.75 + 0.25 * sin(t_game * 2.0);
	vec3 c = vec3(1.0, 0.9, 0.72) * (frame * 0.9 + ring * 0.6 + fill) * (pulse + on * 1.8);
	ALBEDO = c;
}
