// THE CONTRACT of the dark look (owner: LIGHT). Every shader that draws something solid includes this file.
//
//   shader_type spatial; render_mode unshaded;
//   #define DARK_BODY                                   // figures, hands, weapons: stronger rim against the dark (leave it out for buildings)
//   #include "res://dark/surface.gdshaderinc"
//   varying vec3 lp; varying vec3 ln; varying float id; varying float ao; // one name each
//                // place and normal in the object's (bone's) own space: BEFORE any bone moves it
//   void vertex(){lp=VERTEX;ln=NORMAL;id=...;ao=...;}   // skinned: move VERTEX and NORMAL afterwards
//   void fragment(){vec3 a,b;float r,m,g;
//       vec3 tp=dark_texel(lp,ln);                      // middle of the texel this pixel lies in
//       dark_material(id,tp,normalize(ln),a,b,r,m,g);
//       vec3 n=dark_turn(normalize(ln),b,normalize(NORMAL));            // the bump, carried from the object's space to the view
//       vec3 w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
//       ALBEDO=dark_light(w,wn,normalize(CAMERA_POSITION_WORLD-w),a,r,m,g,ao);}
//
//   #define DARK_FINE                                    // before the include: from nearer than about 2 m the texels are divided again (dark_texel) and filled with finer grain (dark_material), so that nothing seen from close by falls into large flat squares
// Before the first such material is made, once per program: preload("res://dark/light.gd").begin()   (adds the globals, loads the textures)
// ids: 0 stone 1 wet stone 2 iron 3 rust 4 old gold 5 leather 6 cloth 7 bone 8 flesh 9 wood 10 moss 11 wax 12 hair 13 ember (glows) 14 eye light (glows)
// The colour that comes back is bent for the dark screen (dark/screen.gdshader): give it to ALBEDO as it is, never scale or mix it afterwards; mix albedo or glow before.
global uniform sampler2D d_lamps : filter_nearest, repeat_disable;     // see light.gd: one column a lamp; row 0 place + reach, row 1 colour + shadow number (behind the point: how dark, .9 = all; -1 none, -2 no haze either), row 2 the place's own numbers, row 3 the squares of the shadows, column 4 where the hero carries his own light, column 5 its colour and reach
global uniform sampler2D d_shadow : filter_nearest, repeat_disable;    // distances seen from the lamps
global uniform sampler2D d_window : filter_nearest_mipmap, repeat_disable;    // what the great window lets through
global uniform sampler2DArray d_skin : filter_nearest, repeat_enable;  // colour, height
global uniform sampler2DArray d_bump : filter_nearest, repeat_enable;  // normal x y, roughness, metal
global uniform float d_time;
uniform float dark_density=40.;    // texels a metre: 40 buildings, 48 to 64 figures, up to 96 hands and weapons

const int D_LAMPS=12;
const float D_SIZE=128.;           // texels of one picture

float d_h21(vec2 p){p=fract(p*vec2(.1031,.1130));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x*7.13);}
float d_h31(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
vec3 d_linear(vec3 c){return mix(c/12.92,pow((c+.055)/1.055,vec3(2.4)),step(vec3(.04045),c));}
vec3 d_put(vec3 c){c=max(c,0.);return sqrt(c/(1.+c));}       // light 0..many -> what the screen shader reads
vec3 d_paint(vec3 c){return pow(c,vec3(1.45))*.80+.004;}                 // the painted colour as a surface: softer than the picture on paper, light does the rest

float d_vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(d_h21(i),d_h21(i+vec2(1,0)),f.x),mix(d_h21(i+vec2(0,1)),d_h21(i+vec2(1,1)),f.x),f.y);}
// how many texels fall on one pixel, as a power of two (whole steps: picture and light stay on one grid)
float d_level(vec3 p){vec3 x=dFdx(p),y=dFdy(p);float a=dot(x,x),b=dot(y,y),s=sqrt(pow(max(a,b),.65)*pow(min(a,b)+1e-12,.35))*dark_density;return clamp(floor(log2(max(s,1e-4))+.35),0.,5.);}

// and from close by, where one texel would cover more than three pixels: 1 or 2 = it is divided in 2 or 4
float d_finer(vec3 p){vec3 x=dFdx(p),y=dFdy(p);float a=dot(x,x),b=dot(y,y),s=sqrt(pow(max(a,b),.65)*pow(min(a,b)+1e-12,.35))*dark_density;return clamp(-floor(log2(max(s,1e-4))+1.55),0.,2.);}
vec2 d_rag(vec2 t,float f){return (vec2(d_vn(t*f*61.+3.),d_vn(t.yx*f*61.+17.))-.5)*1.5;}      // seen from close by the border of a patch of colour wanders, in fine texels; f = 1 / how many a metre in units of 40

