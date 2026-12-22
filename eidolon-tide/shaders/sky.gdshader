// the painting behind everything: a sheet at the far end of the eye
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D sky : source_color, filter_linear, repeat_disable; uniform float asp = 0.46; uniform float now = 0.0;
void vertex(){ POSITION = vec4(VERTEX.xy * 2.0, 1.0 - 0.99999, 1.0); }
void fragment(){ vec2 s = SCREEN_UV; vec3 c = texture(sky, vec2((s.x - 0.5) * asp / 0.558 + 0.5, s.y)).rgb; float near = smoothstep(0.10, 0.85, s.y); ALBEDO = mix(c, c * vec3(0.83, 0.90, 1.05), near * 0.85); }
