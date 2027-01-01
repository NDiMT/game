shader_type spatial;render_mode unshaded,cull_disabled,blend_add,depth_draw_never;
// what is made of nothing but light (added to the picture). Instance colour; custom x: 0 a bubble 1 a beam that goes up (foot at its place, x wide, y long) 2 the shining ceiling seen from below 3 a round light that lies on the land, with the lines of a fingertip 4 a ring that runs over the land; y how strong; z its own number or how far (0..1)
#include "res://picture/light.gdshaderinc"
varying vec3 w;varying vec3 n;varying vec3 c;varying vec2 u;varying vec3 k;
void vertex(){k=INSTANCE_CUSTOM.xyz;c=COLOR.rgb;u=VERTEX.xz;vec3 o=MODEL_MATRIX[3].xyz;w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;n=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
	if(k.x<.5){w+=n*(.05*sin(g_time*2.1+VERTEX.y*5.)+.04*sin(g_time*3.3+VERTEX.x*7.))*length(MODEL_MATRIX[0].xyz);}
	else if(k.x<1.5){vec3 a=normalize(cross(vec3(0.,1.,0.),g_eye-o));w=o+a*VERTEX.x*length(MODEL_MATRIX[0].xyz)*(.35+.65*(VERTEX.z+.5))+vec3(0.,(VERTEX.z+.5)*length(MODEL_MATRIX[1].xyz),0.);}
	else if(k.x>2.5){w.y=land(w.xz)+(k.x>3.5?.22:.08);}
	POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 v=normalize(g_eye-w);float r=length(u)*2.;vec3 o;
	if(k.x<.5){float f=pow(1.-abs(dot(normalize(n),v)),2.6);vec3 i=.55+.45*cos(vec3(0.,2.1,4.2)+f*5.+n.y*3.+g_time*.7);vec3 h=normalize(v+vec3(-.45,.85,.35));o=c*(f*.9*mix(vec3(1.),i,.6)+.05)+vec3(.9,1.,1.)*pow(max(dot(normalize(n),h),0.),60.)*.9;}
	else if(k.x<1.5){float a=1.-abs(u.x)*2.,y=u.y+.5;o=c*(pow(max(a,0.),2.2)*.55+pow(max(a,0.),14.)*.7)*mix(1.,.55,y)*(.9+.1*sin(y*40.-g_time*3.))*smoothstep(0.,.02,y);}
	else if(k.x<2.5){vec2 p=w.xz*.16;vec2 a=p+vec2(sin(p.y*1.7+g_time*.5),cos(p.x*1.5-g_time*.42))*.6;float b=abs(sin(a.x*1.3+.7*sin(a.y*1.3+g_time*.36))),l=abs(sin(a.y*1.5+.8*sin(a.x*1.1-g_time*.3)));float q=pow(1.-min(b,l),7.)*.8+pow(1.-b*l,18.)*.5+.10;o=c*q*pow(max(1.-r,0.),.8)+vec3(1.,.62,.28)*k.z*exp(-r*r*240.)*1.1+vec3(1.,.42,.16)*k.z*exp(-r*r*36.)*.30*(.55+q);}
	else if(k.x<3.5){float a=smoothstep(1.,.15,r),q=.5+.5*sin(length(u*vec2(1.,.72)+vec2(0.,.11)+.02*sin(u.yx*17.+k.z*6.))*95.);o=c*a*(.34+.66*q)*(.9+.1*sin(g_time*2.+k.z*9.));}
	else{float d=(r-k.z)/.10;o=c*exp(-d*d)*smoothstep(0.,.3,k.z)*.45*(1.-k.z)*(.7+.3*sin(atan(u.x,u.y)*9.+g_time*3.));}
	ALBEDO=o*k.y;}
