// A soft warm light at Ione's edge, a hair wide: it parts her from the red walls, and is lost before the pale ones
shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
uniform float k = 1.0;         // none as she comes out of a doorway's dark, goes into the gate's light, or is lost
uniform float inside = 0.0;    // (as in hero.gdshader)
void vertex() { VERTEX += normalize(NORMAL) * 0.016 * k * smoothstep(0.0, 0.10, VERTEX.y) / length(MODEL_MATRIX[1].xyz); }      // (none about her feet, on the floor)
void fragment() { if (k < 0.05 || inside > 0.5) discard; ALBEDO = vec3(1.0, 0.91, 0.78); }
