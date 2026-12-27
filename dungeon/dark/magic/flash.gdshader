shader_type spatial;render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled;
// The moment of a blow, for a few pictures: 0 a star of splinters, 1 a ring. The first axis' length = its radius. INSTANCE_CUSTOM: colour, a = kind + how far (0..1)
#include "res://dark/surface.gdshaderinc"
varying flat vec3 col;varying flat float k;varying flat float kd;varying flat float sd;varying vec2 q;varying flat float px;
void vertex(){vec3 p=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz);col=INSTANCE_CUSTOM.rgb;kd=floor(INSTANCE_CUSTOM.a);k=fract(INSTANCE_CUSTOM.a);sd=fract(dot(p,vec3(3.1,7.7,5.3)));q=VERTEX.xy*2.;vec4 v=VIEW_MATRIX*vec4(p,1.);px=-v.z*2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y)/s;v.xyz+=normalize(-v.xyz)*min(.25,-v.z*.3);POSITION=PROJECTION_MATRIX*(v+vec4(VERTEX.xy*2.*s,0.,0.));}
void fragment(){vec2 g=(floor(q/px)+.5)*px;float l=length(g),a=atan(g.y,g.x),f=0.;
	if(kd<.5){float n=9.,c=a/6.2832*n+sd*7.,i=floor(c),h=d_h21(vec2(mod(i,n),floor(sd*50.))),w=abs(fract(c)-.5);float R=(.35+.65*h*h)*mix(.55,1.,k);f=step(l,R)*step(w*l*(6.2832/n),max(px*.6,.075*(1.-l/R)))*(1.-k*.8)+step(l,.17*(1.-k))*1.4+max(0.,.30-l)*(1.-k);}
	else{float R=.96-.55*(1.-k)*(1.-k);f=smoothstep(max(px*.9,.045*(1.-k)),0.,abs(l-R))*(1.-k)*step(.42,d_h21(vec2(floor(a*7.+sd*9.),floor(k*5.))));}
	f=floor(f*5.+.5)/5.;if(f<=0.)discard;vec3 c=col*f;ALBEDO=d_put(c)*.9;}
