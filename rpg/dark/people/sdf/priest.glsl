// The undertaker who also reads the prayers: a black cassock with a row of small buttons, a short cape on the shoulders, a white band at the neck, a cord with beads and the keys of the crypt.
#define OFF .010
#define WA .010
vec3 chest(vec3 p){vec3 r=N3();float d=coat(p,OFF,.060,.058,WA);r=A(r,max(d,max(1.055-p.y,p.y-1.53))*.75,CLOTH,.10);
  if(p.z>0.){r=A(r,max(abs(d-.001)-.003,abs(abs(p.x-.004)-.0125)-.0016)*.7,CLOTH,.6);float i=clamp(floor((p.y-1.02)/.034+.5),0.,13.);vec3 q=vec3(p.x-.004,p.y-1.02-i*.034,0.);float z=d-.004;r=A(r,(length(vec3(q.xy,z))-.0068)*.8,GOLD,.3);}
  // the cape on his shoulders
  float t=clamp((1.530-p.y)/.27,0.,1.2),a=atan(p.x,p.z);vec2 R=mix(vec2(.086,.084),vec2(.262,.176),sin(min(t*2.2,1.)*1.45));float l=(length((p.xz+vec2(0.,.006))/R)-1.)*min(R.x,R.y)+.0075*t*(1.-abs(sin(a*6.+.5*sin(p.y*12.)))*1.5);l=min(l,d-.012);float hem=1.262+.030*cos(a)-.012*abs(sin(a*6.));float op=abs(p.x)-.006-.10*max(1.50-p.y,0.)*step(0.,p.z);
  float c=max(l,max(p.y-1.524,hem-p.y));c=max(c,-max(max(op,-p.z),-(l+.014)));r=A(r,c*.62,CLOTH,.10+.5*smoothstep(.03,.0,p.y-hem));
  r=A(r,nape(p,.0830,.034,.05)*.8,CLOTH,.05);r=A(r,max(nape(p,.0785,.040,.05),-p.z*.2-.02)*.8,CLOTHB,.0);return r;}
vec3 hips(vec3 p){vec3 r=N3();float d=trunk(p,OFF+.004,WA),y=p.y-1.075-.04*p.z;r=A(r,max(max(d-.006-.002*sin(y*260.),-(d+.01)),abs(y)-.034)*.75,CLOTHC,.10);
  vec3 q=p-vec3(-.072,1.0,.136);r=A(r,max(max(abs(q.x)-.021-.018*smoothstep(.05,-.24,q.y),abs(q.z+.004+.10*(q.y+.05)*-.35-.006*sin(q.x*140.))-.006),max(q.y-.06,-.26-q.y))*.7,CLOTHC,.15+.5*smoothstep(-.2,-.26,q.y));return r;}
vec3 robe_(vec3 p){vec3 r=N3();float t,h;float d=robe(p-vec3(0.,0.,-.002),1.09,.050,vec2(.164,.128),vec2(.262,.250),14.,1.3,.036,.022,t,h);r=A(r,d,CLOTH,clamp(.75-h*3.,.06,1.));r=A(r,max(d+.018,p.y-.9),VOID,0.);
  if(p.z>0.){float i=clamp(floor((p.y-.32)/.052+.5),0.,13.);vec3 q=vec3(p.x-.004,p.y-.32-i*.052,0.);r=A(r,(length(vec3(q.xy,d-.002))-.0066)*.6,GOLD,.3);}return r;}
vec3 beads(vec3 p){vec3 r=N3();vec3 a=vec3(.092,1.045,.132);for(int i=0;i<9;i++){float f=float(i);vec3 c=a+vec3(.012*sin(f*.7)+.004*f,-.0175*f,.004*f+.006);r=A(r,length(p-c)-(mod(f,4.)<.5?.0098:.0070),mod(f,4.)<.5?GOLD:WOOD,.2);}
  vec3 q=p-a-vec3(.040,-.205,.044);r=A(r,min(sdRBox(q,vec3(.0052,.034,.0045),.002),sdRBox(q-vec3(0.,.010,0.),vec3(.020,.0052,.0045),.002))*.9,GOLD,.3);
  vec3 k=p-vec3(.150,.985,.088);r=A(r,max(abs(length(k.xy)-.026)-.0032,abs(k.z)-.0032)*.8,IRON,.4);for(int i=0;i<3;i++){float f=float(i)-1.;vec3 u=k-vec3(f*.012,-.026,.004*f);u.xy=mat2(cos(f*.25),sin(f*.25),-sin(f*.25),cos(f*.25))*u.xy;r=A(r,max(length(vec2(u.x,u.z))-.0036,abs(u.y+.036)-.036)*.8,f==0.?GOLD:IRON,.4);r=A(r,sdRBox(u-vec3(.008,-.064,0.),vec3(.009,.009,.0028),.001)*.8,f==0.?GOLD:IRON,.4);}return r;}
vec3 uparm(vec3 p,float s){UQ;return A(r,arm_(p,q,s,.064,.057)*.85,CLOTH,.12);}
vec3 forearm(vec3 p,float s){return cuffed(p,s,.058,.046,CLOTH,CLOTHB,.004);}
vec3 thigh(vec3 p,float s){return N3();}
vec3 foot(vec3 p,float s){return boots(p,s,LEATHER,.16);}
vec3 hand(vec3 p,float s){return N3();}
vec3 shin(vec3 p,float s){return N3();}
