shader_type spatial;
// What lies on the floor: warnings, circles, ice, fire, waves. Adds light, never hides the stone. The plate looks along -z (UV.y grows towards +z).
render_mode unshaded,blend_add,depth_draw_never,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
uniform int kind=0;uniform float k=0.0;uniform float r=1.0;uniform float a=1.0;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float bone_ring(float l,float an,float R,float w,float n){float s=abs(fract(an/6.2832*n)-.5);return smoothstep(w,w*.4,abs(l-R)-(s>.36?w*.8:0.))*step(.06,s);}      // a ring of little bones
void fragment(){vec2 q=UV*2.-1.;float l=length(q),w=.075/r,t=g_time,an=atan(q.x,-q.y),v=0.;
	float rim=smoothstep(w*1.7,w*.7,abs(l-1.+w*1.8));
	if(kind==0){float bl=.55+.45*step(.5,fract(t*(3.+7.*k*k)));v=rim*bl+smoothstep(w*1.2,w*.4,abs(l-k))*1.2;                                         // it fills until it falls; hatched, so that nobody takes it for a lamp
		float h=step(.5,fract((q.x+q.y)*r*1.6-t*.9));v+=(l<k?.34+.3*h:.07+.1*h)*step(l,1.-w);}
	else if(kind==1){float e=l-k;v=(smoothstep(.13,.0,abs(e))*1.1+.35*step(e,0.)*smoothstep(.45,0.,-e)*step(.5,vnoise(vec3(q*r*3.,1.))))*(1.-k*k*k);}  // a wave that grows
	else if(kind==2){v=bone_ring(l,an+t*.1,1.-w*1.6,w*.62,floor(9.*r+.5))+.8*smoothstep(w,w*.4,abs(l-.70));                                                 // the healing circle: a ring of bones, a star, letters
		float s=9.;for(int i=0;i<5;i++){float b=float(i)*1.2566-t*.1;vec2 n=vec2(cos(b),sin(b));s=min(s,abs(dot(q,n)-.70*.309)+max(0.,abs(dot(q,vec2(-n.y,n.x)))-.70*.951)*3.);}v+=.7*smoothstep(w*.8,w*.3,s)*step(l,.71);
		vec2 g=vec2(an*4.4-t*.3,(l-.83)*13.);vec2 c=floor(g);v+=.75*step(.45,h21(floor(vec2(fract(g.x)*3.,(l-.76)*36.))+c.x*7.))*step(.76,l)*step(l,.88);v+=.10*step(l,1.);}
	else if(kind==3){float f=vnoise(vec3(q*r*2.2,t*1.3)),g=vnoise(vec3(q*r*5.,t*2.6+4.));float e=1.-smoothstep(.55,1.,l+.35*(f-.5));v=e*(.18+1.0*smoothstep(.5,.72,.6*f+.4*g));}   // burning ground
	else if(kind==4){float s=1.;vec2 g=q*r*1.5;vec2 c=floor(g);float d1=9.,d2=9.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=c+vec2(float(x),float(y));vec2 z=o+.5+.42*(vec2(h21(o),h21(o+17.))*2.-1.);float d=distance(z,g);if(d<d1){d2=d1;d1=d;}else d2=min(d2,d);}
		v=(smoothstep(.10,.02,d2-d1)*.8+.16+.12*h21(c))*(1.-smoothstep(.86,1.,l+.1*sin(an*13.)));}                                                   // ice with cracks
	else if(kind==5){v=.5*rim+.25*step(.8,fract(an/6.2832*16.))*step(.8,l)*step(l,1.);}
	else if(kind==6){v=rim*.7+.06*step(l,1.);float s=abs(fract(an/6.2832*4.)-.5);v+=.8*step(s,.035)*step(.86,l)*step(l,1.);v+=.5*smoothstep(w,w*.3,abs(l-.12));}         // a target
	else if(kind==7){v=(smoothstep(.12,.0,abs(l-k*.9))+.4*step(l,k*.9)*step(min(abs(q.x),abs(q.y)),.13)*step(max(abs(q.x),abs(q.y)),.6))*(1.-k);}
	else if(kind==8){v=rim*.35+.05*step(l,1.);}
	else if(kind==9){v=0.;}
	else if(kind==10){float e=abs(an);if(e>1.0)discard;v=(smoothstep(w*1.4,w*.5,abs(l-1.+w*1.6))+smoothstep(w*1.4,w*.5,(1.-e)*l))*(.55+.45*step(.5,fract(t*(3.+7.*k*k))));v+=(l<k?.4:.08)*(.7+.6*step(.5,fract(l*r*1.5-t)));}
	else{float x=abs(q.x)*r/.8;if(x>1.||q.y>0.)discard;v=smoothstep(.12,.05,1.-x)*(.55+.45*step(.5,fract(t*(3.+7.*k*k))));v+=(-q.y<k?.4:.08)*(.6+.8*step(.5,fract((-q.y*r+x*.5)*1.2-t*2.)));}
	if(l>1.02&&kind!=11)discard;float d=distance(wp,CAMERA_POSITION_WORLD);
	ALBEDO=to_linear(vec3(clamp(v*a*mix(fog(d),1.,.5),0.,1.)*.9,0.,0.));}
