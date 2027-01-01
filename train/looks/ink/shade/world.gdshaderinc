// What every shader of this look knows: the lens (a land that bends round the train), the bones, the three steps of light
global uniform vec3 g_sun; global uniform vec3 g_lit; global uniform vec3 g_shd; global uniform vec3 g_deep; global uniform vec3 g_hi;
global uniform vec3 g_haze; global uniform vec3 g_haze2; global uniform vec3 g_air;      // haze colour to the right, to the left; where it starts, where it is full, how much at most
global uniform vec4 g_lens;                                                             // the track bends away beyond |x| x0 by k; what lies behind z0 is tilted up by s: one sees far and deep at once
global uniform vec3 g_eye; global uniform vec2 g_scr; global uniform float g_time; global uniform float g_boil; global uniform float g_night;
global uniform sampler2D g_brush : filter_linear_mipmap, repeat_enable;
uniform bool rig = false; uniform vec4 bones[72];
vec3 lens(vec3 w){ float a = max(abs(w.x) - g_lens.x, 0.); w.z -= g_lens.y * a * a / (1. + a * .02); w.y += g_lens.w * max(-w.z - g_lens.z, 0.); return w; }
vec3 bone(int i, vec4 p){ return vec3(dot(bones[i * 3], p), dot(bones[i * 3 + 1], p), dot(bones[i * 3 + 2], p)); }
vec3 skin(vec4 b, vec4 p){ return mix(bone(int(b.x + .5), p), bone(int(b.y + .5), p), b.z); }
vec3 to_s(vec3 c){ return pow(max(c, vec3(0.)), vec3(2.2)); }                           // all colours here are as painted (sRGB); the engine wants light
