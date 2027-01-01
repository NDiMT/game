shader_type canvas_item;
// the painting: four small brushes look round each point and the calmest wins (fine in the light, broad in the dark); glow, curve, grade, grain
uniform sampler2D src:filter_linear,repeat_disable;uniform sampler2D g1:filter_linear,repeat_disable;uniform sampler2D g2:filter_linear,repeat_disable;uniform float brush=1.;uniform float night=0.;uniform float expo=1.;uniform float grain=1.;
vec3 un(vec3 c){c*=c;return c/max(1.-c,.004);}
void fragment(){vec2 s=vec2(textureSize(src,0)),e=1./s,u=UV;vec3 m=textureLod(src,u,0.).rgb;
	float y0=dot(m,vec3(.3,.55,.15));float R=mix(1.5,.95,smoothstep(.25,.62,y0))*brush*max(s.x/1266.,.62);vec3 c=vec3(0.);float W=0.;
	for(int q=0;q<4;q++){vec2 d=vec2(float(q&1)*2.-1.,float(q>>1)*2.-1.)*R;vec3 a=textureLod(src,u+d*vec2(.35,.35)*e,0.).rgb,b=textureLod(src,u+d*vec2(1.5,.45)*e,0.).rgb,f=textureLod(src,u+d*vec2(.45,1.5)*e,0.).rgb,g=textureLod(src,u+d*vec2(1.35,1.35)*e,0.).rgb;
		vec3 mu=(a+b+f+g)*.25;vec3 v=abs(a-mu)+abs(b-mu)+abs(f-mu)+abs(g-mu);float w=1./(.0006+pow(dot(v,vec3(.33)),2.)*3.);w*=w;c+=mu*w;W+=w;}
	c/=W;if(brush<.01)c=m;c=mix(c,m,.18);c=un(c)*expo;
	vec3 gl=textureLod(g1,u,0.).rgb,gh=textureLod(g2,u,0.).rgb;c+=gl*gl*8.*.16+gh*gh*8.*.34;
	vec2 p=u*2.-1.;c*=1.-.20*pow(dot(p*vec2(.62,.80),p*vec2(.62,.80)),1.4);
	float l=dot(c,vec3(.3,.58,.12));c=mix(c,c*vec3(.82,1.00,1.22),smoothstep(.30,.0,l)*.6);vec3 tc=c*(1.+c*.14)/(c*.80+.64);float tl=l*(1.+l*.14)/(l*.80+.64);c=mix(tc,c/max(l,.001)*tl,.42);c=mix(c,vec3(dot(c,vec3(.3333))),smoothstep(.75,1.6,max(c.r,c.g))*.35);l=dot(c,vec3(.3,.58,.12));c=max(mix(vec3(l),c,1.16),0.);
	c=pow(clamp(c,0.,1.),vec3(.4545));c=mix(c,c*c*(3.-2.*c),.42);c=c*.975+vec3(.012,.016,.030)*(1.-c);
	ivec2 i=ivec2(FRAGCOORD.xy);float n=fract(52.9829189*fract(dot(vec2(i),vec2(.06711056,.00583715))))-.5;COLOR=vec4(c+n*.016*grain,1.);}
