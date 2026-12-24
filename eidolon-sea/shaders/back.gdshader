// the air: rose at the left, lilac at the right, pale green toward the sea; one great pale sun behind her
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2; uniform float px_u = 0.02; uniform float warm = 0.0;
float an(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
void fragment() {
	vec2 u = SCREEN_UV; vec3 a = mix(vec3(1.0, 0.82, 0.715), vec3(0.835, 0.745, 0.915), smoothstep(0.0, 1.0, u.x)), b = mix(vec3(0.80, 0.885, 0.845), vec3(0.735, 0.82, 0.885), u.x); vec3 c = mix(a, b, smoothstep(0.08, 0.62, u.y));
	vec2 d = (u - sun) * vec2(1.0, VIEWPORT_SIZE.y / VIEWPORT_SIZE.x); float r = length(d); vec3 s = mix(vec3(1.0, 0.925, 0.83), c, smoothstep(-0.7, 1.05, d.y / sun_r)); c = mix(c, s, 1.0 - smoothstep(sun_r - 0.0015, sun_r + 0.0015, r)); c = mix(c, vec3(1.0, 0.92, 0.82), 0.20 * exp(-pow(max(r - sun_r, 0.0) / 0.16, 2.0)) * step(sun_r, r) * (1.0 - smoothstep(-0.2, 1.0, d.y / sun_r)));
	c = mix(c, vec3(1.0, 0.93, 0.84), 0.35 * warm); ALBEDO = c + (an(FRAGCOORD.xy) - 0.5) / 255.0;
}
