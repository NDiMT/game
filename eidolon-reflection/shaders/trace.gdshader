// The doorway the wall remembers: a fine line of light tracing on the closed stone the door that the puddle shows open.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float k = 0.0;
uniform vec2 size = vec2(3.4, 4.9);      // (the quad, metres)
uniform vec4 door = vec4(-1.15, 0.0, 1.15, 3.9);      // (the opening, in the quad's own metres from its foot's middle)
uniform vec3 col : source_color = vec3(1.0, 0.86, 0.62);
varying vec2 m;
void vertex(){ m = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y); }
float seg(vec2 p, vec2 a, vec2 b){ vec2 pa = p - a, ba = b - a; float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); return length(pa - ba * h); }
void fragment(){
	vec2 a = door.xy; vec2 b = door.zw;
	float d = min(min(seg(m, vec2(a.x, a.y), vec2(a.x, b.y)), seg(m, vec2(b.x, a.y), vec2(b.x, b.y))), seg(m, vec2(a.x, b.y), vec2(b.x, b.y)));
	d = min(d, seg(m, vec2(a.x - 0.25, b.y + 0.45), vec2(b.x + 0.25, b.y + 0.45)));      // (the lintel's line)
	// drawn upward from the ground, as the water climbs it
	float drawn = smoothstep(0.0, 0.4, k * 5.6 - m.y);
	float line = exp(-pow(d / 0.022, 2.0)) + exp(-d * 9.0) * 0.25;
	ALBEDO = col * line * drawn * k * 1.4;
}
