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
uniform int grade=1;            // 0 rusty 1 worked 2 inlaid with gold 3 with embers in it (4 likewise)
// weapons only (dark/hands/arm.gd). -1 = a hero's clothes, hands and shield: none of this
uniform int rare=-1;            // 0 dull and pitted 1 clean 2 inlaid 3 signs that breathe 4 its edges burn in `aura`
uniform int metal=1;            // 0 brown 1 iron 2 dark steel 3 bronze 4 old gold
uniform vec3 iron=vec3(1.);     // times the brightness of the iron: that metal
uniform vec3 trim=vec3(1.75,1.15,.42);     // the same for its ornaments, and for what is made of gold
uniform vec3 cord=vec3(.085,.040,.018);uniform vec3 timber=vec3(1.);
uniform vec3 aura=vec3(1.,.45,.10);        // the colour of its rarity, or of this one legendary
uniform vec3 spell2=vec3(1.,.42,.10);      // what its signs glow in
uniform int elem=0;             // 0 none 1 fire 2 frost 3 spark 4 rot
uniform vec3 own_at=vec3(0.,-99.,0.);uniform vec3 own=vec3(0.);   // a small light of one's own (the wand, the coals), in the world
uniform float hurt=0.;          // a blow, 1 fades
uniform float die=0.;           // 0..1 falls to ash
uniform float worn=1.;          // how bright the edges are
uniform int who=0;              // whose clothes: 1 knight 2 ranger 3 mage 4 cleric. Gold thread is drawn here, texel by texel, not in the mesh
uniform int folk=0;             // 1: worn by the living of the town (dark/people), 2: and plaid: woven cloth of one dye each, folds, seams, rubbed edges, no patches
uniform int show=0;             // tools: 1 occlusion 2 edges 3 paint 4 plain clay 5 black
uniform vec3 armour[24];         // armour worn (dark/heroes/armour.gd): for helm, chest, hands, feet each steel, cloth, second cloth, leather, trim, what glows
uniform float wear_burn[4];uniform float wear_rust[4];uniform vec3 sash=vec3(.1);   // how much the trim burns; how rusty; the colour of the class, on every set
uniform int slot_all=0;         // 1..4: everything here is of that slot (CUSTOM1.w says it otherwise)
uniform int bones=0;
uniform vec4 bone[72];
varying vec3 lp;varying vec3 ln;varying vec2 c;varying vec2 e;varying flat int slot;varying flat vec3 room;varying flat vec3 rdir;   // all lamps as one, seen from the body: colour and way
void vertex(){room=vec3(0.);rdir=vec3(0.,.2,0.);vec3 at=near>.5?CAMERA_POSITION_WORLD:MODEL_MATRIX[3].xyz+vec3(0.,1.2,0.);
	for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-at,k=texelFetch(d_lamps,ivec2(i,1),0).rgb;float q=dot(d,d);k*=1./(4.+q);room+=k;rdir+=normalize(d)*(k.r+k.b);}
	rdir=normalize(rdir);
	lp=VERTEX;ln=NORMAL;c=CUSTOM0.xy;e=CUSTOM1.xy;slot=slot_all>0?slot_all:int(CUSTOM1.w*255.+.5);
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
	vec3 tp=dark_texel(lp,ln);vec4 dice=d_dice(lp,normalize(ln));float cell=dice.x,big=dice.z;
	if(die>0.&&big*.6+cell*.4<die*1.1)discard;
	int W=(slot-1)*6;bool worn_=slot>0;vec3 st=steel,glo=spell;float burn=0.;if(worn_){st=armour[W];glo=armour[W+5];burn=wear_burn[slot-1]*(.72+.28*sin(d_time*2.1+lp.y*23.+lp.x*17.));}      // a piece of armour has its own colours
	float gr=float(grade);bool signs=false,gilt=false;
	if(id==2.&&!mail){gilt=v4==3.&&grade>1;signs=v4==1.;
		float eat=e.y*1.25+(near>.5?(grade==0?.47:grade==1?.0:-.4):grade==0?.22:0.)+(worn_?wear_rust[slot-1]:0.);if(rare>=0)eat=e.y*(rare>1?.5:1.)+(rare==0?.30:rare==1?-.05:-.4)+(metal==0&&rare<2?.16:metal>2?-.22:0.);if(!gilt&&eat>.35+big*.5+cell*.55)id=3.;}                       // rust eats iron where paint says so, in whole texels
	if(gilt)id=4.;
	bool plain4=id==4.&&v4==0.;	dark_material(id,tp,l,a,b,r,m,g);vec3 n0=abs(l);vec2 fl_=n0.y>n0.x&&n0.y>n0.z?tp.xz:n0.x>n0.z?tp.zy:tp.xy;vec2 tx=floor(fl_*dark_density+.001);     // the texel's own number on the face it lies on
	float lift=0.;
	if(id==6.&&who>0&&!worn_){float k=thread(lp,e.y,v4);if(k==1.)v4=2.;else if(k>1.)v4=k==2.?5.:6.;}
	if(id==11.){a=vec3(0.);b=l;r=1.;m=0.;}                                                             // nothing: the dark under a hood
	if(near<.5&&id!=14.&&id!=11.&&id!=13.){float y=lum(a),q=clamp(d_level(lp)*.35,0.,.7);a=mix(a,a*clamp(.09/max(y,.01),.4,2.2),q);}         // far off: quieter
	if(id==6.){float y=lum(a)/.085;vec3 d=worn_?(v4==1.||v4==2.?armour[W+2]:v4==3.?sash:armour[W+1]):v4==1.||v4==2.?dye[1]:v4==3.?dye[2]:dye[0];y=mix(1.,clamp(y,.12,2.6),near>.5?.62:.80);y*=near>.5?1.:who==4&&v4!=1.?.86+.24*cell*big:.80+.45*cell*big;if(who==4&&v4!=1.)y=mix(1.,y,.7);a=d*y;b=normalize(mix(l,b,.6));
		if(v4==2.){float w=6.,x=mod(tx.x+(mod(floor(tx.y/w),2.)<1.?tx.y:-tx.y),w);if(x<2.){a=vec3(.62,.36,.10)*(.75+.6*cell);r=.35;m=.75;lift=.1;}else if(x==3.&&mod(tx.y,w)==3.){a=vec3(.8,.55,.2);r=.3;m=.8;}}
		if(v4>=5.){a=(v4==5.?vec3(.62,.36,.10):vec3(.50,.42,.28))*(.6+.7*cell);r=.35;m=.7;}
		if(folk>0&&!worn_){                                                                     // threads over and under, two to a millimetre of cloth seen from near; folds that hang from the shoulders; what the sun and the road did to it
			vec2 u=fl_*430.,f=fract(u),i=floor(u);float s1=mod(i.x+i.y,2.)<1.?f.x:f.y,th=.70+.60*sin(3.14159*s1),fw=max(fwidth(u.x),fwidth(u.y));th=mix(1.,th,1.-smoothstep(.30,.85,fw));
			float tw=sin((fl_.x*.6+fl_.y)*560.),f2=fwidth((fl_.x*.6+fl_.y)*560.);th*=1.+.10*tw*(1.-smoothstep(.8,2.4,f2));
			vec2 w1=vec2(fl_.x*21.+1.7*sin(fl_.y*5.),fl_.y*2.6);float g0=d_vn(w1)*.7+d_vn(w1*vec2(2.3,1.7)+9.)*.3,g1=d_vn(w1+vec2(.35,0.))*.7+d_vn(w1*vec2(2.3,1.7)+vec2(9.8,9.))*.3;vec3 tx_=n0.y>n0.x&&n0.y>n0.z||n0.z>=n0.x?vec3(1.,0.,0.):vec3(0.,0.,1.);
			b=normalize(l-tx_*(g1-g0)*mix(1.5,.25,smoothstep(1.52,1.62,lp.y)));a=d*(.90+.24*g0)*th*(.94+.12*big);r=.93;
			a=mix(a,a*vec3(.66,.58,.50),smoothstep(.62,.05,lp.y+.22*(cell-.5)+.12*big)*.75);a=mix(a,vec3(lum(a))*vec3(1.1,1.04,.92),.18*smoothstep(1.30,1.50,lp.y)*smoothstep(1.64,1.54,lp.y)*smoothstep(.2,.9,l.y));      // mud below, bleached on the shoulders; a cap has no folds
			float sd=abs(lp.z+.012),sx=abs(lp.x);if(lp.y>1.05&&lp.y<1.46&&n0.x>.5&&sx<.215){float st=step(.35,fract(lp.y*62.));a*=1.-.42*smoothstep(.0030,.0008,abs(sd-.0035))*st-.0;a*=1.-.30*smoothstep(.0020,.0,sd);}      // the seam at the side
			if(folk==2){vec2 q=abs(fract(vec2(atan(lp.x,lp.z)*2.6,lp.y*9.))-.5);float s1=step(.36,q.x)+step(.36,q.y),s2=step(abs(q.x-.17),.022)+step(abs(q.y-.17),.022);a=mix(a,a*dye[1]/max(dye[0],vec3(.01)),min(s1*.5,1.));a=mix(a,a*vec3(1.9,1.7,1.35),min(s2,1.)*.6);}      // plaid
			if(v4==2.){float x=fract(lp.y*90.+lp.x*60.);a*=.75+.5*x;}}
		else if(e.y>.62){float k=(e.y-.62)*3.2+(big-.5)*.5+(cell-.5)*.3;if(k>.72){a=vec3(.004);if(k>.95&&cell>.72&&lit>0.)g+=0.;}else if(k>.38)a*=.28;else if(k>.18)a=mix(a,a*vec3(.62,.42,.28),.8);}}                    // scorched
	if(id==8.&&near<.5){a=vec3(lum(a))*vec3(.62,.58,.56)+vec3(.004,.005,.007);r=.8;}                    // skin dried to leather
	if(id==14.){g=1.;a=eyes;}
	if(id==13.&&v4==0.){a=glo;float p=.75+.25*sin(d_time*3.+lp.y*9.);g=mix(.65,1.9,cell*.6+big*.4)*lit*p;}
	if(id==13.&&v4==1.){float p=.6+.4*sin(d_time*1.7+big*9.);a=mix(a,vec3(lum(a))*glo*3.,.85);g*=.8*p*lit;}
	hard=id==2.||id==4.;if(hard){b=normalize(mix(l,b,calm));a=mix(mean(id),a,.55);}                                       // plates are planes: the light runs over them whole
	if(id==9.||id==5.){vec3 av=mean(id);a=mix(av,a,id==9.?.62:.34);float y=dot(a,vec3(.3,.6,.1));a=mix(vec3(y),a,near>.5?.70:.95)*(near>.5?(id==9.?.34:.32):id==9.?.70:.85);b=normalize(mix(l,b,.4));if(id==9.&&v4==1.)a*=vec3(.38,.36,.42);if(id==5.&&(v4==1.||worn_))a=(worn_?armour[W+3]*(v4==1.?1.:.62):dye[3])*clamp(y/.05,.4,1.8);}
	if(folk>0&&!worn_&&(id==5.||id==9.)){float g0=d_vn3(lp*vec3(id==9.?70.:34.,id==9.?9.:34.,id==9.?70.:34.))*.6+d_vn3(lp*90.)*.4;a=(id==5.?(v4==1.?dye[3]*1.15:dye[3]*.62):v4==1.?vec3(.030,.024,.022):vec3(.105,.062,.034))*(.78+.44*g0);r=id==5.?.55:.75;m=0.;b=normalize(mix(l,b,.35));}
	if(id==4.&&v4==1.){float p=.8+.2*sin(d_time*2.3+lp.x*40.);a=glo;g=(.35+1.5*pow(max(dot(l,normalize(vec3(.3,.7,.5))),0.),2.)+.5*cell)*lit*p;m=0.;r=.2;}
	if(rare>=0){                                                                                     // which metal, which cord, which wood
		if(plain4||gilt){float y=lum(a);if(rare==0){float k=smoothstep(.40,.66,big*.6+cell*.25+c.y*.1+.15*e.y);a=mix(y*trim*vec3(.52,.50,.52),(metal==1?vec3(.055,.060,.066):metal==2?vec3(.030,.030,.036):vec3(.050,.085,.066))*(.6+.8*cell),k);m=mix(.7,.1,k);r=mix(.5,.9,k);}else a=y*trim*(rare==1?.80:1.);}
		else if(id==5.&&v4==0.)a=cord*clamp(lum(a)/.05,.35,1.9);
		else if(id==9.)a*=timber;}
	else if(id==4.&&v4==0.&&worn_){vec3 tr=armour[W+4];a=tr*clamp(lum(a)/.33,.45,1.5)*(.82+.36*cell);r=.34;m=.8;if(burn>0.){a=mix(a,tr,min(burn*1.6,1.));g+=burn*(.45+.75*cell);m=burn>.5?.2:.4;}}                       // its trim says how rare it is
	else if(id==4.&&v4==0.&&grade!=2){if(grade==0){float k=smoothstep(.35,.62,big*.6+cell*.25+c.y*.1+.15*e.y);a=mix(vec3(lum(a))*vec3(.62,.50,.34),vec3(.050,.085,.066)*(.6+.8*cell),k);m=mix(.7,.1,k);r=mix(.5,.9,k);}else if(grade==1)a=a*vec3(.66,.62,.60);else a=mix(a,vec3(lum(a))*vec3(.62,.50,.42),.55);}   // bronze: green with age, scoured, gold, scorched
	float ao=c.y,wear=(e.x-.5)*2.;
	if(mail){vec2 rg=d_mail(tp*(near>.5?.5:1.),l);a*=rg.x;b=normalize(b+vec3(0.,rg.y*.55,0.));r=.52;m=.85;}
	if(rare>=0&&(id==2.||id==3.)){                                                                    // iron of five kinds; far off it is `steel`
		if(id==3.)a*=metal==3||metal==4?vec3(.42,.66,.60):rare==0?vec3(.86,.82,.80):vec3(1.);
		else{float y=lum(a);a=near>.5?y*iron*(v4==2.?vec3(.42,.44,.50):vec3(1.)):a*steel*(v4==2.?.45:1.);a*=rare==0?.72:rare==1?1.05:rare>2?.86:1.;if(rare==0)r=min(r+.16,1.);else if(rare>1)r=max(r-.05,.16);}}
	else if(near<.5){if(id==2.)a*=mail?st*.62:v4==2.?st*.45:st;else if(id==3.)a*=.7;else if(id==7.)a*=1.12;}
	else if(id==2.&&worn_)a*=st*2.3;
	else if(id==2.){if(v4==2.)a*=vec3(.42,.44,.50);if(grade>=3)a*=vec3(.36,.40,.56);else if(grade==0)a*=vec3(.66,.58,.52);else if(grade==1)a*=vec3(.94,1.,1.10);}               // the best steel is nearly black
	// edges rubbed bright, grooves filled with dirt; hard borders, a little torn by the texel's own number
	float w=wear+(cell-.5)*.34;
	if(id==2.||id==4.||id==3.){float h_=d_on(.52,w);a*=1.+.45*d_on(.30,w)*(1.-h_);a=mix(a,rare>=0&&(id==4.||metal!=1)?(id==4.?trim*.50:iron*(metal==2?.95:.58))*(rare==0?.6:1.):id==4.?(worn_?armour[W+4]*1.5+vec3(.06):vec3(.95,.62,.24)):worn_?st*1.25+vec3(.05):(near>.5?vec3(.62,.64,.68):mix(vec3(.30,.37,.46),steel,.5)),.70*worn*h_);r=mix(r,min(r,.34),h_);m=mix(m,max(m,.8),h_);}
	else a*=1.+(id==7.?.25:folk>0?.55:.4)*(folk>0?smoothstep(.22,.60,w):d_on(.42,w));
	a*=1.-.45*smoothstep(-.26,-.38,w);a*=1.-.5*smoothstep(-.5,-.7,w);
	if(who==5&&id==7.&&v4==1.){vec2 k=vec2(floor((lp.x)*300.),floor((lp.z+.050)*300.));float x=abs(k.x);a=vec3(.300,.235,.150)*(.78+.30*cell+.16*big);r=.95;      // the open book: a page of writing, a page with a sign that is alive
		float edge_=max(abs(k.y)/33.,abs(x-27.)/26.);a*=mix(1.,.42,smoothstep(.72,1.05,edge_+big*.12));
		if(lp.x>0.){float row=floor(k.y/5.),y=mod(k.y,5.),wd=d_h21(vec2(floor(x/5.)+row*7.,row));bool in_=x>6.&&x<47.-8.*step(.6,d_h21(vec2(row,4.)))&&abs(k.y)<28.;
			if(in_&&y<3.&&wd>.16&&mod(x+row,5.+floor(wd*3.))>.5&&d_h21(k)>.22){a*=.16;if(mod(row,4.)==1.&&x<16.){a=spell*.4;g+=.9*lit;}}}
		else{vec2 c_=vec2(x-26.,k.y);float R=length(c_),an=atan(c_.y,c_.x);float star_=abs(R*cos(mod(an+d_time*0.,1.2566)-.6283)-9.);bool on=abs(R-19.)<.7||abs(R-14.5)<.6&&mod(an*9.,2.)>.7||star_<.7&&R<14.||R<2.2||abs(R-23.)<.6&&mod(an*14.,3.)<1.;if(on){a=spell*.4;g+=1.1*lit*(.65+.35*sin(d_time*2.2+R*.25));}}}
	else if(signs||(id==7.&&v4==1.)){vec2 q=vec2(floor(abs(fl_.x)*dark_density*(near>.5?1.25:.7)),floor(fl_.y*dark_density*(near>.5?.8:.5)));if(rare>=0&&id!=7.&&q.x>6.){float col=floor((q.x-1.)/7.);q=vec2(mod(q.x-1.,7.),q.y+col*47.);}float s=sign_(vec2(q.x,q.y+60.));             // cut signs: empty, gold, or alive
		if(id==7.){if(s>.5){a=spell*.5;g+=.9*lit*(.7+.3*sin(d_time*2.+q.y*.35));}}
		else if(rare>=0){                                                                             // the signs on a weapon: worn away, dark, gold, alive, burning
			bool on=s>.5&&d_h21(q)>(rare==0?.45:.10);
			if(!on)a*=rare>2?.45:.8;
			else if(rare>2){float p=rare==4?.75+.35*sin(d_time*5.+q.y*.7)*sin(d_time*3.1):.45+.55*pow(.5+.5*sin(d_time*1.7-q.y*.16),2.);a=spell2;g+=(rare==4?1.2:1.5)*p*lit;m=0.;}
			else if(elem>0){a=spell2;g+=(.35+.35*float(rare))*(.7+.3*sin(d_time*2.6-q.y*.3))*lit;m=0.;}
			else if(rare==2){a=trim*.52;r=.3;m=.9;g+=.10;}else a*=.35;}
		else if(s>.5&&d_h21(q)>.12){if(elem>0||grade>=3){a=spell;float p=elem==3?step(.35,d_h21(vec2(floor(q.y/6.),floor(d_time*9.)))):.7+.3*sin(d_time*2.6-q.y*.3);g+=(elem>0?1.7:.9)*p*lit;m=0.;}else if(grade==2){a=vec3(.85,.52,.16);r=.3;m=.9;g+=.10;}else a*=.35;}
		else a*=.8;}
	if(rare>=0&&id!=13.&&id!=14.&&id!=11.&&!(id==4.&&v4==1.)){                                          // what the element does to the thing itself: glowing cracks, rime, arcs that jump, wet rot
		bool body=id==2.||id==3.||id==4.,soft_=id==5.||id==6.;float pw=(rare==0?.62:.8+.12*float(rare))*(soft_?.45:1.);
		if(elem==1||elem==3){vec3 q=lp*(elem==1?30.:24.);float v=abs(d_vn3(q)-.5),v2=abs(d_vn3(q*2.1+7.)-.5),ln_=min(v,v2*1.6);float far=near>.5?1.:1.8;
			if(elem==1){float k=.5+.5*sin(d_time*2.4+big*9.+lp.y*7.);if(ln_<.020*far&&!soft_){a=mix(spell,vec3(1.,.75,.35),step(ln_,.007*far));g+=pw*(1.0+1.1*k);m=0.;}else if(ln_<.075*far){a*=.34;r=.9;if(cell>.80)g+=.10*k;}}
			else{float jump=d_h21(vec2(floor(d_time*13.),floor(lp.y*16.)+floor(lp.z*9.)*7.));if(ln_<.012*far&&jump>.70){a=mix(spell,vec3(.9,.92,1.),.45);g+=pw*2.6;m=0.;}else if(ln_<.012*far){a=mix(a,spell*.6,.6);g+=pw*.35;}else if(body)a=mix(a,a*vec3(.72,.74,1.15),.5);}}
		if(elem==2){float f=big*.45+cell*.30+max(l.y,0.)*.22+.35*d_vn3(lp*17.)+.10*float(min(rare,3))+.12*clamp(w,-1.,1.);if(f>.86){float k=clamp((f-.86)*3.,0.,1.);a=mix(vec3(.16,.30,.42),vec3(.72,.88,.98),k*(.45+.55*cell));r=mix(.42,.22,cell);m=.05;g+=.10*k*pw;}else a=mix(a,a*vec3(.68,.88,1.15),.6);}
		if(elem==4){float dr=d_vn3(vec3(lp.x*42.,lp.y*11.+d_time*.05,lp.z*42.))*.75+.22*big+.10*e.y+.05*float(min(rare,3));if(dr>.60){float k=clamp((dr-.60)*5.,0.,1.);a=mix(vec3(.055,.085,.018),vec3(.16,.25,.04),k*cell);r=.22;m=0.;if(k>.55&&cell>.62)g+=.75*pw;}else if(dr>.52){a*=.45;r=.9;}}}
	if(rare==3&&(id==4.||id==2.||id==3.)){                                                               // an epic breathes: violet light along its gold and in thin veins in its iron. The violet is a row of its own in every place's table of colours (dark/tools/ramp.py)
		float p=pow(.5+.5*sin(d_time*1.7-lp.y*20.),2.),k=id==4.?d_on(.80,1.-abs(d_vn3(lp*30.)-.5)*2.)*.9:d_on(.93,1.-abs(d_vn3(lp*21.+big*.05)-.5)*2.)*.9;a=mix(a,aura,k);g+=k*(.25+.95*p);m*=1.-.7*k;}
	if(rare==4&&(id==2.||id==4.||id==3.||id==9.||id==7.)){                                               // a legendary burns away at its edges and never gets any smaller: the flame is orange as on its beam and its card, the glow within its own
		float fl=d_vn(vec2(lp.y*26.-d_time*1.6,(lp.x+lp.z)*38.+d_time*.4)),ed=w+fl*.85-(id==2.||id==3.?.68:id==4.?.86:1.02),k=d_on(.16,ed);if(k>0.){float hot=d_on(.52,ed);a=mix(a,mix(vec3(1.,.21,.012),aura,hot*.9),k);g+=k*(.60+.45*hot)*(.75+.35*sin(d_time*6.+big*8.));m*=1.-k;}
		else if(ed>-.02)a*=.42;}
	if(rare<0&&grade==3&&elem==0&&id==2.&&!gilt&&!mail&&near>.5&&w<-.22&&cell>.45){a=spell;g+=.55*lit*(.6+.4*sin(d_time*1.3+big*6.));}
	vec3 n=dark_turn(l,b,normalize(NORMAL)),wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	if(hurt>0.){a=mix(a,vec3(.50,.13,.06),hurt*.32);g+=hurt*.08;}
	vec3 v=normalize(CAMERA_POSITION_WORLD-wp),o=dark_shade(wp,wn,v,id==14.?vec3(0.):a,r,m,g,ao);if(id==14.)o=a*g;
	o+=a*(1.-m*.6)*(room*.05+vec3(.012,.020,.034))*(.55+.45*wn.y)*ao;
	if(own.r+own.g+own.b>0.){vec3 d=own_at-wp;float q=dot(d,d);d*=inversesqrt(q);float f=1./(near>.5?.012+q:.05+q),t=max(dot(wn,d)*.85+.15,0.);f*=t*mix(ao,1.,.3);vec3 k=own*d_step(min(f*(near>.5?.010:.05),4.),5.);
		o+=a*(1.-m*.5)*k+k*mix(vec3(.05),a*2.,m)*pow(max(dot(wn,normalize(d+v)),0.),24.)*2.;}
	if(near>.5){                                                                                   // what the room throws over the shoulder of the one who looks: his own hands are never lost in the dark
		vec3 k=normalize(vec3(-.18,.68,.71)),f=mix(vec3(dot(room,vec3(.4,.4,.2))),room,.62)*.85+vec3(.034,.058,.104);f/=1.+1.6*max(f.r,max(f.g,f.b));     // near a fire it does not burn out
		float t=max(dot(n,k),0.),gl=exp2(8.*(1.-r)+1.5);
		float s=pow(max(dot(n,normalize(k+normalize(-VERTEX))),0.),gl)*(gl+2.)*.05;o+=(a*(1.-m*.66)*d_step(t*t*t*.80+.03,5.)+d_step(s,5.)*mix(vec3(.05),a*3.4,m))*f*ao;}
	if(rare>0){float f=1.-max(dot(wn,v),0.);o+=(rare==4?vec3(1.,.25,.02):aura)*pow(f,3.)*(rare==4?.34:.08+.09*float(rare))*(near>.5?1.:1.6)*(.6+.4*ao);}      // the colour of its rarity on its rim
	ALBEDO=d_put(o);
	if(show>0)ALBEDO=show==1?vec3(ao):show==2?vec3(e.x):show==3?vec3(e.y):show>4?vec3(float(show-5)):vec3(.05+.7*max(dot(wn,normalize(vec3(-.5,.7,.6))),0.)+.1*max(dot(wn,normalize(vec3(.8,.1,.3))),0.))*ao;}
