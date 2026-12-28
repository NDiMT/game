shader_type spatial;render_mode unshaded,cull_disabled,shadows_disabled;
// Fire, as dark/flame.gdshader, but it turns with the camera also from above, and it has a cold kind. INSTANCE_CUSTOM: seed, squares across, calm (0 fire, 1 candle, 2 cold fire, 3 green)
#include "res://dark/surface.gdshaderinc"
varying flat vec4 ic;varying vec2 q;
float vn(vec2 p){return d_vn(p);}
void vertex(){ic=INSTANCE_CUSTOM;q=UV;vec3 c=MODEL_MATRIX[3].xyz,s=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),1.),d=CAMERA_POSITION_WORLD-c;d.y=0.;d=normalize(d+1e-5);vec3 r=vec3(d.z,0.,-d.x);
	POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(c+r*VERTEX.x*s.x+vec3(0.,VERTEX.y+.5,0.)*s.y,1.));}
void fragment(){float n=ic.y,t=d_time+ic.x*7.;vec2 u=q;u.y=1.-u.y;float x=(u.x-.5)*2.,y=u.y;
	if(abs(ic.z-1.)<.3){x+=sin(t*5.+ic.x*9.)*.18*y;float w=.62*sqrt(max(sin(pow(y,.62)*3.1416),0.))*(1.-.35*y);float d=abs(x)/max(w,.001);if(d>1.)discard;vec3 c=mix(vec3(5.,2.3,.5),vec3(8.,5.4,2.3),smoothstep(.62,.25,d)*smoothstep(.10,.24,y)*smoothstep(.74,.48,y));c=mix(vec3(.5,.7,2.),c,smoothstep(.06,.18,y));ALBEDO=d_put(c);}
	else{float a=vn(vec2(u.x*4.+ic.x*13.,y*3.2-t*3.6)),b=vn(vec2(u.x*9.+ic.x*5.,y*7.-t*5.6));x+=(a-.5)*1.1*y+(b-.5)*.35*y;float w=.92*pow(max(1.-y,0.),.75)*smoothstep(-.08,.16,y);
		float f=1.-abs(x)/max(w,.001)+(a-.5)*.75*y+(b-.5)*.8*y-(1.-smoothstep(0.,.1,1.-y));f-=max(y-.45,0.)*(vn(vec2(u.x*6.,y*4.-t*4.4)+40.)*1.9);if(f<.03)discard;
		float h=f*(1.35-y*.85);h+=(vn(vec2(u.x*15.+ic.x*3.,y*11.-t*6.5))-.5)*.42;
		const vec3 W[6]=vec3[6](vec3(8.,5.8,2.5),vec3(6.4,3.6,.95),vec3(4.9,2.,.36),vec3(2.9,.8,.10),vec3(1.3,.24,.035),vec3(.5,.07,.02));
		const vec3 C[6]=vec3[6](vec3(5.5,7.2,8.5),vec3(2.2,4.8,7.4),vec3(.55,2.3,5.2),vec3(.13,.95,2.9),vec3(.04,.36,1.5),vec3(.03,.12,.6));
		const vec3 G[6]=vec3[6](vec3(6.5,8.,4.),vec3(3.,6.,1.6),vec3(1.1,3.4,.7),vec3(.35,1.7,.35),vec3(.10,.7,.18),vec3(.04,.25,.08));
		ALBEDO=d_put(ic.z<.5?d_heat(h,W[5],W[4],W[3],W[2],W[1],W[0],.14,.34,.61,1.,1.30,.11):ic.z<2.5?d_heat(h,C[5],C[4],C[3],C[2],C[1],C[0],.14,.34,.60,1.,1.30,.11):d_heat(h,G[5],G[4],G[3],G[2],G[1],G[0],.14,.34,.60,1.,1.30,.11));}}
