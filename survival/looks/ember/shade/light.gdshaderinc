// The one light model. Light fills things, shadow gives them weight.
global uniform sampler2D g_ramp:filter_linear,repeat_disable;   // rows: lamp by distance, sky light, ground light, horizon by angle to the day, middle of the sky, top of the sky
global uniform sampler2D g_shade:filter_nearest,repeat_disable; // the lamp's picture: distance / 80 in two bytes, angle round the lamp across, steepness down
global uniform sampler2D g_round:filter_nearest,repeat_enable;  // what stands round the fire: distance, height
global uniform vec4 g_lamp;global uniform vec4 g_fire;global uniform vec4 g_edge;global uniform vec3 g_eye;global uniform vec3 g_side;global uniform vec4 g_air;global uniform float g_time;global uniform float g_night;
const float A0=.35,AW=2.05;
vec3 ramp(float u,float r){return textureLod(g_ramp,vec2(clamp(u,.002,.998),(r+.5)/6.),0.).rgb;}
vec3 from_lamp(vec3 p){vec3 d=p-g_lamp.xyz;float l=max(length(d.xz),.01);float a=(mod(atan(d.x,d.z)-A0+3.14159265,6.2831853)-3.14159265)/AW;return vec3(a*1.7/(1.+.7*abs(a)),(d.y/l+1.6)/1.7*2.-1.,length(d)/80.);}
float shade(vec3 p,vec3 n,out float gap){gap=0.;vec3 q=from_lamp(p);q=from_lamp(p+n*(.05+q.z*.22));if(max(abs(q.x),abs(q.y))>.985)return 1.;
	vec2 t=(q.xy*vec2(.5,.5)+.5)*vec2(textureSize(g_shade,0))-.5,f=fract(t);ivec2 i=ivec2(floor(t));
	vec4 x=vec4((1.-f.x)*(1.-f.x),2.+2.*f.x*(1.-f.x)+1.-2.*f.x*.5-1.,1.+2.*f.x*(1.-f.x)+f.x,f.x*f.x),y=vec4((1.-f.y)*(1.-f.y),2.+2.*f.y*(1.-f.y)-f.y,1.+2.*f.y*(1.-f.y)+f.y,f.y*f.y);float s=0.,w=0.;
	for(int k=0;k<16;k++){vec2 c=texelFetch(g_shade,i+ivec2((k&3)-1,(k>>2)-1),0).rg;float z=c.r+c.g/255.,m=x[k&3]*y[k>>2],o=q.z-.0022-z;w+=m;if(o>0.){m*=min(o*900.,1.);s+=m;gap+=m*o;}}
	gap=gap*80./max(s,.001);return 1.-s/w;}
