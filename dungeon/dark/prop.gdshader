shader_type spatial;render_mode unshaded;
// Baked sculpture that stands still (many copies in one draw): CUSTOM0 = surface number * 16, occlusion. Instance colour r = shade, g = moss, b = damp
#define DARK_FINE
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform vec3 stone_tone=vec3(.19,.195,.205);uniform float mossy=0.;varying vec3 lp;varying vec3 ln;varying flat float id;varying float ao;varying vec3 wp;varying vec3 wn;varying vec3 wax_;varying flat vec4 ic;varying flat vec3 off;
void vertex(){float sc=length(MODEL_MATRIX[0].xyz);lp=VERTEX*sc;ln=NORMAL;id=floor(CUSTOM0.x*255./16.+.5);ao=CUSTOM0.y;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;ic=COLOR;off=floor(fract(MODEL_MATRIX[3].xyz*7.31)*4.)*32./dark_density;}
void fragment(){vec3 al,b;float r,m,g;vec3 l=normalize(ln),tp=dark_texel(lp,l);dark_material(id,tp+off,l,al,b,r,m,g);
	vec3 n=dark_turn(l,b,normalize(wn));al*=ic.r;if(id<.5)al=mix(stone_tone,al,.55);
	if(id<.5){float ms=d_vn(tp.xz*3.+tp.y*2.+off.xy)*.5+d_vn(tp.xy*11.+off.yz)*.25+max(wn.y,0.)*.35+ic.g*.25+mossy;if(ms>.98){vec3 b2;dark_material(10.,tp+off,l,al,b2,r,m,g);n=dark_turn(l,b2,normalize(wn));al*=.8;}
		float run=d_vn(vec2(tp.x*9.+tp.z*7.,tp.y*.9)+off.xy);if(run>.62-ic.b*.2){al*=vec3(.50,.55,.60);r=min(r,.45);}}
	if(id==11.){al*=1.15;g=smoothstep(.10,.40,wp.y-(MODEL_MATRIX*vec4(0.,0.,0.,1.)).y)*.9;}                               // wax glows from within near its flame
	ALBEDO=dark_light(wp+mat3(MODEL_MATRIX)*(tp-lp)/length(MODEL_MATRIX[0].xyz),n,normalize(CAMERA_POSITION_WORLD-wp),al,r,m,g,ao);}
