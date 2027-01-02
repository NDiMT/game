shader_type spatial;render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// little lights that face the eye. Instance colour; custom x: 0 floats about 1 halo 2 spark of a fire 3 rain 4 snow 5 puff of smoke 6 a mote (by night a firefly) that goes round with the eye; y its own number; z how strong
#include "res://picture/light.gdshaderinc"
varying vec2 u;varying vec3 c;varying float k;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz;float s=length(MODEL_MATRIX[0].xyz),i=INSTANCE_CUSTOM.y,t=g_time;k=INSTANCE_CUSTOM.x;c=COLOR.rgb*INSTANCE_CUSTOM.z;vec2 e_=VERTEX.xy*s;
	if(k<.5||k>5.5){if(k>5.5){vec3 b=vec3(40.,1.,40.);o=vec3(i*97.,0.,fract(i*31.3)*61.)+vec3(t*.25,0.,sin(t*.1+i*9.)*2.);o.xz=g_box.xz+mod(o.xz-g_box.xz+20.,40.)-20.;o.y=max(land(o.xz),0.)+.4+2.4*fract(i*13.7);float f=.5+.5*sin(t*(1.1+i)+i*50.);c*=mix(mix(g_sunc,vec3(.9),.3)*.55,vec3(.55,1.,.35)*2.*f*f,g_night)*smoothstep(20.,14.,distance(o.xz,g_box.xz));e_*=mix(.7,1.25,g_night);}
		o+=vec3(sin(t*.21+i*41.),sin(t*.33+i*17.)*.5,cos(t*.18+i*29.))*.9;if(k<.5)c*=.6+.4*sin(t*1.1+i*50.);}
	else if(k<1.5)c*=1.+.10*sin(t*9.+i*30.)+.07*sin(t*14.3+i*11.);
	else if(k<2.5){float q=fract(t*(.35+.2*i)+i*7.);o+=vec3(sin(q*6.+i*40.)*.28*q,q*2.4,cos(q*5.+i*20.)*.25*q);c*=vec3(3.,1.1,.25)*(1.-q);e_*=1.-.6*q;}
	else if(k<4.5){bool r=k<3.5;vec3 b=vec3(34.,14.,34.);float f=r?13.:1.3;vec3 p=vec3(i*97.,fract(i*13.7)*14.-t*f*(.8+.4*fract(i*7.)),fract(i*31.3)*61.)+(r?vec3(t*.6,0.,0.):vec3(sin(t*.7+i*60.)*.8,0.,cos(t*.6+i*40.)*.8));o=o+mod(p-o+b*.5,b)-b*.5;if(r)e_=vec2(VERTEX.x*.008,VERTEX.y*.28);}
	else{float q=fract(t*.11+i);o+=vec3(sin(q*4.+i*20.)*.3*q+q*q*1.6,q*3.2,cos(q*3.+i*9.)*.25*q);e_*=.35+1.5*q;c*=(g_sky+g_sunc*.4)*smoothstep(0.,.15,q)*(1.-q)*(1.-q);}
	u=VERTEX.xy;vec4 e=VIEW_MATRIX*vec4(o,1.);e.xy+=e_;if(k>.5&&k<1.5)e.z+=1.;POSITION=PROJECTION_MATRIX*e;}
void fragment(){float r=length(u),a=(k>.5&&k<1.5)||(k>4.5&&k<5.5)?pow(max(1.-r,0.),2.6):smoothstep(1.,.5,r)*.8;ALBEDO=c*a;}