float round_(vec3 p){vec3 d=p-g_fire.xyz;float l=length(d.xz),a=atan(d.z,d.x)/6.2831853+.5,s=0.;for(int i=-2;i<=2;i++){vec2 o=textureLod(g_round,vec2(a+float(i)*.0026,.5),0.).rg;float y=g_fire.y+d.y*(o.r/max(l,.01));s+=l<o.r+.3?1.:smoothstep(-.25,.20,y-o.g);}return s*.2;}
vec3 horizon(vec3 d){return ramp(acos(clamp(dot(normalize(d.xz),g_side.xz),-1.,1.))/3.14159265,3.);}
vec3 skylight(vec3 d){float u=acos(clamp(dot(normalize(d.xz+vec2(1e-4)),g_side.xz),-1.,1.))/3.14159265,h=max(d.y,0.);return mix(mix(ramp(u,3.),ramp(u,4.),smoothstep(0.,.26,h)),ramp(u,5.),smoothstep(.16,.85,h));}
vec3 air(vec3 c,vec3 p){vec3 d=p-g_eye;float l=length(d),f=1.-exp(-max(l-g_air.x,0.)*g_air.y);f=max(f,smoothstep(44.,62.,l)*.92);float m=g_air.z*smoothstep(g_air.w,0.,p.y)*smoothstep(13.,34.,l);return mix(c,horizon(d),clamp(f+m*(1.-f),0.,1.));}
// a colour, th lets light through 0..1, ao, gl polish, code 0 wax 1 ceramic 2 metal 3 frost, fill how much the light paints over the thing's own colour
vec3 lit(vec3 p,vec3 n,vec3 v,vec3 a,float th,float ao,float gl,float code,float fill,float wet){
	vec3 l=g_lamp.xyz-p;float d=length(l),pale=max(0.,.52-fill*.55)*smoothstep(.75,.70,wet);l/=d;if(fill>.55)fill*=mix(.60,1.1,smoothstep(14.,25.,d));vec3 C=ramp(d/48.,0.)*g_lamp.w,up=ramp(d/48.,1.),dn=ramp(d/48.,2.);C=mix(C,vec3(dot(C,vec3(.45,.40,.15)))*vec3(1.08,1.,.92),pale)*1.28;float gap=0.,s=1.;if(C.r+C.b>.004)s=shade(p,n,gap);
	bool metal=code>1.5&&code<2.5,ice=code>2.5;float nl=dot(n,l),nv=clamp(dot(n,v),0.,1.),fr=pow(1.-nv,3.),y=dot(a,vec3(.35,.5,.15));a=mix(a,y*vec3(.45,1.12,1.0),g_night*min(th*.9,.5));
	vec3 af=mix(a,vec3(y*(1.2+.45*wet)+.03),fill),aoc=pow(vec3(max(ao,.02)),vec3(1.15,1.3,.85));
	float w=.10+th*.45,dif=clamp((nl+w)/(1.+w),0.,1.);dif=mix(dif,sqrt(dif),clamp(wet,0.,1.));if(metal||ice)dif=max(nl,0.)*.55;
	vec3 c=af*C*dif*s*mix(.75,1.,ao);
	vec3 sat=a*a/max(max(a.r,max(a.g,a.b)),.05);float back=max(dot(-v,l),0.);                                                         // through it: thin is bright and full of colour
	c+=mix(a,sat,.55)*C*th*(.30+1.25*back*back)*exp(-gap*.32)*mix(.55,1.,s)*mix(.45,1.,ao)*2.1;
	c+=mix(a,vec3(y+.03),clamp(fill*.75+th*.25+g_night*.42+smoothstep(.70,.75,wet)*.34,0.,.85))*mix(dn,up,n.y*.5+.5)*aoc*(metal?.5:1.)*(1.+.35*step(.69,wet)*(1.-g_night));
	c+=a*mix(vec3(1.15,.88,.80),vec3(.55,.95,1.15),g_night*.8)*dot(mix(up,dn,.5),vec3(.33))*max(nv,0.)*1.15*(1.-max(fill,wet))*ao;                                                                                         // what looks at us is not lost
	c+=C*s*fr*smoothstep(-.35,.45,nl)*(.22+.55*gl)*mix(.3,1.,ao)*(metal?2.2:1.)*(ice?.25:1.)*(1.-fill);                                                                      // the line of light
	vec3 h=normalize(l+v);float e=mix(14.,190.,gl*gl);c+=C*s*pow(max(dot(n,h),0.),e)*smoothstep(0.,.1,nl)*gl*gl*mix(.25,1.5,gl)*(metal?1.8:1.);
	vec3 r=reflect(-v,n);if(ice)dn*=.3;vec3 env=(ice?vec3(.55,.75,1.1):vec3(1.))*(r.y>0.?skylight(r):mix(dn*.5,horizon(r),.35));c+=env*(metal?a*1.5*(.35+.65*ao):vec3(gl*(.03+.5*fr)*ao*ao*(1.-fill)));                     // what it mirrors
	c+=vec3(1.,.60,.20)*g_edge.w*1.5*pow(1.-nv,5.)*smoothstep(.10,.7,dot(n,g_edge.xyz))*(1.-.6*th)*mix(.25,1.,ao)*max(1.-1.36*wet,0.);                    // where the day is, at night
	c+=mix(a,vec3(y),.3)*vec3(.10,.42,.62)*g_night*(pow(clamp(dot(n,vec3(.52,.55,-.65)),0.,1.),1.5)*.9+fr*.5*(1.-fill))*ao;                     // the clear cold sky from behind, so that night has shape
	vec3 q=g_fire.xyz-p;float z=dot(q,q);if(g_fire.w>0.&&z<110.){float o=max(round_(p),1.-g_night);q*=inversesqrt(z);float i=g_fire.w/(1.+z*.42)*smoothstep(80.,8.,z)*o*(1.-.45*wet),k=dot(n,q);vec3 fc=mix(vec3(1.,.40,.12),vec3(.55,.16,.70),smoothstep(3.,26.,z));c+=a*fc*i*(clamp((k+.25+th*.3)/(1.25+th*.3),0.,1.)+th*.55*pow(max(dot(-v,q),0.),2.))*mix(.5,1.,ao);c+=vec3(1.,.5,.18)*i*(.25*fr*smoothstep(-.2,.5,k)+gl*gl*.8*pow(max(dot(n,normalize(q+v)),0.),e));}
	c+=sat*th*g_night*.13;                                                                                                            // afterglow
	if(ice){float k=pow(1.-nv,4.);c=mix(c,vec3(.030,.070,.20)*(.5+1.1*max(n.y,0.)+.6*ao),.62);c+=vec3(.16,.46,1.)*(th*th*1.3+k*.9)*mix(.35,1.,ao)*(.5+.25*g_night);vec3 g=floor(p*7.);float i=fract(sin(dot(g,vec3(12.99,78.23,37.72)))*43758.5);vec3 o=fract(p*7.)-.5;c+=vec3(.7,.95,1.)*step(.72,i)*smoothstep(.20,.0,length(o+.25*vec3(sin(i*50.),cos(i*70.),0.)))*(.25+pow(max(sin(i*90.+dot(v,vec3(9.,13.,7.))*3.),0.),4.))*3.2;}
	return c;}
vec3 put(vec3 c){return sqrt(c/(1.+c));}
