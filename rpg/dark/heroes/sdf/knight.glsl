// THE KNIGHT: bright plate over mail, a torn crimson surcoat, a helmet with a comb and a crimson tail, the skull in its opening.
vec3 head(vec3 p){vec3 q=(p-SKULL)/1.07;vec3 r=skull(q);r.x=max(r.x,max(q.y-.052,-.012-q.z));vec3 e=mirrorx(q);float ax=e.x;      // what the helmet hides is not made
  // helmet: open before the face; a comb, a peak between the eyes, a long tail over the neck, one cheek plate - the other was struck away
  vec3 k=q-vec3(0.,.014,-.016);float back=smoothstep(.02,-.06,k.z);float dome=length(k*vec3(1.09,.99,.905))-.1035;float side=length(k.xz*vec2(1.09,.905))-.1035;
  float body=mix(dome,side,smoothstep(.01,-.02,k.y))-back*.75*max(-k.y-.050,0.)-.018*back*smoothstep(.0,-.05,k.y);
  float edge=q.y-(.026-.26*ax*smoothstep(.0,.03,ax)*.12+.030*smoothstep(.012,.0,ax)*-1.35)*smoothstep(-.03,.03,k.z)-mix(-.112-.12*max(-k.z-.05,0.),0.,smoothstep(-.03,.03,k.z));
  float sh=max(max(body,-max(body+.0065,max(-.020-k.z,q.y-.046))),-edge);sh=max(sh,-.150-q.y);if(k.z<-.019&&q.y<-.02)r=A(r,sh+.0030,VOID,0.);r=A(r,sh*.72,IRON,.12);
  r=A(r,max(max(abs(body-.0010)-.0060,-edge-.001),edge-.0085)*.7,GOLD,.2);                                                     // its border
  float nas=max(max(ax-.0066+.05*max(.0-q.y,0.),abs(q.z-.1015+.35*max(-q.y-.01,0.)*-1.*.3)-.0050),max(q.y-.03,-.052-q.y));r=A(r,nas*.8,IRON,.05);
  float ch=max(max(length(e.xz*vec2(1.12,.90)-vec2(0.,-.012))-.0990-.05*max(-q.y-.05,0.),-(length(e.xz*vec2(1.12,.90)-vec2(0.,-.012))-.0930-.05*max(-q.y-.05,0.))),max(max(-.122+.55*max(q.z-.045,0.)-q.y,q.y-.022),max(-.030-q.z,q.z-.078+.30*max(q.y+.05,0.)-.25*max(-q.y-.06,0.))));
  if(q.x>0.){r=A(r,ch*.7,IRON,.15);r=A(r,length(q-vec3(.0925,.000,.018))-.0085,GOLD,.2);}
  r=A(r,max(max(body-.0050,-body-.003),max(abs(k.y-.040+.10*k.z)-.0070,-edge))*.75,IRON,.05);
  for(int i=0;i<9;i++){float b=(float(i)-4.)*.60;vec3 c=k-vec3(sin(b)*.0915,.040,cos(b)*.1090);c.y+=.10*k.z;r=A(r,length(c)-.0056,GOLD,.3);}
  float R=length(k.yz*vec2(.99,.905));float comb=max(ax-.0058-.12*max(.118-R,0.),max(R-.1215-.020*smoothstep(.05,-.08,k.z),.09-R));comb=max(comb,.030-k.y-.0*k.z);r=A(r,comb*.8,IRON,.0);r=A(r,max(max(ax-.0085,abs(R-.1180-.020*smoothstep(.05,-.08,k.z))-.0042),.032-k.y)*.8,GOLD,.1);
  {vec2 c=mat2(.8,.6,-.6,.8)*(vec2(k.z,k.y)-vec2(.040,.070));float cut=max(max(abs(c.y)-.0050*(1.-abs(c.x)/.05),abs(c.x)-.05),k.x);r.x=max(r.x,-max(cut,-(body+.0085)));}                                   // a cut through the brow on his right
  r.x*=1.07;
  // gorget
  {vec3 g=p-vec3(0.,1.482,.004);float gr=length(g.xz*vec2(.90,1.))-.098-.14*max(-g.y,0.)-.10*max(g.y,0.);r=A(r,max(max(gr,-max(gr+.0070,.012-g.y)),abs(g.y)-.034)*.75,IRON,.15);r=A(r,max(abs(gr)-.0060,abs(g.y-.034)-.0055)*.75,GOLD,.3);}
  return r;}
