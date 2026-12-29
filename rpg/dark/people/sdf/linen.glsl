// What everybody wears under it, and what one wakes up in: a shift of rough linen to the shins, a cord.
#define OFF .014
#define WA .014
vec3 chest(vec3 p){vec3 r=N3();float d=coat(p,OFF,.070,.074,WA)+.0040*(1.-abs(sin(atan(p.x,p.z)*8.+1.2*sin(p.y*9.)))*1.5)*smoothstep(1.45,1.25,p.y);float slit=max(max(abs(p.x)-.004-.10*max(p.y-1.36,0.),-p.z),1.335-p.y);
  float nk=length(vec2(p.x,(p.z+.012)*.95))-.088-.10*max(1.47-p.y,0.);r=A(r,max(max(d,max(1.055-p.y,p.y-1.52)),-min(max(slit,-(d+.03)),sdEll(p-vec3(0.,1.530,.044),vec3(.098,.090,.101))))*.7,CLOTH,.15);
  float ne=-sdEll(p-vec3(0.,1.530,.044),vec3(.098,.090,.101))+.004;r=A(r,max(max(max(abs(d-.0015)-.0045,abs(slit)-.0042),max(-p.z,1.33-p.y)),ne)*.7,CLOTHB,.2);r=A(r,max(max(abs(d-.0015)-.0045,abs(ne-.004)-.0050),max(1.42-p.y,p.y-1.512))*.7,CLOTHB,.2);float y=(p.y-1.345)/.030,i=floor(y),f=(fract(y)-.5)*.030;r=A(r,max(max(abs(d-.002)-.0024,abs(f-(mod(i,2.)<.5?1.:-1.)*p.x*.8)-.0022),max(abs(p.x)-.017,max(max(-p.z,1.345-p.y),ne)))*.7,LEATHER,.2);return r;}
vec3 hips(vec3 p){vec3 r=N3();float d=trunk(p,OFF+.004,WA),y=p.y-1.078,a=atan(p.x,p.z);r=A(r,(length(vec2(d-.002,y))-.0095-.0022*sin(a*52.+y*280.))*.7,BRAID,.3);for(int i=0;i<2;i++){float f=float(i);vec3 k=p-vec3(.040+.012*f,1.075,.128);r=A(r,(sdCaps(k,vec3(0.),vec3(.012+.012*f,-.17-.06*f,.030),.0072)+.0016*sin(k.y*260.))*.7,BRAID,.3);r=A(r,length(k-vec3(.012+.012*f,-.175-.06*f,.030))-.0125,BRAID,.5);}return r;}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float d=robe(p,1.09,.330,vec2(.164,.128),vec2(.236,.206),13.,2.6,.030,.030,t,h);r=A(r,d,CLOTH,clamp(.55-h*2.4,.10,1.));r=A(r,max(d+.014,p.y-.9),VOID,0.);return r;}
vec3 beads(vec3 p){return N3();}
vec3 uparm(vec3 p,float s){UQ;float R=arm_(p,q,s,.070,.078);r=A(r,max(R,q.x-L*.95)*.85,CLOTH,.12+.5*smoothstep(.05,.0,L*.95-q.x));r=A(r,max(max(length(q.yz)-.050,q.x-L*.95-.002),.19-q.x)*.8,VOID,0.);return r;}
vec3 forearm(vec3 p,float s){return N3();}
vec3 thigh(vec3 p,float s){return N3();}
vec3 foot(vec3 p,float s){return N3();}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
