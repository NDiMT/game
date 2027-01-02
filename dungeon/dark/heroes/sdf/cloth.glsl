// Robes and hoods, shared by ranger, mage and cleric.
// A robe from the belt to the ground, solid: r0 r1 half width and depth above and below, n folds, tw how deep the torn hem is. out t: 0 above 1 at the hem, h: how far above the hem
float robe(vec3 p,float y0,float y1,vec2 r0,vec2 r1,float n,float seed,float amp,float tw,out float t,out float h){t=clamp((y0-p.y)/(y0-y1),0.,1.2);float a=atan(p.x,p.z);vec2 R=mix(r0,r1,pow(t,.85));float l=length(p.xz/R);
  float f=1.-abs(sin(a*n*.5+seed+.30*sin(p.y*5.+seed*3.)+.25*sin(a*2.+seed)))*1.5,g=1.-abs(sin(a*n*.23+seed*2.3+.5*sin(p.y*3.)))*1.4;float d=(l-1.)*min(R.x,R.y)+amp*(.25+.9*t)*(f*.62+g*.55);
  float k=floor(a*n*.36+seed),q=abs(fract(a*n*.36+seed)-.5);float hem=y1+tw*h11(k+seed*7.)*(1.-q*1.7)+tw*.35*abs(sin(a*7.+seed));h=p.y-hem;return max(d*.80,max(-h*.8,p.y-y0));}
// a hood round q (from the middle of the skull): out op: the arch of its opening, <0 inside
float hood(vec3 q,float lip,float point,out float op){vec3 e=mirrorx(q);float d=sdEll(q-vec3(0.,.010,-.024),vec3(.106,.124,.122));d=smin(d,sdEll(q-vec3(0.,.030,.030),vec3(.088,.094,.052+lip)),.045);
  float a=atan(q.x,q.z);float nk=(length(q.xz*vec2(1.,.92)-vec2(0.,-.012))-.100-.62*max(-q.y-.080,0.)-.010*sin(a*5.+q.y*18.)*smoothstep(.0,-.12,q.y));d=smin(d,max(nk,q.y+.03),.05);
  if(point>0.)d=smin(d,sdCone(q,vec3(0.,.075,-.030),vec3(0.,.085+point,-.150),.066,.014),.060);
  d+=.0050*(1.-abs(sin(q.y*46.+q.z*30.+4.*sin(e.x*20.)))*1.5)*smoothstep(.06,-.04,q.z)+.0040*sin(q.z*70.+q.y*20.)*smoothstep(-.02,.06,q.z);
  op=(length(vec2(q.x*(1.+max(q.y+.05,0.)*7.)/.0690,(q.y+.046)/.092))-1.)*.066;return d;}
vec3 hooded(vec3 r,vec3 q,float d,float op,float m,float mb,float cut){float cv=max(op,-.004-q.z);float h=max(max(d,-cv),-cut-q.y);r=A(r,h*.75,m,.25+.25*smoothstep(-.06,-.16,q.y));r=A(r,max(max(op-.004,abs(q.z+.010)-.006),d+.01)*.8,VOID,0.);
  r=A(r,max(max(abs(op-.001)-.0068,abs(d)-.0062),max(-cut+.003-q.y,.0-q.z))*.7,mb,.2);return r;}
// the skull as far as one sees it in a hood
vec3 faceonly(vec3 q){vec3 r=skull(q);r.x=max(r.x,max(max(-q.z-.002,q.y-.085),abs(q.x)-.074));return r;}
// a collar of cloth leaves over the shoulders: y0 above, y1 below at the shoulder, n leaves
float leaves(vec3 p,float y0,float y1,vec2 r0,vec2 r1,float n,float seed,float deep){float t=clamp((y0-p.y)/(y0-y1),0.,1.3),a=atan(p.x,p.z);vec2 R=mix(r0,r1,sin(min(t,1.)*1.45));float l=(length(p.xz/R)-1.)*min(R.x,R.y);float u=fract(a*n/6.2832+seed),w=abs(u-.5)*2.;
  l+=.010*w*t-.006*sin(a*n*2.+seed)*t+.004*sin(p.y*40.+a*5.);float hem=y1+deep*(w*w*.9+.5*h11(floor(a*n/6.2832+seed)+3.));return max(max(l,-(l+.012)),max(p.y-y0,(hem-p.y)*.8))*.7;}
