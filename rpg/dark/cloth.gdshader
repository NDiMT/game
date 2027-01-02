shader_type spatial;render_mode unshaded,cull_disabled;
// A torn banner. UV 0..1, y down; the sign on it: a crowned ring over three waves
#include "res://dark/surface.gdshaderinc"
uniform vec2 size=vec2(1.1,3.4);uniform vec3 dye=vec3(.40,.030,.036);
varying vec3 wp;varying vec3 wn;varying flat float seed;
float vn(vec2 p){return d_vn(p);}
vec3 hang(vec2 u,float s){float w=sin(u.x*11.+s+u.y*1.3)*.055+sin(u.x*23.+s*2.+u.y*3.)*.02,m=u.y*u.y;return vec3((u.x-.5)*size.x*(1.-.10*u.y),-u.y*size.y,w*(.35+u.y)+m*(.10*sin(d_time*.9+s)+.045*sin(d_time*2.1+s+u.x*3.)));}
void vertex(){seed=MODEL_MATRIX[3].x*3.1+MODEL_MATRIX[3].z;vec3 a=hang(UV,seed),x=hang(UV+vec2(.02,0.),seed)-a,y=hang(UV+vec2(0.,.02),seed)-a;VERTEX=a;NORMAL=normalize(cross(y,x));wp=(MODEL_MATRIX*vec4(a,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;}
void fragment(){float g=44.;vec2 p=UV*size,u=UV;float ld=d_lod(vec3(p,0.));float e=min(u.x,1.-u.x)*size.x,tear=vn(vec2(p.x*7.+seed,p.y*1.4))*.62+vn(vec2(p.x*21.,p.y*3.+seed))*.38;
	if(u.y>1.-.34*tear-.05*step(.5,vn(vec2(p.x*30.,seed)))||e<.05*vn(vec2(p.y*6.,seed+u.x*4.))*u.y*3.||(vn(p*5.+seed)>.86-.12*u.y&&u.y>.18))discard;
	vec3 c=vec3(p.x,p.y,0.)*g/128.+vec3(0.,0.,6.);vec4 s,b;d_look(c.xy,vec2(0.),6.,ld,s,b);b.xy=b.xy*.5+.5;float k=dot(d_paint(s.rgb),vec3(.33))*3.3;
	vec3 al=dye*k;vec2 q=p-vec2(size.x*.5,size.y*.33);float r=length(q),me=0.;
	bool gold=abs(r-.25)<.026||(r<.10&&r>.05)||(abs(q.y+.36+abs(fract(q.x*7.5)-.5)*.16)<.028&&abs(q.x)<.20)||(abs(q.y-.42-floor(clamp((q.y-.36)/.13,0.,2.))*.13-.022*sin(q.x*24.))<.016&&abs(q.x)<.32)||abs(e-.075)<.014;
	if(gold&&vn(p*13.+seed)>.30){al=vec3(.50,.34,.12)*k;me=.3;}al*=mix(1.,.45,smoothstep(.5,1.,u.y))*mix(.65,1.1,vn(vec2(p.x*4.+seed,p.y*.8)));
	vec3 n=normalize(wn)*(FRONT_FACING?1.:-1.),v=normalize(CAMERA_POSITION_WORLD-wp);n=normalize(n+vec3(b.x-.5,b.y-.5,0.)*.7);
	vec3 o=vec3(0.);for(int i=textureSize(d_lamps,0).y-2;i>=0;i-=2)o+=dark_shade(wp,i==0?-n:n,v,i==0?al*vec3(.55,.3,.3):al,i==0?1.:.8,i==0?0.:me,0.,1.);ALBEDO=d_put(o);}      // the light on it and the light through it: once in the text
