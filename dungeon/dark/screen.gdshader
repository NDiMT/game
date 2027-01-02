shader_type canvas_item;
// Light becomes colour: glow, a curve with true black, and the colours of the place (dark/tools/ramp.py): hard = few of them, in whole steps, with a pattern of 4 x 4 between two; else a soft grade and smooth edges.
uniform sampler2D src:filter_linear,repeat_disable;uniform sampler2D glow:filter_linear,repeat_disable;uniform sampler2D lut:filter_linear,repeat_disable;
uniform float gain=1.;uniform float pain=0.;uniform float fade=0.;uniform float flash=0.;uniform float ramp=1.;uniform float bloom=1.;uniform float whisper=.7;uniform float hard=1.;
float y(vec3 c){return dot(c,vec3(.32,.54,.14));}
vec3 look(vec3 c){c=pow(clamp(c,0.,1.),vec3(.62))*31.;float b=min(floor(c.b),30.);vec2 u=vec2(b*32.+c.r+.5,c.g+.5)/vec2(1024.,32.);return mix(textureLod(lut,u,0.).rgb,textureLod(lut,u+vec2(1./32.,0.),0.).rgb,c.b-b);}
// a stair in an edge is laid along the edge: only where light changes much from one pixel to the next
vec3 clean(vec2 u,vec2 e,ivec2 p){vec3 m=texelFetch(src,p,0).rgb;if(hard>.5)return m;float a=y(textureLod(src,u+vec2(-.5,-.5)*e,0.).rgb),b=y(textureLod(src,u+vec2(.5,-.5)*e,0.).rgb),c=y(textureLod(src,u+vec2(-.5,.5)*e,0.).rgb),d=y(textureLod(src,u+vec2(.5,.5)*e,0.).rgb),k=y(m);
	float lo=min(k,min(min(a,b),min(c,d))),hi=max(k,max(max(a,b),max(c,d)));if(hi-lo<max(.030,hi*.13))return m;
	vec2 g=vec2((c+d)-(a+b),(a+c)-(b+d));g=clamp(g/(min(abs(g.x),abs(g.y))+max((a+b+c+d)*.03,.004)),-6.,6.)*e;
	vec3 q=.5*(textureLod(src,u-g*.1667,0.).rgb+textureLod(src,u+g*.1667,0.).rgb),w=q*.5+.25*(textureLod(src,u-g*.5,0.).rgb+textureLod(src,u+g*.5,0.).rgb);float l=y(w);return mix(m,l<lo||l>hi?q:w,.85);}
void fragment(){ivec2 p=ivec2(FRAGCOORD.xy);vec2 s=vec2(textureSize(src,0)),u=(vec2(p)+.5)/s;vec3 c=clean(u,1./s,p);c*=c;c/=max(1.-c,.004);
	c+=pow(textureLod(glow,u,0.).rgb,vec3(2.))*2.2*bloom;
	vec2 q=u*2.-1.;c*=gain*(1.-.42*pow(dot(q*vec2(.72,.85),q*vec2(.72,.85)),1.3));
	c=max(c-(hard>.5?.0024:.0018),0.);c=c*(1.+c*.12)/(c*.92+.62);c=pow(c*1.18,vec3(.4545));                         // toe, shoulder, screen
	c=mix(c,vec3(.45,.02,.02)*c.r,clamp(pain*(dot(q*q,vec2(.75,.95))*1.2-.12),0.,1.));c=mix(c,vec3(1.,.97,.9),flash)*(1.-fade);
	if(hard>.5){float d=(float(((p.x^p.y)&1)*8+(p.y&1)*4+(((p.x>>1)^(p.y>>1))&1)*2+((p.y>>1)&1))+.5)/16.-.5;
		ivec3 i=ivec3(clamp(pow(clamp(c,0.,1.),vec3(.62))*31.+.5+d*whisper,0.,31.));COLOR=vec4(mix(c,texelFetch(lut,ivec2(i.b*32+i.r,i.g),0).rgb,ramp),1.);}
	else{c=mix(c,look(c),ramp);float n=fract(52.9829189*fract(dot(vec2(p),vec2(.06711056,.00583715))))-.5;COLOR=vec4(c+n/255.,1.);}}      // less than one step of the glass: no bands in the dark, nothing to be seen
