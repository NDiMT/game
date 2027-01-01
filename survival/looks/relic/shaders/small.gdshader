shader_type canvas_item;
// the glow: kind 0 takes what is brighter than paint, 1 spreads it
uniform sampler2D src:filter_linear,repeat_disable;uniform float kind=0.;uniform vec2 px=vec2(.01);
vec3 un(vec3 c){c*=c;return c/max(1.-c,.004);}
void fragment(){vec3 c=vec3(0.);if(kind<.5){for(int i=0;i<4;i++){vec3 t=un(textureLod(src,UV+(vec2(float(i&1),float(i>>1))-.5)*px*.5,0.).rgb);float y=max(t.r,max(t.g,t.b));c+=min(t*smoothstep(.75,2.2,y),vec3(6.));}c*=.25;}
	else{for(int i=0;i<12;i++){float a=float(i)*2.4,r=sqrt((float(i)+.5)/12.)*3.2;vec3 t=textureLod(src,UV+vec2(cos(a),sin(a))*r*px,0.).rgb;c+=t*t*8.*exp(-r*r*.14);}c/=6.6;}
	COLOR=vec4(sqrt(c/8.),1.);}
