shader_type canvas_item;
// unbends the light, glow, grade, hurt (red edge), fade
uniform sampler2D src:filter_linear,repeat_disable;uniform sampler2D glow:filter_linear,repeat_disable;uniform float bloom=.5;uniform float sat=1.12;uniform vec3 tint=vec3(1.);uniform float hurt=0.;uniform float fade=0.;uniform float mind=0.;uniform float crisp=0.;
void fragment(){vec2 q=UV*2.-1.;vec2 uv=UV+mind*.004*vec2(sin(UV.y*9.+TIME*1.1),cos(UV.x*8.+TIME*.9));vec3 c=texture(src,uv).rgb;c*=c;c/=max(1.-c,.004);vec3 g=texture(glow,uv).rgb;g*=g;c+=g/max(1.-g,.02)*bloom;c*=tint*(1.-.16*dot(q*q,vec2(.55,.45)));
	c=1.-exp(-c*1.25);float y=dot(c,vec3(.3,.58,.12));c=mix(vec3(y),c,sat*(1.-mind*.5));c=mix(c,c*c*(3.-2.*c)*1.06+.006,crisp);c=mix(c,c*vec3(.75,1.08,.95),mind);c=mix(c,vec3(.55,.02,.05),hurt*smoothstep(.3,1.5,dot(q,q)));c=pow(clamp(c,0.,1.),vec3(.4545));float n=fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))-.5;COLOR=vec4((c+n/200.)*(1.-fade),1.);}
