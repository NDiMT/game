// The Ranger's chakram: a ring that cuts, held by a bar across it. It lies in the plane of y and z; the hand is at its back.
#define CC vec3(0.,0.,-.105)
vec2 pol2(vec3 p){vec3 q=p-CC;return vec2(length(q.yz),atan(q.y,-q.z));}
vec3 bar(vec3 p){vec3 r=N3();r=A(r,max(length(p.xz)-.0112,abs(p.y)-.125)*.9,IRON,.2);r=wrapd(r,p,-.066,.066,.0152,HIDE);r=ringy(r,p,.072,.0170,.0035,IRON);r=ringy(r,p,-.072,.0170,.0035,IRON);
  vec3 q=vec3(p.x,abs(p.y),p.z);r=A(r,smax(sdCone(q,vec3(0.,.096,.0),vec3(0.,.134,-.010),.0130,.0190),abs(p.x)-.0110,.004),IRON,.15);r=A(r,length(vec3(abs(p.x)-.0108,q.y-.118,p.z+.004))-.0062,IRON,.05);return r;}
vec3 cut_(vec3 p,float d2){float i=-d2;return vec3(sharp(d2,p.x,.0074,.45),i>.0225&&i<.0320?RUNE:i>.0165&&i<.0195?INLAY:IRON,.12);}
vec3 ring0(vec3 p){vec2 q=pol2(p);float w=1.5708,m=mod(q.y+w*.5,w)-w*.5;float fin=.034*pow(max(0.,1.-abs(m-.05)/.17),1.5);float d2=max(q.x-.1760-fin,.1310-q.x)*.9+nick(q.y*.17,2.)*.8;return cut_(p,d2);}
vec3 ring1(vec3 p){vec2 q=pol2(p);float f=fract(q.y*3./6.2832+.12);float d2=max(q.x-.1560-.092*f*f*(3.-2.*f)*smoothstep(1.,.93,f)-.0,.1290-q.x-.0*f)*.62;return cut_(p,d2);}
vec3 ring2(vec3 p){vec2 q=pol2(p);float n=18.,f=fract(q.y*n/6.2832);float d2=max(q.x-.1660-.030*f*smoothstep(1.,.86,f),.1330-q.x)*.62;for(int i=0;i<6;i++){float a=float(i)*1.0472+.52;d2=max(d2,.0068-length(vec2(cos(a),sin(a))*.1520-vec2(cos(q.y),sin(q.y))*q.x));}return cut_(p,d2);}
vec3 o1(vec3 p){vec3 r=N3();vec2 q=pol2(p);for(int i=0;i<8;i++){float a=float(i)*.7854+.3927;r=A(r,length(vec3(abs(p.x)-.0068,vec2(cos(a),sin(a))*.1390-vec2(cos(q.y),sin(q.y))*q.x))-.0052,IRON,0.);}return r;}
vec3 o2(vec3 p){vec3 r=N3();vec2 q=pol2(p);r=A(r,max(length(vec2(q.x-.1330,abs(p.x)-.0050))-.0032,-9.),GOLD,.1);float a=1.5708,m=mod(q.y+a*.5,a)-a*.5;vec3 e=vec3(abs(p.x)-.0078,sin(m)*q.x,cos(m)*q.x-.1480);r=A(r,sdEll(e,vec3(.0050,.0095,.0072)),GEM,0.);r=A(r,max(abs(length(e.yz*vec2(.8,1.))-.0088)-.0020,abs(e.x)-.0028),GOLD,.1);r=ringy(r,p,0.,.0172,.0028,GOLD);return r;}
vec3 o3(vec3 p){vec3 r=N3();vec2 q=pol2(p);float w=6.2832/6.,m=mod(q.y+.4+w*.5,w)-w*.5;vec3 e=vec3(p.x,sin(m)*q.x,cos(m)*q.x);r=A(r,sdCone(e*vec3(1.4,1.,1.),vec3(0.,0.,.134),vec3(0.,.018,.104),.0062,.0008),GLOW,0.);return r;}
vec3 all_(vec3 p){return bar(p);}
