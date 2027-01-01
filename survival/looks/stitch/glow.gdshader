shader_type canvas_item;
uniform sampler2D src:filter_linear;uniform vec2 dir;uniform float first;
void fragment(){vec3 c=vec3(0.);float w=0.;for(int k=-4;k<=4;k++){float g=exp(-float(k*k)*.14);vec3 e=texture(src,UV+dir*float(k)).rgb;if(first>.5){e*=e;e=e/max(1.-e,.03);float l=max(e.r,max(e.g,e.b));e*=smoothstep(.95,2.6,l);e=min(e,vec3(7.));e=sqrt(e/8.);}c+=e*e*g;w+=g;}COLOR=vec4(sqrt(c/w),1.);}
