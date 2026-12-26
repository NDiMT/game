// The one lighting model of the game: SENTENCE's stage, in a world one can walk through.
// Every 3D shader ends with put(): red = brightness 0..1 (dithered to four tones by core/screen.gdshader),
// green = nearness exp(-metres/8), blue = whose picture this is (0 the building, else a number per creature or thing: its outline).
// Nothing here uses the engine's lights. Lamps come from art/light.gd in a small texture: per lamp (column) six rows:
//   0: x y z strength   1: x0 z0 x1 z1 of the space it hangs in   2..5: openings of that space (axis 0/1, plane, middle, half width; 0 = none)
global uniform sampler2D g_lights : filter_nearest, repeat_disable;
global uniform float g_time;
global uniform float g_theme;

const float M_DARK=0.0,M_MID=1.0,M_LIGHT=2.0,M_GLOW=3.0,M_VOID=4.0,M_WET=5.0,M_METAL=6.0,M_STONE=7.0,M_FLAG=8.0,M_WOOD=9.0,M_VAULT=10.0;
const int LAMPS=12;

float h11(float n){return fract(sin(n*127.1)*43758.5453);}
float h21(vec2 p){p=fract(p*vec2(.1031,.1130));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x*7.13);}
float h31(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float vnoise(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(mix(h31(i),h31(i+vec3(1,0,0)),f.x),mix(h31(i+vec3(0,1,0)),h31(i+vec3(1,1,0)),f.x),f.y),
	mix(mix(h31(i+vec3(0,0,1)),h31(i+vec3(1,0,1)),f.x),mix(h31(i+vec3(0,1,1)),h31(i+vec3(1,1,1)),f.x),f.y),f.z);}

float tone_of(float m){return m<.5?.26:m<1.5?.56:m<2.5?1.:m<4.5?0.:m<5.5?.5:m<6.5?.24:m<7.5?.52:m<8.5?.5:m<9.5?.36:.42;}

// masonry on q with blocks s: x = tone wobble per block, y = 1 in the joint
vec2 brick(vec2 q,vec2 s,float j){q/=s;q.x+=.5*mod(floor(q.y),2.)+.13*h11(floor(q.y));vec2 f=(.5-abs(fract(q)-.5))*s;
	return vec2(h21(floor(q)+7.)-.5,1.-smoothstep(j*.55,j,min(f.x,f.y)));}

// how much of lamp i reaches p over the floor plan: all of it inside its room, else only through the doors
float through(vec2 p,vec2 l,int i){
	vec4 r=texelFetch(g_lights,ivec2(i,1),0);
	if(p.x>r.x-.05&&p.y>r.y-.05&&p.x<r.z+.05&&p.y<r.w+.05)return 1.;
	float v=0.;
	for(int k=2;k<6;k++){vec4 d=texelFetch(g_lights,ivec2(i,k),0);if(d.w<=0.)break;
		vec2 a=d.x<.5?p:p.yx,b=d.x<.5?l:l.yx;float s=a.x-d.y,t=b.x-d.y;if(s*t>=0.)continue;
		float o=abs(mix(b.y,a.y,t/(t-s))-d.z),w=.06+.05*abs(s);v=max(v,(1.-smoothstep(d.w-w,d.w+w,o))*(1.-smoothstep(5.,11.,abs(s))));}
	return v;}

// light falling on p: x diffuse, y highlight
vec2 lamps(vec3 p,vec3 n,vec3 rd,float gloss){vec2 s=vec2(0.);
	for(int i=0;i<LAMPS;i++){vec4 l=texelFetch(g_lights,ivec2(i,0),0);if(l.w<=.001)continue;
		vec3 d=l.xyz-p;float q=dot(d,d);float fade=1.-smoothstep(60.,130.,q);if(fade<=0.)continue;
		float e=max(dot(n,d)*inversesqrt(q)*.85+.15,0.)*l.w/(.35+q)*fade;if(e<.004)continue;
		e*=through(p.xz,l.xz,i);s.x+=e;
		if(gloss>0.)s.y+=e*pow(max(dot(reflect(rd,n),d*inversesqrt(q)),0.),gloss);}
	return s;}

float fog(float dist){return exp(-max(dist-5.,0.)*.1);}

vec3 to_linear(vec3 c){return mix(c/12.92,pow((c+.055)/1.055,vec3(2.4)),step(vec3(.04045),c));}   // the engine turns this back
vec3 put(float v,float dist,float who){return to_linear(vec3(pow(clamp(v,0.,1.2),.82)/1.0,exp(-dist*.125),who));}
