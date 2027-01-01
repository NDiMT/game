// one sheet that stays with the train; what it shows moves by g_dist. Heights: way.gdshaderinc
#include "res://picture/light.gdshaderinc"
#include "res://picture/way.gdshaderinc"
uniform vec3 near_=vec3(.36,.50,.13);uniform vec3 far_=vec3(.66,.55,.16);uniform vec3 soil=vec3(.42,.27,.16);uniform vec3 rock=vec3(.20,.13,.17);uniform vec3 deep=vec3(.05,.24,.30);
uniform sampler2D noise:filter_linear_mipmap,repeat_enable;varying vec3 w;varying vec3 n;varying vec2 q;varying float fog;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;q=vec2(w.x+g_dist,w.z);vec2 e=vec2(.6,0.);w.y=way_h(q)-.02;n=normalize(vec3(way_h(q-e)-way_h(q+e),1.2,way_h(q-e.yx)-way_h(q+e.yx)));w=bend(w);fog=mist(w);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec3 z=texture(noise,q*.023).rgb,y=texture(noise,q.yx*.13+.37).rgb;float a=abs(q.y);vec3 m=normalize(n+vec3(z.g-.5,0.,y.g-.5)*.34);
	float p=(z.r*.8+z.b*.4)*6.,f=fract(p),u=fwidth(p)*1.3;f=mix(f*(1.-smoothstep(1.-u,1.,f)),.5,clamp(u*1.5-.2,0.,1.));
	vec3 c=mix(near_,far_,smoothstep(.42,.62,z.b+(y.r-.5)*.3))*(.80+.36*f)*(.88+.24*y.r);
	float row=smoothstep(.55,.75,sin(q.y*3.2+z.r*4.))*smoothstep(6.5,8.,a)*(1.-smoothstep(13.,15.,a));c=mix(c,c*vec3(.78,.74,.7),row*.5);              // drawn furrows beyond the lane
	float bed=smoothstep(2.25,1.75,a+(y.b-.5)*.9);c=mix(c,soil*(.78+.5*y.r)*(1.-.25*smoothstep(.5,.3,y.g)),bed);
	float st=smoothstep(.80,.55,n.y);c=mix(c,rock*(.7+.6*smoothstep(.3,.7,fract(w.y*1.1+z.g*1.5))),st);if(g_cut.z>0.)c=mix(c,rock*(.55+.5*f),smoothstep(g_cut.z-.5,g_cut.z-.1,w.y));
	vec3 v=normalize(g_eye-w),o=lit(w,m,v,c,.14*(1.-bed),1.,.10,1.);
	if(w.y<g_cut.z+1.5&&g_cut.z<0.){float t=g_time;vec3 b=deep*(g_sky+g_sunc*.4)+g_sunc*.5*smoothstep(.80,.95,sin(q.x*.9+sin(q.y*1.4+t)*1.3+t*.6)*sin(q.y*1.1-t*.9+sin(q.x*.7)));o=mix(b,o,smoothstep(g_cut.z+.2,g_cut.z+1.2,w.y));}
	ALBEDO=put(mix(o,airc(w.xz),fog));}