vec3 dark_texel(vec3 p,vec3 n){float g=dark_density*exp2(-d_level(p));
#ifdef DARK_FINE
	g*=exp2(d_finer(p));
#endif
	vec3 q=(floor(p*g+.0001)+.5)/g,a=abs(n),d=q-p;
	if(a.y>=a.x&&a.y>=a.z)d.y=-(n.x*d.x+n.z*d.z)/(n.y==0.?1.:n.y);
	else if(a.x>=a.z)d.x=-(n.y*d.y+n.z*d.z)/(n.x==0.?1.:n.x);
	else d.z=-(n.x*d.x+n.y*d.y)/(n.z==0.?1.:n.z);
	return p+clamp(d,vec3(-1.5/g),vec3(1.5/g));}

// carries a bump from the object's space to where the surface's normal now points
vec3 dark_turn(vec3 from,vec3 bump,vec3 to){vec3 v=cross(from,to);float c=dot(from,to);if(c<-.999)return -bump;return normalize(bump*c+cross(v,bump)+v*(dot(v,bump)/(1.+c)));}

void dark_material(float id,vec3 p,vec3 n,out vec3 albedo,out vec3 bump,out float rough,out float metal,out float glow){
	vec3 a=abs(n);vec2 u;int k;
	if(a.y>=a.x&&a.y>=a.z){u=p.xz;k=1;}else if(a.x>=a.z){u=vec2(p.z,-p.y);k=0;}else{u=vec2(p.x,-p.y);k=2;}
	float l=d_level(p);int m=int(id+.5);                             // the middle of a texel tells its own size: 1/2, 1, 2 ... texels off the grid (offsets you add must be whole 32 texels)
	vec2 z=u*dark_density;for(int i=0;i<6;i++){vec2 f=abs(fract(z*exp2(-float(i)))-.5);if(max(f.x,f.y)<.03){l=float(i);break;}}
	vec3 c=vec3(u*dark_density/D_SIZE,float(m));
#ifdef DARK_FINE
	vec2 hz=abs(abs(fract(u*dark_density)-.5)-.25);float fi=max(hz.x,hz.y)<.04?1.:max(abs(hz.x-.125),abs(hz.y-.125))<.04?2.:0.;if(fi>.5){l=0.;c.xy+=d_rag(u,dark_density/40.)/D_SIZE;}
#endif
	vec4 s=textureLod(d_skin,c,l),b=textureLod(d_bump,c,l);
	albedo=d_paint(s.rgb);vec2 t=(b.xy*2.-1.)*1.4;
#ifdef DARK_FINE
	if(fi>.5){vec3 e=vec3(u*dark_density*4./D_SIZE+.37,float(m));vec4 s2=textureLod(d_skin,e,2.-fi),b2=textureLod(d_bump,e,2.-fi);albedo*=clamp(dot(s2.rgb,vec3(.33))/max(dot(textureLod(d_skin,e,7.).rgb,vec3(.33)),.02),.45,1.7);t+=(b2.xy*2.-1.)*.9;}      // the same skin again, four times as fine
#endif
	bump=normalize(n+(k==1?vec3(t.x,0.,t.y):k==0?vec3(0.,-t.y,t.x):vec3(t.x,-t.y,0.)));
	rough=b.z;metal=b.w;glow=m==13?s.a*3.5:m==14?s.a*5.:0.;}

// --- shadows: d_shadow is 1024 x 1024: 512 x 512 for the moon at the right above, 32 squares of 128 below (six for each lamp that throws shadows)
float d_far(vec2 uv){vec2 t=textureLod(d_shadow,uv,0.).rg;return (floor(t.r*31.+.5)+clamp((t.g-.05)/.9,0.,1.))/31.;}
float d_soft(vec2 px,vec2 lo,vec2 hi,float far){px-=.5;vec2 f=fract(px),i=floor(px);vec4 s=vec4(0.);          // four texels, mixed: the border wanders in steps
	for(int k=0;k<4;k++){vec2 q=clamp(i+vec2(float(k&1),float(k>>1)),lo,hi);s[k]=step(far,d_far((q+.5)/1024.));}
	return mix(mix(s.x,s.y,f.x),mix(s.z,s.w,f.x),f.y);}
