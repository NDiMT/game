// One of the dead the King wore: on its face, long and thin, still in its shroud, reaching ahead (+z). 1.7 m from heel to crown.
#define LINEN 9.
#define ROPE 5.
float e_rib(vec3 p){return .006*sst(.4,1.,sin(p.z*62.));}
float e_trunk(vec3 p){float d=sdEll(p-vec3(0.,.135,.10),vec3(.150,.098,.215));d=smin(d,sdEll(p-vec3(0.,.120,-.16),vec3(.115,.082,.120)),.09);d=smin(d,sdEll(mir(p)-vec3(.135,.150,.250),vec3(.058,.050,.060)),.05);d=smin(d,sdCone(p,vec3(0.,.150,.28),vec3(0.,.165,.40),.046,.038),.03);
 for(int i=0;i<7;i++){float z=-.18+.075*float(i);d=smin(d,length(p-vec3(0.,.222-.9*(z-.08)*(z-.08),z))-.016,.018);}return d-e_rib(p)*step(-.05,p.z)*step(p.z,.27);}
vec2 e_body(vec3 p){vec2 r=vec2(e_trunk(p),FLESH);
 // legs together under the cloth, the feet come out
 vec3 m=mir(p);float g=smin(sdCone(m,vec3(.070,.105,-.20),vec3(.080,.085,-.58),.072,.046),sdCone(m,vec3(.080,.085,-.58),vec3(.060,.060,-.98),.044,.026),.02);g=smin(g,sdCone(m,vec3(.060,.055,-.98),vec3(.075,.028,-1.14),.032,.018),.02);r=U(r,vec2(g,FLESH));
 float n=vnoise(vec3(atan(p.x,p.y-.1)*3.,p.z*3.,2.));float s=smin(e_trunk(p),g,.10)-.020-.010*cos(p.z*46.+5.*p.x+4.*n)-.030*sst(-.55,-.95,p.z);s=max(s,p.z-.10-.07*sin(p.x*17.)-.10*n);s=max(s,-.93-.10*vnoise(vec3(p.x*24.,1.,1.))-p.z);s=max(s,.012-p.y);
 r=U(r,vec2(s*.75,LINEN));float rope=1e3;for(int i=0;i<3;i++){float z=-.18-.24*float(i);rope=min(rope,max(abs(abs(s-.004)-.0)-.011,abs(p.z-z-.05*p.x)-.012));}r=U(r,vec2(rope,ROPE));return r;}
vec2 e_head(vec3 p){vec3 q=p-vec3(0.,.185,.50);float d=sdEll(q,vec3(.078,.086,.105));d=smin(d,sdEll(q-vec3(0.,-.070,.020),vec3(.048,.045,.060)),.04);d=smin(d,sdEll(mir(q)-vec3(.055,-.045,.020),vec3(.022,.018,.035)),.02);d=smax(d,-(length((mir(q)-vec3(.034,-.080,.045))/vec3(1.,1.,1.))-.027),.008);d=smax(d,-sdEll(q-vec3(0.,-.110,-.012),vec3(.026,.036,.030)),.008);
 float h=1e3;for(int i=0;i<8;i++){float f=float(i),a=(f-3.5)*.38;h=min(h,sdCone(q,vec3(sin(a)*.065,.05+.02*cos(a),.0),vec3(sin(a)*.12,-.09-.05*h11(f*3.),.03+.10*h11(f*5.)),.014,.004));}return U(vec2(d,FLESH),vec2(h,HAIR));}
float e_arm(vec3 p,float s){p.x*=s;float d=smin(sdCone(p,vec3(.150,.150,.260),vec3(.270,.125,.500),.040,.030),sdCone(p,vec3(.270,.125,.500),vec3(.220,.055,.760),.032,.021),.02);d=smin(d,sdEll(p-vec3(.215,.036,.815),vec3(.040,.020,.050)),.02);for(int i=0;i<4;i++){float x=(float(i)-1.5)*.024;vec3 a=vec3(.213+x,.038,.850),b=vec3(.211+x*1.7,.052,.905),c=vec3(.210+x*2.,.012,.950);d=smin(d,smin(sdCone(p,a,b,.0125,.011),sdCone(p,b,c,.011,.006),.006),.008);}return d;}
vec2 e_arml(vec3 p){return vec2(e_arm(p,1.),FLESH);}
vec2 e_armr(vec3 p){return vec2(e_arm(p,-1.),FLESH);}
vec2 e_all(vec3 p){return U(e_body(p),e_head(p));}
vec2 e_paint(vec3 p){float n=fbm(p*9.);return vec2(.8*sst(.52,.70,n+.12*sst(.3,-.1,abs(p.z))),.55*sst(.45,.7,fbm(p*5.+7.)));}
