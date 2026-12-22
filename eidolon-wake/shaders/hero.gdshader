// The small one: marble and terracotta, small in the great light
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
#include "res://shaders/common.gdshaderinc"
uniform vec3 marble = vec3(0.985, 0.972, 0.965); uniform vec3 bands = vec3(0.70, 0.31, 0.24); uniform float fade = 1.0;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment(){
	bool mir = INV_VIEW_MATRIX[2].y < 0.0; float hi = MODEL_MATRIX[3].y - sea; if (mir && (wp.y < sea - 0.05 || hi > 1.3)) discard; vec3 n = normalize(wn); if (!FRONT_FACING) n = -n;
	float w = clamp(fwidth(COLOR.a) * 0.8, 0.003, 0.2); float rw = smoothstep(0.5 - w, 0.5 + w, COLOR.a); float ao = COLOR.b;
	vec3 mb = marble * clamp(COLOR.g * 1.824, 0.86, 1.03) * mix(0.80, 1.0, ao), cb = bands * clamp(COLOR.r * 2.0, 0.72, 1.14) * mix(0.74, 1.0, smoothstep(0.0, 0.6, ao)); vec3 c = mix(mb, cb, rw);
	float t = clamp(dot(n, normalize(vec3(0.80, 0.52, 0.30))) * 0.5 + 0.5, 0.0, 1.0); c *= mix(vec3(0.66, 0.60, 0.76), vec3(1.05, 1.0, 0.96), smoothstep(0.15, 0.8, t));
	if (mir) c = mix(c, open_sea(SCREEN_UV), smoothstep(0.6, 1.3, hi)); ALBEDO = lin(c);
}
