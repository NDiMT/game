// one lamp that is the sun, one fire, a sky. Everything that is drawn asks here how it is lit.
global uniform sampler2D s_shade:filter_nearest,repeat_disable;       // distance to the nearest thing, seen from the lamp (or the fire, at night): a cylinder unrolled
global uniform sampler2DArray s_cloth:filter_linear_mipmap_anisotropic,repeat_enable;
global uniform vec4 s_lamp;        // place, strength
global uniform vec4 s_from;        // the picture's own lamp, w = which (0 the day, 1 the fire)
global uniform vec4 s_span;        // turn, half the angle, lowest and highest slope
global uniform vec4 s_fire;        // place, strength
global uniform vec4 s_edge;        // where the day is when it is gone: direction, strength
global uniform vec4 s_mood;        // x = how much day is in the air (0 night, 1 dusk, 2 noon), y fog from, z fog thickness, w sky light
global uniform vec3 s_eye;
global uniform float s_time;
const vec3 GOLD=vec3(1.,.69,.33),COPPER=vec3(.90,.33,.135),ROSE=vec3(.84,.27,.27),TEAL=vec3(.040,.150,.190),INDIGO=vec3(.034,.056,.170),MIST=vec3(.255,.42,.455);
vec4 picture(vec3 p){vec3 d=p-s_from.xyz;float r=length(d.xz),a=atan(d.x,d.z)+s_span.x;a-=6.2831853*floor(a/6.2831853+.5);return vec4(a/s_span.y,((d.y/max(r,.05))-s_span.z)/(s_span.w-s_span.z)*2.-1.,r/90.,r);}
float shade(vec3 p,float bias,float soft){vec4 q=picture(p);if(abs(q.x)>.99||abs(q.y)>.99)return 1.;vec2 s=vec2(textureSize(s_shade,0)),u=(q.xy*.5+.5)*s;float v=0.,z=(q.w-bias)/90.;
	for(int k=0,n=textureSize(s_shade,0).x>0?12:3;k<n;k++){float a=float(k)*2.39996,r=sqrt(float(k)+.5)*.2887*soft;vec2 g=u+vec2(cos(a),sin(a)*.75)*r;vec3 c=texelFetch(s_shade,ivec2(g),0).rgb;v+=step(z,c.r+c.g/255.+c.b/65025.);}
	return smoothstep(.04,.96,v/12.);}
vec3 day(float r){vec3 c=mix(mix(GOLD*2.7,COPPER*3.3,smoothstep(13.,22.,r)),ROSE*3.3,smoothstep(20.,27.,r))*(1.-smoothstep(28.,35.5,r));float n=clamp(s_mood.x-1.,0.,1.);return mix(c,vec3(1.,.86,.60)*2.35*(1.-smoothstep(28.,36.,r)),n*.80);}   // by day the lamp burns nearly white
vec3 around(float r,float up){                                         // light without a direction
	vec3 n=mix(INDIGO*1.0+vec3(.004,.014,.02),vec3(.040,.175,.235)*1.35,up)*s_mood.w;float k=min(s_mood.x,1.);
	vec3 d=mix(vec3(.19,.10,.095),mix(vec3(.265,.20,.255),vec3(.36,.50,.66),max(s_mood.x-1.,0.)),up),e=mix(vec3(.105,.050,.075),vec3(.150,.108,.205),up);
	return mix(n,mix(mix(d,e,smoothstep(14.,27.,r)),n,smoothstep(25.,35.,r)),k);}
vec3 air(vec3 v){                                                      // colour of far air and sky in a direction
	vec3 l=normalize(s_lamp.xyz-s_eye);float a=dot(normalize(v.xz+vec2(1e-4)),normalize(l.xz)),h=max(v.y,0.);float k=acos(clamp(a,-1.,1.));
	vec3 night=mix(MIST*.34,mix(vec3(.040,.105,.155),INDIGO*.62,smoothstep(.06,.42,h)),smoothstep(-.02,.17,h));night+=vec3(.95,.46,.16)*.55*exp(-pow(max(0.,1.-dot(normalize(v.xz),normalize(s_edge.xz))),1.)*5.)*exp(-h*7.)*(1.-min(s_mood.x,1.));
	vec3 warm=mix(vec3(1.10,.58,.26),vec3(.74,.235,.215),smoothstep(.08,.46,k));warm=mix(warm,mix(vec3(.62,.34,.25),vec3(.20,.115,.245),smoothstep(.05,.48,k)),smoothstep(.04,.34,h));
	vec3 du=mix(warm,night*1.25,smoothstep(.34,.98,k+h*.35));vec3 noon=mix(vec3(.72,.70,.56),vec3(.13,.36,.56),smoothstep(-.01,.25,h))+vec3(.55,.34,.12)*exp(-k*k*5.)*exp(-h*3.);
	return s_mood.x<1.?mix(night,du,s_mood.x):mix(du,noon,s_mood.x-1.);}
