// The Mage's wand: a thighbone cut with signs, wound with black iron; four talons hold a cold stone.
vec3 rod(vec3 p){vec3 r=N3();float y=p.y;float c=.006*sin(y*13.);vec3 q=p-vec3(c*.5,0.,c*.4);float R=.0118+.0035*pow(abs(clamp((y-.075)/.21,-1.,1.)),4.)+.0006*sin(y*160.);r=A(r,max(length(q.xz)-R,max(-.130-y,y-.295))*.9,BONER,.15);
  r=A(r,length(vec3(abs(p.x)-.0100,y+.133,p.z)*vec3(1.,.85,1.))-.0155,BONE,.3);
  // the iron that winds up it: a snake without eyes
  float a=y*34.;for(int i=0;i<2;i++){float b=a+3.1416*float(i);vec3 k=vec3(cos(b),0.,sin(b))*(R+.0010);r=A(r,max((length(q.xz-k.xz)-.0045+.0012*step(.5,fract(y*70.)))*.42,max((i==0?-.095:.085)-y,y-.300)),BLACK,.05);}
  r=wrapd(r,q,-.050,.045,.0155,HIDE);r=ringy(r,q,.052,.0170,.004,IRON);r=ringy(r,q,-.057,.0170,.004,IRON);r=ringy(r,p,.292,.0175,.006,IRON);r=ringy(r,p,.306,.0205,.004,IRON);return r;}
vec3 claw(vec3 p){vec3 r=N3();vec2 k=polar(vec3(p.x*.707-p.z*.707,p.y,p.x*.707+p.z*.707),4.);vec3 q=vec3(k.x,p.y,k.y);float d=smin(sdCone(q,vec3(0.,.300,.012),vec3(0.,.345,.0370),.0080,.0070),sdCone(q,vec3(0.,.345,.0370),vec3(0.,.400,.0330),.0070,.0052),.006);d=smin(d,sdCone(q,vec3(0.,.400,.0330),vec3(0.,.438,.0125),.0052,.0008),.005);r=A(r,d*.85,IRON,.05);r=A(r,length(q-vec3(0.,.347,.0400))-.0078,IRON,.1);r=A(r,sdCone(q,vec3(0.,.347,.040),vec3(0.,.338,.058),.0048,.0008),IRON,.0);return r;}
vec3 stone(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,.368,0.);q.xz=mat2(.8,.6,-.6,.8)*q.xz;vec3 e=abs(q);float d=max(dot(e,normalize(vec3(1.,.55,.3)))-.0200,max(dot(e,normalize(vec3(.3,.55,1.)))-.0200,max(dot(e,normalize(vec3(1.,.25,1.)))-.0215,e.y-.036)));return A(r,d*.9,GEM,0.);}
vec3 o1(vec3 p){vec3 r=N3();r=ringy(r,p,.230,.0165,.006,IRON);r=studs(r,p,.306,.0225,8.,.0030,IRON);r=ringy(r,p,.120,.0160,.005,IRON);return r;}
vec3 o2(vec3 p){vec3 r=N3();r=ringy(r,p,.318,.0190,.003,GOLD);r=ringy(r,p,.278,.0190,.003,GOLD);r=ringy(r,p,.0,.0178,.0025,GOLD);r=ringy(r,p,.070,.0170,.003,GOLD);vec2 k=polar(vec3(p.x*.707-p.z*.707,p.y,p.x*.707+p.z*.707),4.);r=A(r,length(vec3(k.x,p.y-.362,k.y-.0385))-.0050,GOLD,.1);
  vec3 q=p-vec3(0.,.368,0.);r=A(r,max(abs(length(q.xz)-.0290)-.0016,abs(q.y)-.0030),GOLD,.1);return r;}
vec3 o3(vec3 p){vec3 r=N3();vec2 k=polar(p,4.);vec3 q=vec3(k.x,p.y,k.y);r=A(r,sdCone(q,vec3(0.,.315,.020),vec3(0.,.400,.056),.0060,.0008),BLACK,0.);r=A(r,sdEll(q-vec3(0.,.438,.022),vec3(.0045,.0135,.0045)),GEM,0.);r=A(r,length(vec3(abs(p.x)-.0100,p.y+.136,p.z))-.0100,GEM,0.);return r;}
vec3 all_(vec3 p){return AU(rod(p),claw(p));}
