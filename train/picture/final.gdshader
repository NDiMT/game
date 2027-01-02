shader_type canvas_item;
// the 3D picture onto the glass: colours pass as they were painted; hurt: torn red strokes come in from the edge; fade
uniform sampler2D src : filter_linear, repeat_disable; uniform sampler2D wash : filter_linear_mipmap, repeat_enable; uniform float hurt = 0.; uniform float fade = 0.;
void fragment(){ vec3 c = texture(src, UV).rgb; if (hurt > .01) { vec2 q = UV * 2. - 1.; float e = dot(q * q, vec2(.62, .5)) + (texture(wash, UV * vec2(1.6, .8)).g - .5) * .5; c = mix(c, vec3(.90, .16, .20), step(1.22 - .55 * hurt, e) * .85); } COLOR = vec4(c * (1. - fade), 1.); }