// the crimson tail of the helmet: a broad torn cloth and strands of horsehair, hangs on the bone "plume"
vec3 plume(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,1.775,-.110);float t=clamp(-q.y/.40,0.,1.);float zc=-.055*sin(t*2.6)-.075*t,x=q.x-.018*sin(t*7.+1.);float w=.022+.040*sin(min(t*1.5,1.)*2.2)*(1.-.35*t);
  float hem=-.36+.10*abs(fract(q.x*24.)-.5)*2.-.06*sin(q.x*31.);float ridge=.009*(abs(sin(x*95.+t*5.))*1.6-1.);float d=max(max(abs(q.z-zc-ridge)-.0125*(1.-t*.4),abs(x)-w),max(q.y-.012,hem-q.y));r=A(r,d*.62,CLOTH,.25);
  r=A(r,(length(vec3(q.x,q.y*1.3,q.z+.004))-.0205),GOLD,.3);r=A(r,max(length(q.xz-vec2(0.,zc))-.026,abs(q.y+.045)-.010)*.8,GOLD,.35);return r;}
float brst(vec3 p){float ax=abs(p.x);float b=.062*smoothstep(1.03,1.19,p.y)*smoothstep(1.50,1.24,p.y);return .098+b-ax*.26-max(ax-.085,0.)*.75-max(ax-.135,0.)*1.0+max(.018-ax,0.)*.45;}
vec3 chest(vec3 p){vec3 r=N3();float ax=abs(p.x),a=atan(p.x,p.z);
  float w=mix(.142,.186,smoothstep(1.06,1.34,p.y))*(1.-.55*smoothstep(1.39,1.50,p.y));float b=(length(vec2(p.x/w,(p.z+.005)/(w*.68)))-1.)*w*.62+.003*sin(a*9.+p.y*34.);{float hole=length((p-vec3(-.105,1.130,.085))*vec3(1.,.72,.7))-.070-.010*abs(sin(a*17.))-.008*sin(p.y*70.);r=A(r,max(max(b,abs(p.y-1.25)-.215),-hole)*.8,MAIL,.3);r=A(r,max(b+.026,abs(p.y-1.25)-.2)*.8,VOID,0.);for(int i=0;i<4;i++){float y=1.075+float(i)*.040;vec2 e=vec2(length(vec2(p.x/.132,p.z/.092))-1.,p.y-y-.10*(p.z-.05)+.012*sin(p.x*9.));r=A(r,max((length(e*vec2(.10,1.))-.0115)*.8,-p.z),BONE,.2);}}
  // breastplate and back, keeled; a gold edge at neck and arms
  float pw=mix(.150,.202,smoothstep(1.05,1.36,p.y))*(1.-.35*smoothstep(1.41,1.52,p.y));float pl=(p.z-brst(p))*.72;
  float cut=max(ax-pw+.35*max(p.y-1.37,0.),max(p.y-1.452+.5*max(.085-ax,0.),1.045+.10*ax-p.y));cut=max(cut,-(length((p.xy-vec2(-.150,1.105))*vec2(1.,.8))-.098-.022*abs(fract(atan(p.x+.15,p.y-1.105)*2.1)-.5)));float sh=max(max(pl,-(p.z-.0)),cut);
  sh+=.014*smoothstep(.05,.0,length(p-vec3(-.085,1.30,.12)));r=A(r,sh*.75,IRON,.12);
  r=A(r,max(max(abs(pl)-.0068,abs(max(ax-pw+.35*max(p.y-1.37,0.),p.y-1.452+.5*max(.085-ax,0.))+.004)-.0052),max(-p.z,1.1-p.y))*.75,GOLD,.25);
  float bk=(-p.z-.098-.030*smoothstep(1.10,1.34,p.y)+ax*.22+max(ax-.10,0.)*.7)*.75;r=A(r,max(max(bk,p.z),max(ax-pw,max(p.y-1.46,1.06-p.y)))*.75,IRON,.2);
  // the surcoat over it: torn open on his right, its edge folded back; the sign on it: an upright blade in a broken ring
  float edge=p.x+.040+.25*(p.y-1.25)+.012*sin(p.y*50.)+.010*abs(fract(p.y*23.)-.5);float sc=pl-.0125-.0045*folds(p.x*17.,2.,.6,p.y);float cl=max(max(sc,-(pl-.0015)),max(max(-edge,ax-pw+.010),max(p.y-1.415+.5*max(.085-ax,0.),1.04-p.y)));cl=max(cl,-p.z+.01);
  vec2 s=p.xy-vec2(.055,1.270);float ring=max(abs(length(s)-.047)-.0055,-(abs(atan(s.x,-s.y)+.7)-.42));float bl=max(abs(s.x)-.0062+max(-s.y-.055,0.)*.35,abs(s.y+.005)-.076);bl=min(bl,max(abs(s.x)-.024,abs(s.y-.038)-.0058));bool gold=min(ring,bl)<0.;
  r=A(r,cl*.62,gold?BRAID:CLOTH,.2+.3*smoothstep(.02,.0,edge));
  r=A(r,max(max(abs(pl-.012)-.0052,abs(edge-.004)-.0060),max(p.y-1.39,1.05-p.y))*.6,CLOTH,.75);
  // the strap of his shield across the chest
  float st=dot(p-vec3(0.,1.27,0.),normalize(vec3(.62,.78,0.)));r=A(r,max(max(pl-.0200,-(pl-.008)),max(abs(st)-.0135,max(ax-.17,-p.z)))*.7,LEATHER,.2);r=A(r,max(sdRBox(p-vec3(-.050,1.310,brst(vec3(-.050,1.310,0.))+.028),vec3(.021,.021,.0055),.002),-(max(abs(p.x+.050),abs(p.y-1.310))-.0115)),GOLD,.3);
  return r;}
