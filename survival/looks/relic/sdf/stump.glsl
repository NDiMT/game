//@ fn=stump box=-1.0,-.1,-1.0,1.0,1.45,1.0 cell=.026 tris=900 aoh=.1 crease=.78 edge=.05 dust=16
// the only bench there is: a stump, a hammer, two nails, a lump of wax that is still warm
vec3 stump(vec3 p){float an=atan(p.x,p.z),l=length(p.xz);float R=.50+.035*sin(an*3.)+.03*sin(an*5.+1.)+.30*pow(clamp(1.-p.y/.5,0.,1.),2.6)*(.55+.75*pow(abs(sin(an*2.5+.6)),1.6));float d=max((l-R)*.75,p.y-.60-.05*p.x-.02*sin(an*4.));d-=.02*fold(an*13.)*sst(.60,.35,p.y);d=max(d,-max(abs(an-1.1)-.05*l,.42-p.y)*.5);bool top=p.y>.56+.05*p.x-.02;vec3 r=vec3(d+chis(p,5.)*.010,top?ID(24):ID(26),top?pow(abs(sin(l*44.+sin(an*3.)*.8)),.7)*.8:.2+.7*vnoise(p*vec3(6.,2.,6.)));if(!top&&vnoise(p*4.)>.60&&p.y<.4)r.yz=vec2(ID(12),vnoise(p*12.));
 // an axe stuck in it, its handle against the sky
 vec3 a=p-vec3(-.17,.66,-.05);a=rz(a,-.50);a=ry(a,.5);r=M3(r,vec3(sdCone(a,vec3(0.,.02,0.),vec3(.05,.72,0.),.026,.032),ID(24),.5));vec3 h=a-vec3(-.05,.02,0.);float ax=max(max(abs(h.z)-.035*sst(-.20,.10,h.x),abs(h.x)-.16),abs(h.y)-.055-.28*max(-h.x,0.));r=M3(r,vec3(ax,ID(5),sst(-.06,-.02,h.x)*.9));
 // hammer
 vec3 k=p-vec3(.16,.655,.22);k=ry(k,.9);r=M3(r,vec3(sdCaps(k,vec3(-.20,0.,0.),vec3(.16,.0,0.),.021),ID(24),.8));r=M3(r,vec3(sdRBox(k-vec3(.17,.01,0.),vec3(.040,.042,.088),.01),ID(13),.3));
 for(float i=0.;i<2.;i++){vec3 n=p-vec3(.02+i*.13,.64,.36-.05*i);r=M3(r,vec3(min(sdCone(n,vec3(0.),vec3(-.02+.04*i,.17,.0),.008,.014),sdEll(n-vec3(-.02+.04*i,.17,0.),vec3(.032,.014,.032))),ID(5),0.));}
 vec3 w=p-vec3(.27,.69,-.16);r=M3(r,vec3(smin(sdEll(w,vec3(.105,.075,.09)),sdEll(w-vec3(.03,.06,.01),vec3(.05,.05,.05)),.03),ID(36),sst(-.05,.08,w.y)));return r;}
