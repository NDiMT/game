shader_type spatial;render_mode unshaded,cull_disabled,depth_draw_never;
#include "light.gdshaderinc"
varying vec3 w_;uniform float noon=0.;
void vertex(){w_=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float dens(vec2 u){float w=textureLod(g_brush,u*.21,1.).b-.5;vec2 q=u+w*.9;float c=textureLod(g_brush,q*vec2(.10,.17)+vec2(g_time*.0011,0.),1.).b*.62+textureLod(g_brush,q*vec2(.27,.43)+.3,0.).b*.25+textureLod(g_brush,q*vec2(.55,.95),0.).r*.13;return c;}
void fragment(){vec3 d=normalize(w_-g_eye);float a=toward(d),y=max(d.y,0.);vec3 l=normalize(g_lamp.xyz-g_eye);float near=1.-smoothstep(.0,mix(.48,.75,noon),length((d-l)*vec3(1.,.75,1.)));
	// bare sky
	vec3 top=mix(vec3(.030,.070,.155),vec3(.040,.090,.205),g_night),mid=mix(vec3(.050,.150,.225),vec3(.085,.215,.335),g_night);
	vec3 c=mix(mid,top,smoothstep(.04,.42,y));vec3 w=mix(vec3(.95,.38,.12),vec3(.17,.060,.125),smoothstep(.01,.27,y));float k=smoothstep(.66,.985,a);c=mix(c,w,k*mix(.92,.30*(1.-smoothstep(0.,.25,y)),g_night));
	c=mix(c,mix(vec3(.95,.74,.40),vec3(.12,.36,.58),smoothstep(.02,.22,y+.14*(1.-a))),noon*.85);c=mix(mist(d),c,smoothstep(-.01,.14,y));
	// stars
	vec2 su=vec2(atan(d.x,-d.z),d.y)*46.;vec2 ci=floor(su);vec2 rr=fract(sin(vec2(dot(ci,vec2(127.1,311.7)),dot(ci,vec2(269.5,183.3))))*43758.5);float sd=length(fract(su)-.25-.5*rr);float br=fract(rr.x*37.7);float star=smoothstep(.055+.07*br*br,.0,sd)*step(.42,fract(rr.y*17.3))*(.45+2.6*br*br*br)*(.8+.2*sin(g_time*3.+br*40.));
	float dark=mix(1.-smoothstep(.30,.78,a),1.,g_night);c+=vec3(.75,.88,1.)*star*dark*smoothstep(.02,.16,y)*1.1;
	// torn clouds, lit from below by the lamp that walks under them
	vec2 u=d.xz/(y+.17)*1.15;float n=dens(u);vec2 to=normalize(g_lamp.xz-g_eye.xz)*.34;float n2=dens(u+to*mix(1.,.6,g_night)+vec2(.0,.10));
	float cv=smoothstep(.43,.55,n)*smoothstep(-.02,.07,y);float ed=clamp((n-n2)*7.+.35,0.,1.);float body=smoothstep(.50,.72,n);
	vec3 cd=mix(mix(vec3(.050,.085,.155),vec3(.120,.050,.095),k),vec3(.070,.125,.215),g_night),cl=mix(mix(vec3(.235,.335,.43),vec3(.78,.27,.15),smoothstep(.66,.97,a)),vec3(.165,.285,.40),g_night);
	cl=mix(cl,vec3(2.0,1.05,.34),near*near*(1.-g_night));cl=mix(cl,vec3(.60,.33,.20),g_night*smoothstep(.55,.98,a)*.8);vec3 cc=mix(cd,cl,clamp(ed*(1.15-.55*body)+(1.-body)*.28,0.,1.));
	cc=mix(cc,mix(vec3(.50,.42,.36),vec3(1.9,1.35,.72),clamp(ed+.1,0.,1.)),noon*.85);cc*=mix(1.,.50,smoothstep(.13,.34,y)*(1.-g_night)*(1.-noon));
	c=mix(c,cc,cv*.93);
	float z=400.;c+=vec3(1.,.55,.20)*halo(g_eye,d,60.,g_lamp.xyz,1.3)*.40*g_lamp.w*(1.-g_night);c+=vec3(1.,.40,.11)*halo(g_eye,d,30.,g_fire.xyz,.7)*.03*g_fire.w;ALBEDO=put(c);}
