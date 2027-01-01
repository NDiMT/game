shader_type spatial; render_mode unshaded, cull_disabled, skip_vertex_transform;
// the sun's picture: depth in two bytes. (does not know the picture itself: WebGL drops draws that do)
global uniform vec3 g_sun; global uniform vec4 g_box; uniform bool rig = false; uniform vec4 bones[72];
vec3 bone(int i, vec4 p){ return vec3(dot(bones[i * 3], p), dot(bones[i * 3 + 1], p), dot(bones[i * 3 + 2], p)); }
varying float z;
void vertex(){
	vec3 p = VERTEX; if (rig) p = mix(bone(int(CUSTOM0.x + .5), vec4(p, 1.)), bone(int(CUSTOM0.y + .5), vec4(p, 1.)), CUSTOM0.z);
	p = (MODEL_MATRIX * vec4(p, 1.)).xyz; vec3 r = normalize(cross(-g_sun, vec3(0., 1., 0.))), u = cross(r, -g_sun), d = p - g_box.xyz;
	vec3 q = vec3(dot(d, r) / g_box.w, dot(d, u) / g_box.w, dot(d, -g_sun) / 80. + .5); z = q.z; POSITION = vec4(q.xy, 1. - clamp(q.z, 0., 1.), 1.); }
void fragment(){ float v = clamp(z, 0., .999) * 255.; ALBEDO = vec3(floor(v) / 255., fract(v), 0.); }
