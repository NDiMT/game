shader_type spatial;render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// little lights that face the eye. Instance colour; custom x: 0 floats about 1 halo 2 spark of a fire 3 rain 4 snow 5 puff; y its own number; z how strong
#include "res://picture/light.gdshaderinc"
varying vec2 u;varying vec3 c;varying float k;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz),i=INSTANCE_CUSTOM.y,t=g_time;k=INSTANCE_CUSTOM.x;c=COLOR.rgb*INSTANCE_CUSTOM.z;vec2 e_=VERTEX.xy*s;
	if(k<.5){o+=vec3(sin(t*.21+i*41.),sin(t*.33+i*17.)*.5,cos(t*.18+i*29.))*.9;c*=.6+.4*sin(t*1.1+i*50.);}
	else if(k>1.5&&k<2.5){float q=fract(t*(.35+.2*i)+i*7.);o+=vec3(sin(q*6.+i*40.)*.28*q,q*2.6,cos(q*5.+i*20.)*.25*q);c*=vec3(3.,1.1,.25)*(1.-q);e_*=1.-.6*q;}
	else if(k>2.5&&k<4.5){bool r=k<3.5;vec3 b=vec3(34.,14.,34.);float f=r?13.:1.3;vec3 p=vec3(i*97.,fract(i*13.7)*14.-t*f*(.8+.4*fract(i*7.)),fract(i*31.3)*61.)+(r?vec3(t*.6,0.,0.):vec3(sin(t*.7+i*60.)*.8,0.,cos(t*.6+i*40.)*.8));o=o+mod(p-o+b*.5,b)-b*.5;if(r)e_=vec2(VERTEX.x*.008,VERTEX.y*.28);}
	u=VERTEX.xy;vec4 e=VIEW_MATRIX*vec4(o,1.);e.xy+=e_;if(k>.5&&k<1.5)e.z+=1.;POSITION=PROJECTION_MATRIX*e;}
void fragment(){float r=length(u),a=k>.5&&k<1.5?pow(max(1.-r,0.),2.6):smoothstep(1.,.5,r)*.8;ALBEDO=c*a;}
