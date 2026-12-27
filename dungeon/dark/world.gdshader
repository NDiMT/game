shader_type spatial;render_mode unshaded;
// Everything built of stone in a place: dressed blocks, flagstones, mouldings, vaults. UV is in metres along the surface (tangent = u), CUSTOM0 = kind, occlusion, surface number, how broken (blocks fall out over .5)
// kinds: 0 blocks  1 moulding (joints across u only)  2 floor  3 vault  4 plain, by its surface number  5 the back of a book: UV from the middle of its foot, CUSTOM0.w = its width and height (kit.gd book)
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform vec3 stone_tone=vec3(.150,.160,.175);uniform float mossy=0.;uniform float soot=0.;uniform float ember=0.;       // what a place does to its stone; ember: it burns under the floor
uniform vec4 gap[4];                                             // what has fallen in: middle, radius (dark/rooms/build.gd)
varying vec3 wp;varying vec3 wn;varying vec3 wt;varying vec3 wb;varying vec4 k;varying flat float inst;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;wt=mat3(MODEL_MATRIX)*TANGENT;wb=mat3(MODEL_MATRIX)*BINORMAL;k=CUSTOM0;if(k.x*255.<4.5)for(int i=0;i<4;i++)if(gap[i].w>0.)k.w=max(k.w,clamp(.5+(gap[i].w-distance(wp,gap[i].xyz))/(gap[i].w*.95),0.,1.));vec3 o=MODEL_MATRIX[3].xyz;inst=o.x*3.1+o.z*7.7;if(k.x*255.<4.5)UV.x+=floor(dot(floor(o+.5),vec3(3.,0.,7.)))*1.3;}   // pieces of the kit (dark/rooms): each its own stones
void fragment(){
	int kind=int(k.x*255.+.5);float id=floor(k.z*255.+.5);
	vec2 ux=dFdx(UV),uy=dFdy(UV);float a=dot(ux,ux),b=dot(uy,uy),lod=clamp(floor(log2(max(sqrt(pow(max(a,b),.65)*pow(min(a,b)+1e-12,.35))*40.,1e-4))+.35),0.,5.),fine=clamp(-floor(log2(max(sqrt(pow(max(a,b),.65)*pow(min(a,b)+1e-12,.35))*40.,1e-4))+1.55),0.,2.),g=40.*exp2(fine-lod);      // fine: from close by the texels are divided again
	vec2 t=(floor(UV*g)+.5)/g,d=t-UV;vec3 N=normalize(wn),T=normalize(wt),B=normalize(wb);
	vec3 P=wp+T*clamp(d.x,-1./g,1./g)+B*clamp(d.y,-1./g,1./g);
	vec2 bid=vec2(0.),off=vec2(0.);float edge=9.,tone=1.;vec2 tilt=vec2(0.),out_=vec2(0.);
	float tx=1./g,rag=d_h21(floor(t*20.)+3.);
	if(kind==0||kind==3){float ch=kind==3?.30:.46,r=floor(t.y/ch),w=kind==3?.62:mix(.62,1.18,d_h21(vec2(r,1.3))),x=t.x/w+d_h21(vec2(r,5.9));bid=vec2(floor(x),r);
		vec2 f=vec2(fract(x)*w,t.y-r*ch),z=vec2(w,ch)-f;vec2 e=min(f,z);edge=min(e.x,e.y);out_=e.x<e.y?vec2(f.x<z.x?-1.:1.,0.):vec2(0.,f.y<z.y?-1.:1.);}
	else if(kind==1){float r=floor(t.x/.52+.25*step(.5,d_h21(vec2(floor(P.x),floor(P.z)))));bid=vec2(r,floor(P.z*.2+.5)+floor(P.x));float f=fract(t.x/.52+.25*step(.5,d_h21(vec2(floor(P.x),floor(P.z)))))*.52;edge=min(f,.52-f)+.008;out_=vec2(f<.26?-1.:1.,0.);}
	else if(kind==2){vec4 f=d_flag(t);bid=f.xy;edge=f.z;vec2 q=vec2(d_flag(t+vec2(tx,0.)).z-d_flag(t-vec2(tx,0.)).z,d_flag(t+vec2(0.,tx)).z-d_flag(t-vec2(0.,tx)).z);out_=-sign(q)*step(tx*.5,abs(q));}
	float h1=d_h21(bid+.5),h2=d_h21(bid.yx+17.3),h3=d_h21(bid*1.7+31.1);
	if(kind<5&&k.w>.02&&k.w+(h1-.5)*.34+(rag-.5)*.05>.5)discard;
	if(kind<4){off=floor(vec2(h1,h2)*8.)/8.;tone=mix(.68,1.24,h3);tilt=(vec2(h2,h1)-.5)*.30;id=kind==2?0.:id;}
	float ly=kind==2?0.:id;
	vec2 rg=fine>.5?d_rag(t,1.)/128.:vec2(0.);
	vec4 s=textureLod(d_skin,vec3(t*40./128.+off+rg,ly),lod),bm=textureLod(d_bump,vec3(t*40./128.+off+rg,ly),lod);
	vec3 al=d_paint(s.rgb);vec2 bu=(bm.xy*2.-1.)*(kind==2?.7:.95)*exp2(-lod*.5)+tilt;float ro=bm.z,me=bm.w,gw=id==13.?s.a*3.5:0.,ao=k.y;
	if(fine>.5){vec3 e=vec3(t*160./128.+off+.37,ly);vec4 s2=textureLod(d_skin,e,2.-fine);float gr=dot(s2.rgb,vec3(.33))/max(dot(textureLod(d_skin,e,7.).rgb,vec3(.33)),.02);al*=clamp(gr*sqrt(gr),.42,1.7);bu+=(textureLod(d_bump,e,2.-fine).xy*2.-1.)*1.25;
		if(kind<4){float pit=d_vn(t*23.+off*40.)*.6+d_vn(t*61.+7.)*.4,cut=abs(fract((t.x+t.y*(h2<.5?.45:-.6))*15.+d_vn(t*5.)*1.6)-.5);if(pit<.33){al*=.52;bu.y+=.5;}else if(pit<.37){bu.y-=.7;al*=1.15;}else if(cut<.07&&d_vn(t*vec2(3.,7.)+bid)>.56){al*=.68;bu.y-=.4;}}}      // grain, pits and the strokes of the chisel: only seen from close by
	if(kind==5){float wh=floor(k.w*255.+.5);vec2 sz=vec2(mod(wh,16.)*.006+.03,floor(wh/16.)*.016+.22);float c=abs(t.x)/(sz.x*.5),y=t.y/sz.y,hh=d_h21(vec2(k.w*91.,k.z*77.+floor(inst)));           // a book: round back, bands, worn gold, a title nobody can read
		vec3 av=d_paint(textureLod(d_skin,vec3(.5,.5,id),7.).rgb);float ba=min(min(abs(y-.12),abs(y-.30)),min(abs(y-.72),abs(y-.88)))*sz.y;al=mix(al,av,.5)*mix(.55,1.25,hh);bu.x+=(t.x/(sz.x*.5))*1.3;
		if(ba<.007){al*=1.5;bu.y-=.4;}else if(ba<.014)al*=.45;if(y>.50&&y<.66&&c<.62&&hh>.4){al=mix(al,vec3(.42,.27,.08),step(.42,d_h21(floor(vec2(t.x*g*.5,t.y*g))))*.8);ro=.4;}if(c>.86)al*=.45;if(y>.965||y<.02)al*=.6;}
	if(kind<4)al=mix(stone_tone,al,.47);
	// the place writes on its stones: big stains, damp from below, soot above, moss where water runs
	vec2 sv=kind==1?t.yx:t;float big=d_vn(sv*vec2(.6,.35)+2.)*.65+d_vn(sv*vec2(2.1,.9))*.35,run=d_vn(vec2(sv.x*3.1,sv.y*.25)+11.);
	if(kind<4){
		tone*=mix(.76,1.14,big);
		float jw=fine>.5?.010+.011*d_vn(t*31.)+.012*max(rag-.6,0.)+(kind==2?.004:0.):max(.016,.42*tx)+.030*max(rag-.55,0.)*step(kind==1?9.:0.,1.)+(kind==2?.006:0.);bool joint=edge<jw;
		if(soot>0.){float so=d_vn(sv*vec2(.45,.30)+20.)*.7+d_vn(sv*vec2(1.7,.7)+5.)*.3;so=smoothstep(.62-soot*.25,.74,so)*soot;tone*=mix(1.,.30,floor(so*3.+.5)/3.);ro=mix(ro,.98,so);}
		if(joint&&fine>.5){float in_=clamp(edge/jw,0.,1.);al*=mix(.16,.34,step(.34,in_))*mix(.6,1.3,step(.45,rag));bu=bu*.6-out_*.5*step(.34,in_);tone=min(tone,.9);ro=.95;ao*=.7;}                  // from close by: crumbling mortar with a dark seam, not a black gap
		else if(joint){al=vec3(.0035,.0045,.0065)*(1.+s.a*2.);bu=vec2(0.);ro=.95;ao*=.55;}
		else if(edge<jw+tx*1.05){bu+=out_*(kind==2?.55:.75);tone*=1.12;}
		float low=1.-smoothstep(.0,2.6,P.y),dampy=kind==2?0.:clamp(low*.8+run*.75-.62,0.,1.)*3.;
		if(dampy>.35){float w2=dampy>1.1?1.:.5;tone*=1.-.26*w2;ro=min(ro,mix(.6,.42,w2));al=mix(al,al*vec3(.72,1.0,1.08),.8*w2);}
		float ms=mossy+(joint?.30:0.)+low*.30+max(N.y,0.)*.24*step(.05,P.y)+d_vn(t*2.3+40.)*.55+(s.a-.5)*.45-(kind==2?.06:0.);
		if(ms>(kind==2?.86:.90)){vec4 m2=textureLod(d_skin,vec3(t*40./128.,10.),lod);al=d_paint(m2.rgb)*.85;bu=(textureLod(d_bump,vec3(t*40./128.,10.),lod).xy*2.-1.)*1.2;ro=.95;tone=mix(.7,1.1,h1);}
	}
	if(kind<5){float ne=distance(wp,CAMERA_POSITION_WORLD);tone*=mix(.40,1.,smoothstep(.3,2.4,ne));}                       // who stands right before a wall takes its light away
	vec3 n=normalize(N+T*bu.x+B*bu.y);
	if(kind==2){float wa=abs(P.y-wet.y)<.1?d_water(P.xz):0.;
		if(ember>0.&&N.y>.5){float he=d_vn(P.xz*.42+31.)*.7+d_vn(P.xz*1.9+4.)*.3,ln=edge/max(tx,.02);he=smoothstep(.60-ember*.2,.80,he);if(ln<1.6&&he>.05){float pu=.75+.25*sin(d_time*1.3+h1*9.);al=mix(vec3(.55,.06,.008),vec3(1.,.30,.04),he*step(ln,.9));gw=he*(ln<.9?3.6:.9)*pu;}else al*=1.-.45*he;}
		if(wet.x<-5.)		ao*=mix(.35,1.,smoothstep(.0,1.1,length(vec2(abs(P.x)-4.7,(fract((P.z-3.)/5.+.5)-.5)*5.))-.62))*mix(.4,1.,smoothstep(0.,.9,8.4-abs(P.x)));
		if(wa>.5){al*=vec3(.16,.22,.25);n=normalize(vec3((d_vn(P.xz*5.+d_time*.35)-.5)*.05,1.,(d_vn(P.xz*5.+9.-d_time*.3)-.5)*.05));ro=.12;}
		else if(wa>.02){al*=vec3(.45,.52,.56);ro=.26;}else ro=min(ro,.55);}
	else if(kind<4&&wet.x<-5.)ao*=mix(.45,1.,smoothstep(0.,.7,P.y));
	ALBEDO=d_put(dark_shade(P,n,normalize(CAMERA_POSITION_WORLD-P),al*tone,ro,me,gw,ao));}
