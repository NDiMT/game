// shared by all: the sea's height at each place, soft noise, the paintings' own (screen) colours to the engine's
uniform float sea = 0.7; uniform float now = 0.0; uniform float mv = 0.0; uniform float tr = 0.0;
uniform sampler2D sky : repeat_disable, filter_linear; uniform vec4 view = vec4(0.0, 0.0, 1536.0, 2752.0);
uniform sampler2D noise_t : repeat_enable, filter_linear;          // h1's own values on a 256 grid: one look in place of four hashes
const float TC = 0.898794; const float TS = 0.438371;
float sq(float x){ return x * x; }
float h1(vec2 p){ p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float n2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return textureLod(noise_t, (i + f + 0.5) / 256.0, 0.0).r; }
float fb(vec2 p){ return n2(p) * 0.62 + n2(p * 2.03 + 7.0) * 0.27 + n2(p * 4.1 + 3.0) * 0.11; }
float level(vec2 p){ return sea + (n2(p * vec2(0.55, 0.45) + vec2(now * 0.13, now * 0.10) + 40.0) * 0.7 + n2(p * vec2(1.25, 1.1) - vec2(now * 0.12, now * 0.17) + 71.0) * 0.3 - 0.86) * (0.13 + 0.10 * mv) + tr * 0.03 * sin(p.x * 4.5 - now * 5.0); }
vec3 lin(vec3 c){ return clamp(c, 0.0, 1.0); }                 // (this renderer shows an unshaded colour as it is)
vec2 mr(vec2 u){ return 1.0 - abs(mod(u, 2.0) - 1.0); }        // past the painting's edge the sky goes on as its own image
vec3 open_sea(vec2 su){ return texture(sky, mr((view.xy + vec2(su.x, 1.0 - su.y) * view.zw) / vec2(1536.0, 2752.0))).rgb; }       // (seen from under the water the picture is turned over)
