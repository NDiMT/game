// THE CONTRACT of the dark look (owner: LIGHT). Every shader that draws something solid includes this file.
//
//   shader_type spatial; render_mode unshaded;
//   #define DARK_BODY                                   // figures, hands, weapons: stronger rim against the dark (leave it out for buildings)
//   #include "res://dark/surface.gdshaderinc"
//   varying vec3 lp; varying vec3 ln; varying float id; varying float ao; // one name each
//                // place and normal in the object's (bone's) own space: BEFORE any bone moves it
//   void vertex(){lp=VERTEX;ln=NORMAL;id=...;ao=...;}   // skinned: move VERTEX and NORMAL afterwards
//   void fragment(){vec3 a,b;float r,m,g;
//       vec3 tp=dark_texel(lp,ln);                      // the place on the thing where its surface is read
//       dark_material(id,tp,normalize(ln),a,b,r,m,g);
//       vec3 n=dark_turn(normalize(ln),b,normalize(NORMAL));            // the bump, carried from the object's space to the view
//       vec3 w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz,wn=(INV_VIEW_MATRIX*vec4(n,0.)).xyz;
//       ALBEDO=dark_light(w,wn,normalize(CAMERA_POSITION_WORLD-w),a,r,m,g,ao);}
//
// Nothing snaps to texels any more: pictures are read with filters, and what a pixel cannot hold fades by itself. What a shader paints on top uses the same helpers:
//   d_dice(p,n)      four even numbers 0..1 of this spot (x fine, y twice, z eight times as wide, w another fine one); far off they all become .5       d_vn d_vn3   smooth noise, one and two looks into a picture
//   d_on(a,x)        step(a,x) with a clean edge one pixel wide        d_level(p)  how far off: 0 near, 1, 2 ... each half as fine       d_mail(p,n)  rings: x shade, y how the light falls on them
// Before the first such material is made, once per program: preload("res://dark/light.gd").begin()   (adds the globals, loads the textures)
// ids: 0 stone 1 wet stone 2 iron 3 rust 4 old gold 5 leather 6 cloth 7 bone 8 flesh 9 wood 10 moss 11 wax 12 hair 13 ember (glows) 14 eye light (glows)
// The colour that comes back is bent for the dark screen (dark/screen.gdshader): give it to ALBEDO as it is, never scale or mix it afterwards; mix albedo or glow before.
global uniform sampler2D d_lamps : filter_nearest, repeat_disable;     // see light.gd: one column a lamp; row 0 place + reach, row 1 colour + shadow number (behind the point: how dark, .9 = all; -1 none, -2 no haze either), row 2 the place's own numbers, row 3 the squares of the shadows, column 4 where the hero carries his own light, column 5 its colour and reach
global uniform sampler2D d_shadow : filter_nearest, repeat_disable;    // distances seen from the lamps
global uniform sampler2D d_window : filter_linear_mipmap, repeat_disable;    // what the great window lets through
global uniform sampler2DArray d_skin : filter_linear_mipmap, repeat_enable;  // colour, height
global uniform sampler2DArray d_bump : filter_linear_mipmap, repeat_enable;  // normal x y, roughness, metal
global uniform sampler2D d_noise : filter_linear_mipmap, repeat_enable;  // 128 x 128: raw dice, small patches, larger patches; each evenly spread over 0..1
global uniform float d_time;
uniform float dark_density=40.;    // how large the pictures lie on it: 128 of these are one tile. Painted are twice as many texels (80 a metre on buildings, 128 on figures, 576 on hands), and from close by the same skin once more, four times as fine

#define D_LAMPS (textureSize(d_lamps,0).x-4)      // twelve; asked of the picture and not written as a number, so that no phone writes the loop out twelve times when it translates
const float D_SIZE=128.;           // one tile, in units of dark_density