float d_lit(float slot,vec3 l,float reach,vec3 p){vec3 d=p-l,a=abs(d);float m=max(a.x,max(a.y,a.z)),f;vec2 q;     // 1 = the lamp sees p
	if(m==a.x){f=d.x>0.?0.:1.;q=vec2(d.z,d.y);}else if(m==a.y){f=d.y>0.?2.:3.;q=vec2(d.x,d.z);}else{f=d.z>0.?4.:5.;q=vec2(d.x,d.y);}
	float n=slot*6.+f;vec2 o=vec2(mod(n,8.),4.+floor(n/8.))*128.;
	return d_soft(o+(q/m*.5+.5)*128.,o,o+127.,length(d)/reach-.0015);}
vec3 d_moonframe(vec3 p){vec4 md=texelFetch(d_lamps,ivec2(0,2),0),mc=texelFetch(d_lamps,ivec2(4,2),0);vec3 f=md.xyz,r=normalize(cross(f,vec3(0.,1.,0.))),u=cross(r,f),d=p-mc.xyz;return vec3(dot(d,r)/mc.w,dot(d,u)/mc.w,dot(d,f)/60.+.5);}
float d_moonlit(vec3 p){vec3 q=d_moonframe(p);if(max(abs(q.x),abs(q.y))>.99)return 0.;return d_soft(vec2(768.,256.)+q.xy*256.,vec2(512.,0.),vec2(1023.,511.),q.z-.002);}
float d_moonray(vec3 p){vec3 q=d_moonframe(p);if(max(abs(q.x),abs(q.y))>.99)return 0.;return step(q.z-.002,d_far((vec2(768.,256.)+q.xy*256.)/1024.));}

// The great window's glass: rgb = how it colours the light, white where it has fallen out. Where the window stands is written in row 2: column 5 = left, sill, 1/width, 1/height; column 6 = its depth z, 1 = there is one
vec3 d_pane(vec3 p){vec4 w=texelFetch(d_lamps,ivec2(6,2),0);if(w.y<.5)return vec3(1.);vec3 m=texelFetch(d_lamps,ivec2(0,2),0).xyz;vec4 r=texelFetch(d_lamps,ivec2(5,2),0);
	vec2 u=((p-m*((p.z-w.x)/m.z)).xy-r.xy)*r.zw;if(u.x<0.||u.y<0.||u.x>1.||u.y>1.)return vec3(1.);vec4 c=textureLod(d_window,vec2(u.x,1.-u.y),0.);return c.rgb*(c.a>.75?vec3(5.2,2.3,2.1):vec3(2.));}

vec3 d_pane_soft(vec3 p){vec4 w=texelFetch(d_lamps,ivec2(6,2),0);if(w.y<.5)return vec3(1.);vec3 m=texelFetch(d_lamps,ivec2(0,2),0).xyz;vec4 r=texelFetch(d_lamps,ivec2(5,2),0);      // for the air: without the lead between the panes
	vec2 u=((p-m*((p.z-w.x)/m.z)).xy-r.xy)*r.zw;if(u.x<0.||u.y<0.||u.x>1.||u.y>1.)return vec3(1.);vec3 c=textureLod(d_window,vec2(u.x,1.-u.y),2.).rgb*2.;return mix(vec3(dot(c,vec3(.33))),c,.9);}

// few clean steps of light, wide in the bright, narrow in the dark, as a painter mixes them
float d_step(float v,float n){v=sqrt(v);return pow(floor(v*n+.5)/n,2.);}

