// THE LIGHT, one for all that stands in the sea (after common.gdshaderinc): it belongs to the world and goes round with it, easing, so that from each of the four sides forms have a light side and a shade side
// (world.gd _light says where it stands, `key`, and its two tones). What was painted by another light, her pictures, the gate, has it turned by the ball of light it was painted with
uniform sampler2D ball_t : filter_linear, repeat_enable; uniform float ball_u = 0.0; uniform float side_k = 0.0;      // ball_u: how far the light has gone round from where it stood as they were painted, in rounds; side_k: how much her far side, painted all in one even shade, needs a shade side of its own
vec3 ball(vec3 n, float k, float du) { return textureLod(ball_t, vec2(atan(n.z, n.x) / 6.2831853 + du, (clamp(acos(clamp(n.y, -1.0, 1.0)) / 3.14159265 * 48.0, 0.5, 47.5) + 48.0 * k) / 192.0), 0.0).rgb; }
vec3 relit(vec3 c, vec3 n, float k) {                                         // a painted colour in the light as it is now, over what it was; k: 0 stone, 1 alive (there only lighter and darker, never another colour)
	vec3 a = ball(n, k, ball_u), b = ball(n, k, 0.0), l = vec3(0.35, 0.5, 0.15), r = a / b; if (k > 0.5) return c * clamp(sqrt(dot(a, l) / dot(b, l)), 0.78, 1.14);
	float y = dot(c, l); return c * mix(vec3(1.0), vec3(0.84, 0.79, 0.90), side_k * smoothstep(0.35, -0.75, dot(n.xz, key))) * (1.0 + (max(r, vec3(1.0)) - 1.0) * (1.0 - smoothstep(0.58, 0.78, y)) - (1.0 - min(r, vec3(1.0))) * smoothstep(0.28, 0.58, y));      // (what was painted light grows no lighter, and what was in shade, or deep in a fold, no darker)
}
vec3 cast(vec3 n) {                                                           // its warm side, its cool side; and from right over against it the pale light of the moon, so that no side is dull
	float s = dot(n.xz, key) + 0.25 * n.y; return mix(dim_c, lit_c, smoothstep(-0.75, 0.75, s)) + back_c * smoothstep(-0.45, -1.0, s);
}
