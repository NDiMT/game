shader_type spatial;render_mode unshaded,cull_disabled;
#include "light.gdshaderinc"
// blades and leaves: lit at their corners. custom: hue, frost, kind (0 grass, 1 leaf), phase
varying vec3 c_;
void vertex(){vec4 k=INSTANCE_CUSTOM;vec3 o=MODEL_MATRIX[3].xyz;vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;float t=COLOR.a;float g=sin(g_time*.9+o.x*.23+o.z*.17)*.6+sin(g_time*2.3+o.x*.9+k.w*6.)*.4;
	w.x+=g*t*t*mix(.17,.10,k.z);w.z+=g*t*t*.08;vec3 L=normalize(g_lamp.xyz-w),v=normalize(w-g_eye);
	float s=shade1(mix(o+vec3(0.,.12,0.),w,k.z>.5?.8:.06));float j=COLOR.r;
	vec3 lo=vec3(.062,.088,.032),hi=mix(vec3(.150,.270,.075),vec3(.27,.26,.085),clamp(k.x*1.3-.15+j*.3,0.,1.));
	if(k.z>.5){lo=mix(vec3(.10,.11,.030),vec3(.20,.07,.030),k.x);hi=mix(vec3(.34,.30,.07),vec3(.52,.17,.05),clamp(k.x+j*.4-.2,0.,1.));}
	if(k.z<.9&&k.z>.5){lo=vec3(.026,.060,.046);hi=mix(vec3(.050,.190,.110),vec3(.19,.20,.07),clamp(k.x*.5+j*.5,0.,1.));}
	if(k.z<.5){float pa=textureLod(g_brush,o.xz*.043+.4,1.).b;hi=mix(hi,vec3(.095,.185,.085),smoothstep(.50,.66,pa)*.85);hi=mix(hi,vec3(.29,.135,.085),smoothstep(.44,.30,pa)*.26);lo*=.85;}
	lo=mix(lo,vec3(.018,.036,.095),k.y);hi=mix(hi,vec3(.10,.24,.46),k.y);vec3 a=mix(lo,hi,t);
	vec3 nn=normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);vec3 n=normalize(vec3(nn.x*.5,.8,nn.z*.5));if(k.z>.5)n=normalize(nn+vec3(0.,.5,0.));
	float ao=mix(mix(.62,1.,t),1.,step(.5,k.z)*.5);vec3 c=lit(w,n,a,(j-.5)*.35,ao,-1.,s);float d=length((g_lamp.xyz-w).xz);
	float th=pow(max(dot(v,L),0.),3.);c+=hi*vec3(1.5,.80,.27)*g_edge.w*t*t*.24*step(.6,j);c+=hi*zone(d)*th*s*t*.85*(1.-k.y*.7);c+=vec3(.35,.62,1.)*k.y*step(.82,j)*t*t*.55;if(k.z<.5)c*=mix(.48,1.,max(s,g_night));c=mix(c,c*vec3(.55,.95,1.25)*.85,g_night*.8);c+=vec3(.10,.42,.34)*g_night*t*t*step(.72,j)*.9*smoothstep(.56,.70,textureLod(g_brush,o.xz*.031+.7,1.).b);if(k.z<.5)c*=mix(1.,.62+.5*textureLod(g_brush,o.xz*.06,1.).b,g_night);if(k.z>.5)c+=vec3(1.5,.80,.27)*hi*g_edge.w*(k.z<.9?.25:k.x>.99?.5:1.)*smoothstep(.1,.7,dot(nn,g_edge.xyz))*.8;
	c_=air(c,w);VERTEX=(inverse(MODEL_MATRIX)*vec4(w,1.)).xyz;}
void fragment(){ALBEDO=put(c_);}