vec3 dark_shade(vec3 p,vec3 n,vec3 v,vec3 albedo,float rough,float metal,float glow,float ao){
#ifdef DARK_BODY
	albedo=max(mix(vec3(dot(albedo,vec3(.33))),albedo,1.4),0.);                                     // fog and ramp take colour away from figures: they start with more
#endif
	vec3 e=vec3(0.),h=vec3(0.),bounce=vec3(0.);float gl=exp2(8.5*(1.-rough)+1.);
	for(int i=0;i<D_LAMPS;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec4 c=texelFetch(d_lamps,ivec2(i,1),0);
		vec3 d=l.xyz-p;float q=dot(d,d),f=1.-q/(l.w*l.w);if(f<=0.)continue;d*=inversesqrt(q);
		f*=f*f/((l.w>0.&&c.w<-1.5?1.5:.35)+q);bounce+=c.rgb*f;float w=max(dot(n,d)*.94+.06,0.);if(w*f*c.r<.0015&&w*f*c.b<.0015)continue;
		if(c.w>=0.){float sl=floor(c.w);f*=mix(1.,d_lit(sl,l.xyz,l.w,p+n*.05+d*.03),min((c.w-sl)/.88,1.));}
		e+=c.rgb*f*w;h+=c.rgb*f*w*pow(max(dot(n,normalize(d+v)),0.),gl)*(gl+2.)*.055;}
	vec4 md=texelFetch(d_lamps,ivec2(0,2),0),mc=texelFetch(d_lamps,ivec2(1,2),0),am=texelFetch(d_lamps,ivec2(2,2),0);
	float mw=max(dot(n,-md.xyz)*.9+.1,0.);
#ifndef DARK_BODY
	mw*=smoothstep(.06,.34,mw);                                                                     // along a wall it would only smear the colours of the glass
#endif
	if(mw>0.){vec3 ml=vec3(d_moonlit(p+n*.06));if(ml.x>0.){ml*=d_pane(p);
#ifndef DARK_BODY
		if(n.y<.5)ml=mix(vec3(dot(ml,vec3(.30,.45,.25))),ml,.42)*.62;                                  // on a wall the panes are drawn out as wide as a man: less of their colour there
#else
		ml=mix(vec3(dot(ml,vec3(.30,.45,.25))),ml,.35);                                             // on a body too: it is told by its own colours
#endif
		}e+=mc.rgb*mw*ml;h+=mc.rgb*ml*pow(max(dot(n,normalize(v-md.xyz)),0.),gl)*(gl+2.)*.05;}
	float r2=pow(1.-max(dot(n,v),0.),3.);
#ifdef DARK_BODY
	float back=max(dot(md.xyz,v)*.6+.4,0.);e+=(mc.rgb*.18+am.rgb*3.)*r2*(back*.8+.2)*(.55+.45*n.y);float sees=r2>.25?d_moonray(p+n*.45-md.xyz*.7):0.;h+=(mc.rgb*.8*mix(.22,1.,sees)+am.rgb*2.)*smoothstep(.30,.75,r2)*back*(.35+.65*max(n.y*.6+.4,0.))*mix(1.6,.55,metal);
#endif
	vec4 ho=texelFetch(d_lamps,ivec2(5,3),0);
#ifdef DARK_BODY
	ho.rgb=vec3(1.12,1.,.84)*dot(ho.rgb,vec3(.33))*1.9;ho.w*=1.25;e=mix(e,vec3(1.08,1.,.88)*dot(e,vec3(.36,.44,.20)),.55);                                  // figures keep their colours in every place: what the hero carries is neutral on them, and light from elsewhere tints them only half
#endif
	if(ho.w>0.){vec3 d=texelFetch(d_lamps,ivec2(4,3),0).xyz-p;float q=dot(d,d),f=1.-q/(ho.w*ho.w);if(f>0.)e+=ho.rgb*(f*f*(max(dot(n,d)*inversesqrt(q)*.8+.2,0.))/((2.+q*.10)*(1.+1.6*max(e.r,max(e.g,e.b)))));}      // what the hero carries: weak, wide, and only where nothing else shines
	float s=max(e.r,max(e.g,e.b));if(s>0.)e*=d_step(min(s,7.),6.)/s;                                                  // light in steps
	
#ifdef DARK_BODY
	am.rgb=mix(am.rgb,vec3(1.06,1.,.90)*dot(am.rgb,vec3(.33)),.6);
#endif
	s=max(h.r,max(h.g,h.b));if(s>0.)h*=d_step(min(s,16.),4.)/s;
	e+=(am.rgb*(.65+.35*n.y)+dot(bounce,vec3(.3))*am.rgb*1.2+bounce*.018)*ao;                                           // what the walls throw back stays cold
	vec3 sheen=vec3(.10);
#ifdef DARK_BODY
	sheen*=mix(vec3(1.),albedo*1.25/max(max(albedo.r,max(albedo.g,albedo.b)),.02),.65);       // the light on its edges has the colour of the cloth, too
#endif
	return albedo*(1.-metal*.6)*e*mix(ao,1.,.25)+h*mix(sheen,albedo*2.4,metal)*ao+albedo*glow;}
vec3 dark_light(vec3 p,vec3 n,vec3 v,vec3 albedo,float rough,float metal,float glow,float ao){return d_put(dark_shade(p,n,v,albedo,rough,metal,glow,ao));}
