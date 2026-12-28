shader_type spatial;
// Whatever moves by itself: monsters, heroes, hands. Lit like the figures on SENTENCE's stage: a key light over the shoulder of the one who looks.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float who=64.0;         // number of its outline, one per creature
uniform float hurt=0.0;         // 1 at the blow, fades
uniform float die=0.0;          // 0..1 falls apart
uniform float angry=0.0;        // 0..1 a wind-up: it brightens so that nobody can say it was not told
uniform float near=0.0;         // 1: held in the viewer's own hands
uniform float thin=0.4;         // how much light falls through what is mid-toned: a wing 1
uniform float wob=0.0;          // softness of a body, metres
uniform int elem=0;             // what a weapon is made of: 1 fire 2 frost 3 spark 4 rot, seen from .13 m off the grip on
uniform int marks=0;            // what was done to it: 1 burns 2 slow 4 frozen 8 rot
uniform float chief=0.0;        // 1: one of the elite, its edge is lit
uniform float book=0.0;         // 1: an open book, its light parts that look up are written on
uniform float seam=0.0;         // > 0: it will split in two, along x = 0; how wide
uniform int bones=0;            // > 0: a model with bones, art/rig.gd fills them in, three rows each
uniform vec4 bone[48];
varying vec3 wp;varying vec3 wn;varying vec4 c;varying vec3 op;varying float up;
void vertex(){c=CUSTOM0;op=VERTEX;up=NORMAL.y;
	if(bones>0){int k=int(c.z*255.+.5),a=(k>>4)*3,b=(k&15)*3;float w=c.w;vec4 q=vec4(VERTEX,1.);
		vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
		VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL));}
	if(wob>0.){float a=g_time*2.4+VERTEX.y*3.;VERTEX.x+=wob*sin(a)*VERTEX.y;VERTEX.z+=wob*.6*cos(a*.8)*VERTEX.y;}
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;
	POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));if(near>.5)POSITION.z=mix(POSITION.z,POSITION.w,.92);}   // hands never go into a wall
