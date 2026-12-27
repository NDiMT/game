shader_type spatial;
// Skin, bone, hair, iron and cloth of a beast: the pixel materials of dark/surface.gdshaderinc, painted over with what was baked into the corners (blood, dirt, worn edges).
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#define DARK_BODY
#include "res://dark/surface.gdshaderinc"
#include "res://dark/beasts/marks.gdshaderinc"
uniform vec4 bone[96];
uniform vec4 face=vec4(0.,9.,0.,0.);   // the middle of its head at rest and how far around it everything is a little paler: one must find it at once (w 0 = none)
uniform vec3 tint[15];
uniform float pale=0.;             // 0 tanned hide .. 1 the skin of something long dead
uniform float dead=0.;             // 1: flesh is skin without life, its veins show
uniform vec3 seal=vec3(0.,0.,-9.);  // the stone's middle and the depth of its carved face (z), in the object: there the sign is cut in, texel by texel
uniform float hurt=0.;
uniform float die=0.;
uniform float angry=0.;
uniform float grey=0.;             // how much of its own colour everything but blood has lost
uniform float rim=.7;              // the cold light along its back edge
uniform float shape=0.;            // 1: only the black shape, for the test against the light
varying vec3 lp;varying vec3 ln;varying float id;varying float ao;varying vec3 paint;
float vn(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(d_h31(i),d_h31(i+vec3(1,0,0)),f.x),mix(d_h31(i+vec3(0,1,0)),d_h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(d_h31(i+vec3(0,0,1)),d_h31(i+vec3(1,0,1)),f.x),mix(d_h31(i+vec3(0,1,1)),d_h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
float ink(vec2 q){                    // the carving, 1 = stands out .. 0 the ground .. -1 cut in. y up on the standing stone. Our own sign: a shut eye in a ring, a nail through it; below it lines nobody can read
	vec2 u=q-vec2(0.,.10);float d=abs(length(u)-.215)-.017;float c=length(u-vec2(0.,.13))-.20;d=min(d,max(abs(c)-.014,max(u.y+.005,abs(u.x)-.165)));
	for(int i=0;i<5;i++){float a=(float(i)-2.)*.36;vec2 o=vec2(sin(a),-cos(a)),w=u-vec2(0.,.13)-o*.21;d=min(d,length(w-o*clamp(dot(w,o),0.,.045))-.0085);}
	d=min(d,max(abs(u.x)-.0165,abs(u.y-.03)-.33));d=min(d,max(abs(u.x)-.050,abs(u.y-.355)-.0165));if(d<0.)return 1.;
	vec2 g=vec2(q.x+.3125,-q.y-.171);ivec2 t=ivec2(floor(g*64.));if(g.x<0.||g.x>=.625||g.y<0.||g.y>=.374)return 0.;
	int row=t.y/6,y=t.y-row*6,col=t.x/5,x=t.x-col*5;if(y>4||x>3)return 0.;float h=d_h21(vec2(float(col)+.5,float(row)*7.+.5)),h2=fract(h*37.7),h3=fract(h*91.3);if(h<.16||(row==3&&col>4))return 0.;
	bool on=(x==0&&h2>.25)||(x==2&&h3>.35)||(y==0&&h2<.6)||(y==2&&h3<.7&&x<3)||(y==4&&h2>.5&&x<3)||(x==3&&y==int(h3*5.));return on?-1.:0.;}
void vertex(){lp=VERTEX;ln=NORMAL;id=floor(CUSTOM0.x*255./16.+.5);ao=CUSTOM0.y;paint=CUSTOM1.xyz;
	int a=int(CUSTOM0.z*255.+.5)*3,b=int(CUSTOM0.w*255.+.5)*3;float w=CUSTOM1.w;vec4 q=vec4(VERTEX,1.);
	vec4 x=mix(bone[b],bone[a],w),y=mix(bone[b+1],bone[a+1],w),z=mix(bone[b+2],bone[a+2],w);
	VERTEX=vec3(dot(x,q),dot(y,q),dot(z,q));NORMAL=normalize(vec3(dot(x.xyz,NORMAL),dot(y.xyz,NORMAL),dot(z.xyz,NORMAL)));}
void fragment(){
	if(shape>.5){ALBEDO=vec3(0.);}else{
	vec3 l=normalize(ln),tp=dark_texel(lp,l),a,b;float r,m,g;int k=int(id+.5);
	float cell=dark_density*exp2(-d_level(lp));vec3 q=floor(tp*cell+.01);float s1=d_h31(q+7.),s2=d_h31(floor(q*.5)+31.),s=s1*.35+s2*.65-.5;       // one die per texel, one per four
	float head_=k==7?.45:1.,w=clamp(paint.x*head_+s*.50*step(.02,paint.x)*exp2(-d_level(lp)*.7),0.,1.);float raw=0.;
	if(k==5&&pale>0.&&w>.50){k=8;raw=1.;}                                       // the hide is gone here
	if(k==3&&vn(tp*4.6+3.)+s*.16>.50)k=2;                                       // rust eats the iron in patches
	bool mail=k==15;if(mail)k=2;
	dark_material(float(k),tp,l,a,b,r,m,g);
	if(mail){vec3 x=abs(l);ivec2 u=ivec2(x.y>max(x.x,x.z)?q.xz:x.x>x.z?q.zy:q.xy);int i=(u.x+(u.y>>1&1)*2)&3,j=u.y&1;                     // rows of rings: light above, a dark hole below
		float v=dot(a,vec3(.3,.5,.2));a=mix(vec3(v),a,.35)*.8+.02;a*=j==1?(i==1?1.45:i==2?1.0:.52):(i==0||i==3?.70:.32);r=.42;m=.75;}
	if(k==2||k==3){float v=dot(a,vec3(.35,.5,.15));a=mix(mix(vec3(.105,.112,.128),vec3(.112,.064,.038),float(k==3)),a,.42);b=normalize(mix(l,b,.55));r=max(r,.47);}   // quieter than on a wall: the forms speak
	if(k==5){float v=dot(a,vec3(.35,.5,.15));a=mix(a,v*vec3(1.42,1.30,1.32)+.010,pale);}
	if(k==8&&dead>.5&&w<=.50){float v=dot(a,vec3(.45,.45,.10));a=mix(vec3(v),a,.16)*vec3(1.05,1.02,.98)+vec3(.030,.030,.032);r=max(r,.62);b=normalize(mix(l,b,.6));}
	if(k==0&&l.z>.6&&abs(lp.z-seal.z)<.05){vec2 o=tp.xy-seal.xy;o=vec2(-o.x,-o.y);float z=1./64.,c=ink(o),ix=ink(o+vec2(z,0.)),iy=ink(o+vec2(0.,z)),jx=ink(o-vec2(z,0.)),jy=ink(o-vec2(0.,z));
		b=normalize(b+vec3((ix-jx),(iy-jy),0.)*.75);float v=dot(a,vec3(.35,.5,.15));a=mix(a,v*vec3(1.05,1.04,1.0),.6);bool in_=length(o-vec2(0.,.10))<.20;a*=c>.5?1.9:c<-.5?.14:in_?.34:.80;if(c<.5&&max(max(ix,jx),max(iy,jy))>.5)a*=.45;if(c<-.5)w=0.;}
	{float y=dot(a,vec3(.35,.5,.15)),far=clamp(d_level(lp)*.38,0.,.72);a=mix(a,mix(vec3(y),a,.9)*(k==0?1.:clamp(.085/max(y,.01),.35,2.2)),k==14||k==13||raw>.5?0.:far*.8);a=mix(a,vec3(dot(a,vec3(.35,.5,.15))),k==4||k==14||k==13||raw>.5?0.:grey);}      // far off: quieter, the big forms speak
	a*=tint[k];float near_=face.w>0.?smoothstep(1.,.45,length(lp-face.xyz)/face.w):0.,ao_=mix(ao,1.,near_*.45);if(k!=14&&k!=13)a*=1.+.9*near_;
	float lum=dot(a,vec3(.3,.6,.1));
	// dirt: cold, dull, lies in the hollows
	float d=clamp(paint.y*.8*head_+(1.-ao)*.35+s*.22*exp2(-d_level(lp)*.7),0.,1.);d=floor(d*3.+.5)/3.;a=mix(a,mix(vec3(lum),vec3(.034,.034,.040),.55)*vec3(.62,.60,.58),d*.72);r=mix(r,1.,d*.5);
	// worn edges and dark seams
	float e=paint.z-.5+s*.10;
	if(k==2||k==3||k==4){a=mix(a,vec3(.42,.42,.44),step(.13,e)*.55*(1.-d));r=mix(r,.42,step(.13,e));}
	else if(k==7||k==0||k==9)a*=1.+.38*step(.12,e);
	else if(k!=14&&k!=13)a*=1.+.24*step(.12,e);
	a*=1.-.42*step(e,-.10)-.25*step(e,-.24);
	// blood: old and black at the rim, red and wet in the middle
	
	if(k!=14&&k!=13&&k!=12){float o=step(.32,w),i=step(.60,w);vec3 red=mix(vec3(.050,.014,.012),vec3(.150,.016,.012),i);if(k==8&&dead>.5){if(w>.5){a=vec3(.050,.010,.008)+a*vec3(.16,.035,.03);r=.34;}else if(w>.3)a*=vec3(.62,.44,.40);}
		else if(k==8){a=a*a*3.4*vec3(.60,.32,.30)+vec3(.012,.005,.005);a*=mix(vec3(1.),vec3(.62,.34,.32),o*(1.-i)*(1.-raw));r=mix(r,.38,.8);}else{a=mix(a,red+a*.10,o*.72);r=mix(r,.24,i*.9);m*=1.-o*.7;}}
	if(die>0.){float f=vn(tp*9.)*.62+s2*.30+s1*.08;if(f<die*1.1-.05)discard;if(f<die*1.1-.015){a=vec3(.55,.11,.02);g=1.1;}}
	{float hv=dot(a,vec3(.4,.4,.2));a=mix(a,vec3(.62,.30,.20)*(.25+hv*3.),hurt*.34);g+=hurt*.05;}      // struck: lit up from within, the wounds first
	if(marks>0||chief>0)body_marks(tp,l,s,k,a,b,r,m,g);
	vec3 n=dark_turn(l,b,normalize(NORMAL));if(k==14){g*=1.+angry*1.5;}
	vec3 wp=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
	vec3 vw=normalize(CAMERA_POSITION_WORLD-wp);float f=1.-max(dot(wn,vw),0.);
	float off_=smoothstep(4.,11.,length(VERTEX));          // far off the edge of light is broader: nobody is lost against the dark
	ALBEDO=d_put(dark_shade(wp,wn,vw,a,r,m,g,ao_*ao_*.55+ao_*.45)+vec3(.15,.27,.46)*d_step(pow(f,mix(4.,2.9,off_))*(.25+.75*max(wn.y,0.)),3.)*(.35+.65*ao)*rim*(1.+.3*off_)+a*vec3(.34,.31,.35)*off_*(.35+.65*ao));}
}
