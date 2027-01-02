shader_type spatial;
// The well from above: black water, rings, light from far down, and somebody who keeps looking at whoever looks in.
render_mode unshaded,cull_disabled,shadows_disabled;
#include "res://dark/surface.gdshaderinc"
uniform float full=0.;          // 0..1 how high it stands
uniform float gulp=0.;          // it has just been given something, 1 fades
uniform vec3 tint:source_color=vec3(.10,.42,.40);
varying vec3 wp;varying vec3 mid;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;mid=MODEL_MATRIX[3].xyz;}
void fragment(){vec2 p=wp.xz-mid.xz;vec3 v=normalize(CAMERA_POSITION_WORLD-wp);float r=length(p);
	float a=d_vn(p*5.+vec2(d_time*.31,d_time*.17)),b=d_vn(p*11.-vec2(d_time*.43,d_time*.29));float ring=sin(r*26.-d_time*(3.+9.*gulp))*(.25+gulp)*smoothstep(.85,.1,r);vec2 w=(vec2(a,b)-.5)*.10+normalize(p+.0001)*ring*.03;
	vec3 o=vec3(.004,.010,.012)+tint*.05*(a*.6+b*.5);
	vec2 to=normalize(v.xz+.0001);vec2 deep=p-to*(.34*(1.-full)+.05)*0.7+w;                                     // lies under the surface
	float glow=exp(-dot(deep,deep)*5.5);o+=tint*glow*(.30+.22*sin(d_time*.9)+gulp*1.6);
	// the face: turned so that it looks up at one
	vec2 f=vec2(dot(deep,vec2(to.y,-to.x)),dot(deep,to));f+=vec2(.03*sin(d_time*.7),.02*sin(d_time*.5));float open=.045+.03*sin(d_time*1.3)+.10*gulp;
	f/=1.32;float jaw=max(f.y,0.);float face=smoothstep(1.,.80,length(f*vec2(5.0+7.*jaw,3.0)));vec2 e=vec2(abs(f.x)-.070,f.y+.045-.25*abs(f.x));                    // long, sunken, the mouth hangs open
	float hole=smoothstep(.056,.030,length(e*vec2(1.,1.35)));float mouth=smoothstep(1.,.62,length((f-vec2(.006*sin(d_time*2.1),.150+open*.35))/vec2(.034,.030+open)));float cheek=smoothstep(.055,.0,length(vec2(abs(f.x)-.105,f.y-.075)*vec2(1.6,.8)))*.45;float nose=smoothstep(.013,.004,abs(abs(f.x)-.013))*smoothstep(.016,.0,abs(f.y-.055))*.8;
	float brow=smoothstep(.02,.0,abs(f.y+.105-.5*abs(f.x)))*smoothstep(.14,.02,abs(f.x))*.35;float dark_=max(max(hole,mouth),max(cheek,nose));float lit=(.40+.45*a+brow)*(1.-dark_*.96);o=mix(o,(tint*.50+vec3(.20,.23,.20))*max(lit,0.)*(.60+.45*full+gulp),face*(.66+.3*full));
	float blink=step(.04,fract(d_time*.19));o+=vec3(.75,.95,.80)*smoothstep(.011,.004,length(e))*face*blink*(.5+.6*full+gulp);                                                   // two points of light, on whoever looks in
	float hair=smoothstep(.55,.75,d_vn(vec2(atan(f.x,f.y)*5.,length(f)*3.-d_time*.12)))*smoothstep(.62,.26,length(f))*smoothstep(.20,.30,length(f*vec2(1.3,1.)));o*=1.-.75*hair;
	float fr=pow(1.-max(v.y,0.),3.);o+=vec3(.30,.36,.40)*smoothstep(.62,.80,a*.5+b*.5+ring*.12)*(.05+.35*fr);o+=tint*smoothstep(.70,.83,r)*.10;
	ALBEDO=d_put(o);}
