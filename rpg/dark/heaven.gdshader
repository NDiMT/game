shader_type spatial;render_mode unshaded,cull_front;
// The sky over the places that lie outside: the stars that are left, the river of light that runs into the round place over the cathedral where there are none, and all round the horizon what lies far off.
// Three pictures of dark/sky (bake/stars.py, bake/vista.py), put here by dark/sky/sky.gd dress(). A direction r lies on the disc of the night at r.xz/(1+r.y); north is -z.
#include "res://dark/surface.gdshaderinc"
uniform sampler2D stars:filter_nearest,repeat_disable;           // 128 x 128 cells: where in its cell, how bright, how warm
uniform sampler2D dust:filter_linear,repeat_disable;
uniform sampler2D vista:filter_nearest,repeat_enable;            // the far country, alpha 0 = sky
uniform float dressed=0.;                                       // 0: only hills, 1: with the pictures
uniform float land=1.;                                          // the town and the cathedral in the picture (seen from the graveyard); 0 = only hills
uniform float storm=0.;                                         // 1 rain: clouds, no star
uniform vec4 hour=vec4(1.,0.,0.,1.);                            // the last light in the west, the first grey in the east, how far the lamps have burnt down, how clear the stars are
uniform float page=0.;                                          // 1: one reads in it (rpg/ui/sky.gd): the land sinks away
uniform vec3 moon=vec3(0.);                                     // not used any more; dark/rooms/view.gd still sets it
varying vec3 d;
float fb(vec2 p){return d_vn(p)*.5+d_vn(p*2.1+3.)*.27+d_vn(p*4.3+9.)*.15+d_vn(p*9.+1.)*.08;}
void vertex(){d=VERTEX;POSITION=PROJECTION_MATRIX*vec4(mat3(VIEW_MATRIX)*VERTEX,1.);}
void fragment(){vec3 r=normalize(d);float el=asin(clamp(r.y,-1.,1.))*57.2958,az=atan(r.x,-r.z),up=max(el,0.);float px=2./(abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y);
	vec3 o;
	if(storm>.5){vec2 q=r.xz/(max(r.y,0.)+.16);float w=d_time*.05,c=fb(q*.62+vec2(w,w*.4)),c2=fb(q*1.7+vec2(w*1.8,-w*.5)+c*1.3);
		o=mix(vec3(.036,.049,.062)+vec3(.022,.034,.052)*(1.-c2),vec3(.016,.026,.044),1.-smoothstep(.16,.60,c*.62+c2*.38));
		float fl=step(.985,d_h21(vec2(floor(d_time*.35),3.)))*step(.45,fract(d_time*7.3))*smoothstep(.35,.0,fract(d_time*.35));o+=vec3(.55,.70,.95)*fl*smoothstep(.45,.75,c);}
	else{float e=exp(-up*.055),aw=abs(mod(az+1.5+3.14159,6.28319)-3.14159),ae=abs(mod(az-1.5+3.14159,6.28319)-3.14159),we=exp(-aw*aw*.9),ea=exp(-ae*ae*.83);
		o=mix(vec3(.0078,.0092,.0330),vec3(.013,.033,.082),e);                                                                          // above nearly black, a cold blue towards the land
		o+=hour.x*(we*(vec3(1.30,.42,.09)*exp(-up*.26)*.85+vec3(.62,.17,.15)*exp(-up*.105)*.52+vec3(.11,.075,.19)*exp(-up*.042)*.60)+vec3(.014,.024,.052)*e);
		o+=hour.y*(ea*(vec3(.85,.55,.38)*exp(-up*.20)*.50+vec3(.30,.36,.46)*exp(-up*.060)*.55)+vec3(.05,.075,.11)*e);
		if(dressed>.5&&r.y>-.06){vec2 u=r.xz/(1.+r.y);float k=2./(1.+dot(u,u)),clear=hour.w*(1.-.65*hour.y)*smoothstep(-1.,9.,el)*(1.-.75*hour.x*we*exp(-up*.06));
			vec3 c=texture(dust,u/1.05*.5+.5).rgb;c*=c;o+=c/(1.02-c)*clear*mix(.85,.70,page);
			vec2 g=(u/1.05*.5+.5)*128.,b=floor(g-.5);
			for(int i=0;i<4;i++){vec2 q=b+vec2(float(i&1),float(i>>1));vec4 s=texelFetch(stars,ivec2(clamp(q,vec2(0.),vec2(127.))),0);if(s.b<.02)continue;
				float l=length(g-q-s.rg)/64.*1.05*k,m=s.b,big=smoothstep(.55,1.,m);float tw=1.-(.18+.30*exp(-up*.09))*(.5+.5*sin(d_time*(1.6+3.*fract(s.r*7.3))+s.g*40.));
				float fade=smoothstep(.62,.30,length(g-q-s.rg)),w=px*(.62+.55*big),core=clamp((w-l)/px+.5,0.,1.);
				vec3 h=mix(vec3(.56,.74,1.22),vec3(1.25,.80,.42),smoothstep(.25,.85,s.a));o+=h*tw*clear*(core*(m*m*3.2+.16)+big*fade*(.55*exp(-l/(px*1.5))+.10*exp(-l/(px*5.))));}}}
	if(dressed>.5){vec4 v=texture(vista,vec2(az/6.28319+.5,clamp((27.-el)/47.,.002,.997)));float a=v.a*step(el,27.);vec3 c=v.rgb*v.rgb;c=c/(1.02-c);float hot=smoothstep(.10,.5,c.r-c.b*1.6);
		if(land<.5&&abs(az)<.62){a=0.;}                                                                                                   // the town itself stands there
		c*=mix(1.,.62+.16*sin(d_time*1.3+floor(az*70.)*2.1)+.10*sin(d_time*3.7+floor(el*3.)),hot);c=mix(c*(.62+.38*hour.x)+vec3(.05,.07,.10)*hour.y*(1.-hot),c*(1.-.75*hour.z),hot);
		if(storm>.5){c=mix(c,vec3(.030,.042,.052),.7);}
		o=mix(o,c,a*(1.-page));}
	else{float h1=3.2+9.*d_vn(vec2(sin(az),cos(az))*2.3+4.)*d_vn(vec2(sin(az),cos(az))*1.1+9.);if(el<h1)o=mix(o,vec3(.018,.030,.050),.85);}
	if(page>0.)o=mix(o,o*smoothstep(-32.,14.,el),page);
	ALBEDO=d_put(o);}