vec3 hips(vec3 p){vec3 r=N3();float a=atan(p.x,p.z);float w=mix(.172,.140,smoothstep(.86,1.10,p.y));float b=(length(vec2(p.x/w,p.z/(w*.74)))-1.)*w*.70;
  float hem=.76+.020*sin(a*5.+1.)+.012*sin(a*13.);r=A(r,max(b+.004*sin(a*11.),max(p.y-1.115,hem-p.y))*.75,MAIL,.3);
  for(int i=0;i<3;i++){float y=1.035-float(i)*.052,f=b-.010-.010*float(i)-.10*max(y-p.y,0.);float s=max(max(f,-(f+.008)),abs(p.y-y)-.030);r=A(r,s*.75,IRON,.15+.1*float(i));r=A(r,max(max(f-.0028,-f-.003),abs(p.y-y+.027)-.0045)*.75,i==2?GOLD:IRON,.2);}
  for(int k=0;k<2;k++){float s=float(k)*2.-1.;float L;vec3 q=loc(p,vec3(s*.105,.90,.085),vec3(s*.125,.735,.105),vec3(s*.45,0.,1.),L);r=A(r,lame(q,-.01,L*.55,.062,.004,-.012),IRON,.2);r=A(r,lame(q,L*.48,L,.060,-.018,-.012),IRON,.2);r=A(r,lame(q,L*.40,L*.47,.0655,.0,-.014),GOLD,.3);}
  r=A(r,max(max(b-.027,-(b-.010)),abs(p.y-1.083+.04*p.x)-.0190)*.75,LEATHER,.3);
  vec3 k=p-vec3(-.005,1.083,.134);r=A(r,max(length(k*vec3(1.,1.,1.4))-.030,-(length(k.xy)-.0165)),GOLD,.2);r=A(r,sdCaps(k,vec3(0.,-.026,.012),vec3(0.,.022,.012),.0042),GOLD,.1);
  r=A(r,sdRBox(p-vec3(.150,1.00,.060),vec3(.034,.046,.030),.012),LEATHER,.4);r=A(r,sdRBox(p-vec3(.153,1.022,.078),vec3(.036,.024,.018),.006),LEATHER,.2);
  return r;}
