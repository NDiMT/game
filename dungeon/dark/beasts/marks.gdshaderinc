// What the fights do to a body, painted on it texel by texel (hound, executioner, hollow; giant.gdshader, horde.gdshader and king.gdshader have their own). After surface.gdshaderinc. Kind: base.gd mark(bits) rule(name).
uniform int marks=0;               // 1 burns 2 slow 4 frozen 8 rot
uniform int chief=0;               // an elite: 1 armoured 2 splitting 3 thieving 4 loud, as in game/table.gd RULES
float mk_n(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(d_h31(i),d_h31(i+vec3(1,0,0)),f.x),mix(d_h31(i+vec3(0,1,0)),d_h31(i+vec3(1,1,0)),f.x),f.y),mix(mix(d_h31(i+vec3(0,0,1)),d_h31(i+vec3(1,0,1)),f.x),mix(d_h31(i+vec3(0,1,1)),d_h31(i+vec3(1,1,1)),f.x),f.y),f.z);}
// p l: texel and normal on the thing itself; s: a die -.5 .. .5; k: material (13, 14 glow and stay as they are)
void body_marks(vec3 p,vec3 l,float s,int k,inout vec3 a,inout vec3 b,inout float r,inout float m,inout float g){
	if(k==13||k==14)return;
	if((marks&8)>0){float f=mk_n(p*5.+9.)+s*.25;if(f>.46){a=mix(a,vec3(.030,.052,.016)+a*vec3(.25,.42,.12),.80);r=.30;m=0.;if(f>.72)a=vec3(.13,.17,.03);}}
	if((marks&6)>0){float ice=(marks&4)>0?.75:.40,f=mk_n(p*8.)+l.y*.35+s*.35;if(f>.95-ice*.85){a=mix(a,vec3(.075,.21,.42)*(1.+s*.7)*(.55+3.*dot(a,vec3(.35,.5,.15))),.50+ice*.35);if(f>1.25-ice*.5)a=vec3(.30,.52,.74);r=.22;m=0.;g+=.05*ice;}}
	if((marks&1)>0){float f=mk_n(vec3(p.x*6.,p.y*3.-floor(d_time*12.)*.16,p.z*6.))+s*.22;if(f>.65){a=f>.84?vec3(1.,.62,.18):f>.73?vec3(.90,.24,.03):vec3(.30,.045,.012);g+=f>.82?1.5:f>.73?.85:.45;m=0.;}else a*=f>.56?.30:.75;}
	if(chief==1){vec3 u=p*vec3(3.9,3.4,3.9)+vec3(.5,.5*mod(floor(p.x*3.9+.5),2.),.5),c=abs(fract(u)-.5);bool side=abs(l.x)>.6;float ed=max(c.y,side?c.z:c.x),on=d_h31(floor(u)+3.);                                     // black plates nailed over it, bright at the edge
		if(on>.42&&ed<.46){vec2 h=vec2(side?c.z:c.x,c.y);bool rv=length(h-.34)<.075;a=rv?vec3(.60,.64,.70):ed>.405?vec3(.42,.48,.56):vec3(.070,.090,.130)*(1.+s*.5);m=.30;r=.36;b=normalize(mix(l,b,.3));}}
	else if(chief==2){float f=abs(mk_n(p*3.4+5.)-.5)+abs(mk_n(p*7.3)-.5)*.35,be=.75+.25*sin(floor(d_time*8.)*.55);if(f<.060){a=f<.026?vec3(1.,.42,.12):vec3(.75,.06,.03);g+=(f<.026?3.4:1.5)*be;m=0.;}else if(f<.085)a*=.25;}       // it is about to come apart
	else if(chief==3){vec3 u=p*11.;float f=d_h31(floor(u)+3.);vec3 c=fract(u)-.5;c-=l*dot(c,l);float h=length(c);if(f>.66&&h<.36){a=h<.14?vec3(.30,.16,.03):h>.27?vec3(1.,.78,.30):vec3(.72,.46,.10);m=.6;r=.22;g+=h>.27?.30:.10;}else if(f>.66&&h<.46)a*=.35;}      // other people's coins, sewn on
	else if(chief==4){float t=abs(fract(length(p-vec3(0.,1.4,.2))*1.6-d_time*1.4)-.5);if(t<.030&&s>-.22){a=vec3(.62,.36,.10);g+=.35;}else if(t<.075)a*=.5;}}                                   // the sound runs through it in rings
