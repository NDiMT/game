shader_type spatial;
// Things: stone, wood, iron, wax, bone and embers with worn edges, dirt in the grooves, moss and damp. Meshes of dark/things/bake (CUSTOM0 material*16, occlusion; CUSTOM1 edge, paint).
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform vec3 dye:source_color=vec3(.42,.035,.035);   // cloth, sealing wax
uniform float heat=1.;           // embers
uniform float lift=0.;           // can be used now
uniform float die=0.;            // falls to ash
uniform float moss=.5;           // on stone
uniform float bright=1.;
varying vec3 lp;varying vec3 ln;varying vec3 wp;varying vec3 wn;varying flat float id_;varying float ao;varying vec2 e;varying flat vec3 off;varying flat vec3 room;varying flat vec3 rdir;
void vertex(){float sc=length(MODEL_MATRIX[0].xyz);lp=VERTEX*sc;ln=NORMAL;id_=floor(CUSTOM0.x*255./16.+.02);ao=CUSTOM0.y;e=CUSTOM1.xy;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;off=floor(fract(MODEL_MATRIX[3].xyz*7.31)*4.)*32./dark_density;
	room=vec3(0.);rdir=vec3(0.,.2,0.);vec3 at=MODEL_MATRIX[3].xyz+vec3(0.,.6,0.);for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-at,k=texelFetch(d_lamps,ivec2(i,1),0).rgb;float q=dot(d,d);k*=1./(4.+q);room+=k;rdir+=normalize(d)*(k.r+k.b);}rdir=normalize(rdir);}
void fragment(){vec3 l=normalize(ln),a,b;float r,m,g;int id=int(id_);vec3 tp=dark_texel(lp,l);vec4 dice=d_dice(lp,normalize(ln));float cell=dice.x,big=dice.z;
	if(die>0.&&big*.6+cell*.4<die*1.1)discard;
	if(id==2&&e.y*1.25>.45+big*.5+cell*.5)id=3;                                                      // rust where paint says so
	float wear=(e.x-.5)*2.+(cell-.5)*.34;vec3 n0=normalize(wn);bool green=false;      // moss lies over the stone: which of the two it is, is known before a picture is read
	if(id==0)green=d_vn(tp.xz*3.+tp.y*2.+off.xy)*.5+d_vn(tp.xy*9.+off.yz)*.25+max(n0.y,0.)*.38+moss*.25-wear*.25+(ao<.6?.10:0.)>.98;
	dark_material(green?10.:float(id),tp+off,l,a,b,r,m,g);
	if(id==0){if(green){a*=.85;wear=0.;}else{a=mix(vec3(.17,.175,.185),a,.55);float run=d_vn(vec2(tp.x*9.+tp.z*7.,tp.y*.9)+off.xy);if(run>.60){a*=vec3(.52,.57,.62);r=min(r,.45);}}}
	if(id==2||id==4){b=normalize(mix(l,b,.4));a=mix(d_paint(textureLod(d_skin,vec3(.5,.5,float(id)),7.).rgb),a,.6);if(id==2)a*=vec3(.42,.52,.68);}
	if(id==9){vec3 av=d_paint(textureLod(d_skin,vec3(.5,.5,9.),7.).rgb);a=mix(av,a,.75)*vec3(.80,.74,.70);b=normalize(mix(l,b,.6));}
	if(id==6){float y=dot(a,vec3(.33));a=dye*y*3.2;r=.55;}
	if(id==7)a*=.92;
	if(id==11){a=mix(a,vec3(.62,.50,.34),.4);g=e.y*.55;}
	if(id==13){float s=sin(d_time*1.7+off.x*9.)*.12+sin(d_time*4.3)*.06;vec3 q=tp;float n=d_vn(q.xz*9.+q.y*7.+vec2(0.,d_time*.25))*.6+d_vn(q.xy*21.-d_time*.35)*.4;a=mix(vec3(1.,.09,.008),vec3(1.,.42,.07),smoothstep(.35,.75,n));g=(.35+3.2*n*n*(1.+s*2.))*heat;a*=.03+.97*min(heat,1.);}
	if(id==2||id==3||id==4){float h_=d_on(.50,wear);a*=1.+.4*d_on(.26,wear)*(1.-h_);a=mix(a,id==4?vec3(.95,.62,.24):vec3(.44,.50,.58),.70*h_);r=mix(r,min(r,.36),h_);m=mix(m,max(m,.8),h_);}else if(id!=13)a*=1.+.38*d_on(.38,wear);
	a*=1.-.45*smoothstep(-.26,-.38,wear);a*=1.-.5*smoothstep(-.5,-.7,wear);
	vec3 n=dark_turn(l,b,n0),v=normalize(CAMERA_POSITION_WORLD-wp),P=wp+mat3(MODEL_MATRIX)*(tp-lp)/length(MODEL_MATRIX[0].xyz);
	vec3 o=dark_shade(P,n,v,a*bright,r,m,g,ao);
	float f=pow(1.-max(dot(n,v),0.),2.6);o+=(room*.45+vec3(.03,.055,.10))*d_step(f*(.25+.75*max(dot(n,rdir),0.))*(.4+.6*ao),3.)*(.05+a);
	if(lift>0.)o+=vec3(1.,.62,.26)*d_step(f*1.3+.06*max(wear,0.),4.)*lift*(.55+.15*sin(d_time*3.));
	ALBEDO=d_put(o);}
