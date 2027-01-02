// THE CROWN of the King Below: the iron of a great candle ring, forced onto his head, and antlers of rust that grew out of it. Own mesh, because it outlives him. Middle of the lower ring = 0 0 0, y up, z ahead.
const vec2 C_R=vec2(.152,.196);
float c_ring(vec3 p,vec2 R,float y,float h,float w){float d=(length(p.xz/R)-1.)*min(R.x,R.y);return length(max(abs(vec2(d,p.y-y))-vec2(w,h),0.))-.006;}
vec2 c_iron(vec3 p){float a=atan(p.x,p.z),n=vnoise(p*26.)-.5;float d=c_ring(p,C_R,.0+.012*sin(a*3.),.030,.009);
 d=min(d,c_ring(p,vec2(.33,.35),.170+.010*sin(a*2.+1.),.017,.013));                                                        // the ring that carries the lights
 float w=TAU/8.,i=floor(a/w)+.5,b=i*w;vec3 A=vec3(sin(b)*C_R.x,.0,cos(b)*C_R.y),B=vec3(sin(b)*.33,.165,cos(b)*.35),M=mix(A,B,.55)+vec3(0.,-.055,0.);d=min(d,min(sdCaps(p,A,M,.0125),sdCaps(p,M,B,.0125)));
 d=min(d,sdCone(p,A,A*1.06+vec3(0.,.17+.05*sin(b*5.),0.),.022,.004));                                                                              // points of the first crown
 vec2 r=vec2(d+.005*n,IRON);
 float w2=TAU/9.,j=floor(a/w2)+.5,c=j*w2;vec3 K=vec3(sin(c)*.33,.185,cos(c)*.35);vec3 q=p-K;float cup=max(abs(length(q.xz)-.036)-.007,abs(q.y-.014)-.016);cup=min(cup,max(length(q.xz)-.038,abs(q.y)-.007));r=U(r,vec2(cup,GOLD));
 vec3 f=p-vec3(0.,.015,C_R.y+.012);r=U(r,vec2(sdRBox(f,vec3(.034,.040,.012),.006),GOLD));r=U(r,vec2(sdEll(f-vec3(0.,.0,.014),vec3(.018,.024,.012)),1.));return r;}
float c_h(float j){return .05+.13*h11(j*3.7+2.);}
vec2 c_wax(vec3 p){float a=atan(p.x,p.z),w=TAU/9.,j=floor(a/w)+.5,c=j*w,H=c_h(j);vec3 q=p-vec3(sin(c)*.33,.185,cos(c)*.35);vec3 o=vec3(sin(c),0.,cos(c)),t=vec3(o.z,0.,-o.x);if(j==2.5)return vec2(1.,WAX);
 float d=sdCyl(q-vec3(0.,H*.5,0.),.0235,H*.5)-.005;for(int k=0;k<4;k++){float g=float(k),b=c+g*1.7+j;vec3 s=vec3(sin(b),0.,cos(b))*.031;d=smin(d,sdCone(q,s+vec3(0.,H*.8-.02*g,0.),s*1.12-vec3(0.,.04+.13*h11(g+j*2.),0.),.0095,.0125),.014);}
 return vec2(d,WAX);}
vec2 c_fire(vec3 p){float a=atan(p.x,p.z),w=TAU/9.,j=floor(a/w)+.5,c=j*w,H=c_h(j);vec3 q=p-vec3(sin(c)*.33,.185+H+.012,cos(c)*.35);if(j==2.5||j==-1.5)return vec2(1.,EYE);float h=.105+.035*h11(j*5.);float y=clamp(q.y/h,0.,1.);float R=.024*pow(1.-y,.8)*(.55+1.6*y*(1.-y)*2.);return vec2((length(vec3(q.x,q.y-y*h,q.z))-R-.002)*.7,EYE);}
vec2 c_firep(vec3 p){float a=atan(p.x,p.z),w=TAU/9.,j=floor(a/w)+.5,H=c_h(j);return vec2(clamp((p.y-.185-H-.012)/.14,0.,1.),0.);}
float c_br(vec3 p,vec3 a,vec3 b,float r,float s){float t=clamp(dot(p-a,b-a)/dot(b-a,b-a),0.,1.);return sdCone(p,a,b,r,s)+.0045*sin(t*length(b-a)*70.+2.*sin(t*9.));}
vec2 c_horn(vec3 p){float d=1e3;float L=step(0.,p.x);vec3 q=vec3(abs(p.x),p.yz);
 vec3 A=vec3(.13,-.005,-.03),B=vec3(.36,.10,-.13),C=vec3(.60,.33,-.16),D=vec3(.70,.60,-.06),E=vec3(.62,.86,.05);
 d=c_br(q,A,B,.046,.040);d=smin(d,c_br(q,B,C,.040,.034),.02);
 if(L>.5){d=smin(d,c_br(q,C,D,.034,.026),.02);d=smin(d,c_br(q,D,E,.026,.006),.02);d=smin(d,c_br(q,D,D+vec3(.21,.17,-.03),.021,.005),.02);d=smin(d,c_br(q,C,C+vec3(.30,.12,.05),.026,.005),.02);d=smin(d,c_br(q,mix(B,C,.5),mix(B,C,.5)+vec3(-.03,.34,.12),.026,.005),.02);}
 else{d=smin(d,c_br(q,C,mix(C,D,.62),.034,.029),.02);d=smin(d,c_br(q,C,C+vec3(.33,.05,.10),.026,.005),.02);d=smin(d,c_br(q,mix(B,C,.35),mix(B,C,.35)+vec3(-.02,.20,.10),.026,.020),.02);vec3 k=mix(C,D,.66);d=max(d,-(length(q-k-vec3(.0,.02,.01))-.030));}                // this one is broken off
 d=smin(d,c_br(q,B+vec3(-.03,.0,.0),B+vec3(.07,-.05,.24),.024,.005),.02);d=smin(d,length(q-A-vec3(.015,.0,0.))-.058,.02);
 return vec2((d+.008*(vnoise(p*32.)-.5))*.85,RUST);}
vec2 c_chain(vec3 p){vec3 a=vec3(-.56,.29,-.15),b=vec3(-.44,.03,-.05),c=vec3(-.27,.10,.17);float d=min(chain(p,a,b,.050,.022,.0085),chain(p,b,c,.050,.022,.0085));d=min(d,chain(p,vec3(.88,.43,-.10),vec3(.88,.14,-.10),.050,.022,.0085));vec2 r=vec2(d,IRON);
 vec3 q=p-vec3(.88,.085,-.10);float e=max(abs(sdEll(q,vec3(.040,.052,.040)))-.007,-q.y-.026);r=U(r,vec2(min(e,length(q-vec3(0.,-.034,0.))-.013),GOLD));return r;}
vec2 c_all(vec3 p){return U(U(c_iron(p),c_wax(p)),c_horn(p));}
vec2 c_paint(vec3 p){return vec2(0.,.5*sst(.42,.7,fbm(p*14.)));}