float d_h21(vec2 p){p=fract(p*vec2(.1031,.1130));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x*7.13);}
float d_h31(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
vec3 d_linear(vec3 c){return mix(c/12.92,pow((c+.055)/1.055,vec3(2.4)),step(vec3(.04045),c));}
vec3 d_put(vec3 c){c=max(c,0.);return sqrt(c/(1.+c));}       // light 0..many -> what the screen shader reads
vec3 d_paint(vec3 c){return pow(c,vec3(1.45))*.80+.004;}                 // the painted colour as a surface: softer than the picture on paper, light does the rest

float d_vn(vec2 p){vec2 i=floor(p),f=fract(p);return textureLod(d_noise,(i+f*f*(3.-2.*f)+.5)/128.,0.).r;}
float d_vn3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);vec2 u=(i.xy+f.xy+i.z*vec2(37.,17.)+.5)/128.;return mix(textureLod(d_noise,u,0.).r,textureLod(d_noise,u+vec2(37.,17.)/128.,0.).r,f.z);}
float d_on(float a,float x){return clamp((x-a)/max(fwidth(x),1e-3)+.5,0.,1.);}
// colours of a glow from its cold end to its hot one; e: where each begins (c1 .. c5), w: how far they run into each other
vec3 d_heat(float h,vec3 c0,vec3 c1,vec3 c2,vec3 c3,vec3 c4,vec3 c5,float e1,float e2,float e3,float e4,float e5,float w){vec3 c=mix(c0,c1,smoothstep(e1-w,e1+w,h));c=mix(c,c2,smoothstep(e2-w,e2+w,h));c=mix(c,c3,smoothstep(e3-w,e3+w,h));c=mix(c,c4,smoothstep(e4-w,e4+w,h));return mix(c,c5,smoothstep(e5-w,e5+w,h));}
// how many painted texels fall on one pixel, as a power of two; below 0 one texel covers several pixels
float d_lod(vec3 p){vec3 x=dFdx(p),y=dFdy(p);float a=dot(x,x),b=dot(y,y);return log2(max(sqrt(pow(max(a,b),.6)*pow(min(a,b)+1e-12,.4))*dark_density*2.,1e-4));}
float d_level(vec3 p){return clamp(d_lod(p)-.2,0.,5.);}
vec2 d_face(vec3 p,vec3 n){vec3 a=abs(n);return a.y>=a.x&&a.y>=a.z?p.xz:a.x>=a.z?vec2(p.z,-p.y):vec2(p.x,-p.y);}
vec4 d_dice(vec3 p,vec3 n){vec2 u=d_face(p,n)*dark_density/128.;float l=d_lod(p);vec4 a=textureLod(d_noise,u*1.7,max(l-.2,0.)),b=textureLod(d_noise,u*.62+.3,max(l-1.7,0.));return vec4(a.g,b.g,b.b,a.b);}
// chain mail: rings through rings, four to a hand's breadth of dark_density
vec2 d_mail(vec3 p,vec3 n){vec2 u=d_face(p,n)*dark_density*.42;float l=clamp(d_lod(p)*.7-.35,0.,1.);u.x+=.5*mod(floor(u.y*2.),2.);vec2 q=vec2(fract(u.x)-.5,(fract(u.y*2.)-.5)*.62);float r=length(q),k=smoothstep(.20,.30,r)*smoothstep(.52,.40,r);
	return vec2(mix(mix(.42,mix(.95,1.75,clamp(-q.y*2.2+.5,0.,1.)),k),1.,l),clamp(-q.y*2.4,-1.,1.)*k*(1.-l));}

vec3 dark_texel(vec3 p,vec3 n){return p;}

// carries a bump from the object's space to where the surface's normal now points
vec3 dark_turn(vec3 from,vec3 bump,vec3 to){vec3 v=cross(from,to);float c=dot(from,to);if(c<-.999)return -bump;return normalize(bump*c+cross(v,bump)+v*(dot(v,bump)/(1.+c)));}

// a texel seen from very near keeps a clean edge and does not run into its neighbour like fog
vec2 d_crisp(vec2 t,float l){float k=clamp(exp2(-l)*.6,1.,1.9);vec2 i=floor(t-.5),f=t-.5-i;return i+.5+clamp((f-.5)*k+.5,0.,1.);}
// one picture and, from near by, the same once more in its own grain: colour, height; bump, roughness, metal
void d_look(vec2 u,vec2 off,float m,float l,out vec4 s,out vec4 b){       // u in tiles, l from d_lod
	vec2 t=d_crisp((u+off)*256.,l)/256.;float q=max(l-.25,0.);s=textureLod(d_skin,vec3(t,m),q);b=textureLod(d_bump,vec3(t,m),q);
	float w=clamp(.55-l*.6,0.,1.);b.xy=(b.xy*2.-1.)*exp2(-q*.25);
	if(w>0.){float f=max(l+1.75,0.);vec3 e=vec3((u+off)*4.+.37,m);vec4 d=textureLod(d_skin,e,f),c=textureLod(d_bump,e,f);float h=(d.a-.5)*5.;s.rgb*=1.+clamp(h,-.75,1.1)*.42*w;b.xy+=(c.xy*2.-1.)*1.05*w;b.z=clamp(b.z-h*.06*w,0.,1.);}
	b.z=mix(b.z,max(b.z,.72),clamp(q*.28,0.,.6));}

