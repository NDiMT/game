shader_type spatial;render_mode unshaded,cull_back,shadows_disabled;
// Ice that came out of the floor: cold planes, white edges, darker and bluer where it is thick; every lamp shows in it.
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform float a=1.;varying vec3 wp;varying vec3 wn;varying vec3 mp;varying flat float ed;varying vec2 c1;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;mp=VERTEX;c1=CUSTOM1.xy;}
void fragment(){float s=.0357;vec3 g=(floor(wp/s)+.5)*s;vec3 n=normalize(wn),v=normalize(CAMERA_POSITION_WORLD-wp);float h=d_h21(g.xz+g.y*7.),nv=d_vn(vec2(g.x+g.z,g.y*.7)*9.)*.6+d_vn(vec2(g.x-g.z,g.y)*21.)*.4,e=(c1.x-.5)*2.,fr=1.-abs(dot(n,v)),top=clamp(mp.y*1.3,0.,1.);
	if(a<1.&&nv+h*.3>a*1.4)discard;vec3 al=mix(vec3(.05,.13,.22),vec3(.30,.44,.54),floor((nv*.6+top*.5)*4.)/4.);float gl=.05+.10*top+.20*step(.62,nv)*top+smoothstep(.10,.4,e)*.55+fr*fr*.22;gl=floor(gl*8.+h*.6)/8.;
	ALBEDO=d_put(dark_shade(wp,n,v,al,.22,.15,0.,.6+.4*top)*1.0+vec3(.07,.21,.38)*gl*1.3);}
