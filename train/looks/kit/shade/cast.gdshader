shader_type spatial; render_mode unshaded, skip_vertex_transform, cull_disabled, shadows_disabled;
// the sun's picture: how far from the sun, in red and green
#include "pen.gdshaderinc"
varying float z_;
void vertex(){ vec3 p = VERTEX, n = NORMAL; if (rig) limb(CUSTOM0 * 255., p, n); vec3 w = (MODEL_MATRIX * vec4(p, 1.)).xyz;
	vec3 r = normalize(cross(-g_sun, vec3(0., 1., 0.))), u = cross(r, -g_sun), d = w - g_box.xyz; z_ = dot(d, -g_sun) / 90. + .5;
	POSITION = vec4(dot(d, r) / g_box.w, dot(d, u) / g_box.w, 1. - z_ * 2., 1.);
	if (UV2.x > 1.5) POSITION = vec4(9., 9., 9., 1.); }
void fragment(){ float a = clamp(z_, 0., .9999) ; float hi = floor(a * 255.) / 255.; ALBEDO = vec3(hi, (a - hi) * 255., 0.); }
