shader_type spatial;render_mode unshaded,cull_disabled;
// pieces that fly (kind 0) and balls of smoke (kind 1): born once by fx/fx.gd, everything after that happens here. The instance's matrix is not a matrix:
//   column 0 size, birth, life   column 1 speed   column 2 pull down, drag, floor    origin: where it begins. Colour; alpha = how much it shines. Custom: x its own number, y kind, z stretch, w how much of the train's wind takes it (1 = it stays behind with the land)
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying vec4 c;varying vec2 k;
vec3 turn(vec3 p,vec3 a,float r){return p*cos(r)+cross(a,p)*sin(r)+a*dot(a,p)*(1.-cos(r));}
void vertex(){float s=MODEL_MATRIX[0].x,t=g_time-MODEL_MATRIX[0].y,life=MODEL_MATRIX[0].z,i=INSTANCE_CUSTOM.x,g=MODEL_MATRIX[2].x,d=MODEL_MATRIX[2].y,f=MODEL_MATRIX[2].z;vec3 o=MODEL_MATRIX[3].xyz,v=MODEL_MATRIX[1].xyz,p;float q=t/life;c=COLOR;
	if(q>-.1&&q<0.){t=0.;q=0.;}if(q<0.||q>=1.){POSITION=vec4(2.,2.,2.,1.);w=o;n=vec3(0.,1.,0.);}else{
	float e=d>.01?(1.-exp(-d*t))/d:t;vec3 ax=normalize(vec3(sin(i*50.),cos(i*71.),sin(i*23.)+.1));vec3 l=VERTEX,m=NORMAL;
	if(INSTANCE_CUSTOM.y<.5){                                                       // a piece: two hops, then it lies and goes away with the land
		p=o+v*e;float h=max(o.y-f,0.),t1=(v.y+sqrt(v.y*v.y+2.*g*h))/g,v2=.38*(g*t1-v.y),t2=2.*v2/g,lie=f<.5?g_speed:0.;
		if(t<t1)p.y=o.y+v.y*t-.5*g*t*t;else{float r=t-t1;p.xz=o.xz+v.xz*(t1+min(r,t2)*.5);p.y=f+max(v2*r-.5*g*r*r,0.)*step(r,t2);p.x-=lie*r;}
		float a=min(t,t1+t2)*(9.+12.*i);l.y*=INSTANCE_CUSTOM.z;l=turn(l,ax,a);m=turn(m,ax,a);l*=s*smoothstep(0.,.03,t)*(1.-smoothstep(.75,1.,q));}
	else{p=o+v*e+vec3(-g_speed*INSTANCE_CUSTOM.w*max(t-.10,0.)*min(t*1.6,1.),-.5*g*t*t,0.);float b=min(t/max(.09,life*.18),1.);l*=s*(.35+.65*b*(2.-b)+.5*q)*(1.-pow(q,2.6));l+=m*s*.07*sin(i*40.+VERTEX.x*7.+VERTEX.y*9.+t*5.);}
	w=bend(p+l);n=m;k=vec2(q,INSTANCE_CUSTOM.y);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}}
void fragment(){vec3 m=normalize(n),v=normalize(g_eye-w),a=c.rgb*c.rgb,o;if(!FRONT_FACING)m=-m;
	if(k.y>.5){float e=side(w.xz),l=dot(m,g_sun)*.5+.5;o=a*(mix(g_sunc2,g_sunc,e)*l*l*1.05+mix(g_dn,mix(g_sky2,g_sky,e),m.y*.5+.5)*1.25);}else o=lit(w,m,v,a,.1,1.,.3,1.);
	o+=a*c.a*3.*max(1.-k.x*1.4,0.);ALBEDO=put(air(o,w));}
