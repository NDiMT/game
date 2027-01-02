// One light for everything (COUNTRY). Words that stay for all shaders: lit(place, normal, towards the eye, colour, through, ao, polish, code)  air(light, place)  put(light)  land(xz)
// What the globals mean: head of picture.gd. Loops and picture sizes are kept as they are: see TECH.md 2.1
global uniform sampler2D g_land:filter_linear,repeat_disable;    // height, 1 m a texel, half floats
global uniform sampler2D g_soil:filter_linear,repeat_disable;    // r share of Tallow Wood, g of the Clatter (the rest is Honeygrass), b how lush, a metres to the edge of a path (a*4-1.5, negative on it)
global uniform sampler2D g_shade:filter_nearest,repeat_disable;  // the sun's picture: depth in two bytes
global uniform sampler2D g_pool:filter_linear,repeat_disable;    // the light of all fires on the ground: way to it (rg), how much (b squared x 8)
global uniform vec3 g_sun;global uniform vec3 g_sunc;global uniform vec3 g_sunc2;global uniform vec3 g_sky;global uniform vec3 g_sky2;global uniform vec3 g_dn;global uniform vec3 g_fog;global uniform vec3 g_fog2;global uniform vec2 g_air;global uniform vec4 g_box;global uniform vec3 g_eye;
global uniform vec4 g_poolbox;                                   // middle x z, half its width (0 = no fire), height of the nearest fire
global uniform vec4 g_feet;                                      // the one who plays here, and how wide the grass gives way
global uniform float g_time;global uniform float g_night;global uniform float g_snow;global uniform float g_wet;global uniform float g_wind;global uniform float g_mind;global uniform float g_ripple;
const float SIDE=224.;const float HALF=112.;
float land(vec2 p){return textureLod(g_land,(p+HALF)/SIDE,0.).r;}
// 1 on the sun's side of the picture, 0 on the far side: three hues in one picture, warm to cool
float side(vec2 p){return smoothstep(-20.,19.,dot(p-g_box.xz,normalize(g_sun.xz+vec2(.0001))));}
vec3 in_sun(vec3 p){vec3 r=normalize(cross(-g_sun,vec3(0.,1.,0.))),u=cross(r,-g_sun),d=p-g_box.xyz;return vec3(dot(d,r)/g_box.w,dot(d,u)/g_box.w,dot(d,-g_sun)/120.+.5);}
#ifdef WEAK
float shade(vec3 p,vec3 n){vec3 q=in_sun(p+n*.12);vec2 a=textureLod(g_shade,q.xy*.5+.5,0.).rg;return max(smoothstep(-.0006,.0006,a.x+a.y/255.-q.z+.0028),step(.96,max(abs(q.x),abs(q.y))));}
#else
float shade(vec3 p,vec3 n){vec3 q=in_sun(p+n*.09);float m=max(abs(q.x),abs(q.y));if(m>.98)return 1.;vec2 t=(q.xy*.5+.5)*vec2(textureSize(g_shade,0))-.5,f=fract(t);ivec2 i=ivec2(floor(t));
	vec2 a=texelFetch(g_shade,i,0).rg,b=texelFetch(g_shade,i+ivec2(1,0),0).rg,c=texelFetch(g_shade,i+ivec2(0,1),0).rg,d=texelFetch(g_shade,i+ivec2(1,1),0).rg;const vec2 k=vec2(1.,1./255.);
	vec4 v=smoothstep(vec4(-.0006),vec4(.0006),vec4(dot(a,k),dot(b,k),dot(c,k),dot(d,k))-q.z+.0028);f=f*f*(3.-2.*f);return max(mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y),smoothstep(.90,.98,m));}
#endif
float mist(vec3 p){return 1.-exp(-max(distance(p,g_eye)-g_air.x,0.)*g_air.y);}
vec3 airc(vec2 p){return mix(g_fog2,g_fog,side(p));}
vec3 air(vec3 c,vec3 p){return mix(c,airc(p.xz),mist(p));}
#ifdef WEAK
// the same light in half the work, for phones that cannot do more (set_tier(2)): one look at the shadow, no gloss, no metal
vec3 lit(vec3 p,vec3 n,vec3 v,vec3 a,float th,float ao,float gl,float code){
	float e=side(p.xz),nl=dot(n,g_sun),w=.10+th*.45,s=shade(p,n),y=dot(a,vec3(.35,.5,.15)),back=max(dot(-v,g_sun)*.8+.2,0.),f=1.-max(dot(n,v),0.);vec3 S=mix(g_sunc2,g_sunc,e)*s,K=mix(g_sky2,g_sky,e);
	vec3 c=a*S*(max((nl+w)/(1.+w),0.)*(.75+.25*ao)+th*(.22+.9*back*back)*ao)+mix(a,vec3(y+.03),th*.15+g_night*.28)*mix(g_dn,K,n.y*.5+.5)*ao*1.3+S*f*f*f*(.12+.5*gl)+a*vec3(.08,.30,.48)*g_night*max(n.y*.55-n.z*.5,0.);
	if(g_poolbox.z>0.){vec3 q=textureLod(g_pool,(p.xz-g_poolbox.xy)/(g_poolbox.z*2.)+.5,0.).rgb;c+=a*vec3(1.05,.50,.20)*q.b*q.b*8.*clamp(.45+.6*dot(n,vec3(q.r*2.-1.,.25,q.g*2.-1.))+th*.3,0.,1.2);}return c;}
