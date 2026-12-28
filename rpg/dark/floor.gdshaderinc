// wet: x how much water stands about (-9 = as in the nave of the proof, 0 puddles, .35 all of it), y the height of the floor it stands on, z w another pattern
#define wet texelFetch(d_lamps,ivec2(7,2),0)
// Where water stands on the floor of the nave: world shader and air shader must agree. 0 dry .. 1 deep
vec4 d_flag(vec2 p){                                          // a flagstone: number, how far to the joint, its two halves of a tilt
	float r=floor(p.y/.92),w=mix(.78,1.35,d_h21(vec2(r,3.7))),x=p.x/w+d_h21(vec2(r,9.1));vec2 id=vec2(floor(x),r);
	vec2 f=vec2(fract(x)*w,p.y-r*.92),e=min(f,vec2(w,.92)-f);return vec4(id,min(e.x,e.y),w);}
float d_water(vec2 p){vec4 f=d_flag(p);float sink=d_h21(f.xy+4.4);if(wet.x>-5.){vec2 q=p+wet.zw;return clamp((d_vn(q*.33+7.)*.62+d_vn(q*1.1+3.)*.26+d_vn(q*4.3)*.10+sink*.30+(f.z<.035?.12:0.)-.52+wet.x)*7.,0.,1.);}
	return clamp((d_vn(p*.33+7.)*.62+d_vn(p*1.1+3.)*.26+d_vn(p*4.3)*.10+sink*.30+(f.z<.035?.12:0.)-.49-.14*smoothstep(3.2,6.5,abs(p.x))+.17*exp(-p.x*p.x*.22-(p.y+3.5)*(p.y+3.5)*.045))*7.,0.,1.);}
vec2 d_rings(vec2 p,float t){vec2 o=vec2(0.);                  // drops from the vault: rings on the water, here and there, now and then
	for(int i=0;i<2;i++){float g=1.9+float(i)*.7;vec2 c=floor(p/g);float h=d_h21(c+float(i)*17.+3.),k=t*(.22+.15*h)+h*9.,n=floor(k);k=fract(k);vec2 m=(c+.25+.5*vec2(d_h21(c+n*1.3),d_h21(c.yx+n*2.1)))*g,d=p-m;float r=length(d),R=k*1.05;
		float w=sin((r-R)*62.)*exp(-pow((r-R)*13.,2.))*(1.-k)*step(k,.8);o+=d/max(r,.01)*w;}
	return o;}
