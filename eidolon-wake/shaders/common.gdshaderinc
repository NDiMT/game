// shared by all: the sea's height at each place, soft noise, the paintings' own (screen) colours to the engine's
uniform float sea = 0.7; uniform float now = 0.0; uniform float mv = 0.0; uniform float tr = 0.0;
const float TC = 0.898794; const float TS = 0.438371;
float sq(float x){ return x * x; }
float h1(vec2 p){ p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float n2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + 1.0), f.x), f.y); }
float fb(vec2 p){ return n2(p) * 0.62 + n2(p * 2.03 + 7.0) * 0.27 + n2(p * 4.1 + 3.0) * 0.11; }
float level(vec2 p){ return sea + (n2(p * vec2(0.55, 0.45) + vec2(now * 0.13, now * 0.10) + 40.0) * 0.7 + n2(p * vec2(1.25, 1.1) - vec2(now * 0.12, now * 0.17) + 71.0) * 0.3 - 0.86) * (0.13 + 0.10 * mv) + tr * 0.03 * sin(p.x * 4.5 - now * 5.0); }
vec3 lin(vec3 c){ return clamp(c, 0.0, 1.0); }                 // (this renderer shows an unshaded colour as it is)
vec2 mr(vec2 u){ return 1.0 - abs(mod(u, 2.0) - 1.0); }        // past the painting's edge the sky goes on as its own image
