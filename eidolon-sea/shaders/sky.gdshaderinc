// THE SKY of the world (after common.gdshaderinc, and sun, sun_r, warm, far_v, u_h): what one sees of it goes by the way one looks. One picture holds the whole round of it (tex/sky.png, tools/sky.py):
// rose to lilac about the great pale sun, coral, violet, and over against it the blue with the moon in it. back.gdshader paints it; what is far off goes into it by the same words (round.gdshaderinc)
uniform sampler2D sky_t : repeat_enable, filter_linear;
uniform vec4 pan = vec4(0.5, 0.5, 0.00995, 0.0133);      // where in the round the middle of the picture looks, for the sky and for the banks of cloud before it; how much of the round a metre of the picture is, for each (world.gd _far)
uniform float sky_k = 1.0;                                                    // how much wider than usual the picture is
uniform vec4 orb = vec4(1.0, 0.95, 0.865, 0.24); uniform vec3 orb_l = vec3(1.0, 0.925, 0.83);      // the sun, or the moon: its colour, how strong the light is about it, and the light's
vec3 round_sky(float x, float up) {                                           // x along the picture, up over the place where the sea is lost, both in metres
	float h = clamp((24.0 - up / sky_k) / 30.0, 0.004, 0.996); vec3 c = textureLod(sky_t, vec2(pan.x + x * pan.z, h), 0.0).rgb; return mix(c, vec3(1.0, 0.975, 0.955), 0.42 * textureLod(sky_t, vec2(pan.y + x * pan.w, h), 0.0).a);
}
#ifndef SEA
uniform sampler2D isles_t : repeat_disable, filter_linear;                    // THE FAR ISLES (tex/isles.png, tools/isles.py), the round in two halves one over the other: as far off as the sky they go by with the sun, each at its own bearing, and as steadily; the sea laid over them takes their feet
uniform vec2 isle = vec2(1.0, -99.0);                                          // how large they are, how far down (world.gd _far); so far down, none
const vec2 ISLE_UP = vec2(-1.7, 5.630);                                       // from where to where their picture reaches over the place where the sea is lost, in metres
vec3 air(vec2 u, vec2 vp) {
	float asp = vp.x / vp.y, x = (u.x - 0.5) * u_h * asp, far = (far_v - u.y) * u_h, up = far - 0.4 * haze(x), h = (far + isle.y) / isle.x, i = fract(pan.x + x * pan.z * sky_k / isle.x) * 2.0; vec3 c = round_sky(x, up);
	if (h > ISLE_UP.x && h < ISLE_UP.y) { vec4 q = textureLod(isles_t, vec2(fract(i), (floor(i) + clamp((ISLE_UP.y - h) / (ISLE_UP.y - ISLE_UP.x), 0.003, 0.997)) * 0.5), 0.0); c = mix(c, q.rgb, q.a); }
	vec2 d = (u - sun) * vec2(1.0, 1.0 / asp) / sun_r; float r = length(d), e = 1.2 / (vp.x * sun_r);
	c = mix(c, orb_l, orb.a * exp(-r * r * 0.32)); c = mix(c, orb.rgb, (1.0 - smoothstep(1.0 - e, 1.0 + e, r)) * mix(0.92, 0.62, smoothstep(-1.0, 1.0, d.y)));      // the light about it, and itself
	c = mix(c, vec3(1.0, 0.93, 0.84), 0.35 * warm); return mix(c, mix(vec3(0.46, 0.80, 0.81), vec3(0.24, 0.62, 0.73), smoothstep(-3.0, -11.0, up)), smoothstep(-1.2, -5.0, up));      // (under the sea, never seen itself: so her soft edges there take the water's colour, not the sky's)
}
#endif
