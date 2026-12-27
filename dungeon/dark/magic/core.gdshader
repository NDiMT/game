shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_disabled,shadows_disabled;
// Something that burns and flies: a head and a tail that flies after it along +z. Few clean steps, a body that covers what is behind it, a thin corona that does not.
// kind 0 fire, 1 a needle of cold light, 2 a ball of it with things that go round it, 3 gold, 4 not used, 5 only the air behind something fast
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform int kind=0;uniform float r=.16;uniform float len=1.;uniform float a=1.;uniform float seed=0.;
varying vec2 q;varying flat float lu;varying flat float px;
void vertex(){vec3 h=MODEL_MATRIX[3].xyz,b=h+normalize(MODEL_MATRIX[2].xyz)*len;vec3 A=(VIEW_MATRIX*vec4(h,1.)).xyz,B=(VIEW_MATRIX*vec4(b,1.)).xyz,e=normalize(-A),d=B-A,u=d-e*dot(d,e);lu=length(u);u=lu>.02?u/lu:vec3(0.,1.,0.);u=normalize(u-e*dot(u,e));vec3 v=cross(e,u);float pad=r*3.2;px=-A.z*2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y);
	q=vec2(VERTEX.x*2.*pad,mix(-pad,lu+pad,VERTEX.y+.5));vec3 P=A+v*q.x+u*q.y+e*min(r,-A.z*.4);POSITION=PROJECTION_MATRIX*vec4(P,1.);if(A.z>-.15)POSITION=vec4(2.,2.,2.,1.);}
void fragment(){float s=max(px,.012);vec2 g=(floor(q/s)+.5)*s;float t=floor(d_time*18.)/18.+seed*5.,L=length(g),y=max(g.y,0.),k=clamp(y/max(lu,.001),0.,1.),w=r*pow(max(1.-k,.0),.75)*(kind==1?.62:kind==3?.6:.95);
	float n=d_vn(vec2(g.x/r*1.7+seed*9.,g.y/r*1.3-t*7.))*.6+d_vn(vec2(g.x/r*3.6,g.y/r*2.8-t*11.))*.4;float F=1.-L/r,G=lu>r*.5&&g.y>=0.&&k<.98?(1.-abs(g.x+(n-.5)*w*1.6*k)/max(w,.001))-k*.62:-9.;
	float f=max(F,G)+(n-.5)*(kind==0?.80:.35)*(.45+k);float co=max(0.,1.-L/(r*3.));co=floor(co*co*5.+d_h21(floor(q/s))*.55)/5.;vec3 c=vec3(0.),H;float al=0.;
	if(kind==0){H=vec3(2.6,.55,.07);if(f>.74){c=vec3(5.5,3.3,1.1);al=1.;}else if(f>.50){c=vec3(2.9,1.10,.16);al=1.;}else if(f>.26){c=vec3(1.35,.31,.035);al=1.;}else if(f>.04){c=vec3(.42,.065,.012);al=.95;}else if(f>-.20&&g.y>-r*.3){c=vec3(.025,.018,.016);al=.62;}}
	else if(kind==3){H=vec3(1.6,.95,.25);if(f>.60){c=vec3(5.,3.8,2.);al=1.;}else if(f>.32){c=vec3(2.6,1.4,.34);al=1.;}else if(f>.08){c=vec3(.95,.38,.06);al=.9;}}
	else{H=vec3(.12,.55,1.9);if(f>.68){c=vec3(2.8,4.,4.8);al=1.;}else if(f>.42){c=vec3(.55,1.55,3.2);al=1.;}else if(f>.18){c=vec3(.10,.46,1.55);al=1.;}else if(f>.02){c=vec3(.025,.13,.55);al=.9;}
		if(kind==2){for(int i=0;i<3;i++){float b=t*(6.+float(i))+float(i)*2.1;vec2 e=vec2(cos(b),sin(b)*.45);e=mat2(vec2(cos(float(i)*1.05),sin(float(i)*1.05)),vec2(-sin(float(i)*1.05),cos(float(i)*1.05)))*e*r*1.75;float dd=length(g-e);if(dd<max(r*.20,s*.8)){c=vec3(1.8,3.2,4.2);al=1.;}}float ri=abs(L-r*1.35);if(ri<s*.6&&fract(atan(g.x,g.y)*1.6+t*3.)<.55&&al<.5){c=vec3(.25,.9,2.4);al=1.;}}}
	if(kind==5){float w5=max(px*.55,r*(1.-k)),v5=g.y>0.&&k<.98?step(abs(g.x),w5)*(1.-k)*(.55+.45*step(.4,d_h21(vec2(floor(g.y*14.),floor(t*3.))))):0.;v5=floor(v5*4.+.6)/4.;if(v5<=0.)discard;ALBEDO=d_put(vec3(.20,.21,.22)*v5);ALPHA=0.;}else{
	c+=H*co*(1.-al)*.16;if(al<.01&&co<=0.)discard;ALBEDO=d_put(c)*a;ALPHA=al*a;}}
