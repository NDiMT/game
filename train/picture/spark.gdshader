shader_type spatial;render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// light that faces the eye: flashes, rings, streaks. The instance's matrix as in bits.gdshader. Custom: x its own number, y kind: 0 halo that is gone after its life, 1 ring that grows, 2 streak along its way, 3 halo that stays (life <= 0), 4 star; z how strong, w wind
#include "res://picture/light.gdshaderinc"
varying vec2 u;varying vec3 c;varying float k;
void vertex(){float s=MODEL_MATRIX[0].x,t=g_time-MODEL_MATRIX[0].y,life=MODEL_MATRIX[0].z,d=MODEL_MATRIX[2].y,g=MODEL_MATRIX[2].x,i=INSTANCE_CUSTOM.x;vec3 o=MODEL_MATRIX[3].xyz,v=MODEL_MATRIX[1].xyz;k=INSTANCE_CUSTOM.y;float q=t/max(life,.001);c=COLOR.rgb*INSTANCE_CUSTOM.z;u=VERTEX.xy;
	if(q>-.3&&q<0.){t=0.;q=0.;}if(life>0.&&(q<0.||q>=1.)){POSITION=vec4(2.,2.,2.,1.);}else{
	if(life<=0.){t=0.;q=0.;c*=1.+.10*sin(g_time*9.+i*30.)+.07*sin(g_time*14.3+i*11.);}
	float e=d>.01?(1.-exp(-d*t))/d:t;vec3 p=o+v*e;p.y-=.5*g*t*t;p.x-=g_speed*INSTANCE_CUSTOM.w*t;vec4 a=VIEW_MATRIX*vec4(bend(p),1.);vec2 l=VERTEX.xy*s;
	if(k<.5){l*=1.+q*.5;c*=(1.-q)*(1.-q);}else if(k<1.5){l*=.25+.95*(1.-(1.-q)*(1.-q));c*=1.-q;}
	else if(k<2.5){vec3 r=(VIEW_MATRIX*vec4(v*exp(-d*t)-vec3(0.,g*t,0.),0.)).xyz;vec2 f=normalize(r.xy+vec2(.0001,0.));float n=clamp(length(r.xy)*.055,.25,2.2)*(1.-q*.6);l=f*VERTEX.x*s*n*3.+vec2(-f.y,f.x)*VERTEX.y*s*.28;c*=1.-q*q;}
	else if(k>3.5){float r=i*6.28;l=mat2(vec2(cos(r),sin(r)),vec2(-sin(r),cos(r)))*l*(.7+.6*q);c*=1.-q*q;}
	a.xy+=l;a.z+=k<.5||k>2.5?.6:k<1.5?s*.8:0.;POSITION=PROJECTION_MATRIX*a;}}
void fragment(){float r=length(u),a;if(k<.5||(k>2.5&&k<3.5))a=pow(max(1.-r,0.),2.4);else if(k<1.5)a=smoothstep(.72,.86,r)*smoothstep(1.,.92,r);else if(k<2.5)a=smoothstep(1.,.2,r);else{float f=atan(u.y,u.x),m=.34+.66*pow(abs(cos(f*4.)),3.);a=smoothstep(m,m*.55,r);}ALBEDO=c*a;}
