shader_type spatial;
render_mode unshaded;
#include "inc.gdshaderinc"
uniform sampler2D map_a:filter_linear,repeat_disable;uniform sampler2D map_b:filter_linear,repeat_disable;
uniform vec4 blot[10];                                                // round shade under what moves: place, size, strength
varying vec3 pw;
float in_f(float f){return smoothstep(.1,.4,f);}
void vertex(){pw=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){vec2 q=(pw.xz-vec2(-48.,-80.))/96.;vec4 A=texture(map_a,q),B=texture(map_b,q);int id=int(texelFetch(map_a,clamp(ivec2(q*1024.),ivec2(0),ivec2(1023)),0).a*255.+.5)/8,m=id&7,ro=id>>3;
	vec3 g=A.rgb;g=g*g*(g*.305+.695);float a=float(ro)*.7+.3;vec2 d=vec2(cos(a),sin(a)),w=vec2(dot(pw.xz,d),dot(pw.xz,vec2(-d.y,d.x)));float z=m==5?.42:m==6?.60:m==2?.7:.8;vec4 t=texture(s_cloth,vec3(w*z/TILE[m],float(m)));
	vec2 k=(t.rg*2.-1.);k=d*k.x+vec2(-d.y,d.x)*k.y;vec3 n=vec3(B.r*2.-1.,0.,B.g*2.-1.);n.y=sqrt(max(0.,1.-dot(n.xz,n.xz)));n=normalize(n+vec3(k.x,0.,k.y)*.8);
	float v=t.b*2.;vec3 c=g*mix(1.,v,.9);
	if(m==2){vec2 l=abs(fract(w/1.15)-.5)*1.15;float e=min(l.x,l.y);c=mix(c,c*vec3(.5,.6,.6),t.a*.7);c=mix(c,vec3(.62,.44,.13)*.8,smoothstep(.055,.03,e)*.6);}
	else if(m==5)c*=mix(1.,.55+.65*smoothstep(-.5,.5,cos(w.x*z/TILE[5]*50.265)),.5);
	Skin s;s.ao=B.b;s.fuzz=m==1?.25:.6;s.wrap=.30;s.shine=0.;s.thin=0.;s.bias=.10;s.soft=3.2;
	for(int i=0;i<10;i++){vec4 b=blot[i];s.ao*=1.-b.w*smoothstep(b.z,b.z*.15,distance(pw.xz,b.xy));}
	float f=B.a,edge=0.;if(f>.02){vec2 u=pw.xz*5.;vec2 i=floor(u);float h=fract(sin(dot(i,vec2(12.9,78.2)))*43758.5);float bead=smoothstep(.36,.10,length(fract(u)-.5-.22*vec2(sin(h*40.),cos(h*70.))));
		vec2 fern=pw.xz*1.7;float br=abs(sin(fern.x*3.+2.*sin(fern.y*2.)))*abs(sin(fern.y*3.3+2.*sin(fern.x*1.7)));float in_=smoothstep(.30,.62,f);edge=smoothstep(.16,.42,f)*(1.-smoothstep(.46,.80,f));
		c=mix(c,vec3(.010,.017,.050)+vec3(.010,.024,.050)*br,in_);c=mix(c,vec3(.36,.56,.70),edge*smoothstep(.05,.42,br+.3*v-.12)*.8);c+=vec3(.55,.80,.95)*bead*step(.90-.40*edge,h)*max(in_,edge)*(.35+.65*fract(h*17.+s_time*.07));s.shine=in_*.10;s.fuzz*=1.-in_*.6;}
	s.a=c;s.n=n;vec3 o=lit(pw,s);float nt=1.-min(s_mood.x,1.);if(nt>0.&&(m==6||m==0)){float ms=smoothstep(.525,.585,textureLod(s_cloth,vec3(pw.xz*.033+.3,0.),3.).b)*smoothstep(.45,.95,v*.5+.25*sin(pw.x*9.)*sin(pw.z*9.)+.25);o+=vec3(.05,.52,.33)*ms*nt*(.6+.4*sin(s_time*.6+pw.x*.5+pw.z*.3))*(1.-in_f(f));}ALBEDO=bent(misty(o,pw));}
