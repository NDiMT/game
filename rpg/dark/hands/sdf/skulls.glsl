// The Mage's two skulls: they float over his hands and look where he looks. a (his left) wears a crown of nails, b lost half its brow and has horns.
#define SA (vec3(-(p.x+.26),p.y,-p.z)/.78)
#define SB (vec3(-(p.x-.26),p.y,-p.z)/.78)
vec3 sc(vec3 r){r.x*=.78;return r;}
vec3 ska(vec3 p){vec3 q=SA;vec3 r=skull(q);if(r.y==BONE)r.y=q.y>.0&&q.z<.05?BONER:BONE;return sc(r);} vec3 jwa(vec3 p){return sc(jaw(SA));}
vec3 skb(vec3 p){vec3 q=SB;vec3 r=skull(q);if(r.y==BONE)r.y=q.y>.0&&q.z<.05?BONER:BONE;vec3 e=mirrorx(q);r=A(r,smin(sdCone(e,vec3(.050,.055,.010),vec3(.100,.085,.000),.0190,.0140),sdCone(e,vec3(.100,.085,.0),vec3(.118,.165,.030),.0140,.0015),.012)-.0012*sin(length(e-vec3(.05,.055,.01))*190.),EBONY,.1);r.x=max(r.x,-(length(q-vec3(-.052,.082,.030))-.032));return sc(r);} vec3 jwb(vec3 p){return sc(jaw(SB));}
vec3 ca(vec3 p){vec3 q=SA;vec3 r=N3();float l=length(q.xz*vec2(1.10,.90)-vec2(0.,-.018))-.0830;r=A(r,max(abs(l)-.0040,abs(q.y-.036+.10*q.z)-.0100)*.7,IRON,.15);float a=atan(q.x,q.z+.02);for(int i=0;i<9;i++){float b=float(i)*.698;vec3 c=vec3(sin(b)*.078,.036,cos(b)*.092-.018);c.y-=.10*c.z;r=A(r,sdCone(q,c,c+vec3(sin(b)*.012,.052+.022*h11(float(i)),cos(b)*.012),.0058,.0010),IRON,.1);}return sc(r);}
vec3 o1(vec3 p){vec3 r=N3();vec3 q=SB;r=A(r,max(abs(length(q.xz*vec2(1.10,.90)-vec2(0.,-.018))-.0830)-.0035,abs(q.y-.030+.2*q.z)-.0050)*.7,IRON,.1);return sc(r);}
vec3 o2(vec3 p){vec3 r=N3();for(int i=0;i<2;i++){vec3 q=i==0?SA:SB;r=A(r,sdEll(q-vec3(0.,.040,.0900),vec3(.0085,.0125,.0065)),GEM,0.);r=A(r,max(length((q-vec3(0.,.040,.0880))*vec3(1.2,.9,1.))-.0150,abs(q.z-.0870)-.0050),GOLD,.1);r=A(r,max(abs(length(q.xz*vec2(1.10,.90)-vec2(0.,-.018))-.0850)-.0030,abs(q.y-.049+.10*q.z)-.0028)*.7,GOLD,.1);}vec3 q=SB,e=mirrorx(q);r=A(r,max(length(e-vec3(.100,.085,.0))-.0175,abs(dot(e-vec3(.100,.085,.0),normalize(vec3(.7,.7,.1))))-.0045),GOLD,.1);return sc(r);}
vec3 o3(vec3 p){vec3 r=N3();for(int i=0;i<2;i++){vec3 q=i==0?SA:SB;for(int k=0;k<4;k++){float f=float(k);vec3 a=vec3(0.,.098-.012*f*f,-.030-.028*f);r=A(r,sdCone(q,a,a+vec3(0.,.034-.008*f,-.026-.006*f),.0095,.0008),k%2==0?GLOW:BLACK,0.);}}return sc(r);}
vec3 all_(vec3 p){return p.x<0.?AU(ska(p),ca(p)):skb(p);}
