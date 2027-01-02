shader_type canvas_item;
uniform sampler2D src:filter_linear,repeat_disable;uniform vec2 step_=vec2(0.);uniform float cut=0.;
void fragment(){vec3 c=vec3(0.);for(int i=-3;i<=3;i++){float w=exp(-float(i*i)*.18);c+=texture(src,UV+step_*float(i)*1.5).rgb*w;}c/=3.95;
	if(cut>0.){vec3 l=c*c;l/=max(1.-l,.02);float y=max(l.r,max(l.g,l.b));l*=smoothstep(cut,cut*2.2,y);c=sqrt(l/(1.+l));}COLOR=vec4(c,1.);}