#else
// light of the fires at a place: rgb
vec3 pool(vec3 p,vec3 n,vec3 v,vec3 a,float th,float ao){
	vec3 q=textureLod(g_pool,(p.xz-g_poolbox.xy)/(g_poolbox.z*2.)+.5,0.).rgb;float i=q.b*q.b*8.;if(i<.004)return vec3(0.);vec2 d=q.rg*2.-1.;float l=min(length(d),.985),far=.75*l/sqrt(1.-l*l),y=p.y-g_poolbox.w-.75;
	vec3 t=normalize(vec3(d/max(l,.01)*far,-y));i*=(1.+far*far*.16)/(1.+(far*far+y*y)*.16);float k=dot(n,t);vec3 f=mix(vec3(1.,.28,.22),vec3(1.05,.54,.20),smoothstep(.25,2.4,i));
	return a*f*i*(clamp((k+.42+th*.3)/(1.05+th*.3),0.,1.15)+th*.45*pow(max(dot(-v,t),0.),2.))*mix(.5,1.,ao)+vec3(1.,.45,.16)*i*.07*(1.-max(dot(n,v),0.))*smoothstep(-.1,.6,k);}
// n normal, v towards the eye, a colour, th lets light through, ao, gl polish, code 2 metal
vec3 lit(vec3 p,vec3 n,vec3 v,vec3 a,float th,float ao,float gl,float code){
	float e=side(p.xz),nl=dot(n,g_sun),nv=clamp(dot(n,v),0.,1.),fr=pow(1.-nv,3.),w=.10+th*.45,s=shade(p,n),y=dot(a,vec3(.35,.5,.15)),back=max(dot(-v,g_sun)*.8+.2,0.);vec3 S=mix(g_sunc2,g_sunc,e),K=mix(g_sky2,g_sky,e);
	vec3 sat=a*a/max(max(a.r,max(a.g,a.b)),.05),o=ao*vec3(.97,.94,1.);bool metal=code>1.5&&code<2.5;float dif=clamp((nl+w)/(1.+w),0.,1.)*(metal?.45:1.);
	vec3 c=a*S*dif*s*mix(.75,1.,ao);
	c+=mix(a,sat,.55)*S*th*(.26+1.15*back*back)*mix(.34,1.,s)*mix(.45,1.,ao);                            // through it: thin is bright and full of colour
	vec3 am=mix(g_dn,K,n.y*.5+.5);c+=mix(a,vec3(y+.03),th*.15+g_night*.28)*am*o*1.22;
	c+=a*K*nv*.20*ao;                                                                                        // what looks at us is not lost
	c+=S*s*fr*smoothstep(-.35,.45,nl)*(.14+.42*gl)*mix(.3,1.,ao);                                           // the line of light
	vec3 h=normalize(g_sun+v);c+=S*s*pow(max(dot(n,h),0.),mix(14.,150.,gl*gl))*gl*gl*mix(.25,1.25,gl)*(metal?a*2.4+.3:vec3(1.));
	if(metal){vec3 r=reflect(-v,n);c+=a*mix(g_dn*.5,mix(K,airc(p.xz)+S*.25,smoothstep(.75,.1,r.y)),smoothstep(-.25,.35,r.y))*1.6*(.35+.65*ao);}
	c+=mix(a,vec3(y),.3)*vec3(.08,.36,.58)*g_night*(pow(clamp(dot(n,vec3(.52,.55,-.65)),0.,1.),1.5)*.75+fr*.5)*ao; // the clear cold sky from behind: night has shape
	return g_poolbox.z>0.?c+pool(p,n,v,a,th,ao):c;}
#endif
vec3 put(vec3 c){return sqrt(c/(1.+c));}
