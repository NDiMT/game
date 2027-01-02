shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never,blend_mix;
// The floor of the Left Luggage: boards, tiles and carpet under water as thin as a mirror (what stands on it is drawn once more upside down below, this lies over it half clear), and round the rooms black water without an end.
// rooms: middle x z, half width, half depth (five rooms, four ways)      rip: rings, x z age strength      fire: x y z reach
#include "res://picture/light.gdshaderinc"
uniform vec4 rooms[9];uniform vec4 rip[10];uniform vec4 fire[4];
varying vec3 w;
float h1(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5453);}
float wob(vec2 p){return sin(p.x*1.7+g_time*.6+sin(p.y*1.1))*.5+sin(p.y*2.3-g_time*.5+p.x*.7)*.5;}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec2 p=w.xz;float d=1e3;int id=0;for(int i=0;i<9;i++){vec2 q=abs(p-rooms[i].xy)-rooms[i].zw;float e=length(max(q,0.))+min(max(q.x,q.y),0.);if(e<d){d=e;id=i;}}
	vec3 v=normalize(g_eye-w),n=vec3(0.,1.,0.);vec2 g=vec2(0.);float ring=0.;
	for(int i=0;i<10;i++){vec4 r=rip[i];if(r.w<=0.)continue;vec2 o=p-r.xy;float l=length(o),sp=r.w>=2.?7.:1.7,f=l-r.z*sp,wd=r.w>=2.?.9:.22,k=exp(-f*f/(wd*wd))*r.w*.22*smoothstep(r.w>=2.?3.4:1.7,.2,r.z)*smoothstep(.0,.25,l);g+=o/max(l,.05)*k*cos(f/wd*3.);ring+=k;}
	float still=wob(p*.9)*.012;n=normalize(vec3(-g.x+still,1.,-g.y+still*.7));
	bool in_=d<0.;vec3 a;float gl=.85,wet=1.,ao=1.;
	if(in_){vec2 q=p;ao=mix(.42,1.,smoothstep(0.,1.1,-d));
		if(id==3){vec2 t=floor(q/1.0);float c=mod(t.x+t.y,2.);vec2 f=abs(fract(q/1.0)-.5);a=mix(vec3(.10,.045,.14),vec3(.62,.50,.38),c)*(.82+.25*h1(t));a*=mix(.45,1.,smoothstep(.49,.465,max(f.x,f.y)));}
		else if(id==4){vec2 o=abs(q-rooms[4].xy);float b=max(o.x-rooms[4].z,o.y-rooms[4].w);a=mix(vec3(.34,.045,.07),vec3(.62,.34,.08),smoothstep(.04,.0,abs(b+.55)-.05));a*=.85+.2*h1(floor(q*14.));gl=.45;wet=.55;}
		else if(id==2){vec2 t=floor(q/.5);a=mix(vec3(.05,.17,.17),vec3(.09,.27,.23),h1(t));vec2 f=abs(fract(q/.5)-.5);a*=mix(.5,1.,smoothstep(.49,.45,max(f.x,f.y)));}
		else{bool z=id!=1;vec2 u=z?q:q.yx;float i=floor(u.y/.28),s=h1(vec2(i,2.))*3.,j=floor((u.x+s)/1.9);a=mix(vec3(.24,.085,.055),vec3(.46,.20,.10),h1(vec2(i,j)));a*=.86+.16*sin(u.x*9.+h1(vec2(j,i))*30.+sin(u.y*40.));vec2 f=vec2(abs(fract((u.x+s)/1.9)-.5),abs(fract(u.y/.28)-.5));a*=mix(.38,1.,min(smoothstep(.5,.493,f.x),smoothstep(.49,.44,f.y)));}
	}else{a=mix(vec3(.010,.050,.070),vec3(.018,.085,.10),.5+.5*wob(p*.35));ao=mix(.55,1.,smoothstep(0.,2.5,d));}
	float fr=pow(1.-clamp(dot(n,v),0.,1.),3.);vec3 c=lit(w,n,v,a,0.,ao,gl,1.);
	vec3 r=reflect(-v,n),sk=mix(g_fog,g_sky*1.3,smoothstep(.1,.9,r.y));c+=sk*(in_?.10:.16)*(.3+fr)*wet;c+=g_sky*clamp(ring,0.,1.)*(in_?.55:.35)*(.4+.6*dot(normalize(n.xz+1e-4),vec2(.5,-.86)));
	for(int i=0;i<4;i++){vec4 f=fire[i];if(f.w<=0.)continue;vec3 o=f.xyz-w;float l=length(o),k=max(dot(r,o/l),0.);c+=vec3(1.9,.78,.24)*(pow(k,90.)*1.5+pow(k,14.)*.13)*wet*smoothstep(f.w*2.2,f.w*.3,l);}
	float rim=in_?0.:smoothstep(.16,.0,d-.12);c=mix(c,vec3(.10,.05,.07),rim*.8);
	ALBEDO=put(air(c,w));ALPHA=in_?mix(.80,.50,clamp(fr*1.6+.25,0.,1.)*wet):mix(.86,.58,fr);if(rim>.5)ALPHA=1.;}
