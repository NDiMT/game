shader_type canvas_item;
// what is brighter than paper: gathered at a quarter of the size (first), then blurred along one axis and along the other. far = how wide, in its own pixels: a share of the picture's width, whatever its size
uniform sampler2D src:filter_linear,repeat_disable;uniform vec2 dir=vec2(1.,0.);uniform float first=1.;uniform float far=16.;
vec3 g(vec2 u){vec3 c=textureLod(src,u,0.).rgb;c*=c;c/=max(1.-c,.01);float m=max(c.r,max(c.g,c.b));return min(c*max(m-.85,0.)/max(m,.01),vec3(6.))*.16;}
void fragment(){vec2 s=1./vec2(textureSize(src,0));vec3 c=vec3(0.);
	if(first>.5){for(int i=0;i<4;i++)c+=g(UV+s*(vec2(float(i&1),float(i>>1))*2.-1.));COLOR=vec4(sqrt(c*.25),1.);}
	else{float w=0.;for(float i=-10.;i<=10.;i++){float x=i*.24,k=exp(-x*x)+.35*exp(-x*x*9.);vec3 v=textureLod(src,UV+s*dir*i*far*.1,0.).rgb;c+=v*v*k;w+=k;}COLOR=vec4(sqrt(c/w),1.);}}
