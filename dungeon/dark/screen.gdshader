shader_type canvas_item;
// Light becomes colour: glow, a curve with true black, one ramp for the whole place, whole steps.
uniform sampler2D src:filter_nearest,repeat_disable;uniform sampler2D glow:filter_linear,repeat_disable;uniform sampler2D lut:filter_nearest,repeat_disable;
uniform float gain=1.;uniform float pain=0.;uniform float fade=0.;uniform float flash=0.;uniform float ramp=1.;uniform float whisper=.08;uniform float bloom=1.;
void fragment(){ivec2 p=ivec2(FRAGCOORD.xy);vec2 s=vec2(textureSize(src,0));vec3 c=texelFetch(src,p,0).rgb;c*=c;c/=max(1.-c,.004);
	vec2 u=(vec2(p)+.5)/s;c+=pow(textureLod(glow,u,0.).rgb,vec3(2.))*2.2*bloom;
	vec2 q=u*2.-1.;c*=gain*(1.-.42*pow(dot(q*vec2(.72,.85),q*vec2(.72,.85)),1.3));
	c=max(c-.0035,0.);c=c*(1.+c*.12)/(c*.92+.62);c=pow(c*1.18,vec3(.4545));                         // toe, shoulder, screen
	c=mix(c,vec3(.45,.02,.02)*c.r,clamp(pain*(dot(q*q,vec2(.75,.95))*1.2-.12),0.,1.));c=mix(c,vec3(1.,.97,.9),flash)*(1.-fade);
	float d=(float((p.x&1)*2+((p.x+p.y)&1))*.25-.375)*whisper;                                      // a whisper of a pattern between two steps
	vec3 k=clamp(c+d/32.,0.,1.);ivec3 i=ivec3(pow(k,vec3(.62))*31.+.5);vec3 l=texelFetch(lut,ivec2(i.b*32+i.r,i.g),0).rgb;COLOR=vec4(mix(c,l,ramp),1.);}
