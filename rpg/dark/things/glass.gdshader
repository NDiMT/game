shader_type spatial;render_mode unshaded,cull_disabled,shadows_disabled;
// One round medal of dark/things/tex/signs.png.bin with light behind it, in the stand of loot.gd
#include "res://dark/surface.gdshaderinc"
uniform sampler2D pic:filter_nearest,repeat_disable;uniform float pay=0.;uniform vec3 tint=vec3(1.);uniform float lift=0.;
void fragment(){ivec2 g=ivec2(floor(UV*28.));vec2 t_=clamp(UV*28.-.5,vec2(0.),vec2(26.99)),i_=floor(t_),f_=clamp((t_-i_-.5)*1.7+.5,0.,1.);ivec2 o_=ivec2(int(pay)*28,228)+ivec2(i_);vec4 c=mix(mix(texelFetch(pic,o_,0),texelFetch(pic,o_+ivec2(1,0),0),f_.x),mix(texelFetch(pic,o_+ivec2(0,1),0),texelFetch(pic,o_+ivec2(1,1),0),f_.x),f_.y);if(c.a<.6)discard;float l=dot(c.rgb,vec3(.3,.6,.1)),r=length(UV*28.-14.)/13.5;vec3 b=tint*(.18+.55*(1.-r));ALBEDO=mix(b,c.rgb*(.86+.14*lift),smoothstep(.45,.62,l))*(.9+.1*sin(d_time*2.));}
