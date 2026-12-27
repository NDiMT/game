shader_type spatial;render_mode unshaded,blend_mul,depth_draw_never,cull_disabled,shadows_disabled;
// The low tier's shadow: a round dark patch in three steps, on the texels of the floor
varying vec3 wp;varying vec2 q;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;q=VERTEX.xz;}
void fragment(){vec3 c=NODE_POSITION_WORLD;float s=length(MODEL_MATRIX[0].xyz);vec2 t=(floor(wp.xz*20.)+.5)/20.;float r=length(t-c.xz)/s;if(r>1.)discard;ALBEDO=vec3(r<.45?.45:r<.75?.62:.82);}
