shader_type canvas_item;
// what is brighter than paper, blurred along one axis; twice, at a quarter of the size
uniform sampler2D src:filter_linear,repeat_disable;uniform vec2 dir=vec2(1.,0.);uniform float first=1.;
vec3 g(vec2 u){vec3 c=textureLod(src,u,0.).rgb;if(first<.5)return c*c;c*=c;c/=max(1.-c,.01);float m=max(c.r,max(c.g,c.b));return min(c*max(m-.85,0.)/max(m,.01),vec3(6.))*.16;}
void fragment(){vec2 s=1./vec2(textureSize(src,0))*dir*(first>.5?2.:1.);vec3 c=vec3(0.);float w=0.;float n=first>.5?20.:10.;
	for(float i=-n;i<=n;i++){float x=i/n*2.4,k=exp(-x*x)+.35*exp(-x*x*9.);c+=g(UV+s*i)*k;w+=k;}
	COLOR=vec4(sqrt(c/w),1.);}
