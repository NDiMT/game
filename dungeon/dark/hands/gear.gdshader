shader_type spatial;
// Heroes, their hands and their weapons. The light is dark/surface.gdshaderinc; grown out of dark/arms/body.gdshader. Here: bones, dyes, worn edges, mail, embroidery, grades, elements.
// Quarters of a material number: 2.25 iron with signs cut into it (they glow in the element, are gold from grade 2)   2.5 black iron   2.75 iron that becomes gold from grade 2
//   4.25 a stone that glows in `spell`   5.25 leather in dye[3]   6 6.25 6.75 cloth in dye[0] [1] [2]   6.5 a braid of gold thread on dye[1]   7.25 bone with signs that glow in `spell`
//   9.25 black wood   11 nothing (dark)   13 fire inside (glows in `spell`)   13.25 coals   14 eyes   15 mail
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
uniform float near=0.;          // 1: in the viewer's own hands, never goes into a wall
uniform float calm=.35;         // how much of the picture's bumps is left on metal
uniform vec3 dye[4];            // colours of cloth, linear; [3] leather
uniform vec3 steel=vec3(.42,.52,.68);      // colour of iron seen from afar
uniform vec3 eyes=vec3(.95,.26,.05);
uniform vec3 spell=vec3(1.,.42,.10);        // what glows: the element of the weapon, or the class
uniform float lit=1.;           // how strongly
uniform int grade=1;            // 0 rusty 1 worked 2 inlaid with gold 3 with embers in it
uniform int elem=0;             // 0 none 1 fire 2 frost 3 spark 4 rot
uniform vec3 own_at=vec3(0.,-99.,0.);uniform vec3 own=vec3(0.);   // a small light of one's own (the wand, the coals), in the world
uniform float hurt=0.;          // a blow, 1 fades
uniform float die=0.;           // 0..1 falls to ash
uniform float rim=1.;           // how strong the edge of light round a figure is
uniform float worn=1.;          // how bright the edges are
uniform int who=0;              // whose clothes: 1 knight 2 ranger 3 mage 4 cleric. Gold thread is drawn here, texel by texel, not in the mesh
uniform int show=0;             // tools: 1 occlusion 2 edges 3 paint 4 plain clay 5 black
uniform int bones=0;
uniform vec4 bone[72];
varying vec3 lp;varying vec3 ln;varying vec2 c;varying vec2 e;varying flat vec3 room;varying flat vec3 rdir;   // all lamps as one, seen from the body: colour and way
void vertex(){room=vec3(0.);rdir=vec3(0.,.2,0.);vec3 at=near>.5?CAMERA_POSITION_WORLD:MODEL_MATRIX[3].xyz+vec3(0.,1.2,0.);
	for(int i=0;i<D_LAMPS;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-at,k=texelFetch(d_lamps,ivec2(i,1),0).rgb;float q=dot(d,d);k*=1./(4.+q);room+=k;rdir+=normalize(d)*(k.r+k.b);}
	rdir=normalize(rdir);
	lp=VERTEX;ln=NORMAL;c=CUSTOM0.xy;e=CUSTOM1.xy;
	if(bones>0){int a=int(CUSTOM0.z*255.+.5)*3,b=int(CUSTOM0.w*255.+.5)*3;float w=CUSTOM1.z;vec4 q=vec4(VERTEX,1.);
		vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
		VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));}
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.92);}
vec3 mean(float id){return d_paint(textureLod(d_skin,vec3(.5,.5,id),7.).rgb);}
float lum(vec3 a){return dot(a,vec3(.35,.5,.15));}
// signs of nobody's alphabet, 6 texels a letter: 1 on, 0 off
float sign_(vec2 q){float ch=floor(q.y/6.),x=mod(q.y,6.),y=floor(q.x),h=d_h21(vec2(ch,3.)),k=fract(h*17.);if(x>4.5||y<0.||y>4.)return 0.;return (abs(y-2.)<.5&&x<5.)||x==floor(h*5.)||(y<2.&&x==floor(k*5.))||(y>2.&&x==floor(fract(k*13.)*5.))?1.:0.;}
// where gold thread lies on the clothes, from the place in the resting body: 1 a full braid, 2 a thin line, 3 a sign
float thread(vec3 p,float paint,float v4){
	if(who==3&&v4<2.){
		if(p.y>1.795&&p.y<2.13){float ax=abs(p.x),y=p.y;if(p.z>-.02){if(ax<.0135)return 1.;if(abs(y-1.885)<.009||abs(y-1.985)<.009)return 1.;if(abs(y-1.905)<.003||abs(y-1.965)<.003||abs(ax-.021)<.003)return 2.;}else if(ax<.012)return 1.;
			vec2 o=abs(vec2(mod(ax,.05)-.025,mod(y,.05)-.025));if(o.x+o.y<.0095)return 3.;return 0.;}
		if(p.y>1.50)return 0.;if(paint>.27&&paint<.43)return 1.;if(paint>.20&&paint<.225)return 2.;
		if(p.y<1.0&&p.y>.2&&paint<.2){vec2 g=vec2(atan(p.x,p.z)*5.1,p.y*7.);vec2 i=floor(g),f=abs(fract(g)-.5);if(d_h21(i)>.55&&min(f.x*.24,f.y*.143)<.0035&&f.x*.24+f.y*.143<.020)return 3.;}}
	if(who==4){float a=atan(p.x,p.z);
		if(v4<1.){if(p.y<1.5&&paint>.30&&paint<.44)return 1.;if(p.y<1.5&&(abs(paint-.27)<.011||abs(paint-.47)<.011))return 2.;
			if(p.y<1.42&&p.y>.30&&paint<.26){float row=floor(p.y/.165),w=length(p.xz);vec2 g=vec2((a/6.2832+.5)*(p.y<.55?12.:p.y>1.2?7.:10.)+mod(row,2.)*.5,p.y/.165);vec2 u=(fract(g)-.5)*vec2(6.2832*w/(p.y<.55?12.:p.y>1.2?7.:10.),.165);float r=length(u),m=min(abs(u.x),abs(u.y));   // small suns, sewn in rows
				if(d_h21(floor(g))>.24&&(abs(r-.026)<.0075||r<.008||(r<.052&&m<.0075&&r>.03)))return r>.03?2.:1.;}}
		else if(v4==3.){vec2 q=vec2(fract(p.x*0.+abs(p.x)*24.),p.y);float k=mod(p.y,.115);if(k<.010)return 1.;float t=abs(k-.062);if(t+abs(abs(p.x)-.052-.045*max(1.05-p.y,0.)*step(p.y,1.05)-.25*max(p.y-1.36,0.))<.014)return 3.;}}
	return 0.;}