vec3 misty(vec3 c,vec3 p){vec3 d=p-s_eye;float z=length(d);vec3 v=d/z;float low=exp(-max(p.y+.4,0.)*.42);float f=1.-exp(-max(z-s_mood.y,0.)*s_mood.z*(.38+1.1*low));f=max(f,smoothstep(50.,78.,z));v.y=max(v.y,.0);return mix(c,air(v),clamp(f,0.,1.));}
struct Skin{vec3 a;vec3 n;float ao;float fuzz;float wrap;float shine;float thin;float bias;float soft;};
vec3 lit(vec3 p,Skin s){
	vec3 v=normalize(s_eye-p),L=s_lamp.xyz-p;float r=length(L.xz);vec3 l=normalize(L);float up=s.n.y*.5+.5,nv=clamp(dot(s.n,v),0.,1.),rim=pow(1.-nv,2.6);
	float sh=shade(p+s.n*.07,s.bias,s.soft),night=s_from.w;
	float dim=mix(1.,smoothstep(25.,35.,r),min(s_mood.x,1.));s.a=mix(s.a,dot(s.a,vec3(.35,.5,.15))*vec3(.55,1.05,1.32),.42*dim*(1.-night*smoothstep(40.,4.,dot(s_fire.xyz-p,s_fire.xyz-p))));       // at night the eye sees less colour
	vec3 c=s.a*around(r,up)*(.18+.82*s.ao);
	c+=s.a*pow(1.-nv,2.)*s.fuzz*around(r,.9)*.55*s.ao;
	if(s_lamp.w>.0){vec3 D=day(r)*s_lamp.w;float d=dot(s.n,l),k=clamp((d+s.wrap)/(1.+s.wrap),0.,1.),q=mix(sh,1.,night);
		vec3 edge=mix(vec3(1.),vec3(1.28,.80,.62),4.*q*(1.-q));                                // the rim of a shadow is warmer, as if light crept through cloth
		c+=s.a*D*edge*k*q*(.45+.55*s.ao);
		c+=(s.a*.95+.018)*D*q*rim*s.fuzz*(.25+1.15*clamp(dot(-v,l)*1.2,0.,1.))*s.ao*.62;
		c+=s.a*s.a*D*q*s.thin*clamp(-d+.2,0.,1.);
		if(s.shine>0.){vec3 h=normalize(l+v);float g=clamp(dot(s.n,h),0.,1.);c+=D*q*s.shine*(pow(g,90.)*1.6+pow(g,14.)*.22);}}
	if(s_edge.w>0.){float d=clamp(dot(s.n,s_edge.xyz),0.,1.);c+=(s.a*.8+.07)*vec3(1.12,.55,.14)*s_edge.w*(smoothstep(.15,.85,d)*pow(1.-nv,1.3)*4.2+.42*d*d)*(.3+.7*s.ao);}
	if(s.shine>0.){vec3 e=reflect(-v,s.n);c+=air(vec3(e.x,max(e.y,0.),e.z))*s.shine*(.05+.35*pow(1.-nv,4.))*s.ao*(e.y>0.?1.:.35);}
	vec3 F=s_fire.xyz-p;float q=dot(F,F);if(q<130.){vec3 f=normalize(F);float k=clamp((dot(s.n,f)+s.wrap)/(1.+s.wrap),0.,1.);float e=smoothstep(130.,40.,q)*s_fire.w*mix(1.,sh,night);vec3 C=mix(vec3(1.,.30,.065),vec3(1.,.50,.17),1./(1.+q*.3));float fa=7./(1.8+q);c+=s.a*C*(k*e+.16*smoothstep(130.,40.,q)*s_fire.w*night)*(.4+.6*s.ao)*fa;if(s.shine>0.)c+=C*pow(clamp(dot(s.n,normalize(f+v)),0.,1.),40.)*s.shine*e*7./(2.+q);}
	return c;}
vec3 bent(vec3 c){c=max(c,0.);return sqrt(c/(1.+c));}
vec3 wave(vec3 p,float w){float t=s_time;return vec3(sin(t*1.15+p.x*.35+p.z*.22)*.7+sin(t*2.7+p.x*1.3+p.y)*.3,sin(t*1.9+p.z*.8+p.x)*.18,cos(t*1.4+p.z*.4)*.4)*w*w*.22;}
const float TILE[8]={1.1,.44,.74,.9,1.5,.72,.85,.80};                  // one size of cloth for the whole world, in metres
