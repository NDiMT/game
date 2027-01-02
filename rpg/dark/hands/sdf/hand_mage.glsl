vec3 f0(vec3 p){vec3 r=fingerbone(N3(),p,0,BONER);return r;}
vec3 rg(vec3 r,vec3 p,int j,float t,float R,float st){vec3 a,b,c,d;hfj(j,a,b,c,d);float L;vec3 q=loc(p,a,b,vec3(.82,0.,-.57),L);r=A(r,max(abs(length(q.yz)-R)-.0026,abs(q.x-L*t)-.0052+.0016*abs(sin(atan(q.y,q.z)*6.))),GOLD,.1);if(st>0.){vec3 g=q-vec3(L*t,R+.0030,0.);r=A(r,sdEll(g,vec3(.0075,.0062,.0062)*st),GEM,0.);r=A(r,max(length(g*vec3(.85,1.,1.))-.0085*st,abs(g.y+.0010)-.0022),GOLD,.05);}return r;}
vec3 f1(vec3 p){return rg(fingerbone(N3(),p,1,BONER),p,1,.50,.0135,1.);} vec3 f2(vec3 p){return fingerbone(N3(),p,2,BONER);} vec3 f3(vec3 p){vec3 r=rg(fingerbone(N3(),p,3,BONER),p,3,.40,.0118,0.);return rg(r,p,3,.66,.0112,0.);}
vec3 thumb(vec3 p){return thumbbone(N3(),p,BONER);}
vec3 palm(vec3 p){vec3 r=palmbone(N3(),p,BONER);vec3 q;float L=along(p,q);r=A(r,max(abs(length(q.yz*vec2(1.,1.1))-.0345)-.0030,abs(q.x-.030)-.0070)*.85,GOLD,.15);for(int i=0;i<5;i++){float b=float(i)*1.2566;r=A(r,length(q-vec3(.030,cos(b)*.0365,sin(b)*.0345))-.0050,i==1?GEM:GOLD,.0);}
  r=A(r,chain(p,vec3(.0760,-.030,.108),vec3(.0790,.014,.004),.0052,.0016)*.8,GOLD,.1);return r;}
vec3 fore(vec3 p){return forebone2(N3(),p);}
// the sleeve: heavy blue cloth, a wide mouth, its edge burned to lace
vec3 cuff(vec3 p){vec3 q;float L=along(p,q);vec3 r=N3();float a=atan(q.y,q.z);float x=q.x;float R=.0660+.040*smoothstep(.24,.08,x)+.012*smoothstep(.2,.45,x);float f=1.-abs(sin(a*3.5+.5+x*5.))*1.45,g=1.-abs(sin(a*2.+2.+x*9.))*1.3;float d=length(q.yz-vec2(-.012,.0)*smoothstep(.3,.1,x))-R-(.0085*f+.0060*g)*(.5+smoothstep(.35,.1,x));
  float h=x-.098-.018*sin(a*2.+1.)-.022*abs(fract(a*1.9)-.5)-.007*abs(fract(a*5.3)-.5);r=A(r,max(max(d,-max(d+.0065,x-.250)),-h)*.72,CLOTH,clamp(1.02-h*6.,0.,1.));r=A(r,max(d+.004,abs(x-.256)-.006),VOID,0.);return r;}
vec3 all_(vec3 p){return AU(AU(palm(p),AU(fore(p),cuff(p))),AU(thumb(p),AU(AU(f0(p),f1(p)),AU(f2(p),f3(p)))));}