void fragment(){
	vec3 n=normalize(wn),rd=wp-CAMERA_POSITION_WORLD;float dist=length(rd);rd/=dist;
	float m=floor(c.x*16.+.02),ao=c.y,al=tone_of(m),v;
	if(die>0.&&vnoise(op*14.)<die*1.15-.08)discard;
	if(m==3.)v=1.25;else if(m==4.)v=0.;else{
		vec3 r=normalize(INV_VIEW_MATRIX[0].xyz),u=vec3(0.,1.,0.),f=normalize(-vec3(rd.x,0.,rd.z));
		vec3 L=normalize(-r*.62+u*.8+f*.75),L2=normalize(r*.8+u*.35-f*.5);
		vec2 l=lamps(wp+n*.02,n,rd,m>4.?14.:26.,0.);
		float e=.62+.38*(1.-exp(-1.5*l.x));                                       // the room decides how much of the key light there is, never more than all of it
		float dif=max(dot(n,L),0.),rim=pow(max(1.+dot(rd,n),0.),2.6)*max(dot(n,L2)*.6+.5,0.);
		if(m==9.)al=.62;if(m==6.)al=.34;
		if(m==1.){al=.72;dif=max(dif,-thin*dot(n,L));}
		v=al*(dif*1.08*mix(.45,1.,ao)+.27*(.5+.5*n.y)*mix(.3,1.,ao)+.1*ao+.2*min(l.x,1.1)*ao)*e+rim*.62*mix(.4,1.,ao)*e;
		if(m==9.)v*=.75+.5*vnoise(op*vec3(60.,8.,60.));
		if(m>4.5||m==2.)v+=(m>4.5?1.1:.22)*e*ao*(l.y*.5+pow(max(dot(reflect(rd,n),L),0.),m>4.5?22.:36.));
		v+=angry*(.18+.5*rim)+chief*(.16+.10*sin(g_time*5.))*smoothstep(.45,.9,1.+dot(rd,n));}
	if(marks>0){
		if((marks&8)!=0){float f=vnoise(op*11.+vec3(0.,g_time*.35,0.));v=f>.60?0.:f>.55?max(v,.9):v*.8;}
		if((marks&6)!=0){float f=vnoise(op*vec3(16.,11.,16.)),k=vnoise(op*5.+7.),e=abs(vnoise(op*8.+3.)-.5);float s=(marks&4)!=0?1.:.42;v=mix(v,(e<.03?.15:.62+.45*f+.3*max(n.y,0.)),step(k,s+.12*float((marks&4)!=0)));}
		if((marks&1)!=0){float f=vnoise(op*vec3(12.,6.,12.)-vec3(0.,g_time*4.2,0.))+.18*vnoise(op*vec3(27.,14.,27.)-vec3(0.,g_time*7.,0.));v=f>.74?1.25:f>.66?max(v,.72):v*.8;}}
	if(seam>0.){float x=abs(op.x+.09*(vnoise(vec3(op.y*9.,1.,op.z*4.))-.5));if(x<seam*(.7+.3*sin(g_time*6.)))v=1.25;else if(x<seam*2.)v=0.;}
	float leaf=0.;
	if(book>.5&&up>.55&&(m==2.||m==1.)&&abs(op.x)<.172&&abs(op.z)<.116){                     // lines of a hand nobody can read, one letter that is a picture, the fold
		leaf=1.;float s=op.x<0.?-1.:1.;vec2 q=vec2(abs(op.x)-.09,op.z)*vec2(s,1.);v=(.80+.16*smoothstep(.0,.05,abs(op.x)))*smoothstep(-.002,.022,abs(op.x));
		float row=floor((q.y+.1)/.0185),y=fract((q.y+.1)/.0185),x=q.x*62.+h11(row*3.1+s)*9.,w=h11(floor(x*.55)+row*17.+s*5.);
		bool big=s<0.&&q.y<-.02;float left=big?.0:-.066;
		if(y>.34&&y<.74&&row<11.&&row>=0.&&q.x>left&&q.x<.062-.05*step(.8,h11(row+s*2.))&&w>.17)v=.13+.2*step(.5,fract(x*1.7));
		if(big){vec2 k=(q-vec2(-.035,-.062))/.036;float d=length(k*vec2(1.,1.+.25*step(0.,k.y)));if(max(abs(k.x),abs(k.y))<1.05)v=.12;if(d<.86)v=1.1;if(length(vec2(abs(k.x)-.36,k.y-.02))<.24)v=.05;if(abs(k.x)<.4&&k.y>.52&&k.y<.8&&fract(k.x*4.)<.4)v=.05;}
		if(elem>0){float g=vnoise(vec3(op.xz*34.,g_time*1.6));if(v<.4&&g>.56)v=elem==4?.0:1.25;}}
	if(elem>0){float far=smoothstep(.12,.24,length(op))*(1.-leaf);
		if(elem==1){float f=vnoise(op*vec3(34.,17.,34.)-vec3(0.,g_time*4.5,0.));v=mix(v,f>.58?1.25:f>.48?.75:v*.45,far);}
		else if(elem==2){float f=vnoise(op*46.),k=vnoise(op*21.+3.);v=mix(v,f>.55?1.2:max(v,.5+.4*k),far*step(.38,k));}
		else if(elem==3){float t=floor(g_time*13.),f=abs(vnoise(op*17.+vec3(t*3.7,t*1.3,0.))-.5);v=mix(v*.75,1.25,far*step(f,.035)*step(.3,h11(t)));}
		else{float f=vnoise(op*24.+vec3(0.,g_time*.35,0.));v=mix(v,f>.62?1.:f>.5?0.:v*.55,far);}}
	v=mix(v,1.25,hurt*.6);
	v*=mix(fog(dist),1.,near);
	ALBEDO=put(v,near>.5?.3:dist,who/255.);}
