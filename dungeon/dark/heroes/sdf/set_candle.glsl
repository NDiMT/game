// CANDLE VIGIL: he has not blown them out since. A crown of candles, wax over cloth and iron.
vec3 helm(vec3 p){HQ r=faceonly(q);float op,d=hood(q,.012,-1.,op);op-=.006;r=hooded(r,q,d,op,CLOTH,CLOTHB,.200);
  float bn=length(q.xz*vec2(1.02,.93)-vec2(0.,-.016))-.1240,by=q.y-.060;r=A(r,max(shell(bn,.026),abs(by)-.0070)*.75,IRON,.3);r=A(r,band(bn,.0060,by,.0120)*.75,GOLD,.15);
  for(int i=0;i<8;i++){float f=float(i)*.7854+.3927,h=.050+.062*h11(float(i)+2.);vec3 o=vec3(sin(f)*.1090,.064,cos(f)*.1180-.016);r=candle(r,q,o,h,.0165);float dl=.030+.05*h11(float(i)*3.);r=A(r,sdCone(q,o+vec3(sin(f)*.014,.004,cos(f)*.014),o+vec3(sin(f)*.017,-dl,cos(f)*.017),.0085,.0055),WAX,.1);}
  r=candle(r,q,vec3(0.,.112,-.020),.085,.0230);r=A(r,sdEll(q-vec3(0.,.110,-.020),vec3(.052,.026,.052)),WAX,.15);r=A(r,sdCone(q,vec3(.020,.115,.012),vec3(.034,.070,.070),.0110,.0070),WAX,.1);r=A(r,sdCone(q,vec3(-.030,.115,.0),vec3(-.062,.075,.050),.0100,.0060),WAX,.1);
  HEND}
vec3 chest(vec3 p){vec3 r=under(N3(),p,CLOTH);float a=atan(p.x,p.z),b=tb(p),ax=abs(p.x);r=A(r,max(max(b-.015-.006*folds(a,14.,.2,p.y),-(b+.002)),abs(p.y-1.235)-.205)*.65,CLOTH,.18);
  float st=max(abs(ax-.060-.10*max(p.y-1.36,0.))-.026,max(-p.z,max(p.y-1.450,1.03-p.y)));r=A(r,max(max(b-.024,-(b-.008)),st)*.65,CLOTHB,.12);r=A(r,max(max(b-.027,-(b-.010)),max(abs(st+.003)-.0040,-p.z))*.65,GOLD,.2);
  // the tray of iron on chains, with what burns before his heart
  r=A(r,chain(p,vec3(-.085,1.440,.095),vec3(-.050,1.285,.160),.0120,.0030)*.8,IRON,.3);r=A(r,chain(p,vec3(.085,1.440,.095),vec3(.050,1.285,.160),.0120,.0030)*.8,IRON,.3);
  vec3 g=p-vec3(0.,1.272,.150);r=A(r,sdRBox(g,vec3(.070,.0060,.032),.004),IRON,.3);r=A(r,max(sdRBox(g,vec3(.075,.0100,.037),.004),-sdRBox(g,vec3(.066,.03,.028),.004)),GOLD,.2);
  r=candle(r,p,vec3(-.042,1.280,.156),.040,.0135);r=candle(r,p,vec3(.002,1.280,.160),.066,.0150);r=candle(r,p,vec3(.044,1.280,.154),.030,.0135);r=A(r,sdCone(p,vec3(.004,1.275,.184),vec3(.006,1.215,.180),.0095,.0060),WAX,.1);r=A(r,sdCone(p,vec3(-.044,1.275,.182),vec3(-.046,1.235,.180),.0085,.0055),WAX,.1);
  {float l=length(p.xz*vec2(.88,1.)-vec2(0.,-.006))-.098;r=A(r,(length(vec2(l,p.y-1.468))-.020-.004*sin(a*8.))*.7,CLOTHB,.3);}
  r=sash(r,p,.022);return girdle(r,p,.024,LEATHER);}
vec3 uparm(vec3 p,float s){ARMQ r=sleeve(r,p,s,.062,.054,CLOTH,.005);r=A(r,cup(c,q,.092),IRON,.25);r=cupedge(r,c,q,.092);vec3 o=vec3(s*.040,.088,0.);r=A(r,max(length((c-o).xz)-.058,abs(c.y-o.y)-.0055),IRON,.3);r=A(r,max(abs(length((c-o).xz)-.058)-.0052,abs(c.y-o.y-.002)-.0085),GOLD,.2);
  r=candle(r,c,o+vec3(0.,.004,0.),.082,.0180);r=candle(r,c,o+vec3(s*.034,.004,.018),.044,.0135);r=candle(r,c,o+vec3(-s*.012,.004,-.036),.056,.0140);for(int i=0;i<3;i++){float f=(float(i)-1.)*.8;vec3 u=vec3(s*cos(f),0.,sin(f));r=A(r,sdCone(c,o+u*.052,o+u*.068+vec3(0.,-.065-.03*float(i==1),0.),.0120,.0065),WAX,.1);}
  r=A(r,max(abs(length(q.yz)-.060)-.007,abs(q.x-L*.82)-.0065),GOLD,.2);return r;}
vec3 forearm(vec3 p,float s){FOREQ r=wraps(r,q,L,a,.048,.037,32.,CLOTH);r=cuffring(r,q,L*.80,.056,.026,IRON);r=A(r,max(length(q.yz)-.052,abs(q.x-L*.22)-.010)*.8,LEATHER,.3);for(int i=0;i<4;i++){float f=float(i)*1.571+.6;vec2 u=vec2(sin(f),cos(f))*.057;r=A(r,sdCone(q,vec3(L*.86,u),vec3(L*(.62-.10*h11(float(i))),u*1.02),.0100,.0055),WAX,.1);}return r;}
vec3 hand(vec3 p,float s){vec3 q=fist(p,s);vec3 r=glove(p,s,CLOTHB,LEATHER,.0002);r=A(r,sdEll(q-vec3(.072,.010,.050),vec3(.010,.026,.020)),WAX,.1);r=A(r,sdCone(q,vec3(.072,-.010,.045),vec3(.070,-.038,.020),.0085,.0050),WAX,.1);return r;}
vec3 shin(vec3 p,float s){SHINQ r=wraps(r,q,L,a,.057,.044,28.,CLOTH);r=A(r,max(ngon(q.yz,8.,.063-.010*x),max(-q.y+.005,abs(q.x-L*.46)-L*.30))*.75,IRON,.25);r=A(r,max(max(abs(ngon(q.yz,8.,.063-.010*x))-.0062,abs(abs(q.x-L*.46)-L*.30)-.0055),-q.y)*.75,GOLD,.2);r=A(r,sdCone(q,vec3(L*.18,.060,.010),vec3(L*.46,.060,.012),.0110,.0060),WAX,.1);return r;}
vec3 foot(vec3 p,float s){vec3 a=AN(s);vec3 r=boot(p,s,LEATHER);r=A(r,max(length((p-a).xz)-.060,abs(p.y-a.y-.040)-.0065),GOLD,.2);r=A(r,sdEll(p-a-vec3(s*.01,.005,.080),vec3(.030,.018,.034)),WAX,.1);return r;}
