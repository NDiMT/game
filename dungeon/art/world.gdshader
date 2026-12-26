shader_type spatial;
// Stone, wood and things: everything that does not breathe. CUSTOM0: material/16, occlusion, unused, unused. UV only for vaults (metres).
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float who=0.0;          // > 0: gets its own outline
uniform float lift=0.0;         // glow of something one can use
varying vec3 wp;varying vec3 wn;varying vec4 c;varying vec3 op;
void vertex(){c=CUSTOM0;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;op=VERTEX;}
void fragment(){
	vec3 n=normalize(wn),rd=wp-CAMERA_POSITION_WORLD;float dist=length(rd);rd/=dist;
	float m=floor(c.x*16.+.02),ao=c.y,al=tone_of(m),v;
	if(m==3.)v=1.25;else if(m==4.)v=0.;else{
		bool hi=m==2.||m==5.||m==6.;
		vec2 l=lamps(wp+n*.02,n,rd,hi?18.:0.,smoothstep(.5,.8,n.y));float s=l.x;
		// what is painted on: joints, stains, planks
		if(m==7.){bool z=abs(n.z)>abs(n.x);if(abs(n.y)<.75){vec2 b=brick(z?wp.xy+vec2(floor(wp.z/3.+.5)*3.7,0.):wp.zy+vec2(floor(wp.x/3.+.5)*5.3,0.),vec2(.72,.42),.03);
				s*=1.+b.x*.55-b.y*.72;s+=b.x*.03;}
			s*=.82+.36*vnoise(wp*vec3(1.3,2.1,1.3));s*=1.-.55*smoothstep(.55,.0,wp.y+.25*vnoise(wp*2.)-.1);}
		else if(m==8.){vec2 b=brick(wp.xz+vec2(.3,0.),vec2(.95,.8),.035);s*=1.+b.x*.36-b.y*.72;s*=.72+.5*vnoise(vec3(wp.xz*.9,3.));}
		else if(m==10.){vec2 b=brick(UV,vec2(.62,.36),.03);s*=1.+b.x*.5-b.y*.6;}
		else if(m==9.){float g=vnoise(op*vec3(26.,3.,26.));s*=.75+.5*g;al*=1.35;}
		ao=mix(.25,1.,ao);
		float me=max(dot(n,-rd),0.)/(1.+.09*dist*dist);v=(al+.06)*(s*1.15*ao+(.1+.2*me)*ao*(.6+.4*n.y));
		if(m>6.5||m<1.5)v=.86*(1.-exp(-1.75*v));                                // stone stays below the figures
		if(hi)v+=l.y*(m>4.?1.:.2);
		if(who>0.){float k=max(dot(n,normalize(CAMERA_POSITION_WORLD+vec3(0.,1.,0.)-wp)),0.);v+=al*k*(.16+lift*.35)*ao;}}
	v*=fog(dist);
	ALBEDO=put(v,dist,who/255.);}
