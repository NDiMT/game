shader_type canvas_item;
uniform sampler2D src:filter_linear,repeat_disable;uniform sampler2D glow:filter_linear,repeat_disable;uniform float bloom=.5;uniform float sat=1.1;uniform vec3 tint=vec3(1.);
void fragment(){vec3 c=texture(src,UV).rgb;c*=c;c/=max(1.-c,.004);vec3 g=texture(glow,UV).rgb;g*=g;c+=g/max(1.-g,.02)*bloom;vec2 q=UV*2.-1.;c*=tint*(1.-.16*dot(q*q,vec2(.55,.45)));
	c=1.-exp(-c*1.25);float y=dot(c,vec3(.3,.58,.12));c=mix(vec3(y),c,sat);c=pow(clamp(c,0.,1.),vec3(.4545));float n=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))-.5;COLOR=vec4(c+n/200.,1.);}
