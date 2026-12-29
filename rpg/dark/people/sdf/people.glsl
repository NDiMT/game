// What the living wear. Bodies are those of bake/people.py (1.80 m, arms hanging): a garment is a closed form round them, the skin comes out at neck and cuffs.
// the trunk with sloping shoulders; off: how loose
float trunk(vec3 p,float off,float waist){float w=mix(.150-waist,.178,smoothstep(1.08,1.32,p.y))*(1.-.55*smoothstep(1.40,1.54,p.y));w=mix(w,.158,smoothstep(1.10,.98,p.y));float d=(length(vec2(p.x/w,(p.z-.004+.010*smoothstep(1.35,1.46,p.y))/(w*.74)))-1.)*w*.68;
  vec3 e=vec3(abs(p.x),p.yz);d=smin(d,sdCone(e,vec3(.030,1.468,-.012),vec3(.156,1.402,-.014),.050,.050),.05);return d-off*(.35+.65*smoothstep(1.53,1.44,p.y));}
float shoulder(vec3 p,float ra,float rb){vec3 e=vec3(abs(p.x),p.yz);return sdCone(e,SH(1.),EL(1.),ra,rb);}
// creases where cloth is pulled: round the elbow, under the arm, at the waist
float crease(vec3 p){vec3 e=vec3(abs(p.x),p.yz);float a=sin(p.y*88.+9.*e.x+3.*sin(p.z*21.+e.x*30.)),b=sin(p.y*61.-p.x*44.+2.*sin(p.z*33.));return .0030*a*(smoothstep(.10,.02,abs(p.y-1.150))+.5*smoothstep(.10,.0,abs(p.y-1.31)))+.0024*b*smoothstep(.13,.0,abs(p.y-1.10));}
// the chest without sleeves; those are parts of their own, on the bones of the arms
float coat(vec3 p,float off,float ra,float rb,float waist){float d=trunk(p,off,waist);return d+crease(p)*.7+.0022*sin(atan(p.x,p.z)*13.+p.y*17.)*smoothstep(1.42,1.20,p.y);}
#define UQ vec3 r=N3();float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);float x=q.x/L,a=atan(q.y,q.z);
float arm_(vec3 p,vec3 q,float s,float ra,float rb){ra=.046+(ra-.054)*.55;return min(sdCone(p,SH(s)+vec3(-s*.010,-.022,-.004),EL(s),ra,rb),length(p-EL(s))-rb*.97)-.0030*sin(q.x*70.+3.*sin(atan(q.y,q.z)*2.+s))*(.5+smoothstep(.12,.24,q.x));}
float nape(vec3 p,float R,float h,float lean){vec3 q=p-vec3(0.,1.505,.000);q.z-=.16*q.y;float a=atan(q.x,q.z);float l=length(q.xz*vec2(1.,.94))-R-lean*max(q.y,0.);return max(max(l,-(l+.009)),max(q.y-h-.012*cos(a+3.14159),-.05-q.y));}
#define FQ vec3 r=N3();float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/L,0.,1.15);float a=atan(q.y,q.z);
#define SQB float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);float x=clamp(q.x/L,0.,1.);float a=atan(q.y,q.z);
// a sleeve from the elbow to the wrist with a cuff
vec3 cuffed(vec3 p,float s,float ra,float rb,float m,float mc,float wide){FQ;float R=mix(ra,rb,x)+wide*x*x;float d=max(length(q.yz)-R-.0028*sin(q.x*96.+3.*sin(a*2.+s))*(1.-x*.7),max(q.x-L*.95,-.045-q.x));r=A(r,d*.8,m,.12+.5*smoothstep(.75,1.,x)*.4);
  float c=length(q.yz)-R-.0045;r=A(r,max(max(c,-(c+.010)),abs(q.x-L*.915)-.022)*.8,mc,.10);r=A(r,max(length(q.yz)-R+.012,q.x-L*.93)*.8,VOID,0.);return r;}
// legs: trousers from the hip to below the knee, boots with a turned top
vec3 trousers(vec3 p,float s,float m){vec3 r=N3();float d=min(sdCone(p,HP(s)+vec3(s*.004,.03,0.),KN(s),.096,.066),sdCone(p,KN(s),AN(s)+vec3(0.,.02,0.),.066,.054));d+=.0036*sin(p.y*70.+4.*sin(p.x*40.+p.z*25.))*smoothstep(.16,.0,abs(p.y-.48))+.0024*sin(p.y*33.+p.z*30.);r=A(r,max(d,max(p.y-1.02,.22-p.y))*.85,m,.15+.25*smoothstep(.5,.35,p.y));
  return r;}
vec3 boots(vec3 p,float s,float m,float top){vec3 r=boot(p,s,m);SQB float R=mix(.066,.052,smoothstep(0.,.8,x))+.006*sin(x*3.1)-.0026*(1.-abs(sin(q.x*52.+1.6*sin(a+s)))*1.4)*smoothstep(.5,.9,x);float d=max(length(q.yz)-R,max(top-q.x,q.x-L*1.02));r=A(r,d*.8,m,.35);
  r=A(r,max(abs(length(q.yz)-R)-.0065,abs(q.x-top-.016)-.017)*.8,HIDE,.25);r=A(r,max(length(q.yz)-R+.008,q.x-L)*.8,VOID,0.);return r;}
vec3 bare(vec3 p,float s){return N3();}
// what goes round the waist: a belt of leather with its buckle
vec3 belt(vec3 r,vec3 p,float off,float y,float h,float waist,float m){float d=trunk(p,off,waist),yy=p.y-y-.10*p.z;r=A(r,max(max(d-.007,-(d+.006)),abs(yy)-h)*.75,m,.2+.4*smoothstep(h*.6,h,abs(yy)));vec3 q=vec3(p.x+.012,yy,p.z-(.110+off));if(p.z>0.){float z=abs(d-.009)-.0035;r=A(r,max(max(abs(max(abs(q.x)-.017,abs(q.y)-h*1.05))-.0042,z),-1.)*.8,GOLD,.25);r=A(r,max(max(abs(q.y)-.0030,abs(q.x)-.016),z)*.8,GOLD,.4);}return r;}
