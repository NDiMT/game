// The bridge that is only beyond the glass, as it shows in this world once the water has shown it: pale light along
// its edges, its stone a breath of mist, coming in from where she stands outward.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
#include "res://shaders/common.gdshaderinc"
uniform float k = 0.0;
uniform vec3 origin = vec3(0.0, 0.0, -26.0);
uniform vec3 col : source_color = vec3(1.0, 0.9, 0.76);
global uniform float t_game;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment(){
	float reach = k * 14.0 - length(wp - origin);
	float on = smoothstep(-0.5, 1.5, reach);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float fr = pow(1.0 - abs(dot(normalize(wn), v)), 2.0);
	float nz = vn3(wp * 1.6 + vec3(0.0, t_game * 0.2, 0.0));
	float front = exp(-pow(reach * 1.4, 2.0)) * 0.8;
	ALBEDO = col * (0.015 + fr * 0.15 + nz * 0.025 + front * 0.5) * on * k;
}
