shader_type spatial;
// A living human: skin with pores, wrinkles, beard, scars; eyes that look; lashes, teeth; hair in cards and beards in shells. Clothes and armour on him are dark/hands/gear.gdshader. The light is dark/surface.gdshaderinc.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
uniform sampler2DArray skin:filter_linear_mipmap,repeat_disable;      // young man, old man, young woman, old woman (colour / plain skin, half = 1; height), masks (beard, brow, shade, lips), marks (scar, scar, burn, cut hair)
uniform sampler2D face:filter_nearest,repeat_disable;                 // what a face can do: for each doing the shift and the turn of every corner
uniform sampler2D hairs:filter_linear_mipmap,repeat_disable;
uniform float does[16];                                              // person.gd CH
uniform int rows=11;
uniform float reach=.036;
uniform vec4 bone[72];
uniform float woman=0.;
uniform float age=0.;
uniform vec3 tone=vec3(.42,.235,.155);     // the plain skin, linear
uniform vec3 locks=vec3(.05,.028,.016);    // hair
uniform vec3 iris=vec3(.10,.16,.20);
uniform float updo=0.;                     // hair combed back over the ears: nothing painted before them
uniform float cheek=0.;                    // the lower half of the first scar
uniform vec4 marks=vec4(0.);               // scar, scar, burn, cut hair on the skull
uniform float stubble=.0;                  // 0 shaved .. 1 full beard, painted
uniform float brow=.6;
uniform float grime=.35;
uniform float blood=0.;
uniform vec3 eye_l=vec3(.03,1.69,.10);     // the middles of the eyes, before any bone
uniform vec3 eye_r=vec3(-.03,1.69,.10);
uniform vec2 gaze=vec2(0.);                // where the eyes point: left, up (radians)
uniform vec2 hue=vec2(.66,.42);           // green and blue of plain skin in full light, against red
uniform float flush=.6;                    // how much blood one sees in cheeks, nose, ears
uniform float near=0.;                      // 1: one's own hands, never in a wall
uniform float hurt=0.;
uniform int show=0;
varying vec3 lp;varying vec3 ln;varying flat ivec2 id;varying vec2 tuft;varying vec3 room;varying vec3 rdir;varying vec3 back;     // all lamps as one, seen from him
void vertex(){room=vec3(0.);rdir=vec3(0.,.2,0.);vec3 at=near>.5?CAMERA_POSITION_WORLD:MODEL_MATRIX[3].xyz+vec3(0.,1.55,0.);
	for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-at,k=texelFetch(d_lamps,ivec2(i,1),0).rgb;float q=dot(d,d);k*=1./(4.+q);room+=k;rdir+=normalize(d)*(k.r+k.b);}
	rdir=normalize(rdir);
	vec4 c=floor(CUSTOM0*255.+.5);id=ivec2(int(c.x),int(c.y));lp=VERTEX;ln=NORMAL;tuft=CUSTOM1.xy;float w=UV2.x;int k=int(UV2.y+.5);
	if(k>=0&&UV2.y>-.5){ivec2 t=ivec2(k&255,k>>8);vec3 d=vec3(0.),n=vec3(0.);for(int i=0;i<16;i++){float a=does[i];if(abs(a)<.004)continue;d+=(texelFetch(face,ivec2(t.x,t.y+i*2*rows),0).rgb*255.-128.)*a;n+=(texelFetch(face,ivec2(t.x,t.y+(i*2+1)*rows),0).rgb*255.-128.)*a;}
		VERTEX+=d*(reach/127.);NORMAL=normalize(NORMAL+n/127.);}
	if(id.x==7)VERTEX.z-=.0065*(1.-smoothstep(.02,.22,does[8]+does[9]*.6+does[11]*.15));                              // behind closed lips teeth stand back, or they come through thin ones
	int a=int(c.z)*3,b=int(c.w)*3;vec4 q=vec4(VERTEX,1.),x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
	VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.92);}
