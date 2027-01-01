// LAST LIGHT: one lamp that walks, a fire, a wide sky, mist. Everything in the world is lit by lit() and put behind air().
global uniform sampler2D g_brush:filter_linear_mipmap,repeat_enable;   // r long strokes, g short strokes, b soft noise, a cells
global uniform sampler2D g_shade:filter_nearest,repeat_disable;        // the lamp's picture: way to the nearest thing, by azimuth and slope
global uniform sampler2D g_round:filter_nearest,repeat_enable;         // round the fire: way and height of the nearest thing
global uniform vec4 g_lamp;global uniform vec4 g_fire;global uniform vec4 g_edge;global uniform vec3 g_eye;global uniform float g_time;global uniform float g_night;global uniform float g_az;
const float AZW=3.4;
vec3 put(vec3 c){c=max(c,0.);return sqrt(c/(1.+c));}   // light 0..many, kept bent in 8 bits until the last pass
vec2 polar(vec3 q){float r=max(length(q.xz),.01);q.y+=2.6*(1.-g_night);return vec2((atan(q.x,q.z)-g_az)/AZW,sqrt(clamp((-q.y/r+.05)/2.05,0.,1.)));}
float ign(vec2 p){return fract(52.9829189*fract(dot(p,vec2(.06711056,.00583715))));}
float far_(vec2 u){vec2 c=textureLod(g_shade,u,0.).rg;return (1.-(c.r+c.g/255.))*100.;}
// soft near its end, firm near its owner
float shade(vec3 p,vec2 px){vec3 q=p-g_lamp.xyz;float r=length(q.xz);vec2 u=polar(q);if(u.x<.004||u.x>.996||u.y<.01||u.y>.99)return 1.;
	float k=textureLod(g_brush,p.xz*.9+p.y*.37,0.).r*9.+ign(px)*.9,w=1.3*.55/r,s=(u.y*u.y)*2.05,n=0.,b=0.;
	for(int i=0;i<6;i++){float f=(float(i)+.5)/6.,a=k+float(i)*2.4;vec2 o=vec2(cos(a),sin(a))*sqrt(f)*w;float d=far_(vec2(u.x+o.x/AZW,sqrt(max(s+o.y,0.)/2.05)));if(d<r-.22){n+=1.;b+=d;}}
	if(n<.5)return 1.;b/=n;w=max(1.3*(1./b-1./r),.0016);float l=0.;
	for(int i=0;i<11;i++){float f=(float(i)+.5)/11.,a=k+float(i)*2.4;vec2 o=vec2(cos(a),sin(a))*sqrt(f)*w;l+=step(r-.20,far_(vec2(u.x+o.x/AZW,sqrt(max(s+o.y,0.)/2.05))));}
	return l/11.;}