vec3 skirtf(vec3 p){vec3 r=N3();vec3 q=p-vec3(.012,0.,0.);float d=rag(q,1.075,.435,.120,.158,.158,.180,1.7,.085);vec2 s=q.xy-vec2(0.,.71);float m=CLOTH,ax=abs(q.x);float t=clamp((1.075-p.y)/.6,0.,1.);if(abs(ax-mix(.120,.158,t)+.020)<.0085)m=BRAID;r=A(r,d,m,.2+.55*smoothstep(.56,.43,p.y));return r;}
vec3 cape(vec3 p){vec3 r=N3();vec3 q=vec3(p.x-.03,p.y,-p.z);float d=rag(q,1.455,.30,.150,.235,.128,.215,4.2,.16);r=A(r,d,CLOTH,.2+.55*smoothstep(.60,.34,p.y));
  float a=atan(p.x,p.z+.02);r=A(r,(length(vec2(length((p.xz+vec2(0.,.022))*vec2(.80,1.))-.112,p.y-1.468-.02*p.z))-.022-.005*abs(sin(a*7.+p.y*30.)))*.75,CLOTH,.3);return r;}
vec3 uparm(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,SH(s),EL(s),vec3(s,.15,.18),L);r=A(r,sdCone(p,SH(s),EL(s),.058,.046)+.003*sin(q.x*60.),MAIL,.3);
  // the shoulder: a great cup with a standing guard, three plates below it
  vec3 c=p-SH(s)-vec3(s*.018,.004,-.002);float l=length(c*vec3(.96,1.10,.86))-.108;float cup=max(max(l,-(l+.009)),max(-(q.y+.034),q.x-.036));r=A(r,cup*.8,IRON,.12);
  r=A(r,max(max(abs(l)-.0062,abs(q.x-.033)-.0062),-(q.y+.034))*.8,GOLD,.2);r=A(r,max(max(abs(l)-.0050,abs(c.z)-.0050-.02*max(.05-c.y,0.)),max(-q.y+.02,q.x-.03))*.8,IRON,.0);
  {vec3 u=normalize(vec3(s*.90,-.44,0.));float h=s>0.?.158:.134;float d=dot(c,u)+.012;float w=.105-.32*max(length(c.xy)-.09,0.);float rd=max(abs(d)-.0052,max(max(length(c*vec3(1.,1.,.8))-h,.085-length(c)),abs(c.z)-w));rd=max(rd,-c.y+.02);r=A(r,rd*.8,IRON,.05);
   r=A(r,max(max(abs(d)-.0075,abs(length(c*vec3(1.,1.,.8))-h+.004)-.0050),max(-c.y+.02,abs(c.z)-w))*.8,GOLD,.1);}
  for(int i=0;i<3;i++){float f=float(i),t0=.022+f*.036;r=A(r,lame(q-vec3(0.,.010,0.),t0,t0+.050,.0870-f*.0070,.012,.012),IRON,.15+.08*f);}
  vec3 e=p-EL(s);r=A(r,sdEll(e-vec3(s*.008,0.,-.014),vec3(.050,.056,.054)),IRON,.15);r=A(r,max(length(e-vec3(s*.044,0.,0.))-.062,abs(e.x-s*(.048-e.z*.2))-.0052)*.8,IRON,.1);r=A(r,length(e-vec3(s*.052,0.,0.))-.0110,GOLD,.2);
  return r;}
