// shared by all: the sea's height at each place, soft noise, how the far haze wanders
uniform float sea = -5.6; uniform float now = 0.0; uniform float mv = 0.0; uniform float wet_y = -99.0; uniform float run = 0.0;      // the sea's height, the time, how much it moves; how high the stone is still wet; which way the sea goes (-1 down, 1 up)
uniform vec2 ex = vec2(0.70711, -0.70711); uniform vec2 ev = vec2(0.70711, 0.70711);      // the eye turns round: which way is right on the picture, which toward the eye (x and z of the world)
uniform float hz_x = 0.0; uniform vec2 key = vec2(0.70711, -0.70711); uniform vec3 lit_c = vec3(1.0); uniform vec3 dim_c = vec3(1.0); uniform vec3 back_c = vec3(0.0); uniform float moon_k = 0.3;      // the world goes round: how far the haze has gone along the picture; the way to the light (x and z), what it gives to what it falls on, to the shade, and to what looks right away from it, and how much of the light that comes back there
#define EYE vec3(ev.x * 0.86603, 0.5, ev.y * 0.86603)
uniform sampler2D noise_t : repeat_enable, filter_linear;
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return textureLod(noise_t, (i + f + 0.5) / 256.0, 0.0).r; }
float an(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))); }
float level(vec2 p) { return sea + (0.045 + 0.05 * mv) * (sin(p.x * 0.95 + now * 0.8) + 0.8 * sin(p.y * 1.25 - now * 0.65 + 1.3) + 0.5 * sin((p.x + p.y) * 0.55 + now * 0.45)); }
uniform float hz_k = 1.0;
float haze(float x) { x = x * hz_k + hz_x; return 2.5 * sin(x * 0.1875 + 0.9) + 1.8 * sin(x * 0.0625 + 2.4) + 0.4 * sin(x * 0.4375); }      // where the sea is lost in the air is never level: x along the picture, in the world's measure; it stands still in the world, as far off as the sky and the isles in it (tools/isles.py has the same sum: each isle's foot lies in it), and closes after one round (3, 1 and 7 waves)
