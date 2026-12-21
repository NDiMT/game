// A ring of light spreading under her step, where she walks on what is only beyond the glass.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float age = 10.0;
uniform vec3 col : source_color = vec3(1.0, 0.9, 0.74);
void fragment(){
	float r = length(UV - 0.5) * 2.0;
	float life = clamp(age / 1.4, 0.0, 1.0);
	float rr = mix(0.12, 0.95, sqrt(life));
	float a = exp(-pow((r - rr) * 16.0, 2.0)) * (1.0 - life) * smoothstep(0.0, 0.08, age);
	ALBEDO = col * a * 1.2;
}
