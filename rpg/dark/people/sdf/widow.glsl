// The widow: a dress to the ground laced in front, a shawl crossed on her breast, a kerchief under which she hides her hair and what she knows.
#define OFF .006
#define WA .030
float bust(vec3 p,float d){vec3 e=vec3(abs(p.x),p.yz);return smin(d,sdEll(e-vec3(.064,1.300,.082),vec3(.070,.072,.058)),.07);}
vec3 chest(vec3 p){vec3 r=N3();float d=bust(p,coat(p,OFF,.054,.050,WA));r=A(r,max(d,max(1.055-p.y,p.y-1.54))*.72,CLOTH,.10);
  if(p.z>0.){float w=.020+.16*max(p.y-1.10,0.)*.6;r=A(r,max(abs(d)-.0040,max(abs(p.x)-w,p.y-1.33))*.7,CLOTHB,.2);float y=(p.y-1.06)/.030,i=floor(y),f=fract(y)-.5;float k=abs(p.x)-w;r=A(r,max(abs(d-.004)-.0028,max(abs(f*.030-(mod(i,2.)<.5?1.:-1.)*p.x*.55)-.0026,max(k,max(p.y-1.31,1.06-p.y))))*.7,LEATHER,.2);r=A(r,max(max(abs(d-.003)-.0034,abs(k)-.0030),p.y-1.33)*.7,BRAID,.2);}
  // the shawl: over both shoulders, its ends crossed and tucked in
  float a=atan(p.x,p.z),t=clamp((1.530-p.y)/.28,0.,1.2);vec2 R=mix(vec2(.086,.084),vec2(.246,.168),sin(min(t*2.2,1.)*1.5));float l=(length((p.xz+vec2(0.,.010))/R)-1.)*min(R.x,R.y)+.0060*sin(p.y*95.+a*4.+2.*sin(a*3.))*(.3+t)+.004*sin(a*17.);l=min(l,d-.012);float hem=1.300-.090*smoothstep(1.2,2.9,abs(a))+.018*abs(fract(a*9.)-.5);float v=abs(p.x)-.020-.50*(p.y-1.340);v=mix(v,-.1,step(p.z,0.));
  float c=max(l,max(p.y-1.530,hem-p.y));c=max(c,-max(max(abs(p.x)-.62*max(p.y-1.345,0.),-p.z),-(l+.022)));r=A(r,c*.6,CLOTHB,.10+.7*smoothstep(.035,.0,p.y-hem));
  for(int i=0;i<2;i++){float s=float(i)*2.-1.;vec3 n=normalize(vec3(s*.60,.80,0.));float q=dot(p-vec3(0.,1.235+.004*float(i),0.),n);r=A(r,max(d-.014-.009*float(i)-.0035*sin(q*210.),max(abs(q)-.052,max(-p.z+.02,max(s*p.x-.165,-s*p.x-.10))))*.6,CLOTHB,.15);}return r;}
vec3 hips(vec3 p){vec3 r=N3();float d=trunk(p,OFF+.004,WA),y=p.y-1.075;r=A(r,max(max(d-.006,-(d+.01)),abs(y)-.020)*.75,LEATHER,.25);return r;}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float d=robe(p,1.09,.030,vec2(.142,.112),vec2(.330,.320),17.,3.1,.050,.018,t,h);r=A(r,d,CLOTH,clamp(.85-h*2.6,.06,1.));r=A(r,max(max(d-.004,-(d+.01)),abs(h-.050)-.010)*.8,BRAID,.4);r=A(r,max(d+.020,p.y-.9),VOID,0.);
  float t2,h2;float a=atan(p.x,p.z);float dd=robe(p-vec3(0.,0.,.004),1.092,.36,vec2(.150,.122),vec2(.250,.250),17.,3.1,.034,.02,t2,h2);r=A(r,max(max(dd,-(dd+.012)),(abs(a)-.72)*.16)*.8,CLOTHC,clamp(.25+.6*vnoise(p*9.)*t2,0.,1.));return r;}
vec3 beads(vec3 p){return N3();}
vec3 head(vec3 p){vec3 r=N3();vec3 q=p-vec3(0.,1.682,.018);float d=sdEll(q-vec3(0.,.012,-.004),vec3(.108,.134,.118));float a=atan(q.x,q.z);float nk=length(q.xz*vec2(1.,.94)-vec2(0.,-.020))-.092-.38*max(-q.y-.075,0.);d=smin(d,max(nk,q.y+.05),.05);d+=.0050*(1.-abs(sin(q.y*44.+q.z*34.+5.*q.x*q.x*60.))*1.5)*smoothstep(.09,-.02,q.z)+.0026*sin(a*13.+q.y*20.);
  float op=(length(vec2(q.x/.0800,(q.y+.012)/(q.y>-.012?.082:.112)))-1.)*.080;float cv=max(op,.012-q.z);r=A(r,max(d,max(-cv,-.200-q.y))*.7,CLOTHB,.12+.3*smoothstep(-.12,-.2,q.y));r=A(r,max(abs(op-.002)-.0065,max(abs(d)-.0065,.010-q.z))*.7,CLOTHB,.0);return r;}
vec3 plume(vec3 p){vec3 r=N3();vec3 q=vec3(p.x,p.y,-p.z);r=A(r,rag(q,1.66,1.20,.075,.150,.118,.215,1.4,.10),CLOTHB,.10+.40*smoothstep(1.34,1.20,p.y));return r;}
vec3 uparm(vec3 p,float s){UQ;return A(r,arm_(p,q,s,.060,.050)*.85,CLOTH,.12);}
vec3 forearm(vec3 p,float s){return cuffed(p,s,.050,.040,CLOTH,CLOTHB,.0);}
vec3 thigh(vec3 p,float s){return N3();}
vec3 foot(vec3 p,float s){return boots(p,s,LEATHER,.20);}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
