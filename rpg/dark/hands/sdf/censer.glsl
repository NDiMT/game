// The Cleric's censer: a short crozier in the fist; three chains; a vessel like a bell, pierced all round, full of coals. The hanging part is made standing up from the hook: +y is down.
#define CR vec3(0.,.150,-.075)
vec3 crook(vec3 p){vec3 r=N3();r=A(r,max(length(p.xz)-.0120,max(-.150-p.y,p.y-.10))*.9,EBONY,.3);r=wrapd(r,p,-.080,.070,.0160,LEATHER);r=ringy(r,p,.077,.0180,.005,GOLD);r=ringy(r,p,-.086,.0180,.005,GOLD);r=A(r,length(p-vec3(0.,-.165,0.))-.0200,GOLD,.2);r=A(r,sdCone(p,vec3(0.,-.180,0.),vec3(0.,-.205,0.),.0085,.0020),GOLD,.1);
  float d=smin(sdCone(p,vec3(0.,.095,0.),vec3(0.,.160,-.008),.0125,.0110),sdCone(p,vec3(0.,.160,-.008),vec3(0.,.200,-.038),.0110,.0095),.008);d=smin(d,sdCone(p,vec3(0.,.200,-.038),vec3(0.,.188,-.070),.0095,.0080),.008);d=smin(d,sdCone(p,vec3(0.,.188,-.070),vec3(0.,.162,-.080),.0080,.0060),.006);r=A(r,d*.9,GOLD,.15);
  for(int i=0;i<3;i++){float f=float(i);vec3 a=i==0?vec3(0.,.165,-.002):i==1?vec3(0.,.203,-.036):vec3(0.,.196,-.068);r=A(r,sdCone(p,a,a+(i==0?vec3(0.,.022,.026):i==1?vec3(0.,.034,.006):vec3(0.,.020,-.024)),.0062,.0008),GOLD,.05);}r=A(r,link_((p-vec3(0.,.150,-.078)).zyx,.002,.0090,.0030),IRON,.1);return r;}
vec3 cc(vec3 p,float y){vec3 r=N3();vec3 q=p-CR;for(int i=0;i<3;i++){float b=float(i)*2.0944;vec2 o=vec2(sin(b),cos(b))*.0085;r=A(r,chain(q,vec3(o.x,y,o.y),vec3(o.x,y+.085,o.y),.0058,.0019)*.8,GOLD,.25);}return r;}
vec3 c1_(vec3 p){return cc(p,0.);} vec3 c2_(vec3 p){return cc(p,.085);} vec3 c3_(vec3 p){return cc(p,.170);}
float bellw(float y){return .016+.030*smoothstep(.018,.050,y)+.014*smoothstep(.045,.125,y)+.010*smoothstep(.110,.140,y);}
vec3 pot(vec3 p){vec3 r=N3();vec3 q=p-CR-vec3(0.,.255,0.);float y=q.y,l=length(q.xz),a=atan(q.x,q.z);r=A(r,link_(q-vec3(0.,.004,0.),.004,.0085,.0030),GOLD,.1);r=A(r,sdCone(q,vec3(0.,.012,0.),vec3(0.,.026,0.),.0070,.0125),GOLD,.2);
  float R=bellw(y);float w=6.2832/8.,b=mod(a+w*.5,w)-w*.5,x=b*l;float win=max(abs(x)-.0098*(1.-pow(clamp((.098-y)/.040,0.,1.),2.)),max(.060-y,y-.098));win=min(win,length(vec2(mod(a+0.,w)-w*.5,0.)*l+vec2(0.,(y-.048)))-.0042);                                   // pointed windows, small round ones between
  float sh=max(max(l-R,-(l-R+.0050)),max(.020-y,y-.142));r=A(r,max(sh,-win)*.75,GOLD,.25);
  r=A(r,(length(max(abs(vec2(l-R-.002,y-.108))-vec2(.0010,.0025),0.))-.0024),GOLD,.1);r=A(r,(length(max(abs(vec2(l-R-.002,y-.052))-vec2(.0006,.0012),0.))-.0022),GOLD,.1);r=A(r,(length(max(abs(vec2(l-R-.0015,y-.139))-vec2(.0020,.0030),0.))-.0030),GOLD,.05);
  vec2 k=polar(q,8.);r=A(r,sdCone(vec3(k.x,y,k.y),vec3(0.,.104,.058),vec3(0.,.112,.079),.0050,.0008),GOLD,.05);
  r=A(r,(length(q-vec3(0.,.086,0.))*1.-.0420-.0035*sin(q.x*190.)*sin(q.y*170.)*sin(q.z*180.))*.8,COAL,.2);r=A(r,max(l-.054,abs(y-.128)-.004),IRON,.4);
  r=A(r,sdCone(q,vec3(0.,.140,0.),vec3(0.,.158,0.),.0200,.0100),GOLD,.2);r=A(r,length(q-vec3(0.,.164,0.))-.0085,GOLD,.1);return r;}
vec3 o1(vec3 p){vec3 r=N3();r=ringy(r,p,.118,.0155,.004,GOLD);r=studs(r,p,.077,.0205,8.,.0034,GOLD);r=ringy(r,p,-.006,.0175,.003,GOLD);return r;}
vec3 b1(vec3 p){vec3 r=N3();vec3 q=p-CR-vec3(0.,.255,0.);vec2 k=polar(q,8.);r=A(r,sdEll(vec3(k.x,q.y-.156,k.y-.050),vec3(.0055,.0105,.0055)),GOLD,.1);r=A(r,sdCaps(vec3(k.x,q.y,k.y),vec3(0.,.140,.050),vec3(0.,.150,.050),.0016),GOLD,.1);return r;}
vec3 b2(vec3 p){vec3 r=N3();vec3 q=p-CR-vec3(0.,.255,0.);vec2 k=polar(vec3(q.x*.9239-q.z*.3827,q.y,q.x*.3827+q.z*.9239),8.);float R=bellw(.080);r=A(r,sdEll(vec3(k.x,q.y-.078,k.y-R),vec3(.0055,.0085,.0050)),GEM,0.);r=A(r,max(abs(length(vec2(k.x*1.3,q.y-.078))-.0100)-.0022,abs(k.y-R)-.0035),GOLD,.1);return r;}
vec3 b3(vec3 p){vec3 r=N3();vec3 q=p-CR-vec3(0.,.255,0.);vec2 k=polar(q,8.);vec3 e=vec3(k.x,q.y,k.y);r=A(r,sdCone(e,vec3(0.,.036,.030),vec3(0.,.004,.052),.0065,.0008),BLACK,0.);vec2 j=polar(vec3(q.x*.9239-q.z*.3827,q.y,q.x*.3827+q.z*.9239),8.);r=A(r,sdCone(vec3(j.x,q.y,j.y),vec3(0.,.134,.060),vec3(0.,.112,.090),.0060,.0008),GLOW,0.);return r;}
vec3 all_(vec3 p){return AU(crook(p),pot(p));}
