// STAND-IN of FRAME: one light for everything. What the globals mean is written in picture.gd. PICTURE makes the real one; the names of lit(), air(), put(), land() stay.
global uniform sampler2D g_land:filter_linear,repeat_disable;    // height, 1 m a texel, half floats
global uniform sampler2D g_soil:filter_linear,repeat_disable;    // weights of the lands r g b, path a
global uniform sampler2D g_shade:filter_nearest,repeat_disable;  // the sun's picture: depth in two bytes
global uniform sampler2D g_round:filter_nearest,repeat_enable;   // a row per fire: what stands nearest in each direction: distance, height of its head
global uniform vec3 g_sun;global uniform vec3 g_sunc;global uniform vec3 g_sky;global uniform vec3 g_dn;global uniform vec3 g_fog;global uniform vec2 g_air;global uniform vec4 g_box;global uniform vec3 g_eye;
global uniform vec4 g_fire0;global uniform vec4 g_fire1;global uniform vec4 g_fire2;global uniform vec4 g_fire3;
global uniform float g_time;global uniform float g_night;global uniform float g_snow;global uniform float g_wet;global uniform float g_wind;global uniform float g_mind;
const float SIDE=400.;const float HALF=200.;
float land(vec2 p){return textureLod(g_land,(p+HALF)/SIDE,0.).r;}
vec3 in_sun(vec3 p){vec3 r=normalize(cross(-g_sun,vec3(0.,1.,0.))),u=cross(r,-g_sun),d=p-g_box.xyz;return vec3(dot(d,r)/g_box.w,dot(d,u)/g_box.w,dot(d,-g_sun)/120.+.5);}
float shade(vec3 p,vec3 n){vec3 q=in_sun(p+n*.10);if(max(abs(q.x),abs(q.y))>.98)return 1.;vec2 t=(q.xy*vec2(.5,.5)+.5)*vec2(textureSize(g_shade,0))-.5,f=fract(t);ivec2 i=ivec2(floor(t));float v[4];
	for(int k=0,m=textureSize(g_shade,0).x>0?4:3;k<m;k++){vec2 c=texelFetch(g_shade,i+ivec2(k&1,k>>1),0).rg;v[k]=step(q.z-.003,c.r+c.g/255.);}
	return mix(mix(v[0],v[1],f.x),mix(v[2],v[3],f.x),f.y);}
float round_(vec3 d,float y0,float row){float l=length(d.xz),a=atan(d.z,d.x)/6.2831853+.5,s=0.;for(int i=-1,m=textureSize(g_round,0).x>0?2:3;i<m;i++){vec2 o=textureLod(g_round,vec2(a+float(i)*.004,(row+.5)/4.),0.).rg;float y=y0+d.y*(o.r/max(l,.01));s+=l<o.r+.3?1.:smoothstep(-.2,.2,y-o.g);}return s/3.;}
vec3 air(vec3 c,vec3 p){float z=distance(p,g_eye);return mix(c,g_fog,clamp(1.-exp(-max(z-g_air.x,0.)*g_air.y),0.,1.));}
// n normal, v towards the eye, a colour, th lets light through, ao, gl polish, code 2 metal
vec3 lit(vec3 p,vec3 n,vec3 v,vec3 a,float th,float ao,float gl,float code){
	float nl=dot(n,g_sun),nv=clamp(dot(n,v),0.,1.),fr=pow(1.-nv,3.),w=.10+th*.45,s=shade(p,n),dif=clamp((nl+w)/(1.+w),0.,1.),y=dot(a,vec3(.35,.5,.15));
	vec3 sat=a*a/max(max(a.r,max(a.g,a.b)),.05),aoc=pow(vec3(max(ao,.02)),vec3(1.1,1.25,.85));float back=max(dot(-v,g_sun),0.);
	vec3 c=a*g_sunc*dif*s*mix(.75,1.,ao);
	c+=mix(a,sat,.55)*g_sunc*th*(.34+1.1*back*back)*mix(.45,1.,s)*mix(.45,1.,ao);
	c+=mix(a,vec3(y+.03),th*.2+g_night*.25)*mix(g_dn,g_sky,n.y*.5+.5)*aoc*1.25;
	c+=g_sunc*s*fr*smoothstep(-.35,.45,nl)*(.16+.4*gl)*mix(.3,1.,ao);
	vec3 h=normalize(g_sun+v);float e=mix(14.,160.,gl*gl);c+=g_sunc*s*pow(max(dot(n,h),0.),e)*gl*gl*mix(.25,1.2,gl);
	c+=mix(a,vec3(y),.3)*vec3(.10,.36,.60)*g_night*(pow(clamp(dot(n,vec3(.52,.55,-.65)),0.,1.),1.5)*.8+fr*.45)*ao;
	vec4 F[4]=vec4[4](g_fire0,g_fire1,g_fire2,g_fire3);
	for(int i=0,m=textureSize(g_round,0).x>0?4:3;i<m;i++){if(F[i].w<=0.)continue;vec3 q=F[i].xyz-p;float z=dot(q,q),R=F[i].w;if(z>R*R*1.5)continue;
		float o=round_(-q,F[i].y,float(i))*smoothstep(1.5*R*R,R*R*.25,z);q*=inversesqrt(z+.0001);float k=dot(n,q);vec3 fc=mix(vec3(1.,.44,.14),vec3(.80,.22,.20),smoothstep(.1,.9,z/(R*R)));
		c+=a*fc*o*(2.5+R*.34)/(1.+z*6./(R*R)+z*z*12./(R*R*R*R))*(clamp((k+.3+th*.3)/(1.3+th*.3),0.,1.)+th*.5*pow(max(dot(-v,q),0.),2.))*mix(.5,1.,ao)+vec3(1.,.5,.18)*o*.25*fr*smoothstep(-.2,.5,k)/(1.+z*.5);}
	return c;}
vec3 put(vec3 c){return sqrt(c/(1.+c));}
