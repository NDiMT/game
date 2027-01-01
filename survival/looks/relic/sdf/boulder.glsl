//@ fn=boulder box=-1.1,-1.25,-1,1.1,1,1 cell=.036 tris=1000 aoh=.1 crease=.72 edge=.06
vec3 boulder(vec3 p){vec3 q=ry(p,.4);float d=sdEll(q,vec3(1.02,.66,.82));                 // a field stone pulled out like a tooth: flat breaks above, earth and torn roots below
 d=max(d,dot(q,normalize(vec3(.9,.42,.3)))-.66);d=max(d,dot(q,normalize(vec3(-.8,.55,.3)))-.62);d=max(d,dot(q,normalize(vec3(-.35,.10,.9)))-.58);d=max(d,dot(q,normalize(vec3(.55,.25,.80)))-.58);d=max(d,dot(q,normalize(vec3(.6,-.5,-.7)))-.62);d=max(d,dot(q,normalize(vec3(-.30,1.,.35)))-.52);d=max(d,dot(q,normalize(vec3(.55,.9,.15)))-.52);
 float crk=abs(q.x*.8+q.y*.45+.07*sin(q.y*9.)+.12);d+=.06*sst(.05,.0,crk)*step(0.,q.z);d+=chis(q,1.5)*.07-.03;
 float e=q.y+.30+.10*sin(q.x*5.)+.06*sin(q.z*9.);float er=sst(.05,-.05,e);d-=.05*er*vnoise(q*7.);
 float moss=sst(.56,.62,q.y*.9+.50*vnoise(q*2.7+2.));vec3 r=vec3(d-.02*moss,moss>.5?ID(12):er>.5?ID(38):ID(11),.15+.6*vnoise(q*4.));
 for(float i=0.;i<9.;i++){float a=i*2.4,s=.12+.05*i;vec3 o=vec3(cos(a)*s*1.2,-.46+.10*s,sin(a)*s);r=M3(r,vec3(stick(q,o,o+vec3(cos(a)*.07,-.18,sin(a)*.07),o+vec3(cos(a+1.)*.16,-.28-.22*hsh(i),sin(a+1.)*.16),.035,.010),ID(25),.6));}
 vec3 a=rz(q,.12);float k=length(vec2(max(d-.02,0.),a.y-.10-.03*sin(a.x*3.)))-.040;k=min(k,length(vec2(max(d-.02,0.),a.x+.16+.02*sin(a.y*7.)))-.036);
 k=min(k,sdTorus(rx(q-vec3(0.,-.66,0.),1.57),.10,.045));
 return M3(r,vec3(k,ID(25),tri_((a.x+a.y+a.z)*9.)));}
