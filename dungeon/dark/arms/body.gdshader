shader_type spatial;
// Armour, bone and cloth of the Knight's hands, his arms and the Hollow. The light is dark/surface.gdshaderinc; here: bones, worn edges, grime in the grooves, mail, engraving.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
#include "res://dark/beasts/marks.gdshaderinc"
uniform float near=0.;          // 1: in the viewer's own hands, never goes into a wall
uniform float calm=.35;         // how much of the picture's bumps is left on metal
uniform int engrave=0;          // 1: the sword's line of gold
uniform vec3 dye:source_color=vec3(1.);   // colour of the cloth
uniform float hurt=0.;          // a blow, 1 fades
uniform float die=0.;           // 0..1 falls to ash
uniform float rim=1.;            // how strong the edge of light round a figure is
uniform float worn=1.;          // how bright the edges are
uniform int show=0;             // tools: 1 occlusion 2 edges 3 paint 4 plain clay
uniform int bones=0;
uniform vec4 bone[48];
varying vec3 lp;varying vec3 ln;varying vec4 c;varying vec2 e;varying flat vec3 room;varying flat vec3 rdir;   // all lamps as one, seen from the body: colour and way
void vertex(){room=vec3(0.);rdir=vec3(0.,.2,0.);vec3 at=near>.5?CAMERA_POSITION_WORLD:MODEL_MATRIX[3].xyz+vec3(0.,1.2,0.);
	for(int i=0;i<D_LAMPS;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-at,k=texelFetch(d_lamps,ivec2(i,1),0).rgb;float q=dot(d,d);k*=1./(4.+q);room+=k;rdir+=normalize(d)*(k.r+k.b);}
	rdir=normalize(rdir);
	lp=VERTEX;ln=NORMAL;c=CUSTOM0;e=CUSTOM1.xy;
	if(bones>0){int k=int(c.z*255.+.5),a=(k>>4)*3,b=(k&15)*3;float w=c.w;vec4 q=vec4(VERTEX,1.);
		vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
		VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));}
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.92);}
vec3 v_view(vec3 p){return normalize(-p);}
void fragment(){
	vec3 l=normalize(ln),a,b;bool hard;float r,m,g,id=floor(c.x*16.+.02);bool mail=id==15.;if(mail)id=2.;
	vec3 tp=dark_texel(lp,ln);float cell=d_h31(floor(lp*dark_density+.0001)),big=d_h31(floor(lp*dark_density*.25+.0001)+7.);
	if(die>0.&&big*.6+cell*.4<die*1.1)discard;
	// rust eats iron where paint says so, in whole texels
	bool steel=id==2.;if(steel&&!mail&&e.y*1.25>.35+big*.5+cell*.55)id=3.;
	dark_material(id,tp,l,a,b,r,m,g);
	if(id==11.){a=vec3(0.);b=l;r=1.;m=0.;}                                                             // nothing: the dark under a helmet
	if(near<.5&&id!=14.&&id!=11.){float y=dot(a,vec3(.35,.5,.15)),q=clamp(d_level(lp)*.35,0.,.7);a=mix(a,a*clamp(.09/max(y,.01),.4,2.2),q);}         // far off: quieter
	if(id==6.)a*=dye;
	if(id==8.&&near<.5){a=vec3(dot(a,vec3(.35,.5,.15)))*vec3(.62,.58,.56)+vec3(.004,.005,.007);r=.8;}                    // skin dried to leather
	if(id==14.){g=.55;a=vec3(.95,.26,.05);}                                                       // two dim points, not lamps
	hard=id==2.||id==4.;if(hard){b=normalize(mix(l,b,calm));a=mix(d_paint(textureLod(d_skin,vec3(.5,.5,id),7.).rgb),a,.55);}                                       // plates are planes: the light runs over them whole
	if(id==9.||id==5.){vec3 av=d_paint(textureLod(d_skin,vec3(.5,.5,id),7.).rgb);a=mix(av,a,id==9.?.62:.34);float y=dot(a,vec3(.3,.6,.1));a=mix(vec3(y),a,.66)*(id==9.?.92:1.1);b=normalize(mix(l,b,.4));
		if(id==9.&&near>.5){vec3 q=floor(tp*dark_density*.5)/dark_density*2.;float bd=floor(q.x/.088+.5),h=d_h21(vec2(bd,4.)),gr=d_h21(vec2(floor(q.x*150.),floor(q.y*(7.+5.*h)+h*9.)+bd));      // each board its own oak: long dark grain, black sweat round the bar, pale splinters at the rim
			a*=mix(.42,.86,h)*(gr<.22?.50:gr>.88?1.35:1.)*mix(.50,1.,smoothstep(.06,.20,length(q.xy)));a=mix(a,a*vec3(.80,.92,1.10),step(.5,h));}}      // old oak and old leather: greyer, calmer
	float ao=c.y,wear=(e.x-.5)*2.;
	if(mail){vec3 q=tp*dark_density,n=abs(l);vec2 u=n.y>n.x&&n.y>n.z?q.xz:n.x>n.z?q.zy:q.xy;float s=mod(floor(u.x)+2.*floor(mod(floor(u.y),2.)),4.),row=mod(floor(u.y),2.);
		a*=s<1.?1.30:s<2.?.80:s<3.?.95:.38;b=normalize(b+(s<1.?vec3(0.,.5,0.):s<2.?vec3(0.,-.4,0.):vec3(0.)));r=.52;m=.85;}
	if(near<.5){if(id==2.)a*=vec3(.27,.38,.56);else if(id==3.)a*=.62;else if(id==7.)a*=.95;}               // his iron is old and black; only its edges remember
	// edges rubbed bright, grooves filled with dirt; hard borders, a little torn by the texel's own number
	float w=wear+(cell-.5)*.34;
	if(id==2.||id==4.||id==3.){if(w>.52)  {a=mix(a,id==4.?vec3(.95,.62,.24):(near>.5?vec3(.62,.64,.68):vec3(.30,.37,.46)),.70*worn);r=min(r,.34);m=max(m,.8);}else if(w>.30)a*=1.45;}
	else if(w>.42)a*=id==7.?1.25:1.4;
	if(w<-.32)a*=.55;if(w<-.6)a*=.5;
	if(engrave==1){vec2 q=vec2(floor(lp.y*230.),floor(abs(lp.z)*400.));float k=q.x-28.;        // marks of nobody's alphabet in the fuller, gold where it has not fallen out
		if(q.y<2.&&k>0.&&k<92.&&abs(l.x)>.6){float ch=floor(k/6.),x=mod(k,6.),h=d_h21(vec2(ch,3.));bool on=(q.y<1.&&x<4.)||(x==floor(h*4.))||(x==floor(fract(h*17.)*4.)&&lp.z>0.);
			if(on&&d_h21(vec2(k,9.))>.18){a=vec3(.85,.52,.16);r=.3;m=.9;g=.10;}else a*=.45;}}
	if(marks>0||chief>0)body_marks(tp,l,cell*.35+big*.65-.5,int(id+.5),a,b,r,m,g);
	vec3 n=dark_turn(l,b,normalize(NORMAL)),wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	if(hurt>0.){a=mix(a,a*1.7+vec3(.085,.055,.048),hurt*.7);g+=hurt*.025;}      // struck: paler for a moment, never one flat colour
	vec3 v=normalize(CAMERA_POSITION_WORLD-wp),o=dark_shade(wp,wn,v,a,r,m,g,ao);
	{float f=1.-max(dot(wn,v),0.),k=pow(f,2.4)*(.25+.75*max(dot(wn,rdir),0.))*(.4+.6*ao);if(near<.5)o+=(room*.55+vec3(.055,.095,.165))*d_step(k,3.)*(.09+a*1.2)*rim*(1.+1.6*smoothstep(4.,11.,length(VERTEX)));          // an edge of light: nobody is lost against the dark
	o+=a*(1.-m*.6)*(room*.10+vec3(.028,.044,.072))*(.55+.45*wn.y)*ao*rim;}
	if(near>.5){                                                                                   // what the room throws over the shoulder of the one who looks: his own hands are never lost in the dark
		vec3 k=normalize(vec3(-.18,.68,.71)),f=mix(vec3(dot(room,vec3(.4,.4,.2))),room,.38)*1.15+vec3(.034,.056,.098);f*=1.45;f/=1.+1.1*max(f.r,max(f.g,f.b));     // near a fire it does not burn out
		float t=max(dot(n,k),0.),gl=exp2(8.*(1.-r)+1.5);
		float s=pow(max(dot(n,normalize(k+v_view(VERTEX))),0.),gl)*(gl+2.)*.05;o+=(a*(1.-m*.66)*d_step(t*t*.85+.05,5.)+d_step(s,5.)*mix(vec3(.05),a*3.0,m))*f*ao;}
	ALBEDO=d_put(o);
	if(show>0)ALBEDO=show==1?vec3(ao):show==2?vec3(e.x):show==3?vec3(e.y):show==5?vec3(0.):vec3(.05+.7*max(dot(wn,normalize(vec3(-.5,.7,.6))),0.)+.1*max(dot(wn,normalize(vec3(.8,.1,.3))),0.))*ao;}
