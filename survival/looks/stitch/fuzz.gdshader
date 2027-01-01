shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
#include "inc.gdshaderinc"
// loose wool: a card stands up only where its cloth turns away from the eye, so it is seen on outlines and nowhere else. CUSTOM0.y = length
varying vec3 pw;varying vec3 nw;varying vec2 u;
void vertex(){vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz,n=normalize(mat3(MODEL_MATRIX)*NORMAL),v=normalize(s_eye-p);float k=dot(n,v),w=smoothstep(.62,.25,abs(k))*step(-.25,k),l=CUSTOM0.y;u=vec2(floor(UV.x)*3.+(fract(UV.x)-.02)*3.12,UV.y);p+=wave(p,CUSTOM0.z);vec3 o=normalize(n-v*k),s=normalize(cross(o,v));
	p+=(o*(fract(UV.y+.001)*l*1.15-l*.12)+s*(fract(UV.x+.001)-.5)*l*6.)*w+v*.01;pw=p;nw=normalize(n+v*.3);POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);}
void fragment(){vec3 g=COLOR.rgb;g=g*g*(g*.305+.695);float f=0.;for(int k=0;k<4;k++){float q=float(k),h=fract(sin((floor(u.x+.001)*7.+q)*12.9)*437.5),c=(h-.5)*.9*u.y*.9+(q+.5)/4.;f=max(f,(1.-smoothstep(.02,.085,abs(fract(u.x+.0005)-c-sin(u.y*5.+q*2.)*.05)))*(1.-smoothstep(.25,.55+.45*h,u.y)));}
	Skin s;s.a=g*1.1;s.n=normalize(nw);s.ao=COLOR.a;s.fuzz=1.2;s.wrap=.6;s.shine=0.;s.thin=.8;s.bias=.35;s.soft=2.;ALBEDO=bent(misty(lit(pw,s),pw));ALPHA=min(1.,f*1.1)*smoothstep(0.,.5,fract(u.x/3.)*(1.-fract(u.x/3.))*6.)*max(0.,1.-length(pw-s_eye)/42.);}
