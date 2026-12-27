shader_type spatial;render_mode unshaded,cull_disabled,shadows_disabled;
// One round medal of dark/things/tex/signs.png.bin with light behind it, in the stand of loot.gd
#include "res://dark/surface.gdshaderinc"
uniform sampler2D pic:filter_nearest,repeat_disable;uniform float pay=0.;uniform vec3 tint=vec3(1.);uniform float lift=0.;
void fragment(){ivec2 g=ivec2(floor(UV*28.));vec4 c=texelFetch(pic,ivec2(int(pay)*28,228)+g,0);if(c.a<.9)discard;float l=dot(c.rgb,vec3(.3,.6,.1)),r=length(vec2(g)-13.5)/13.5;vec3 b=tint*(.18+.55*(1.-r));ALBEDO=mix(b,c.rgb*(.86+.14*lift),smoothstep(.45,.62,l))*(.9+.1*sin(d_time*2.));}
