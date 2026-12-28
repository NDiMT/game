// The guard: a quilted coat to the thigh, mail at the throat, a stripe of the town's colour, bracers and tall boots.
#define OFF .020
#define WA .004
vec3 chest(vec3 p){vec3 r=N3();float a=atan(p.x,p.z);float d=coat(p,OFF,.070,.062,WA);float qd=d-.0075*sqrt(abs(sin(a*9.)));r=A(r,max(qd,max(1.045-p.y,p.y-1.53))*.65,CLOTH,.12+.5*smoothstep(.35,.0,abs(sin(a*9.))));
  // the stripe in front and behind
  float w=.060;r=A(r,max(d-.015,max(abs(p.x)-w,p.y-1.41))*.7,CLOTHC,.10+.3*vnoise(p*14.));r=A(r,max(d-.018,max(abs(abs(p.x)-w)-.0055,p.y-1.41))*.7,BRAID,.15);
  // mail round the throat
  float t=clamp((1.550-p.y)/.13,0.,1.2);vec2 R=mix(vec2(.084,.084),vec2(.178,.130),t*t*.9);float l=(length((p.xz+vec2(0.,.004))/R)-1.)*min(R.x,R.y);l=min(l,d-.010+.10*max(p.y-1.50,0.));float hem=1.428-.030*cos(a)*cos(a)+.006*abs(sin(a*14.));r=A(r,max(l,max(p.y-1.548,hem-p.y))*.65,MAIL,.2);r=A(r,max(abs(l)-.0065,abs(p.y-1.546)-.0070)*.7,LEATHER,.3);
  // the strap of his sword
  vec3 n=normalize(vec3(-.62,.78,0.));float st=dot(p-vec3(0.,1.255,0.),n);r=A(r,max(d-.022,max(abs(st)-.0170,p.y-1.44))*.7,LEATHER,.3);return r;}
vec3 hips(vec3 p){vec3 r=belt(N3(),p,OFF+.008,1.065,.024,WA,LEATHER);return r;}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float a=atan(p.x,p.z);float d=robe(p,1.10,.640,vec2(.184,.144),vec2(.226,.200),7.,.9,.014,.012,t,h);float sl=min(abs(a),3.14159-abs(a));float cut=abs(abs(a)-1.571)*.19-.004-.03*t;float qd=d-.0075*sqrt(abs(sin(a*9.)))+.002;r=A(r,max(qd,-max(cut,.90-9.))*.65,CLOTH,clamp(.6-h*2.5,.12,1.));
  float t2,h2;float dd=robe(p-vec3(0.,0.,0.),1.10,.520,vec2(.190,.152),vec2(.228,.210),5.,.2,.012,.03,t2,h2);float w=min(abs(p.x),9.)-.062-.012*t2;r=A(r,max(max(dd,-(dd+.011)),w)*.75,CLOTHC,clamp(.6-h2*3.,.12,1.));r=A(r,max(abs(dd)-.0050,abs(w+.004)-.0050)*.75,BRAID,.2);return r;}
vec3 beads(vec3 p){vec3 r=N3();vec3 q=p-vec3(.172,.985,.075);r=A(r,sdRBox(q,vec3(.026,.038,.034),.012)*.9,LEATHER,.35);r=A(r,max(sdRBox(q-vec3(.004,.016,0.),vec3(.027,.026,.037),.012),-q.y+.0)*.9,HIDE,.3);r=A(r,length(q-vec3(.030,.004,.0))-.0070,GOLD,.4);return r;}
vec3 head(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,1.735,.012);q.yz=mat2(.996,.087,-.087,.996)*q.yz;float a=atan(q.x,q.z);float d=sdEll(q-vec3(0.,.0,0.),vec3(.112,.128,.128));r=A(r,max(d,-q.y)*.8,IRON,.25);float l=length(q.xz*vec2(1.10,1.));float br=abs(q.y+.30*(l-.128))-.0032;r=A(r,max(br,max(l-.196,.118-l))*.75,IRON,.3);r=A(r,length(vec2(l-.196,q.y+.0204))-.0062,IRON,.05);
  r=A(r,max(max(d-.004,-d),abs(q.y-.010)-.011)*.8,INLAY,.3);float n=16.,k=6.2832/n;a=mod(a+k*.5,k)-k*.5;r=A(r,length(vec3(a*.118,q.y-.010,d-.004))-.0048,GOLD,.3);r=A(r,max(max(abs(q.x)-.0052,max(d-.007,-d)),-q.y)*.8,IRON,.0);
  float ch=abs(length(vec2(p.x,(p.y-1.668)*.82))-.098);vec3 c=p-vec3(0.,1.66,.020);r=A(r,max(max(ch-.0034,abs(c.z+.02*0.)-.0085),p.y-1.72)*.7,LEATHER,.3);return r;}
vec3 uparm(vec3 p,float s){UQ;return A(r,(arm_(p,q,s,.072,.064)-.0070*sqrt(abs(sin(q.x*62.))))*.8,CLOTH,.12+.5*smoothstep(.35,.0,abs(sin(q.x*62.))));}
vec3 forearm(vec3 p,float s){vec3 r=cuffed(p,s,.060,.047,CLOTH,CLOTH,.0);float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/L,0.,1.);float b=length(q.yz)-mix(.0600,.0490,x)-.004;r=A(r,max(max(b,-(b+.010)),abs(x-.58)-.30)*.8,LEATHER,.25);for(int i=0;i<3;i++)r=A(r,max(abs(b)-.0055,abs(x-.36-.22*float(i))*L-.0075)*.8,HIDE,.45);return r;}
vec3 thigh(vec3 p,float s){return trousers(p,s,CLOTHB);}
vec3 foot(vec3 p,float s){return boots(p,s,LEATHER,.03);}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