void fragment(){
	vec3 l=normalize(ln),a,b;bool hard;float r,m,g,raw=c.x*255./16.,id=floor(raw+.02),v4=floor((raw-id)*4.+.3);bool mail=id==15.;if(mail)id=2.;
	vec3 tp=dark_texel(lp,ln);float cell=d_h31(floor(lp*dark_density+.0001)),big=d_h31(floor(lp*dark_density*.25+.0001)+7.);
	if(die>0.&&big*.6+cell*.4<die*1.1)discard;
	float gr=float(grade);bool signs=false,gilt=false;
	if(id==2.&&!mail){gilt=v4==3.&&grade>1;signs=v4==1.;
		float eat=e.y*1.25+(near>.5?(grade==0?.47:grade==1?.0:-.4):grade==0?.22:0.);if(!gilt&&eat>.35+big*.5+cell*.55)id=3.;}                       // rust eats iron where paint says so, in whole texels
	if(gilt)id=4.;
	dark_material(id,tp,l,a,b,r,m,g);vec3 n0=abs(l);vec2 fl_=n0.y>n0.x&&n0.y>n0.z?tp.xz:n0.x>n0.z?tp.zy:tp.xy;vec2 tx=floor(fl_*dark_density+.001);     // the texel's own number on the face it lies on
	float lift=0.;
	if(id==6.&&who>0){float k=thread((floor(lp*dark_density)+.5)/dark_density,e.y,v4);if(k==1.)v4=2.;else if(k>1.)v4=k==2.?5.:6.;}
	if(id==11.){a=vec3(0.);b=l;r=1.;m=0.;}                                                             // nothing: the dark under a hood
	if(near<.5&&id!=14.&&id!=11.&&id!=13.){float y=lum(a),q=clamp(d_level(lp)*.35,0.,.7);a=mix(a,a*clamp(.09/max(y,.01),.4,2.2),q);}         // far off: quieter
	if(id==6.){float y=lum(a)/.085;vec3 d=v4==1.||v4==2.?dye[1]:v4==3.?dye[2]:dye[0];y=mix(1.,clamp(y,.12,2.6),near>.5?.62:.80);y*=near>.5?1.:who==4&&v4!=1.?.86+.24*cell*big:.80+.45*cell*big;if(who==4&&v4!=1.)y=mix(1.,y,.7);a=d*y;b=normalize(mix(l,b,.6));
		if(v4==2.){float w=6.,x=mod(tx.x+(mod(floor(tx.y/w),2.)<1.?tx.y:-tx.y),w);if(x<2.){a=vec3(.62,.36,.10)*(.75+.6*cell);r=.35;m=.75;lift=.1;}else if(x==3.&&mod(tx.y,w)==3.){a=vec3(.8,.55,.2);r=.3;m=.8;}}
		if(v4>=5.){a=(v4==5.?vec3(.62,.36,.10):vec3(.50,.42,.28))*(.6+.7*cell);r=.35;m=.7;}
		if(e.y>.62){float k=(e.y-.62)*3.2+(big-.5)*.5+(cell-.5)*.3;if(k>.72){a=vec3(.004);if(k>.95&&cell>.72&&lit>0.)g+=0.;}else if(k>.38)a*=.28;else if(k>.18)a=mix(a,a*vec3(.62,.42,.28),.8);}}                    // scorched
	if(id==8.&&near<.5){a=vec3(lum(a))*vec3(.62,.58,.56)+vec3(.004,.005,.007);r=.8;}                    // skin dried to leather
	if(id==14.){g=1.;a=eyes;}
	if(id==13.&&v4==0.){a=spell;float p=.75+.25*sin(d_time*3.+lp.y*9.);g=mix(.65,1.9,cell*.6+big*.4)*lit*p;}
	if(id==13.&&v4==1.){float p=.6+.4*sin(d_time*1.7+big*9.);a=mix(a,vec3(lum(a))*spell*3.,.85);g*=.8*p*lit;}
	hard=id==2.||id==4.;if(hard){b=normalize(mix(l,b,calm));a=mix(mean(id),a,.55);}                                       // plates are planes: the light runs over them whole
	if(id==9.||id==5.){vec3 av=mean(id);a=mix(av,a,id==9.?.62:.34);float y=dot(a,vec3(.3,.6,.1));a=mix(vec3(y),a,.66)*(id==9.?.92:1.1);b=normalize(mix(l,b,.4));if(id==9.&&v4==1.)a*=vec3(.38,.36,.42);if(id==5.&&v4==1.)a=dye[3]*clamp(y/.05,.4,1.8);}
	if(id==4.&&v4==1.){float p=.8+.2*sin(d_time*2.3+lp.x*40.);a=spell;g=(.35+1.5*pow(max(dot(l,normalize(vec3(.3,.7,.5))),0.),2.)+.5*cell)*lit*p;m=0.;r=.2;}
	if(id==4.&&v4==0.&&grade!=2){if(grade==0){float k=smoothstep(.35,.62,big*.6+cell*.25+c.y*.1+.15*e.y);a=mix(vec3(lum(a))*vec3(.62,.50,.34),vec3(.050,.085,.066)*(.6+.8*cell),k);m=mix(.7,.1,k);r=mix(.5,.9,k);}else if(grade==1)a=a*vec3(.66,.62,.60);else a=mix(a,vec3(lum(a))*vec3(.62,.50,.42),.55);}   // bronze: green with age, scoured, gold, scorched
	float ao=c.y,wear=(e.x-.5)*2.;
	if(mail){vec3 q=tp*dark_density,n=abs(l);vec2 u=n.y>n.x&&n.y>n.z?q.xz:n.x>n.z?q.zy:q.xy;float s=mod(floor(u.x)+2.*floor(mod(floor(u.y),2.)),4.);
		a*=s<1.?1.30:s<2.?.80:s<3.?.95:.38;b=normalize(b+(s<1.?vec3(0.,.5,0.):s<2.?vec3(0.,-.4,0.):vec3(0.)));r=.52;m=.85;}
	if(near<.5){if(id==2.)a*=mail?steel*.62:v4==2.?steel*.45:steel;else if(id==3.)a*=.7;else if(id==7.)a*=1.12;}
	else if(id==2.){if(v4==2.)a*=vec3(.42,.44,.50);if(grade==3)a*=vec3(.36,.40,.56);else if(grade==0)a*=vec3(.66,.58,.52);else if(grade==1)a*=vec3(.94,1.,1.10);}               // the best steel is nearly black
	// edges rubbed bright, grooves filled with dirt; hard borders, a little torn by the texel's own number
	float w=wear+(cell-.5)*.34;
	if(id==2.||id==4.||id==3.){if(w>.52)  {a=mix(a,id==4.?vec3(.95,.62,.24):(near>.5?vec3(.62,.64,.68):mix(vec3(.30,.37,.46),steel,.5)),.70*worn);r=min(r,.34);m=max(m,.8);}else if(w>.30)a*=1.45;}
	else if(w>.42)a*=id==7.?1.25:1.4;
	if(w<-.32)a*=.55;if(w<-.6)a*=.5;
	if(who==5&&id==7.&&v4==1.){vec2 k=vec2(floor((lp.x)*300.),floor((lp.z+.050)*300.));float x=abs(k.x);a=vec3(.300,.235,.150)*(.78+.30*cell+.16*big);r=.95;      // the open book: a page of writing, a page with a sign that is alive
		float edge_=max(abs(k.y)/33.,abs(x-27.)/26.);a*=mix(1.,.42,smoothstep(.72,1.05,edge_+big*.12));
		if(lp.x>0.){float row=floor(k.y/5.),y=mod(k.y,5.),wd=d_h21(vec2(floor(x/5.)+row*7.,row));bool in_=x>6.&&x<47.-8.*step(.6,d_h21(vec2(row,4.)))&&abs(k.y)<28.;
			if(in_&&y<3.&&wd>.16&&mod(x+row,5.+floor(wd*3.))>.5&&d_h21(k)>.22){a*=.16;if(mod(row,4.)==1.&&x<16.){a=spell*.4;g+=.9*lit;}}}
		else{vec2 c_=vec2(x-26.,k.y);float R=length(c_),an=atan(c_.y,c_.x);float star_=abs(R*cos(mod(an+d_time*0.,1.2566)-.6283)-9.);bool on=abs(R-19.)<.7||abs(R-14.5)<.6&&mod(an*9.,2.)>.7||star_<.7&&R<14.||R<2.2||abs(R-23.)<.6&&mod(an*14.,3.)<1.;if(on){a=spell*.4;g+=1.1*lit*(.65+.35*sin(d_time*2.2+R*.25));}}}
	else if(signs||(id==7.&&v4==1.)){vec2 q=vec2(floor(abs(fl_.x)*dark_density*(near>.5?1.25:.7)),floor(fl_.y*dark_density*(near>.5?.8:.5)));float s=sign_(vec2(q.x,q.y+60.));             // cut signs: empty, gold, or alive
		if(id==7.){if(s>.5){a=spell*.5;g+=.9*lit*(.7+.3*sin(d_time*2.+q.y*.35));}}
		else if(s>.5&&d_h21(q)>.12){if(elem>0||grade==3){a=spell;float p=elem==3?step(.35,d_h21(vec2(floor(q.y/6.),floor(d_time*9.)))):.7+.3*sin(d_time*2.6-q.y*.3);g+=(elem>0?1.7:.9)*p*lit;m=0.;}else if(grade==2){a=vec3(.85,.52,.16);r=.3;m=.9;g+=.10;}else a*=.35;}
		else a*=.8;}
	if(elem>0&&(id==2.||((id==9.||id==7.)&&(elem==2||w<-.38||elem==4&&c.y<.75)))&&near>.5&&!gilt){                                                      // what the element does to the thing itself
		if(elem==2){float f=big*.6+cell*.5+max(l.y,0.)*.3;if(f>.78){a=mix(vec3(.30,.48,.62),vec3(.75,.88,.95),cell);r=.35;m=.1;}}
		if(elem==4){if(big*.7+cell*.35>.70){a=vec3(.10,.16,.03)*(.6+cell);r=.45;m=0.;if(cell>.86)g+=.5*lit;}}
		if(elem==1&&w<-.12&&cell>.35){a=spell;g+=.8*lit*(.6+.4*sin(d_time*4.+big*9.));}
		if(elem==3&&w>.45&&d_h21(vec2(floor(lp.y*30.),floor(d_time*11.)))>.86){a=spell;g+=2.2*lit;}}
	if(grade==3&&elem==0&&id==2.&&!gilt&&!mail&&near>.5&&w<-.22&&cell>.45){a=spell;g+=.55*lit*(.6+.4*sin(d_time*1.3+big*6.));}
	vec3 n=dark_turn(l,b,normalize(NORMAL)),wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	if(hurt>0.){a=mix(a,vec3(.50,.13,.06),hurt*.32);g+=hurt*.08;}
	vec3 v=normalize(CAMERA_POSITION_WORLD-wp),o=dark_shade(wp,wn,v,id==14.?vec3(0.):a,r,m,g,ao);if(id==14.)o=a*g;
	{float f=1.-max(dot(wn,v),0.),k=pow(f,2.4)*(.25+.75*max(dot(wn,rdir),0.))*(.4+.6*ao);if(near<.5)o+=(room*.55+vec3(.055,.095,.165))*d_step(k,3.)*(.09+a*1.2)*rim;          // an edge of light: nobody is lost against the dark
	o+=a*(1.-m*.6)*(room*.10+vec3(.028,.044,.072))*(.55+.45*wn.y)*ao*rim*(near<.5?1.5:1.);}
	if(own.r+own.g+own.b>0.){vec3 d=own_at-wp;float q=dot(d,d);d*=inversesqrt(q);float f=1./(near>.5?.012+q:.05+q),t=max(dot(wn,d)*.85+.15,0.);f*=t*mix(ao,1.,.3);vec3 k=own*d_step(min(f*(near>.5?.010:.05),4.),5.);
		o+=a*(1.-m*.5)*k+k*mix(vec3(.05),a*2.,m)*pow(max(dot(wn,normalize(d+v)),0.),24.)*2.;}
	if(near>.5){                                                                                   // what the room throws over the shoulder of the one who looks: his own hands are never lost in the dark
		vec3 k=normalize(vec3(-.18,.68,.71)),f=mix(vec3(dot(room,vec3(.4,.4,.2))),room,.38)*1.15+vec3(.034,.056,.098);f*=1.45;f/=1.+1.1*max(f.r,max(f.g,f.b));     // near a fire it does not burn out
		float t=max(dot(n,k),0.),gl=exp2(8.*(1.-r)+1.5);
		float s=pow(max(dot(n,normalize(k+normalize(-VERTEX))),0.),gl)*(gl+2.)*.05;o+=(a*(1.-m*.66)*d_step(t*t*.85+.05,5.)+d_step(s,5.)*mix(vec3(.05),a*3.0,m))*f*ao;}
	ALBEDO=d_put(o);
	if(show>0)ALBEDO=show==1?vec3(ao):show==2?vec3(e.x):show==3?vec3(e.y):show==5?vec3(0.):vec3(.05+.7*max(dot(wn,normalize(vec3(-.5,.7,.6))),0.)+.1*max(dot(wn,normalize(vec3(.8,.1,.3))),0.))*ao;}
