// The veil in the gate: thin, pale, stirring; lifted as the plate is held, and gone in light.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform vec3 col : source_color = vec3(0.98, 0.94, 0.95);
uniform float open = 0.0;
global uniform float t_game;
varying vec2 uv;
void vertex(){
	uv = UV;
	VERTEX.z += sin(UV.y * 5.0 + t_game * 1.3) * 0.05 * (1.0 - UV.y) + sin(UV.x * 7.0 + t_game * 0.9) * 0.03;
	VERTEX.y += open * 7.5 * UV.y * (0.55 + 0.45 * sin(UV.x * 3.14));
}
void fragment(){
	float edge = smoothstep(0.0, 0.08, uv.x) * smoothstep(0.0, 0.08, 1.0 - uv.x);
	float folds = 0.75 + 0.25 * sin(uv.x * 40.0 + sin(uv.y * 3.0 + t_game) * 2.0);
	ALBEDO = col * (0.9 + 0.1 * folds);
	ALPHA = (0.62 + 0.18 * folds) * edge * (1.0 - open) * smoothstep(0.0, 0.05, 1.0 - uv.y);
}