void dark_material(float id,vec3 p,vec3 n,out vec3 albedo,out vec3 bump,out float rough,out float metal,out float glow){
	vec3 a=abs(n);vec2 u;int k;
	if(a.y>=a.x&&a.y>=a.z){u=p.xz;k=1;}else if(a.x>=a.z){u=vec2(p.z,-p.y);k=0;}else{u=vec2(p.x,-p.y);k=2;}
	int m=int(id+.5);vec4 s,b;d_look(u*dark_density/D_SIZE,vec2(0.),float(m),d_lod(p),s,b);
	albedo=d_paint(s.rgb);vec2 t=b.xy*1.4;
	bump=normalize(n+(k==1?vec3(t.x,0.,t.y):k==0?vec3(0.,-t.y,t.x):vec3(t.x,-t.y,0.)));
	rough=b.z;metal=b.w;glow=m==13?s.a*3.5:m==14?s.a*5.:0.;}

// --- shadows: d_shadow is 1024 x 1024: 512 x 512 for the moon at the right above, 32 squares of 128 below (six for each lamp that throws shadows)
float d_far(vec2 uv){vec2 t=textureLod(d_shadow,uv,0.).rg;return (floor(t.r*31.+.5)+clamp((t.g-.05)/.9,0.,1.))/31.;}
float d_soft(vec2 px,vec2 lo,vec2 hi,float far){px-=.5;vec2 f=fract(px),i=floor(px);ivec2 a=ivec2(clamp(i,lo,hi)),b=ivec2(clamp(i+1.,lo,hi));          // four texels, mixed: the border wanders in steps
	vec2 p=texelFetch(d_shadow,a,0).rg,q=texelFetch(d_shadow,ivec2(b.x,a.y),0).rg,r=texelFetch(d_shadow,ivec2(a.x,b.y),0).rg,t=texelFetch(d_shadow,b,0).rg;vec4 s=step(vec4(far),(floor(vec4(p.x,q.x,r.x,t.x)*31.+.5)+clamp((vec4(p.y,q.y,r.y,t.y)-.05)/.9,0.,1.))/31.);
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

// Light runs smoothly, but it keeps a painter's toe: what is nearly nothing is nothing. n: how early (few = more of the dark stays dark)
float d_step(float v,float n){return v*v/(v+.05/(n*n));}

#ifdef DARK_BODY
uniform float rim=1.;            // how strong the edge of light round a figure is
uniform float raised=0.;         // a blow is being raised, 0..1: the edge begins to glow like iron, at the very end it flashes
#endif
vec3 dark_shade(vec3 p,vec3 n,vec3 v,vec3 albedo,float rough,float metal,float glow,float ao){
#ifdef DARK_BODY
	vec3 way=vec3(0.);                                                                              // where most of the warm light comes from
	albedo=max(mix(vec3(dot(albedo,vec3(.33))),albedo,1.4),0.);                                     // fog and ramp take colour away from figures: they start with more
#endif
	vec3 e=vec3(0.),h=vec3(0.),bounce=vec3(0.);float gl=exp2(8.5*(1.-rough)+1.);
	for(int i=0,n_=D_LAMPS;i<n_;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)break;vec4 c=texelFetch(d_lamps,ivec2(i,1),0);
		vec3 d=l.xyz-p;float q=dot(d,d),f=1.-q/(l.w*l.w);if(f<=0.)continue;d*=inversesqrt(q);
		f*=f*f/((l.w>0.&&c.w<-1.5?1.5:.35)+q);bounce+=c.rgb*f;
#ifdef DARK_BODY
		way+=d*(f*c.r);
#endif
		float w=max(dot(n,d)*.94+.06,0.);if(w*f*c.r<.0015&&w*f*c.b<.0015)continue;
		if(c.w>=0.){float sl=floor(c.w);f*=mix(1.,d_lit(sl,l.xyz,l.w,p+n*.05+d*.03),min((c.w-sl)/.88,1.));}
		e+=c.rgb*f*w;h+=c.rgb*f*w*pow(max(dot(n,normalize(d+v)),0.),gl)*(gl+2.)*.055;}
	vec4 md=texelFetch(d_lamps,ivec2(0,2),0),mc=texelFetch(d_lamps,ivec2(1,2),0),am=texelFetch(d_lamps,ivec2(2,2),0);
	float mw=max(dot(n,-md.xyz)*.9+.1,0.);
#ifndef DARK_BODY
	mw*=smoothstep(.06,.34,mw);                                                                     // along a wall it would only smear the colours of the glass
#endif
	if(mw>0.){vec3 ml=vec3(d_moonlit(p+n*.06));if(ml.x>0.){ml*=d_pane(p);
#ifndef DARK_BODY
		vec2 pk=n.y<.5?vec2(.42,.62):vec2(1.3,1.);ml=max(mix(vec3(dot(ml,vec3(.30,.45,.25))),ml,pk.x)*pk.y,0.);      // on a wall the panes are drawn out as wide as a man: less of their colour there; on the floor they lie in full
#else
		ml=mix(vec3(dot(ml,vec3(.30,.45,.25))),ml,.35)*.62;                                           // on a body too: it is told by its own colours
#endif
		}e+=mc.rgb*mw*ml;h+=mc.rgb*ml*pow(max(dot(n,normalize(v-md.xyz)),0.),gl)*(gl+2.)*.05;}
	float r2=pow(1.-max(dot(n,v),0.),3.);
#ifdef DARK_BODY
	float back=max(dot(md.xyz,v)*.6+.4,0.);e+=(mc.rgb*.18+am.rgb*3.)*r2*(back*.8+.2)*(.55+.45*n.y);h+=(mc.rgb*.36+am.rgb*2.)*smoothstep(.30,.75,r2)*back*(.35+.65*max(n.y*.6+.4,0.))*mix(1.6,.55,metal);
#endif
	vec4 ho=texelFetch(d_lamps,ivec2(5,3),0);
#ifdef DARK_BODY
	ho.rgb=vec3(.94,1.,1.10)*dot(ho.rgb,vec3(.33))*1.2;e=mix(e,vec3(1.04,1.,.94)*dot(e,vec3(.36,.44,.20)),.25);                                  // what the hero carries is neutral on figures; fire paints them warm and the moon cold, as in the film, a quarter of their own colour stays
#endif
	if(ho.w>0.){vec3 d=texelFetch(d_lamps,ivec2(4,3),0).xyz-p;float q=dot(d,d),f=1.-q/(ho.w*ho.w);if(f>0.)e+=ho.rgb*(f*f*(max(dot(n,d)*inversesqrt(q)*.8+.2,0.))/((2.+q*.10)*(1.+1.6*max(e.r,max(e.g,e.b)))));}      // what the hero carries: weak, wide, and only where nothing else shines
	float s=max(e.r,max(e.g,e.b));
#ifndef DARK_BODY
	if(s>0.){e=mix(vec3(.62,.86,1.30)*dot(e,vec3(.30,.45,.25)),e,clamp(s*2.7+.29,.35,1.));e*=d_step(min(s,7.),3.4)/s;}                  // stone: warm only near the fire; where its light runs out it turns cold and falls into black. Whoever stands before it does not
#else
	if(s>0.)e*=d_step(min(s,7.),6.)/s;                                                  // light with a dark toe
#endif
#ifdef DARK_BODY
	am.rgb=mix(am.rgb,vec3(1.,1.,1.)*dot(am.rgb,vec3(.33)),.35);
#endif
	s=max(h.r,max(h.g,h.b));if(s>0.)h*=d_step(min(s,16.),4.)/s;
	e+=(am.rgb*(.65+.35*n.y)+dot(bounce,vec3(.3))*am.rgb*1.2+bounce*.018)*ao;                                           // what the walls throw back stays cold
	vec3 sheen=vec3(.085);
#ifdef DARK_BODY
	sheen*=mix(vec3(1.),albedo*1.25/max(max(albedo.r,max(albedo.g,albedo.b)),.02),.65);       // the light on its edges has the colour of the cloth, too
#endif
	vec3 o=albedo*(1.-metal*.6)*e*mix(ao,1.,.25)+h*mix(sheen,albedo*2.4,metal)*ao+albedo*glow;
#ifdef DARK_BODY
	// THE EDGE OF LIGHT by which one finds a figure in the dark: cold all round, warm on the side where a fire is. It does not ask how bright the place is; far off it is broader, because a limb is three pixels wide there. The body between is darker there. In one's own hands it is thin and faint
	float dist=distance(texelFetch(d_lamps,ivec2(4,3),0).xyz,p),off_=smoothstep(2.5,11.,dist),hand=smoothstep(1.3,.8,dist),wl=length(way),side=max(dot(n,way/max(wl,1e-4)),0.)*clamp(wl*5.,0.,1.);
	float k=d_step(pow(1.-max(dot(n,v),0.),mix(3.2,1.45,off_)),3.)*(.35+.65*ao)*rim*mix(1.15+1.5*off_,.35,hand);o*=1.-.40*off_;
	o+=k*(mix(vec3(.15,.27,.46)*(.55+.45*n.y)*(1.-.75*side)+vec3(.62,.30,.10)*side,vec3(.86,.075,.010)*(1.+1.3*smoothstep(.80,1.,raised))*(1.-.45*off_),min(raised*1.6,1.)*(1.-hand)))+albedo*(vec3(.10,.12,.16)*off_*ao+glow*(3.*off_+1.5*raised*(1.-hand)));        // eyes: two pixels far off, so they burn brighter there, and when it strikes
#endif
	return o;}
vec3 dark_light(vec3 p,vec3 n,vec3 v,vec3 albedo,float rough,float metal,float glow,float ao){return d_put(dark_shade(p,n,v,albedo,rough,metal,glow,ao));}
