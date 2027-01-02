shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,depth_test_disabled,cull_front,shadows_disabled;
// Marks of magic that lie on the stone itself: a box is drawn, the depth of the picture says which stone is in it, so a mark goes down a step with the floor. It looks along -z.
// Danger is always the same: the stone goes black, its joints and cracks fill with embers from where the blow comes, and its border burns. What helps is gold or cold.
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform sampler2D dep:hint_depth_texture,filter_nearest,repeat_disable;
uniform int kind=0;uniform float k=0.;uniform float r=1.;uniform float a=1.;uniform vec2 mid=vec2(0.);uniform float seed=0.;
varying flat vec3 o;varying flat vec2 ax;
void vertex(){o=(MODEL_MATRIX*vec4(-mid.x,0.,-mid.y,1.)).xyz;ax=normalize(MODEL_MATRIX[0].xz);}
float cracks(vec2 g){vec2 c=floor(g);float d1=9.,d2=9.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 z=c+vec2(float(x),float(y));z+=.5+.45*(vec2(d_h21(z),d_h21(z+17.))*2.-1.);float d=distance(z,g);if(d<d1){d2=d1;d1=d;}else d2=min(d2,d);}return d2-d1;}
float glyph(vec2 g){vec2 c=floor(g),f=fract(g);if(f.x>.78||f.y>.94)return 0.;return step(.46,d_h21(floor(vec2(f.x*3.9,f.y*5.))+c*7.3));}
vec3 fire(float h){return d_heat(h,vec3(0.),vec3(.16,.018,.006),vec3(.50,.070,.012),vec3(1.25,.27,.032),vec3(2.6,.95,.13),vec3(4.6,2.6,.8),.20,.40,.62,.88,1.15,.10);}
void fragment(){ivec2 sz=textureSize(dep,0);float z=texelFetch(dep,ivec2(FRAGCOORD.xy),0).x;if(z<=0.)discard;vec2 uv=(floor(FRAGCOORD.xy)+.5)/vec2(sz);vec4 v=INV_PROJECTION_MATRIX*vec4(uv*2.-1.,z*2.-1.,1.);v/=v.w;vec3 w=(INV_VIEW_MATRIX*vec4(v.xyz,1.)).xyz;
	float y=w.y-o.y;vec3 nn=normalize(cross(dFdx(w),dFdy(w)));if(abs(y)>.62||(abs(y)>.07&&abs(nn.y)<.75))discard;
	float D=distance(w,CAMERA_POSITION_WORLD),px=D/274.,s=.0179*exp2(clamp(floor(log2(max(px/.0179,1.))+.4),0.,3.));vec2 W=w.xz,e=W-o.xz,q=vec2(dot(e,ax),dot(e,vec2(-ax.y,ax.x)));     // q: right, back
	float l=length(q),t=d_time,h=.5,far=max(.03,px*1.3);
	vec2 cw=W*(kind==1?2.:kind==3?3.1:kind==4?1.7:kind==13?2.6:2.3)+(kind==4||kind==13?seed:kind==1||kind==3?0.:3.);float ck=kind<5&&kind!=2||kind==10||kind==11||kind==13?cracks(cw):9.,jo=kind<2||kind==10||kind==11?d_flag(W).z:9.,hot=0.,hk=0.;      // cracks, joints and embers: asked for once, whichever mark it is
	float dan=0.,u=0.,in_=0.;                                   // danger: how far inside, metres; how far from where the blow comes, 0..1
	if(kind==0){in_=r-l;u=l/r;dan=1.;}else if(kind==10){float an=abs(atan(q.x,-q.y));in_=min(r-l,sin(clamp(1.-an,-1.5,1.5))*l);u=l/r;dan=1.;}else if(kind==11){in_=min(.8-abs(q.x),min(-q.y,r+q.y));u=-q.y/r;dan=1.;}
	if(dan>.5){if(in_<-.02)discard;float c=min(jo,ck*.21),wide=max(.017,px*.62),cr=smoothstep(wide*1.8,wide*.55,c);
		float beat=.5+.5*sin(t*(5.+15.*k*k)),edge=smoothstep(far*2.6+.05,far*.9,in_),front=smoothstep(.16/r+.03,0.,abs(u-k)),full=step(u,k);
		float go=k>.90?1.:0.,g=full*(.40+.16*k+.30*(d_vn(W*3.1-t*.6)-.5))+cr*mix(.30,.62,full)+front*.50;g=max(g,edge*(.78+.22*beat*k+.16*k));g+=go*(.03+.16*step(.5,fract(t*11.)));
		g+=(h-.5)*.16;g*=a;hot=g-.06;hk=.8-.3*smoothstep(1.,3.,1.6/max(D,.4));ALPHA=a*mix(.66,.84,full);}
	else if(kind==1){float e2=(l-k*r);if(l>r+.4||e2>.25||e2<-1.5)discard;float back=smoothstep(-1.4,-.05,e2)*step(e2,.0),c=min(jo,ck*.22),cr=smoothstep(max(.05,px),.012,c);float f=1.-smoothstep(.7,1.,k);     // a wave of the floor itself
		float g=smoothstep(far+.16,0.,abs(e2+.03))*1.25+back*(cr*.62+.12);g=min(g,.95);g=(g+(h-.5)*.14)*f*a;hot=g;hk=.75;ALPHA=a*f*max(back*.72,step(abs(e2),.2)*.8);}
	else if(kind==2){if(l>r)discard;float an=atan(q.x,-q.y),R=l/r,g=0.,lw=max(.030,px*.75);                       // the healing circle: written on the floor in gold, green where life comes up
		g=smoothstep(lw*1.7,lw*.6,abs(l-r+.07))*1.1;g=max(g,smoothstep(lw*1.4,lw*.5,abs(l-r+.44))*.85);vec2 gl=vec2(fract(an/6.2832+t*.006)*floor(r*6.2832/.24),(l-r+.37)/.24);if(gl.y>0.&&gl.y<1.)g=max(g,glyph(gl)*.95);
		float rr=r-.44,sr=9.;for(int i=0;i<7;i++){float b=float(i)*.8976*3.+t*.02;vec2 n=vec2(cos(b),sin(b));float dd=abs(dot(q,n)-rr*.2225),al=abs(dot(q,vec2(-n.y,n.x)));if(al<rr*.975)sr=min(sr,dd);}if(l<rr)g=max(g,smoothstep(lw*1.4,lw*.5,sr)*.75);
		g=max(g,smoothstep(lw*1.6,lw*.5,abs(l-r*.21))*.9);float fill=(.10+.10*d_vn(W*2.7+vec2(0.,t*.5)))*(1.-R*.4)+.16*smoothstep(.10,0.,abs(fract(R-t*.35)-.5)-.42)*0.;float end=1.-smoothstep(.93,1.,k)*.6;
		ALBEDO=d_put((vec3(.90,.52,.14)*g*g+vec3(.009,.032,.013)*(fill*2.2+3.2*max(0.,.7-abs(fract(l*.55-t*.45)*2.-1.))*.24))*a*end);ALPHA=a*(.62+.25*g)*end;}
	else if(kind==3){float n=d_vn(W*2.6+seed)*.6+d_vn(W*7.+seed)*.4,f=1.-l/r+(n-.5)*.42;if(f<0.)discard;float fl=d_vn(vec2(W.x*4.+seed,W.y*4.-t*.7))*.6+d_vn(W*9.+t*.4)*.4,c=smoothstep(.13,.02,ck);float die=1.-smoothstep(.72,1.,k);
		float g=(smoothstep(.42,.80,fl)*1.0+c*.75)*smoothstep(0.,.22,f)*die+smoothstep(.10,.0,abs(f-.05))*.55*die;g=(g+(h-.5)*.18)*a;hot=g;hk=.8;ALPHA=a*min(.86,f*4.)*(1.-smoothstep(.9,1.,k));}
	else if(kind==4){float an=atan(q.x,q.y),f=1.-l/r+.10*(d_vn(vec2(an*5.,seed))-.5)+.05*(d_vn(W*7.)-.5);if(f<0.)discard;float cc=ck,c=smoothstep(max(.055,px*1.2),.012,cc),n=d_vn(W*5.)*.5+d_vn(W*15.)*.5,rays=smoothstep(.10,.0,abs(fract(an/6.2832*11.+n*.12)-.5)*l*.5);float melt=1.-smoothstep(.8,1.,k);     // ice over the stone: plates, white cracks, frost at the border
		float g=.10+.30*n*1.15+c*.85+smoothstep(.14,.0,f)*.45*step(.35,n)+rays*.30*smoothstep(.2,.7,f);vec3 cc3=d_heat(g,vec3(.006,.022,.060),vec3(.016,.060,.135),vec3(.045,.135,.26),vec3(.13,.32,.52),vec3(.42,.80,1.05),vec3(.42,.80,1.05),.2,.38,.62,.95,2.,.09);ALBEDO=d_put(cc3*a*melt);ALPHA=a*melt*min(.80,f*5.);}
	else if(kind==5){if(l>r)discard;float g=smoothstep(far*1.6,far*.5,abs(l-r+.05))*step(.35,fract(atan(q.x,q.y)/6.2832*18.))*.7;g*=.5+.5*step(.4,d_vn(W*9.));ALBEDO=d_put((vec3(1.5,.86,.27)*g*(.75+.25*sin(t*3.))+vec3(.050,.030,.012)*(1.-l/r))*a);ALPHA=a*(g*.4+.34);}
	else if(kind==6){if(l>r)discard;float an=atan(q.x,-q.y),lw=max(.03,px*.8);float g=smoothstep(lw*1.8,lw*.6,abs(l-r+.07));g=max(g,smoothstep(lw*1.4,lw*.5,abs(l-r*.62))*step(.4,fract(an/6.2832*12.+t*.1))*.8);float s4=abs(fract(an/6.2832*4.)-.5)*l*1.5708*1.;g=max(g,smoothstep(lw*1.8,lw*.6,s4)*step(r*.62,l)*.9);g=max(g,smoothstep(.10,.03,abs(l-.12))*.8);     // where arrows will fall: cold and thin, a hunter's mark
		g*=smoothstep(.25,.62,d_vn(W*7.+3.)*.6+d_vn(W*19.)*.4);ALBEDO=d_put(vec3(.16,.40,.66)*g*a);ALPHA=a*(.30+.3*g);}
	else if(kind==7){float n=d_vn(W*2.+t*.15),f=1.-l/r+(n-.5)*.4;if(f<0.)discard;ALBEDO=vec3(.010,.012,.016);ALPHA=a*min(.42,f*2.);}
	else if(kind==8){if(l>r)discard;float an=atan(q.x,-q.y),g=smoothstep(.16,.0,abs(fract(an/6.2832*16.+t*.01)-.5)*l*.8)*smoothstep(.35,.6,l/r)*smoothstep(1.,.6,l/r)*.7+smoothstep(far*1.6,far*.5,abs(l-r*.34));g+=.10*(1.-l/r);ALBEDO=d_put(vec3(.17,.095,.028)*g*a);ALPHA=a*.25*(1.-l/r);}
	else if(kind==12){float e2=l-k*r;if(l>r||e2>.12)discard;float an=atan(q.x,q.y),n=d_vn(vec2(an*9.,seed)),f=1.-k;float g=smoothstep(far+.10,0.,abs(e2))*1.3+smoothstep(-.9*(.4+n),0.,e2)*step(e2,0.)*(.06+.42*step(.66,d_vn(vec2(an*26.,l*2.))));g*=f;ALBEDO=d_put(vec3(.32,.95,1.9)*g);ALPHA=f*step(e2,0.)*.55;}
	else if(kind==13){float an=atan(q.x,q.y),n=d_vn(vec2(an*3.+9.,seed)),f=1.-l/(r*(.75+.4*n));if(f<0.)discard;float jag=.55*(d_vn(vec2(l*3.5,seed+floor(an*1.4)))-.5)+.22*(d_vn(vec2(l*11.,seed))-.5),pie=an/6.2832*11.+jag,ray=abs(fract(pie)-.5)*l*.57;float own=.55+.45*d_h21(vec2(floor(pie),seed));ray+=step(own,l/r)*9.;float c=min(ray,ck*.19+smoothstep(.18,.42,l/r)*.4);float w2=mix(.050,.012,l/r);float in2=step(l/r,k*1.3),cr=smoothstep(max(w2*1.7,px),w2*.4,c);float cool=1.-smoothstep(.15,.85,k);     // the stone breaks: black cracks from the middle, hot for a moment
		float g=cr*(.92*cool)+(1.-l/r)*.28*cool*cool;hot=(g+(h-.5)*.15)*in2;hk=1.;ALPHA=in2*(1.-smoothstep(.8,1.,k))*max(cr*.92,.45*f);}
	else if(kind==14){float R=r*(.35+.65*k);if(l>r)discard;float f=1.-k,an=atan(q.x,q.y),g=smoothstep(far+.05,0.,abs(l-R))*1.1+step(l,R)*step(.75,d_vn(vec2(an*14.,l*5.-t*5.)))*.6*l/R;ALBEDO=d_put(vec3(.36,.34,.11)*g*f);ALPHA=0.;}
	else discard;
	if(hk>0.)ALBEDO=d_put(fire(hot)*hk);}
