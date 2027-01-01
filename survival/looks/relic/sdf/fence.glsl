//@ fn=fence box=-.5,-.2,-.35,2.7,2.0,.35 cell=.042 tris=170 aoh=.1 crease=.78 edge=.07 dust=12
// a length of fence: one tilted post, rails that gave up
vec3 fence(vec3 p){float d=stick(p,vec3(0.,-.2,0.),vec3(.10,.7,.0),vec3(-.12,1.72,.05),.105,.080);d=min(d,stick(p,vec3(-.35,1.16,.09),vec3(1.1,1.02,.10),vec3(2.5,1.22,.05),.055,.045));d=min(d,stick(p,vec3(-.3,.62,.09),vec3(.9,.62,.12),vec3(2.1,.10,.16),.055,.042));d=max(d+chis(p,4.)*.022,p.y-1.66-.4*p.x);vec3 r=vec3(d,ID(14),.1+.8*vnoise(p*vec3(5.,5.,9.)));if(vnoise(p*3.)>.58)r.yz=vec2(ID(12),vnoise(p*9.));return r;}
