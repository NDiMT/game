shader_type spatial;
// Whatever moves by itself: monsters, heroes, hands. Lit like the figures on SENTENCE's stage: a key light over the shoulder of the one who looks.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform float who=64.0;         // number of its outline, one per creature
uniform float hurt=0.0;         // 1 at the blow, fades
uniform float die=0.0;          // 0..1 falls apart
uniform float angry=0.0;        // 0..1 a wind-up: it brightens so that nobody can say it was not told
uniform float near=0.0;         // 1: held in the viewer's own hands
uniform float wob=0.0;          // softness of a body, metres
varying vec3 wp;varying vec3 wn;varying vec4 c;varying vec3 op;
void vertex(){c=CUSTOM0;op=VERTEX;
	if(wob>0.){float a=g_time*2.4+VERTEX.y*3.;VERTEX.x+=wob*sin(a)*VERTEX.y;VERTEX.z+=wob*.6*cos(a*.8)*VERTEX.y;}
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;
	if(near>.5){POSITION=PROJECTION_MATRIX*(MODELVIEW_MATRIX*vec4(VERTEX,1.));POSITION.z=mix(POSITION.z,POSITION.w,.92);}}   // hands never go into a wall
void fragment(){
	vec3 n=normalize(wn),rd=wp-CAMERA_POSITION_WORLD;float dist=length(rd);rd/=dist;
	float m=floor(c.x*16.+.02),ao=c.y,al=tone_of(m),v;
	if(die>0.&&vnoise(op*14.)<die*1.15-.08)discard;
	if(m==3.)v=1.25;else if(m==4.)v=0.;else{
		vec3 r=normalize(INV_VIEW_MATRIX[0].xyz),u=vec3(0.,1.,0.),f=normalize(-vec3(rd.x,0.,rd.z));
		vec3 L=normalize(-r*.62+u*.8+f*.75),L2=normalize(r*.8+u*.35-f*.5);
		vec2 l=lamps(wp+n*.02,n,rd,m>4.?14.:26.);
		float amb=clamp(.42+l.x*.6,.0,1.05);
		float dif=max(dot(n,L),0.)*mix(.55,1.,ao);
		float rim=pow(max(1.+dot(rd,n),0.),2.6)*max(dot(n,L2)*.6+.5,0.);
		v=al*(dif*1.05*amb+.2*(.5+.5*n.y)*ao*amb+.55*l.x*ao)+rim*.5*ao*amb;
		if(m==9.)v*=.75+.5*vnoise(op*vec3(60.,8.,60.));
		if(m>4.5||m==2.)v+=(m>4.5?1.1:.25)*(l.y*.8+amb*pow(max(dot(reflect(rd,n),L),0.),m>4.5?22.:36.));
		v+=angry*(.18+.5*rim);}
	v=mix(v,1.25,hurt*.6);
	v*=mix(fog(dist),1.,near);
	ALBEDO=put(v,near>.5?.3:dist,who/255.);}
