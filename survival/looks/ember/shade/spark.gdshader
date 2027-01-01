shader_type spatial;render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// round motes, sparks of the fire, the halo of lamp and fire. Custom x: 0 mote 1 halo 2 spark; y = its own number
#include "res://shade/light.gdshaderinc"
varying vec2 u;varying vec3 c;varying float k;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz),i=INSTANCE_CUSTOM.y,t=g_time;k=INSTANCE_CUSTOM.x;c=COLOR.rgb;
	if(k<.5){o+=vec3(sin(t*.21+i*41.),sin(t*.33+i*17.)*.5,cos(t*.18+i*29.))*.9;float d=distance(o,g_lamp.xyz);c=ramp(d/48.,0.)*g_lamp.w*.9+vec3(.25,.95,.7)*g_night*.45;c*=.6+.4*sin(t*1.1+i*50.);}
	else if(k>1.5){float q=fract(t*(.35+.2*i)+i*7.);o+=vec3(sin(q*6.+i*40.)*.28*q,q*2.6,cos(q*5.+i*20.)*.25*q);c=vec3(3.,1.1,.25)*(1.-q)*g_fire.w*.35;s*=1.-.6*q;}
	u=VERTEX.xy;vec4 e=VIEW_MATRIX*vec4(o,1.);e.xy+=VERTEX.xy*s;if(k>.5&&k<1.5)e.z+=1.2;POSITION=PROJECTION_MATRIX*e;}
void fragment(){float r=length(u);float a=k>.5&&k<1.5?pow(max(1.-r,0.),2.6):smoothstep(1.,.55,r)*.8+.0;ALBEDO=c*a;}