vec4 look(vec2 u,float l){float o=smoothstep(.12,.95,age);vec4 a=textureLod(skin,vec3(u,woman*2.),l);return o<.01?a:mix(a,textureLod(skin,vec3(u,woman*2.+1.),l),o);}
void fragment(){
	vec3 l=normalize(ln),a=tone,b=l,vn=normalize(NORMAL);float r=.6,m=0.,g=0.,ao=1.;int k=id.x;bool bare=true;vec3 v=normalize(CAMERA_POSITION_WORLD-(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	vec4 dice=d_dice(lp,l);float glint=0.,lipsy=0.,warm_=0.,flesh=1.;
	if(k<=4){                                                                   // skin
		float ts=float(textureSize(skin,0).x);vec2 t=UV*ts;vec2 dx=dFdx(t),dy=dFdy(t);float lod=.5*log2(max(max(dot(dx,dx),dot(dy,dy)),1e-4))-.35;lod=max(lod,0.);
		vec4 s=look(UV,lod),q=textureLod(skin,vec3(UV,4.),lod),sc=textureLod(skin,vec3(UV,5.),lod);
		vec3 rat=s.rgb*s.rgb*1.72;float scar=clamp(sc.r*mix(cheek,marks.r,smoothstep(1.668,1.676,lp.y))+sc.g*marks.g+sc.b*marks.b*smoothstep(1.672,1.640,lp.y+.012*(dice.y-.5)),0.,1.);
		float e=exp2(lod),h1=look(UV+vec2(e*1.2/ts,0.),lod).a,h2=look(UV+vec2(0.,e*1.2/ts),lod).a;            // pores and wrinkles as light falls on them
		vec3 p1=dFdx(VERTEX),p2=dFdy(VERTEX);vec2 u1=dFdx(UV),u2=dFdy(UV);vec3 T=normalize(p1*u2.y-p2*u1.y),B=normalize(p2*u1.x-p1*u2.x);if((u1.x*u2.y-u1.y*u2.x)<0.){T=-T;B=-B;}
		vec2 slope=(vec2(s.a)-vec2(h1,h2))/max(1.,e*.6);float f=(k==0?mix(2.6,1.5,woman):1.8)*(1.+.9*age)*(1.-.7*q.a);
		vn=normalize(vn+(T*slope.x+B*slope.y)*f);
		float dark_=1.-smoothstep(.02,.25,dot(tone,vec3(.4,.4,.2)));rat=mix(vec3(dot(rat,vec3(.35,.5,.15))),rat,.45);rat=mix(vec3(1.),rat,mix(1.05,.8,dark_));
		a=tone*rat;
		if(k==0){vec3 z=vec3(abs(lp.x),lp.yz);float blood_=smoothstep(.034,.0,length((z-vec3(.050,1.632,.105))*vec3(1.,1.15,.6)))*.7+smoothstep(.022,.0,length(z-vec3(0.,1.640,.150)))*.9+smoothstep(.030,.0,length(z-vec3(.095,1.66,.0)))*.6;warm_=blood_*(.7+.6*dice.y)*flush;a*=mix(vec3(1.),vec3(1.12,.80,.78),min(warm_,1.));a*=1.-.07*smoothstep(.45,.75,dice.z);}     // cheeks, nose and ears have more blood in them; nobody's skin is even
		float lip=q.a;lipsy=max(lip,scar);a*=mix(vec3(1.),mix(vec3(.80,.72,.72),vec3(.88,.66,.68),woman),lip*.8);float oily=k==0?smoothstep(.045,.0,abs(lp.x))*smoothstep(.06,.11,lp.z)*smoothstep(1.60,1.64,lp.y):0.;r=.52-.10*lip+.08*age-.13*oily+.10*dice.y;
		ao=mix(1.,q.b,k==0?1.:.85);ao*=ao*.55+.45;a*=mix(vec3(.60,.34,.30),vec3(1.),smoothstep(.15,.85,q.b));       // folds glow red before they are dark
		float bs=q.r*smoothstep(.02,.5,stubble*1.1)*(k<=1?1.:0.);a=mix(a,mix(a*vec3(.62,.61,.60),locks*.9,smoothstep(.35,1.,stubble)),clamp(bs*(.55+.75*stubble),0.,.94));r=mix(r,.8,bs);
		float br=smoothstep(1.-brow,1.-brow+.30,q.g)*step(.02,q.g);a=mix(a,locks*mix(.46,.95,smoothstep(.20,.45,locks.g)),br*.93);r=mix(r,.7,br);
		float cut=smoothstep(.10,.62,sc.a*marks.w+.35*(dice.x-.5)*step(.02,sc.a));if(updo>.5)cut*=max(smoothstep(-.026,-.040,lp.z),smoothstep(.030,.044,lp.y-eye_l.y-1.1*clamp(abs(lp.x)-.040,0.,.03)));a=mix(a,mix(a*.10,mix(vec3(dot(locks,vec3(.35,.45,.2))),locks,.6)*(.50+.45*dice.x),.88),cut*.96);r=mix(r,.85,cut);warm_*=1.-cut;ao*=1.-.75*cut;flesh=1.-.95*cut;flesh*=1.-.45*br;
		float weal=smoothstep(.10,.40,scar),seam_=smoothstep(.60,.90,scar)*(1.-marks.b);a=mix(a,a*vec3(.46,.29,.26),weal*mix(1.,1.05,marks.b));a=mix(a,tone*vec3(.86,.62,.58),seam_*.32);flesh*=1.-.42*weal;r=mix(r,.36,scar*.7);
		float dirt=smoothstep(.62,.95,dice.z*.55+dice.y*.25+(1.-q.b)*.55)*grime+smoothstep(.95,.4,q.b)*grime*.35;a=mix(a,a*vec3(.40,.34,.28),clamp(dirt,0.,.85));
		if(blood>0.){float bl=smoothstep(1.05-blood*.75,1.10-blood*.75,dice.z*.6+dice.y*.4);a=mix(a,vec3(.16,.006,.004),bl*.9);r=mix(r,.25,bl);}
		if(k==2){a=vec3(.16,.038,.032)*smoothstep(.050,.112,lp.z)*(.5+.5*q.b);r=.6;ao=.50;bare=false;}
	}else if(k==5){                                                              // the eye: a ball, the iris painted by where it points
		vec3 d=normalize(lp-(id.y==1?eye_l:eye_r));vec2 z=gaze;float cy=cos(z.x),sy=sin(z.x),cx=cos(z.y),sx=sin(z.y);vec3 q=vec3(d.x*cy-d.z*sy,d.y,d.x*sy+d.z*cy);q=vec3(q.x,q.y*cx-q.z*sx,q.y*sx+q.z*cx);
		float w=length(q.xy)/max(q.z,.05),an=atan(q.y,q.x),px=fwidth(w);float fib=d_vn(vec2(an*9.+20.,w*6.))*.6+d_vn(vec2(an*23.+50.,w*9.))*.4;
		vec3 white=vec3(.42,.385,.34)*mix(1.,.80,age);float vein=smoothstep(.62,.9,d_vn(vec2(an*7.,w*9.+3.)))*smoothstep(.55,1.2,w);white=mix(white,vec3(.40,.10,.08),clamp(vein*.5+smoothstep(.85,1.5,w)*.45,0.,.7));
		vec3 col=iris*(.35+1.5*fib)*mix(1.6,.55,smoothstep(.20,.50,w));col=mix(col,iris*vec3(1.6,1.2,.7)*.9,smoothstep(.30,.20,w)*.5);
		float R=.50,pu=.20;a=mix(col,white,smoothstep(R-.02-px,R+.03+px,w));a*=1.-.85*smoothstep(R-.13,R-.01,w)*smoothstep(R+.06+px,R-.01,w);a=mix(vec3(.004),a,smoothstep(pu-px,pu+px+.02,w));
		float lid=dot(d,normalize(vec3(0.,1.,.15)));ao=mix(1.,.24,smoothstep(.05,.62,lid))*mix(1.,.55,smoothstep(.45,.95,abs(d.x)))*mix(1.,.7,smoothstep(-.2,-.6,lid));a*=mix(vec3(1.),vec3(.8,.62,.6),smoothstep(.1,.5,lid));
		b=d;vn=normalize(NORMAL);r=.16;bare=false;vec3 wn0=(INV_VIEW_MATRIX*vec4(vn,0.)).xyz;                         // wet: a point of the strongest lamp, and always a faint one from above
		vec3 rf=reflect(-v,wn0);vec3 hv=normalize(v+normalize(rdir+vec3(0.,.55,0.)+v*.5));float hi=smoothstep(.982,.992,dot(wn0,hv)),hi2=smoothstep(.80,.97,dot(rf,-rdir*.5+v*.6));glint=(hi*2.6+hi2*.05)*(.45+.55*ao);
	}else if(k==6){float c=abs(fract(UV.x*14.+UV.y*(UV.x-.45)*2.2)-.5)*2.;if(UV.y>.30&&c>1.25-UV.y*1.1)discard;a=locks*.25+.002;r=.8;ao=.6;bare=false;}        // lashes
	else if(k==7){float th=abs(fract(UV.x*11.)-.5)*2.,in_=smoothstep(.031,.012,abs(lp.x));a=mix(vec3(.25,.225,.18),vec3(.17,.13,.08),age)*(1.-.35*smoothstep(.80,1.,th))*(id.y==0?smoothstep(.0,.75,UV.y):.30*smoothstep(.2,1.,UV.y));r=.5;ao=.10+.60*in_;bare=false;}      // the upper row comes out of the shadow of the lip, of the lower one there is hardly anything
	else if(k==9){                                                               // hair: locks; the picture says where a strand is and how light it is
		vec4 s=texture(hairs,UV);if(s.a<.36+.12*(dice.x-.5))discard;
		float y=s.r*(.72+.56*tuft.x),g_=dot(locks,vec3(.4,.4,.2));a=mix(vec3(g_)*vec3(1.05,1.,.94),locks,.80)*(.42+1.05*y)*(1.+.55*smoothstep(.55,1.,UV.y));if(dot(vn,VERTEX)>0.)vn=-vn;
		vec3 t1=dFdx(VERTEX)*dFdy(UV.x)-dFdy(VERTEX)*dFdx(UV.x),T=normalize(t1+vec3(1e-7)),ey=normalize(-VERTEX),L=normalize((VIEW_MATRIX*vec4(rdir,0.)).xyz);float th=dot(T,normalize(L+ey)),hi=pow(max(1.-th*th,0.),26.);   // light lies across the strands in a band
		glint=hi*(.10+.9*y)*(g_*1.1+.012)*.55*max(dot(vn,L)*.7+.3,0.)*tuft.y;r=.95;vn=normalize(vn+ey*.30);ao=(.10+.90*tuft.y)*(.45+.55*y);bare=false;}
	else{                                                                         // a beard: skins over the skin, further and further out; each strand has its own length
		float hi=tuft.x;vec2 u=UV*1024.;u.x+=8.*sin(u.y*.05);float n1=textureLod(d_noise,u*vec2(.0105,.0030),0.).r,n2=textureLod(d_noise,u*vec2(.023,.0062)+.37,0.).r,q=textureLod(skin,vec3(UV,4.),1.).r;
		float len=(.25+n1*.55+n2*.45)*smoothstep(.02,.40,q)*smoothstep(.05,.45,tuft.y);if(len<hi*.80+.16)discard;a=locks*(.35+1.1*n1)*(.5+.7*hi);r=.62;ao=.35+.65*hi;bare=false;}
	vec3 wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=normalize((INV_VIEW_MATRIX*vec4(vn,0.)).xyz);
	if(k==7||k==2)wn=v;                                                          // in the mouth there is no edge of light
	if(bare){float t=dot(wn,rdir);a*=1.+vec3(.42,-.02,-.08)*smoothstep(-.35,.05,t)*smoothstep(.55,.05,t);}                // where light runs out it has gone through blood
	if(hurt>0.)a=mix(a,a*1.6+vec3(.09,.02,.015),hurt*.7);
	vec3 o=dark_shade(wp,wn,v,a,r,m,g,ao);
	float up=dot(wn,rdir)*.5+.5;o+=a*(room*.085*up*up*up+vec3(.010,.015,.024)*(.55+.45*wn.y))*ao;                             // light that wanders in the skin, and a little of the room
	if(k<=4&&k!=2){                                                              // the colours of a place have one row for flesh: warm skin is led to it, or it would burn orange in patches
		float y0=dot(o,vec3(.3,.55,.15)),top_=.57*pow(dot(tone,vec3(.3,.55,.15))/.48,.88),kn=top_*.45;if(y0>kn)o*=(kn+(top_-kn)*(1.-exp((kn-y0)/(top_-kn))))/y0;      // a face right under a lamp does not burn white: it has a brightest colour of its own
		float t=max(o.r,1e-4),y=dot(o,vec3(.3,.55,.15)),lo=smoothstep(.16,.03,y),dk=smoothstep(.035,.006,y);                      // full light: his own hue; where it fades one sees the blood; in the shade it is cool
		vec2 h=hue-vec2(.10,.07)*warm_-vec2(.05,.03)*lipsy-vec2(.09,.04)*lo+(dice.x-.5)*vec2(.03,.05);h=mix(h,vec2(.80,.88),dk);vec3 w=vec3(1.,h);w*=y/dot(w,vec3(.3,.55,.15));
		o=mix(o,w,.92*flesh*smoothstep(1.12,.95,o.g/t));}
	o+=glint*(room*.55+vec3(.10,.11,.12));
	ALBEDO=d_put(o);
	if(show>0)ALBEDO=show==1?vec3(ao):show==2?vn*.5+.5:show==3?d_put(a):vec3(.05+.7*max(dot(wn,normalize(vec3(-.5,.7,.6))),0.)+.15*max(dot(wn,normalize(vec3(.8,.1,.3))),0.));}