float shade1(vec3 p){vec3 q=p-g_lamp.xyz;float r=length(q.xz);vec2 u=polar(q);if(u.x<.004||u.x>.996||u.y<.01||u.y>.99)return 1.;float l=0.;for(int i=0;i<4;i++)l+=step(r-.25,far_(u+vec2(float(i&1)-.5,float(i>>1)-.5)*.006));return l*.25;}
// the colour of day by the way to the lamp: gold, copper, rose, nothing
float noon_(){return smoothstep(1.05,1.15,g_lamp.w);}                                                  // the lamp stands near: real day
vec3 zone(float d){vec3 c=mix(vec3(2.5,1.50,.48),vec3(1.95,1.02,.25),smoothstep(5.,17.,d));c=mix(c,vec3(1.62,.60,.185),smoothstep(16.,23.5,d));c=mix(c,vec3(1.50,.47,.40),smoothstep(23.,29.,d));c=mix(c,vec3(1.95,1.62,1.02)*smoothstep(44.,0.,d)*1.35,noon_()*.72);return c*smoothstep(34.5,28.5,d)*g_lamp.w;}
float round_(vec3 p){vec3 d=p-g_fire.xyz;float l=length(d.xz);vec2 o=textureLod(g_round,vec2(atan(d.z,d.x)/6.2831853+.5,.5),0.).rg;if(l<o.r+.95)return 1.;float y=g_fire.y+d.y*(o.r/max(l,.01));return smoothstep(-.12,.16,y-o.g);}
vec3 sky_up(float k){return mix(mix(vec3(.085,.185,.30),vec3(.105,.075,.185),k),vec3(.13,.25,.42),g_night);}
// p place, n normal, a colour, st stroke -.5...5, ao, gloss 0..1, s light of the lamp that arrives
vec3 lit(vec3 p,vec3 n,vec3 a,float st,float ao,float gl,float s){
	vec3 q=g_lamp.xyz-p;float d=length(q.xz)+st*3.2+.42*max(p.x-1.5,0.)*smoothstep(-16.,-4.,p.z);vec3 L=normalize(q),v=normalize(g_eye-p);vec3 z=zone(d);float k=smoothstep(36.,20.,d)*g_lamp.w;
	float nl=smoothstep(-.10,.72,dot(n,L)+st*.30),hem=s*(1.-s)*4.;
	vec3 c=a*z*(nl*s)+a*z*vec3(1.3,.55,.30)*hem*nl*.42;                                                    // the thin burning edge of a shadow
	float y=dot(a,vec3(.3,.55,.15));vec3 w=mix(a,vec3(y),.25+.3*g_night);
	vec3 up=sky_up(k),dn=mix(vec3(.06,.09,.15),vec3(.13,.055,.085),k)*mix(1.,.8,g_night);
	c+=w*mix(dn,up,smoothstep(-.9,.9,n.y+st*.5))*ao*1.30;
	c+=w*mix(vec3(.10,.15,.24),vec3(.165,.115,.165),k)*max(dot(n,normalize(v+vec3(.35,.05,0.))),0.)*ao*mix(1.,.45,max(n.y,0.));
	c+=w*vec3(.055,.010,.075)*k*(1.-s)*max(n.y,0.);                                                          // shade is wine, never grey
	c*=1.-.34*k*(1.-s)*(1.-g_night)*smoothstep(.1,.7,n.y);
	vec3 f=g_fire.xyz-p;float g=dot(f,f);if(g<90.){vec3 F=f/sqrt(g);float fl=g_fire.w*(.22+.78*smoothstep(-.15,.75,dot(n,F)+st*.3))/(1.+g*mix(.30,.17,g_night))*smoothstep(90.,25.,g);c+=a*vec3(2.9,1.13,.30)*fl*mix(.35,1.,ao)*round_(p);}
	float e=1.-max(dot(n,v),0.);
	if(gl<0.)return c;
	c+=(.22+a)*z*pow(e,3.)*smoothstep(-.35,.5,dot(n,L))*(.15+.85*s)*.55;                                    // edge of light from behind
	c+=(.25+a)*vec3(1.5,.80,.27)*smoothstep(.42,.80,e)*smoothstep(.05,.55,dot(n,g_edge.xyz))*smoothstep(.95,.55,n.y)*g_edge.w;      // the side where the day is
	if(gl>.02){vec3 h=normalize(L+v);float m=pow(max(dot(n,h),0.),mix(8.,60.,gl));c+=z*s*m*gl*1.6;vec3 rf=reflect(-v,n);c+=up*gl*.55*smoothstep(-.2,.9,rf.y)*(.25+.75*e*e);h=normalize(f+v*.0);if(g<60.)c+=vec3(2.9,1.13,.30)*g_fire.w*pow(max(dot(n,normalize(h+v)),0.),mix(8.,40.,gl))*gl/(1.+g*.3);}
	return c;}
// ---- air
float toward(vec3 d){return dot(normalize(d.xz+1e-5),normalize(g_lamp.xz-g_eye.xz));}                      // 1 = where the lamp is
vec3 mist(vec3 d){float a=toward(d);vec3 day=mix(vec3(.060,.120,.175),vec3(.235,.095,.120),smoothstep(.62,.93,a));day=mix(day,vec3(.92,.38,.090),smoothstep(.84,1.,a));day=mix(day,mix(vec3(.17,.30,.36),vec3(.62,.52,.30),smoothstep(.70,1.,a)),noon_()*.85);
	vec3 nig=mix(vec3(.070,.140,.215),vec3(.25,.14,.12),smoothstep(.55,1.,a)*.55);return mix(day,nig,g_night);}
float halo(vec3 eye,vec3 v,float z,vec3 src,float soft){vec3 o=src-eye;float b=dot(o,v),h=sqrt(max(dot(o,o)-b*b,0.)+soft*soft);return (atan((z-b)/h)+atan(b/h))/h;}
vec3 air(vec3 c,vec3 p){vec3 v=p-g_eye;float z=length(v);v/=z;float lo=exp(-max(p.y,0.)*.38);float m=1.-exp(-max(z-13.,0.)*(.0025+.021*lo));
	c=mix(c,mist(v),m);c+=vec3(1.,.52,.17)*halo(g_eye,v,z,g_lamp.xyz,1.3)*.10*g_lamp.w*(1.-g_night);c+=vec3(1.,.40,.11)*halo(g_eye,v,z,g_fire.xyz,.7)*.030*g_fire.w*(1.+g_night);return c;}
