shader_type spatial;render_mode unshaded,cull_front;
// The sky over the places that lie outside (dark/rooms/grand.gd): night, torn clouds that travel, a moon or a storm, and all round the horizon what lies far off: hills, a dead town with its towers, a bare wood in the mist
#include "res://dark/surface.gdshaderinc"
uniform vec3 moon=vec3(24.,31.,1.6);                             // degrees right of -z, degrees up, size
uniform float storm=0.;                                         // 0 the moon stands in it, 1 rain
varying vec3 d;
float fb(vec2 p){return d_vn(p)*.5+d_vn(p*2.1+3.)*.27+d_vn(p*4.3+9.)*.15+d_vn(p*9.+1.)*.08;}
void vertex(){d=VERTEX;POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*VERTEX,1.);}
void fragment(){vec3 r=normalize(d);vec2 a=vec2(atan(r.x,-r.z),asin(r.y))*57.2958;a=(floor(a*11.)+.5)/11.;vec2 ar=a/57.2958;r=vec3(sin(ar.x)*cos(ar.y),sin(ar.y),-cos(ar.x)*cos(ar.y));vec2 rd=vec2(sin(ar.x),cos(ar.x));
	vec2 mm=moon.xy/57.2958;vec3 mv=vec3(sin(mm.x)*cos(mm.y),sin(mm.y),-cos(mm.x)*cos(mm.y));float l=acos(clamp(dot(r,mv),-1.,1.))*57.2958/moon.z;
	vec2 q=r.xz/(max(r.y,0.)+.16);float w=d_time*mix(.012,.05,storm);
	float c=fb(q*.62+vec2(w,w*.4)),c2=fb(q*1.7+vec2(w*1.8,-w*.5)+c*1.3),cl=smoothstep(mix(.36,.16,storm),mix(.72,.60,storm),c*.62+c2*.38);          // how thick the clouds are
	float glow=1.35*exp(-l*.075)+1.1*exp(-l*.26);
	vec3 sky=mix(vec3(.007,.014,.034),vec3(.026,.046,.085),exp(-max(a.y,0.)*.045))*(1.+.4*(1.-storm))+vec3(.34,.52,.80)*glow*.34*(1.-storm*.75);
	float st=d_h21(floor(a*2.2)+7.);if(st>.9955&&storm<.5&&fract(a.x*2.2)<.30&&fract(a.y*2.2)<.30)sky+=vec3(.5,.62,.8)*(st-.9955)*210.*(.6+.4*sin(d_time*2.+st*9000.));
	if(storm<.5&&l<2.05){vec2 u=(a-moon.xy)/moon.z*vec2(cos(ar.y),1.);float s=fb(u*.9+5.);float s2=fb(u*3.1+1.);sky=vec3(1.15,1.42,1.62)*mix(1.,.50,smoothstep(.44,.60,s))*mix(1.12,.86,s2)*(1.-.45*smoothstep(1.2,2.05,l));}
	vec3 lit=mix(vec3(.014,.022,.038),vec3(.036,.049,.062),storm)+vec3(.42,.60,.85)*glow*(1.12-cl)*(1.-storm*.6)+vec3(.022,.034,.052)*(1.-c2);        // clouds: dark in the middle, silver where the moon is behind their edge
	float fl=storm*step(.985,d_h21(vec2(floor(d_time*.35),3.)))*step(.45,fract(d_time*7.3))*smoothstep(.35,.0,fract(d_time*.35));lit+=vec3(.55,.70,.95)*fl*smoothstep(.45,.75,c);
	vec3 o=mix(sky,lit,cl*mix(.86,.97,storm));
	// the horizon, three times: each nearer, darker, sharper
	vec3 mist=mix(vec3(.038,.062,.105),vec3(.055,.072,.086),storm)*(1.+glow*1.2*(1.-storm));
	float h1=3.2+9.*d_vn(rd*2.3+4.)*d_vn(rd*1.1+9.)+1.2*d_vn(rd*17.);if(a.y<h1)o=mix(mist*.95,mist*.55,clamp(a.y/9.,0.,1.));
	float k=a.x*.5,id=floor(k),x=(fract(k)-.5)*2.,ho=d_h21(vec2(id,11.)),h2=2.2+2.8*d_vn(rd*5.+1.)+1.6*d_h21(vec2(floor(a.x*1.6),2.));                       // the town: roofs, and now and then a tower
	if(ho>.84){float tw=mix(.35,.75,d_h21(vec2(id,5.))),up=5.+3.5*d_h21(vec2(id,21.))+6.*step(.95,ho);if(abs(x)<tw)h2=max(h2,up+(tw-abs(x))*mix(1.,7.,step(.5,d_h21(vec2(id,8.))))+(fract(a.x*4.)<.5?.35:0.));}
	if(a.y<h2){o=mix(mist*.62,mist*.22,clamp(a.y/8.,0.,1.));if(ho>.84&&abs(x)<.12&&a.y>4.6&&a.y<5.7&&d_h21(vec2(id,31.))>.45)o=vec3(1.1,.48,.14)*(.7+.3*sin(d_time*1.7+id));}                // somebody has a light on
	float h3=1.4+1.5*d_vn(rd*9.+7.),t=a.x*.9,ti=floor(t),tx=(fract(t)-.5)/.9+(d_h21(vec2(ti,1.))-.5)*.4,th=4.+7.*d_h21(vec2(ti,2.));                               // bare trees
	float ay=a.y-h3*.5,lean=tx+sin(ay*.9+ti)*.10;if(ay<th*.55&&abs(lean)<.10*(1.-ay/th))h3=99.;for(int i=0;i<4;i++){float y0=th*(.22+.13*float(i)),sg=mod(float(i)+ti,2.)<1.?1.:-1.,e=lean*sg,y=ay-y0-e*1.5-e*e*.9;if(e>0.&&e<.62-.10*float(i)&&abs(y)<.13-.12*e)h3=99.;}
	if(a.y<h3&&d_h21(vec2(ti,6.))>.18||a.y<1.4)o=mist*mix(.42,.12,clamp(a.y/5.,0.,1.));
	ALBEDO=d_put(o*mix(1.55,1.35,storm));}
