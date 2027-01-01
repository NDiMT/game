shader_type canvas_item;
uniform sampler2D src:filter_linear;uniform sampler2D glow:filter_linear;uniform float expo=1.;uniform vec3 tint=vec3(1.);uniform float sat=1.;
vec3 s(vec2 u){return texture(src,u).rgb;}
float l(vec3 c){return dot(c,vec3(.35,.5,.15));}
void fragment(){vec2 p=1./vec2(textureSize(src,0)),u=UV;vec3 m=s(u),a=s(u+p*vec2(-1.,-1.)),b=s(u+p*vec2(1.,-1.)),c=s(u+p*vec2(-1.,1.)),d=s(u+p);                       // soft edges: the usual quick way
	float A=l(a),B=l(b),C=l(c),D=l(d),M=l(m),lo=min(M,min(min(A,B),min(C,D))),hi=max(M,max(max(A,B),max(C,D)));vec2 e=vec2(-((A+B)-(C+D)),(A+C)-(B+D));e*=1./(min(abs(e.x),abs(e.y))+max((A+B+C+D)*.03,.008));e=clamp(e,-6.,6.)*p;
	vec3 r=.5*(s(u+e*(1./3.-.5))+s(u+e*(2./3.-.5))),q=r*.5+.25*(s(u-e*.5)+s(u+e*.5));float Q=l(q);if(hi-lo>.03)m=(Q<lo||Q>hi)?r:q;
	vec3 x=m*m;x=x/max(1.-x,vec3(.01));vec3 g=texture(glow,u).rgb;x+=g*g*8.*.20;x*=expo*tint;vec2 v=u-.5;x*=1.-dot(v*vec2(.8,1.),v)*.55;
	x=x*(2.3*x+.16)/(x*(2.25*x+.72)+.17);x=clamp(x,0.,1.);float y=dot(x,vec3(.3,.55,.15));x=clamp(mix(vec3(y),x,1.+(sat-1.)*(1.-y)),0.,1.);COLOR=vec4(pow(x,vec3(1./2.2)),1.);}
