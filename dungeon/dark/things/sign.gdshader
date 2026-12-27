shader_type spatial;
// The glass over a door: put together from dark/things/tex/signs.png.bin (signs.py). 64 x 88 texels: the arch with who waits, under it the medal with what it pays, beside that a ruby for each step of danger.
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform sampler2D pic:filter_nearest,repeat_disable;
uniform float face=0.;uniform float frame=0.;uniform float pay=-1.;uniform float risk=0.;uniform float seed=0.;uniform float open_=1.;     // open_: 0 = this way is shut now, the glass goes dark
varying vec3 wp;varying vec3 wn;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize(mat3(MODEL_MATRIX)*NORMAL);}
vec4 at(ivec2 t){return texelFetch(pic,t,0);}
vec4 look(ivec2 g){
	if(pay>=0.){ivec2 m=g-ivec2(18,59);if(m.x>=0&&m.y>=0&&m.x<28&&m.y<28){vec4 c=at(ivec2(int(pay)*28,228)+m);if(c.a>0.)return c;}}
	int n=int(risk);for(int i=0;i<n;i++){ivec2 m=g-ivec2(i==0?9:48,62);if(m.x>=0&&m.y>=0&&m.x<7&&m.y<9){vec4 c=at(ivec2(168,228)+m);if(c.a>0.)return c;}}
	if(g.y<76){int fr=int(frame);vec4 c=at(ivec2(fr*64,152)+g);if(c.a>0.)return c;int f=int(face);return at(ivec2(f%7*64,f/7*76)+g);}
	return vec4(0.);}
void fragment(){ivec2 g=ivec2(floor(UV*vec2(64.,88.)));vec4 c=look(g);if(c.a<.1)discard;vec3 cc=c.rgb;
	if(!OUTPUT_IS_SRGB)cc=mix(cc/12.92,pow((cc+.055)/1.055,vec3(2.4)),step(.04045,cc));
	if(c.a>.9){float w=.5+.5*sin(d_time*1.7+seed*9.+float(g.y)*.05),b=.90+.10*floor(w*2.99)/2.;cc=mix(cc*vec3(.20,.21,.26),cc*b,open_);ALBEDO=cc;}
	else{float h=d_h21(vec2(g));vec3 n=normalize(wn+.35*vec3(h-.5,d_h21(vec2(g)+7.)-.3,0.));ALBEDO=max(d_put(dark_shade(wp,n,normalize(CAMERA_POSITION_WORLD-wp),c.rgb*c.rgb*.9,.45,.6,0.,1.)),cc*.30);}}
