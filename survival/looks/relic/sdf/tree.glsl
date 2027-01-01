//@ fn=trunk box=-4.0,-.25,-2.0,3.6,9.4,2.4 cell=.060 tris=1350 aoh=.25 crease=.78 edge=.12 dust=14
//@ fn=button box=-1.1,1.9,-.5,1.3,4.3,.9 cell=.034 tris=300 aoh=.08 crease=.8 edge=.06
// a tree of Button Orchard: it grew round a coat button and never let go. Front to +z.
vec3 bt(vec3 p){p-=vec3(.10,3.12,.20);p=ry(p,.18);p=rx(p,.10);p=rz(p,.3);return p;}
vec3 trunk(vec3 p){float d=stick(p,vec3(0.,-.2,0.),vec3(-.75,1.0,.05),vec3(-.22,2.15,0.),.50,.36);
 d=smin(d,stick(p,vec3(-.25,2.0,0.),vec3(-1.62,3.0,.05),vec3(-.15,4.30,.05),.30,.24),.18);d=smin(d,stick(p,vec3(-.15,2.0,.0),vec3(1.62,2.9,.05),vec3(.22,4.25,0.),.27,.22),.18);
 d=smin(d,stick(p,vec3(0.,4.15,.0),vec3(.62,5.2,-.1),vec3(-.15,6.3,0.),.33,.17),.15);d=smin(d,stick(p,vec3(-.15,6.2,0.),vec3(-.6,7.2,.1),vec3(.15,8.7,.1),.16,.04),.1);
 d=smin(d,stick(p,vec3(-.05,4.4,0.),vec3(-1.3,5.7,.3),vec3(-3.2,4.95,.5),.21,.05),.12);d=smin(d,stick(p,vec3(.3,4.7,0.),vec3(1.6,5.0,.3),vec3(2.9,6.15,.1),.19,.045),.12);d=smin(d,stick(p,vec3(-.05,5.7,0.),vec3(-1.0,6.2,-.5),vec3(-2.2,7.55,-.6),.15,.04),.10);d=smin(d,stick(p,vec3(.05,5.6,0.),vec3(1.1,6.3,.5),vec3(1.65,7.95,.6),.14,.04),.10);
 d=smin(d,stick(p,vec3(-1.9,5.45,.38),vec3(-2.4,6.0,.6),vec3(-3.3,6.25,.9),.09,.035),.06);d=smin(d,stick(p,vec3(1.8,5.35,.2),vec3(2.3,4.9,.5),vec3(3.2,4.75,.8),.08,.035),.06);d=smin(d,stick(p,vec3(-.9,2.9,.0),vec3(-1.9,3.1,.3),vec3(-2.5,3.9,.4),.10,.04),.08);                       // and small ones
 for(float i=0.;i<6.;i++){float a=i*1.05+.3;vec3 o=vec3(sin(a),0.,cos(a));float L=1.05+.6*hsh(i);d=smin(d,stick(p,vec3(0.,.55,0.)+o*.18,o*.7+vec3(0.,.22,0.),o*L+vec3(.2*sin(i*3.),-.12,.15),.24,.07),.16);}
 float an=atan(p.x+.3,p.z);d+=.055*fold(an*4.+p.y*2.3+sin(p.y*1.3)*1.5)*sst(.06,.3,abs(d)+.3)+chis(p,2.2)*.05;d=smax(d,-sdEll(p-vec3(-.48,1.25,.42),vec3(.15,.26,.16)),.06);                    // a hole somebody lives in
 float mo=sst(.50,.60,vnoise(p*1.6)+.10*p.z-.03*p.y);return vec3(d-.02*mo,mo>.5&&p.y<3.?ID(12):ID(26),.3+.7*vnoise(p*vec3(5.,1.2,5.)));}
vec3 button(vec3 p){vec3 q=bt(p);float l=length(q.xy);float d=max(l-.94,abs(q.z)-.11+.05*sst(.62,.45,l));d=min(d,length(vec2(l-.86,q.z))-.145);vec2 h=abs(q.xy)-.25;d=max(d,-(length(h)-.155));vec3 r=vec3(d+chis(q,1.8)*.016,ID(4),.25+.6*vnoise(q*3.)*sst(.2,.9,l));
 float th=min(length(vec2(q.x-q.y,q.z-.11))-.045,length(vec2(q.x+q.y,q.z-.14))-.045);r=M3(r,vec3(max(th,l-.40),ID(27),.2));return r;}