vec3 forearm(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,EL(s),WR(s),vec3(s,.0,.2),L);float x=clamp(q.x/L,0.,1.);r=A(r,sdCone(p,EL(s),WR(s),.040,.032),MAIL,.4);
  float v=ngon(q.yz,8.,mix(.054,.039,x)+.006*sin(x*3.1));r=A(r,max(v,max(.030-q.x,q.x-L*.80))*.8,IRON,.12);r=A(r,max(v-.0035,abs(q.x-L*.30)-.009)*.8,LEATHER,.2);
  float cr=.038+.024*pow(clamp((L*1.0-q.x)/.095,0.,1.),1.4);float cu=ngon(q.yz,10.,cr);r=A(r,max(max(cu,-(cu+.007)),max(L-.085-q.x,q.x-L*1.03))*.75,IRON,.1);r=A(r,max(abs(cu)-.0042,abs(q.x-L+.083)-.0052)*.75,GOLD,.2);return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=handbone(N3(),q,IRON,.0022);r=A(r,sdRBox(q-vec3(.058,-.002,.036),vec3(.020,.056,.040),.012),IRON,.1);r=A(r,max(abs(q.x-.066)-.018,max(abs(q.z-.010)-.0045,abs(q.y)-.058))*.8,GOLD,.2);return r;}
vec3 thigh(vec3 p,float s){vec3 r=N3();float L;vec3 q=loc(p,HP(s),KN(s),vec3(0.,0.,1.),L);r=A(r,sdCone(p,HP(s),KN(s),.080,.056),MAIL,.4);r=A(r,lame(q,L*.30,L*.84,.078,-.006,-.004),IRON,.15);
  vec3 k=p-KN(s);r=A(r,sdEll(k-vec3(0.,.0,.014),vec3(.060,.066,.062)),IRON,.1);r=A(r,max(length(k.yz)-.070,abs(k.x-s*.054)-.0065)*.8,IRON,.1);r=A(r,sdCone(k,vec3(0.,.0,.066),vec3(0.,.010,.092),.016,.004),GOLD,.1);return r;}
vec3 shin(vec3 p,float s){vec3 r=N3();if(s>0.){r=shinbone(r,p,s);float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);float a=atan(q.y,q.z);float c=length(q.yz)-.046-.004*sin(a*4.+q.x*30.);
    for(int i=0;i<4;i++)r=A(r,max(length(q.yz)-.047+.002*float(i%2),abs(q.x-L*(.52+.10*float(i))-.012*sin(a+float(i)*2.))-.0165)*.8,CLOTHB,.3+.1*float(i));r=A(r,rag((p-vec3(s*.105+.02,0.,-.10)).xyz*vec3(1.,1.,1.),.285,.12,.020,.016,.055,.045,2.,.03),CLOTHB,.4);return r;}
  float L;vec3 q=loc(p,KN(s),AN(s),vec3(0.,0.,1.),L);float x=clamp(q.x/L,0.,1.);r=A(r,sdCone(p,KN(s),AN(s),.050,.042),MAIL,.4);float v=ngon(q.yz,8.,mix(.060,.046,x)+.012*sin(x*3.1));v=min(v,max(abs(q.z)*.8+q.y*.6-.036-.01*sin(x*3.1),v-.008));
  r=A(r,max(v,max(.045-q.x,q.x-L*.95))*.8,IRON,.12);r=A(r,max(v-.0036,abs(q.x-L*.93)-.008)*.8,GOLD,.2);r=A(r,max(v-.0036,abs(q.x-L*.34)-.009)*.8,LEATHER,.3);return r;}
vec3 foot(vec3 p,float s){vec3 r=N3(),a=AN(s);vec3 q=p-vec3(a.x+s*.008,0.,0.);
  for(int i=0;i<5;i++){float f=float(i),z=-.035+f*.040,h=.105-.017*f;float d=max(max(abs(q.x)*(.95+.10*f)+q.y*.42-.062+.004*f,q.y+.20*(q.z-z)-h),max(z-.004-q.z,q.z-z-.047+max(abs(q.x)-.01,0.)*.5));d=max(d,-q.y);r=A(r,d*.75,IRON,.15);}
  r=A(r,sdRBox(q-vec3(0.,.010,.052),vec3(.042,.010,.122),.008),LEATHER,.6);r=A(r,sdEll(p-a-vec3(0.,.004,-.01),vec3(.050,.045,.052)),IRON,.15);r=A(r,sdCone(p,vec3(a.x,.035,-.06),vec3(a.x,.030,-.09),.022,.012),IRON,.1);return r;}
