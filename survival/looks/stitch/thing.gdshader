shader_type spatial;
render_mode unshaded,cull_disabled;
#include "inc.gdshaderinc"
// everything that is solid: eight skins by number. CUSTOM0 = skin, fuzz, wind, own light. INSTANCE_CUSTOM = frost, -, -, kind (1 = tuft: its colour comes with the copy)
varying vec3 pw;varying vec3 nw;varying flat float skin;varying vec3 x;varying flat vec4 own;
void vertex(){vec4 w=MODEL_MATRIX*vec4(VERTEX,1.);w.xyz+=wave(w.xyz,CUSTOM0.z*(INSTANCE_CUSTOM.w>.5?1.25:1.));pw=w.xyz;nw=mat3(MODEL_MATRIX)*NORMAL;skin=CUSTOM0.x*15.;x=CUSTOM0.yzw;own=INSTANCE_CUSTOM;POSITION=PROJECTION_MATRIX*VIEW_MATRIX*w;}
void fragment(){int m=int(skin+.5);vec3 g=COLOR.rgb;g=g*g*(g*.305+.695);vec2 u=UV/TILE[m];vec4 t=texture(s_cloth,vec3(u,float(m)));
	vec3 n=normalize(nw),dx=dFdx(pw),dy=dFdy(pw),fn=cross(dx,dy);if(own.w<.5&&dot(fn,s_eye-pw)*dot(fn,n)<0.)n=-n;vec2 a=dFdx(UV),b=dFdy(UV);float e=a.x*b.y-b.x*a.y;vec2 k=(t.rg*2.-1.)*(own.w>.5?.0:1.);
	if(abs(e)>1e-12){vec3 T=(dx*b.y-dy*a.y)/e,B=(dy*a.x-dx*b.x)/e;n=normalize(n+(normalize(T)*k.x+normalize(B)*k.y)*(m==4?.30:1.));}
	float v=t.b*2.;vec3 c=g*(own.w>.5?1.:mix(1.,v,m==0?.75:1.));
	if(m==2)c=mix(c,c*vec3(.50,.55,.66),t.a*.85);else if(m==4)c=mix(c,vec3(.25,.085,.03),t.a*.5);else if(m==3)c*=mix(vec3(1.),vec3(.7,.6,.5),t.a);
	Skin s;s.ao=COLOR.a;s.fuzz=x.x*(m==4||m==3?.2:own.w>.5?.45:1.);s.wrap=m==4||m==3?.08:.42;s.shine=m==4?.85:m==3?.22:0.;s.thin=own.w>.5?1.0:m==6?.45:.12;s.bias=.30;s.soft=2.4;
	if(own.x>0.){float f=smoothstep(.05,-.32,dot(n,normalize(vec3(-.93,.25,-.28)))+.3*(v-1.)+.25*sin(pw.y*2.1+pw.x*1.7));vec2 q=pw.xy*9.+pw.z*7.;vec2 i=floor(q);float h=fract(sin(dot(i,vec2(12.9,78.2)))*43758.5),b2=smoothstep(.34,.08,length(fract(q)-.5-.25*vec2(sin(h*40.),cos(h*70.))))*step(.80,h);
		c=mix(mix(c,vec3(dot(c,vec3(.33)))*1.25+.06,.35),vec3(.016,.026,.070)*(.6+.6*v),f*own.x);s.shine=mix(s.shine,.55,f);c+=vec3(.50,.76,.92)*b2*f*(.25+.75*fract(h*17.+s_time*.07));s.fuzz=mix(s.fuzz,.35,f);}
	s.a=c;s.n=n;vec3 o=lit(pw,s);o=mix(o,vec3(0.),step(.05,x.z)*own.x)+(own.x>0.&&x.z>.05?g:c)*x.z*(own.w>.5?5.*(1.-min(s_mood.x,1.)):4.5);ALBEDO=bent(mix(misty(o,pw),o,own.y));}
