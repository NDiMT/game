// the air: rose at the left, lilac at the right, pale toward the sea; one great pale sun behind her, always whole and clear of the sea (world.gd _eye): it goes up before it
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec2 sun = vec2(0.5, 0.17); uniform float sun_r = 0.2; uniform float px_u = 0.02; uniform float warm = 0.0; uniform float far_v = 0.6; uniform float u_h = 22.6;
void fragment() {
	vec2 u = SCREEN_UV; float asp = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, up = (far_v - u.y) * u_h - 0.4 * haze((u.x - 0.5) * u_h * asp);      // how far over the haze where the sea is lost, in the world's own measure
	vec3 a = mix(vec3(1.0, 0.82, 0.715), vec3(0.835, 0.745, 0.915), smoothstep(0.0, 1.0, u.x)), b = mix(vec3(0.985, 0.90, 0.83), vec3(0.875, 0.845, 0.925), smoothstep(0.0, 1.0, u.x)), g = mix(vec3(0.88, 0.925, 0.885), vec3(0.80, 0.885, 0.915), u.x);
	vec3 c = mix(b, a, smoothstep(0.0, 13.0, up)); c = mix(c, g, smoothstep(6.0, -4.0, up));
	vec2 d = (u - sun) * vec2(1.0, 1.0 / asp) / sun_r; float r = length(d), e = 1.2 / (VIEWPORT_SIZE.x * sun_r);
	c = mix(c, vec3(1.0, 0.925, 0.83), 0.24 * exp(-r * r * 0.32));                                                        // the light about it
	c = mix(c, vec3(1.0, 0.95, 0.865), (1.0 - smoothstep(1.0 - e, 1.0 + e, r)) * mix(0.92, 0.62, smoothstep(-1.0, 1.0, d.y)));
	c = mix(c, vec3(1.0, 0.93, 0.84), 0.35 * warm); c = mix(c, mix(vec3(0.46, 0.80, 0.81), vec3(0.24, 0.62, 0.73), smoothstep(-3.0, -11.0, up)), smoothstep(-1.2, -5.0, up));      // (under the sea, never seen itself: so her soft edges there take the water's colour, not the sky's)
	ALBEDO = c + (an(FRAGCOORD.xy) - 0.5) / 255.0;
}
