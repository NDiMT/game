// Parts that many weapons share. Grip at the origin along +y, shoots towards -z.
vec3 wrapd(vec3 r,vec3 p,float y0,float y1,float R,float m){float a=atan(p.x,p.z);float s=abs(fract((p.y-y0)*62.+a/6.2832)-.5);return A(r,max(length(p.xz)-R-.0016*(1.-s*3.),max(y0-p.y,p.y-y1))*.8,m,.15+.5*step(.4,s));}
vec3 ringy(vec3 r,vec3 p,float y,float R,float h,float m){return A(r,(length(max(abs(vec2(length(p.xz)-R,p.y-y))-vec2(.0010,h),0.))-.0020)*.9,m,.1);}
vec3 studs(vec3 r,vec3 p,float y,float R,float n,float s,float m){float a=atan(p.x,p.z),w=6.2832/n;a=mod(a+w*.5,w)-w*.5;float l=length(p.xz);return A(r,length(vec3(sin(a)*l,p.y-y,cos(a)*l-R))-s,m,.1);}
float twist(vec3 p,float n,float k,float amp){return amp*abs(sin(atan(p.x,p.z)*n*.5+p.y*k));}
vec2 polar(vec3 p,float n){float w=6.2832/n,a=atan(p.x,p.z);a=mod(a+w*.5,w)-w*.5;return vec2(sin(a),cos(a))*length(p.xz);}     // x across, y outwards
