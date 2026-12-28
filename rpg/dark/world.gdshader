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
	vec2 t=UV;vec3 N=normalize(wn),T=normalize(wt),B=normalize(wb),P=wp;
	vec2 ux=dFdx(UV),uy=dFdy(UV);vec3 qx=dFdx(P),qy=dFdy(P);
	if(kind<5&&abs(ux.x*uy.y-ux.y*uy.x)<.55*length(cross(qx,qy))){t=d_face(P,N);ux=dFdx(t);uy=dFdy(t);vec3 g=abs(N);T=g.y>=g.x&&g.y>=g.z?vec3(1.,0.,0.):g.x>=g.z?vec3(0.,0.,1.):vec3(1.,0.,0.);B=g.y>=g.x&&g.y>=g.z?vec3(0.,0.,1.):vec3(0.,-1.,0.);}      // the narrow sides of some pieces have no picture of their own: they take the one of the room
	float a=dot(ux,ux),b=dot(uy,uy),fp=sqrt(pow(max(a,b),.6)*pow(min(a,b)+1e-12,.4))+1e-5,lod=log2(fp*80.),fine=clamp(-lod*.7,0.,1.);      // fp: metres that one pixel covers; fine: 1 = from near by
	vec2 bid=vec2(0.),off=vec2(0.);float edge=9.,tone=1.;vec2 tilt=vec2(0.),out_=vec2(0.);
	vec3 ra=textureLod(d_noise,t*(20./128.),max(log2(fp*20.),0.)).rgb,rf=textureLod(d_noise,t*(80./128.)+.4,max(lod,0.)).rgb;float rag=ra.g;      // how a border wanders
	if(kind==0||kind==3){float ch=kind==3?.30:.46,r=floor(t.y/ch),w=kind==3?.62:mix(.62,1.18,d_h21(vec2(r,1.3))),x=t.x/w+d_h21(vec2(r,5.9));bid=vec2(floor(x),r);
		vec2 f=vec2(fract(x)*w,t.y-r*ch),z=vec2(w,ch)-f;vec2 e=min(f,z);edge=min(e.x,e.y)+.012*clamp(1.-abs(e.x-e.y)*18.,0.,1.)*(ra.b-1.4);out_=e.x<e.y?vec2(f.x<z.x?-1.:1.,0.):vec2(0.,f.y<z.y?-1.:1.);}
	else if(kind==1){float q=t.x/.52+.25*step(.5,d_h21(vec2(floor(P.x),floor(P.z)))),r=floor(q);bid=vec2(r,floor(P.z*.2+.5)+floor(P.x));float f=(q-r)*.52;edge=min(f,.52-f)+.008;out_=vec2(f<.26?-1.:1.,0.);}
	else if(kind==2){vec4 f=d_flag(t);bid=f.xy;edge=f.z;float x=fract(t.x/f.w+d_h21(vec2(f.y,9.1)))*f.w,y=t.y-f.y*.92;out_=min(x,f.w-x)<min(y,.92-y)?vec2(x<f.w*.5?-1.:1.,0.):vec2(0.,y<.46?-1.:1.);}
	float h1=d_h21(bid+.5),h2=d_h21(bid.yx+17.3),h3=d_h21(bid*1.7+31.1);
	if(kind<5&&k.w>.02&&k.w+(h1-.5)*.34+(rag-.5)*.05>.5)discard;
	if(kind<4){off=floor(vec2(h1,h2)*8.)/8.;tone=mix(.56,1.22,h3);tilt=(vec2(h2,h1)-.5)*.30;id=kind==2?0.:id;}
	float ly=kind==2?0.:id;vec4 s,bm;d_look(t*(64./128.),off,ly,lod+.68,s,bm);
	vec3 al=d_paint(s.rgb);vec2 bu=bm.xy*(kind==2?.50:.70)+tilt;float ro=bm.z,me=bm.w,gw=id==13.?s.a*3.5:0.,ao=k.y;
	if(fine>0.&&kind<4){float pit=d_vn(t*23.+off*40.)*.55+d_vn(t*61.+7.)*.45,cut=abs(fract((t.x+t.y*(h2<.5?.45:-.6))*15.+d_vn(t*5.)*1.6)-.5);cut=smoothstep(.10,.02,cut)*smoothstep(.50,.66,d_vn(t*vec2(3.,7.)+bid));
		float in_=smoothstep(.33,.20,pit),lip=smoothstep(.48,.34,pit)*(1.-in_);al*=1.-fine*(.40*in_+.16*cut);bu.y+=fine*(.34*in_-.14*lip-.20*cut);}      // pits and the strokes of the chisel: only seen from close by
	if(kind==5){float wh=floor(k.w*255.+.5);vec2 sz=vec2(mod(wh,16.)*.006+.03,floor(wh/16.)*.016+.22);float c=abs(t.x)/(sz.x*.5),y=t.y/sz.y,hh=d_h21(vec2(k.w*91.,k.z*77.+floor(inst)));           // a book: round back, bands, worn gold, a title nobody can read
		vec3 av=d_paint(textureLod(d_skin,vec3(.5,.5,id),7.).rgb);float ba=min(min(abs(y-.12),abs(y-.30)),min(abs(y-.72),abs(y-.88)))*sz.y;al=mix(al,av,.5)*mix(.55,1.25,hh);bu.x+=(t.x/(sz.x*.5))*1.3;
		if(ba<.007){al*=1.5;bu.y-=.4;}else if(ba<.014)al*=.45;if(y>.50&&y<.66&&c<.62&&hh>.4){al=mix(al,vec3(.42,.27,.08),step(.42,d_h21(floor(vec2(t.x*40.,t.y*80.))))*.8);ro=.4;}if(c>.86)al*=.45;if(y>.965||y<.02)al*=.6;}
	if(kind<4)al=mix(stone_tone,al,.40);
	// the place writes on its stones: big stains, damp from below, soot above, moss where water runs
	vec2 sv=kind==1?t.yx:t;float big=d_vn(sv*vec2(.6,.35)+2.)*.65+d_vn(sv*vec2(2.1,.9))*.35,run=d_vn(vec2(sv.x*3.1,sv.y*.25)+11.);
	if(kind<4){
		tone*=mix(.76,1.14,big);
		float jw=.0075+.008*ra.b+.016*smoothstep(.66,.98,rag)+.005*rf.g+(kind==2?.004:0.),th=max(jw,.36*fp),joint=clamp((th-edge)/max(fp,.0025)+.5,0.,1.)*clamp(.04/fp,.35,1.),rim_=clamp((th+max(.013,fp)-edge)/max(fp,.007),0.,1.)*(1.-joint);
		if(soot>0.){float so=d_vn(sv*vec2(.45,.30)+20.)*.7+d_vn(sv*vec2(1.7,.7)+5.)*.3;so=smoothstep(.62-soot*.25,.74,so)*soot;tone*=mix(1.,.30,so);ro=mix(ro,.98,so);}
		bu+=out_*(kind==2?.55:.95)*rim_;tone*=1.+.42*rim_;
		if(joint>0.){float in_=smoothstep(.15,.75,edge/th);vec3 mo=al*mix(.05,.20,in_*fine)*mix(.7,1.25,rf.g);al=mix(al,mix(vec3(.0035,.0045,.0065)*(1.+s.a*2.),mo,fine),joint);bu=mix(bu,bu*.5*fine-out_*.45*in_*fine,joint);tone=mix(tone,min(tone,.9),joint);ro=mix(ro,.95,joint);ao*=1.-.42*joint;}      // from close by: crumbling mortar with a dark seam, not a black gap
		float low=1.-smoothstep(.0,2.6,P.y),dampy=kind==2||mossy<-.3?0.:clamp(low*.8+run*.75-.62,0.,1.)*3.,w2=smoothstep(.1,1.4,dampy);
		tone*=1.-.26*w2;ro=min(max(ro,kind==2?0.:.62),mix(1.,.42,w2));al=mix(al,al*vec3(.72,1.0,1.08),.8*w2);
		float ms=mossy+joint*.30+low*.30+max(N.y,0.)*.24*step(.05,P.y)+d_vn(t*2.3+40.)*.50+(s.a-.5)*.60-(kind==2?.06:0.),mk=smoothstep(-.03,.05,ms-(kind==2?.86:.90));
		if(mk>0.){vec4 m2,b2;d_look(t*(64./128.),vec2(0.),10.,lod+.68,m2,b2);al=mix(al,d_paint(m2.rgb)*vec3(.52,.62,.66),mk);bu=mix(bu,b2.xy*1.2,mk);ro=mix(ro,.95,mk);tone=mix(tone,mix(.7,1.1,h1),mk);}
	}
	if(kind<5){float ne=distance(wp,CAMERA_POSITION_WORLD);tone*=mix(.40,1.,smoothstep(.3,2.4,ne));}                       // who stands right before a wall takes its light away
	vec3 n=normalize(N+T*bu.x+B*bu.y);
	if(kind==2){float wa=abs(P.y-wet.y)<.1?d_water(P.xz):0.;
		if(ember>0.&&N.y>.5){float he=d_vn(P.xz*.42+31.)*.7+d_vn(P.xz*1.9+4.)*.3,ln=edge/max(fp,.022);he=smoothstep(.60-ember*.2,.80,he);float hot=smoothstep(1.8,1.2,ln)*smoothstep(.02,.10,he),core_=smoothstep(1.1,.6,ln);al*=1.-.45*he;if(hot>0.){float pu=.75+.25*sin(d_time*1.3+h1*9.);al=mix(al,mix(vec3(.55,.06,.008),vec3(1.,.30,.04),he*core_),hot);gw=he*mix(.9,3.6,core_)*pu*hot;}}
		if(wet.x<-5.)		ao*=mix(.35,1.,smoothstep(.0,1.1,length(vec2(abs(P.x)-4.7,(fract((P.z-3.)/5.+.5)-.5)*5.))-.62))*mix(.4,1.,smoothstep(0.,.9,8.4-abs(P.x)));
		ro=min(ro,.55);float da=smoothstep(0.,.10,wa),de=smoothstep(.38,.58,wa);al*=mix(mix(vec3(1.),vec3(.45,.52,.56),da),vec3(.24,.32,.37),de);ro=mix(ro,mix(.30,.15,de),da);
		if(de>0.){n=normalize(mix(n,vec3(d_vn(P.xz*vec2(11.,31.)+d_time*.5)*.34-.17,1.,d_vn(P.xz*vec2(12.,28.)-d_time*.4)*.34-.17),de));}}      // a fire over water lies in it in torn streaks: on a smooth one it was a round pale disc nobody could explain
	else if(kind<4&&wet.x<-5.)ao*=mix(.45,1.,smoothstep(0.,.7,P.y));
	ALBEDO=d_put(dark_shade(P,n,normalize(CAMERA_POSITION_WORLD-P),al*tone,ro,me,gw,ao));}
