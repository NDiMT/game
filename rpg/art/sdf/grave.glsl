// A gravestone that has grown a mouth and roots: one of ITs roots. Looks along +z.
vec2 gr_slab(vec3 p){vec3 q=p-vec3(0.,.82,0.);float top=length(vec2(q.x,max(q.y-.28,0.)))-.52,d=max(max(top,abs(q.z)-.13),-q.y-.86);d=smax(d,-max(abs(top+.1)-.018,.105-q.z),.02);
  float ch=length(p-vec3(.5,1.5,.0))-.2;d=max(d,-ch);d+=.02*(vnoise(p*7.)-.5);float m=M_MID;
  if(p.z>.08&&top<-.13){float l=(p.y-1.12)*11.,i=floor(l);if(p.y>1.12&&p.y<1.45&&fract(l)>.35&&fract(l)<.8&&fract(p.x*(5.+i)+h11(i)*3.)>.25&&abs(p.x)<.3-.1*step(2.5,i))m=M_VOID;}
  vec2 r=vec2(d*.9,m);float cr=abs(p.x-.16*sin(p.y*7.)-.25)-.012;if(p.z>.08&&cr<0.&&p.y>.9)r.y=M_VOID;
  return U(r,vec2(sdRBox(p-vec3(0.,.09,.02),vec3(.68,.13,.3),.05)+.03*(vnoise(p*6.)-.5),M_MID));}
vec2 gr_lipu(vec3 p){return it_mouthf(p-vec3(0.,.68,.17),.4,.27,.115,.075,.62,1.);}
vec2 gr_lipd(vec3 p){return it_mouthf(p-vec3(0.,.68,.17),.4,.27,.115,.075,.62,-1.);}
vec2 gr_throat(vec3 p){return vec2(sdEll(p-vec3(0.,.68,.13),vec3(.38,.25,.06)),M_VOID);}
vec2 gr_root(vec3 p,float a,float h){p.xz=vec2(p.x*cos(a)-p.z*sin(a),p.x*sin(a)+p.z*cos(a));vec3 A=vec3(.55,.02,0.),B=vec3(.95,.3+h*.4,.05),C=vec3(1.,.55+h,-.12),D=vec3(.78,.8+h,-.05);
  float d=smin(sdCone(p,A,B,.15,.11),sdCone(p,B,C,.11,.075),.05);d=smin(d,sdCone(p,C,D,.075,.02),.04);d=smin(d,sdEll(p-vec3(.6,0.,0.),vec3(.3,.1,.26)),.08);return vec2(d*.9,M_WET);}
vec2 gr_roots(vec3 p){return U(U(gr_root(p,-.25,.15),gr_root(p,.9,-.12)),U(gr_root(p,2.3,-.05),gr_root(p,3.45,.25)));}
vec2 gr_heads(vec3 p){vec2 r=vec2(9.);for(int i=0;i<3;i++){vec3 q=p-vec3(-.5+.5*float(i),.13,.45+.07*float(i&1));q.xz=rot(.5-.5*float(i))*q.xz;q.xy=rot(.3*float(i)-.2)*q.xy;vec2 k=it_skull(q/.62);k.x*=.62;r=U(r,k);}return r;}
vec2 gr_all(vec3 p){return U(gr_slab(p),U(gr_roots(p),gr_heads(p)));}
