shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never;
// As dark/puff.gdshader, in finer pixels when it is large. Dust (a ragged cloud in its own pixels) and chips (one small hard square). INSTANCE_CUSTOM: colour, a = 0..1 dust still there, 1..2 a chip
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
varying flat vec3 lit;varying flat float al;varying flat float sd;varying flat float gr;
void vertex(){vec3 p=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz);al=INSTANCE_CUSTOM.a;sd=fract(al*7.+float(INSTANCE_ID)*.37);
	vec3 e=texelFetch(d_lamps,ivec2(2,2),0).rgb*2.;for(int i=0;i<D_LAMPS;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-p;float q=dot(d,d),f=1.-q/(l.w*l.w);if(f>0.)e+=texelFetch(d_lamps,ivec2(i,1),0).rgb*f*f*.55/(.35+q);}
	e+=texelFetch(d_lamps,ivec2(1,2),0).rgb*d_moonray(p)*.7;lit=INSTANCE_CUSTOM.rgb*e;
	vec4 v=VIEW_MATRIX*vec4(p,1.);if(al>=1.)s=clamp(s,1.02*-v.z*2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y),2.02*-v.z*2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y));gr=clamp(s*abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y*.5/max(-v.z,.2)*.6,8.,90.);POSITION=PROJECTION_MATRIX*(v+vec4(VERTEX.xy*s,0.,0.));}
void fragment(){if(al>=1.){ALBEDO=d_put(min(lit*.45,vec3(.25,.12,.10)));ALPHA=1.;}
	else{vec2 g=(floor(UV*gr)+.5)/gr,q=g-.5;float n=d_vn(g*5.+sd*40.)*.6+d_vn(g*11.+sd*90.)*.4,v=(1.-length(q)*2.)+(n-.62)*1.5;v*=al;if(v<.10)discard;ALBEDO=d_put(lit*(1.1+.5*n));ALPHA=(v>.55?.42:v>.28?.26:.13)*min(al*3.,1.);}}
