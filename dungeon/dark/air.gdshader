shader_type spatial;render_mode unshaded,depth_test_disabled,depth_draw_never,cull_disabled,shadows_disabled;
// One pass over the finished picture, still in light and not in colours: edges, the mirror of the wet floor, fog that the lamps light up, shafts of the moon.
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
uniform sampler2D scr:hint_screen_texture,filter_nearest,repeat_disable;
uniform sampler2D dep:hint_depth_texture,filter_nearest,repeat_disable;
uniform vec3 fog_colour=vec3(.006,.012,.022);uniform float fog_thick=.016;
uniform vec4 hole=vec4(1.6,-7.6,2.2,1.);                       // where the sky falls through the vault: x z radius strength
uniform vec4 hole2=vec4(0.);uniform vec2 hole_y=vec2(12.);          // a second one; how high they are
uniform float outline=.55;                                      // how much of the fog's own light the edges of dark things keep
uniform vec4 bank=vec4(0.,-9.,0.,1.);uniform float bank_k=0.;     // a bank of fog that something may come out of: place, radius, how thick
uniform float wall_z=-16.5;uniform float shafts=1.;uniform float edges=1.;
uniform int steps=10;uniform int mirror=20;                      // how finely shafts and mirror are looked for (dark/look.gd set_tier); 0 = no mirror. Two neighbours share the way through the shafts, each looks at other places (pair): 10 steps are 20
uniform vec3 box_lo=vec3(-8.2,-99.,-99.);uniform vec3 box_hi=vec3(8.2,13.,99.);   // outside of it no shaft is looked for
uniform vec4 abyss=vec4(0.);                                    // what glows in the depth of a chasm; w: there is one
uniform float lift=0.;                                          // the lowest floor: the fog on the ground lies over it
// where the way of a glance crosses the light that falls through something: x from, y to (metres). A window (rect in x y at depth z) or a round hole (x z radius at a height)
vec2 through_window(vec3 o,vec3 d,vec3 m){vec4 w=texelFetch(d_lamps,ivec2(6,2),0);if(w.y<.5)return vec2(1e4,-1e4);vec4 r=texelFetch(d_lamps,ivec2(5,2),0);vec2 a=o.xy-m.xy*((o.z-w.x)/m.z),b=d.xy-m.xy*(d.z/m.z),lo=r.xy-.3,hi=r.xy+1./r.zw+.3;b+=vec2(1e-5);vec2 p=(lo-a)/b,q=(hi-a)/b,n=min(p,q),f=max(p,q);return vec2(max(n.x,n.y),min(f.x,f.y));}
vec2 through_hole(vec3 o,vec3 d,vec3 m,vec4 h,float y){if(h.w<=0.||h.z<=0.)return vec2(1e4,-1e4);vec2 a=o.xz-m.xz*((o.y-y)/m.y)-h.xy,b=d.xz-m.xz*(d.y/m.y);float R=h.z*1.3+.3,A=dot(b,b)+1e-6,B=dot(a,b),D=B*B-A*(dot(a,a)-R*R);if(D<=0.)return vec2(1e4,-1e4);D=sqrt(D);return vec2(-B-D,-B+D)/A;}
// Pixels are made in blocks of 2 x 2. The mean of two neighbours, from what each of them has found: half the work, no pattern (four would need finer differences than some machines give)
vec3 pair(vec3 v,ivec2 p){float b=float(p.x&1);return max(v+.5*(1.-2.*b)*sign(dFdx(b))*dFdx(v),0.);}
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
vec3 light_of(vec2 uv){vec3 x=textureLod(scr,uv,0.).rgb;x*=x;return x/max(1.-x,.004);}
float raw(ivec2 p,ivec2 s){return texelFetch(dep,clamp(p,ivec2(0),s-1),0).x;}
void fragment(){
	ivec2 s=textureSize(dep,0),px=ivec2(FRAGCOORD.xy);vec2 uv=(vec2(px)+.5)/vec2(s);
	float z0=raw(px,s);vec4 q=INV_PROJECTION_MATRIX*vec4(uv*2.-1.,z0*2.-1.,1.);vec3 vp=q.xyz/q.w;vec4 q1=INV_PROJECTION_MATRIX*vec4(uv*2.-1.,.5,1.);
	vec3 eye=CAMERA_POSITION_WORLD,vd=normalize(q1.xyz/q1.w);float dist=z0<=0.?80.:min(length(vp),80.);vec3 rd=normalize((INV_VIEW_MATRIX*vec4(vd,0.)).xyz),wp=eye+rd*dist;
	vec3 c=light_of(uv);
	// --- edges: 1/z is flat over every plane, so what bends it is a crease or a border
	float A=INV_PROJECTION_MATRIX[2][3],Bz=INV_PROJECTION_MATRIX[3][3];
	#define IZ(o) (A*(raw(px+o,s)*2.-1.)+Bz)
	float i0=IZ(ivec2(0)),ix=IZ(ivec2(1,0)),jx=IZ(ivec2(-1,0)),iy=IZ(ivec2(0,1)),jy=IZ(ivec2(0,-1));
	float fi=float(s.x)*(1./600.),lx=((ix+jx)/i0-2.)*fi,ly=((iy+jy)/i0-2.)*fi,near=max(max(ix,jx),max(iy,jy))/i0;
	if(dist<79.){float up=clamp((-min(lx,ly)-.004)*110.,0.,1.),dn=clamp((max(lx,ly)-.004)*90.,0.,1.);
		float w=mix(1.,.38,smoothstep(2.5,9.,dist));c*=1.+edges*(.85*up-.45*dn*(1.-up))*w;c+=fog_colour*outline*edges*up*w;}                 // far off, small things keep their planes and not their scratches
	if(near>1.10+.0*dist)c*=mix(1.,.38,edges);                                          // the first pixel behind something: a dark line
	// --- the floor's mirror; what is only damp gives back a soft gleam, a puddle a picture
	vec3 mi=vec3(0.);float mk=0.;
	if(mirror>0&&wp.y<wet.y+.012&&wp.y>wet.y-.05&&rd.y<0.&&dist<40.){float wa=d_water(wp.xz);if(wa>.02){
		vec2 sx=wp.xz;
		vec3 o=vec3(wp.x,wet.y,wp.z);float dp=smoothstep(.38,.58,wa),fade_=smoothstep(.02,.12,wa),grain=clamp(.16/(dist*.0036*30.*600./float(s.x)),0.,1.);vec2 rip=vec2(d_vn(sx*vec2(3.,9.)+d_time*.4)-.5,d_vn(sx*vec2(4.,11.)-d_time*.33+5.)-.5)*mix(.16,.045,dp)+(vec2(d_vn(sx*23.),d_vn(sx*23.+31.))-.5)*mix(.07,.012,dp)*grain;
		rip+=d_rings(sx,d_time)*.13*dp;vec3 n=normalize(vec3(rip.x,1.,rip.y)),r=reflect(rd,n);r.y=max(r.y,.02);
		float fr=mix(.10,1.,pow(1.-clamp(-rd.y,0.,1.),3.))*mix(.25,1.,dp);vec3 m=vec3(0.);bool hit=false;float t=.12,ls=0.;
		for(int i=0;i<22;i++){if(i>=mirror)break;vec3 w=o+r*t;vec4 cp=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));vec2 u=cp.xy/cp.w*.5+.5;if(cp.w<.05||u.x<0.||u.x>1.||u.y>1.||u.y<0.)break;
			float dz=raw(ivec2(u*vec2(s)),s);float zz=1./(A*(dz*2.-1.)+Bz),me=cp.w;
			if(zz<me&&me-zz<.5+t*.22){hit=true;m=light_of(u);break;}ls=t;t*=mirror>16?1.27:1.55;}
		if(!hit&&r.z<0.){float tw=(wall_z+.45-o.z)/r.z;vec3 w=o+r*tw;vec4 wr=texelFetch(d_lamps,ivec2(5,2),0);if(w.x>wr.x-1.4&&w.x<wr.x+1./wr.z+1.4&&w.y<box_hi.y)m=texelFetch(d_lamps,ivec2(1,2),0).rgb*d_moonray(w)*d_pane(w)*.55;}
		mi=m;mk=fr*.9*fade_*mix(.6,1.,dp);}}
	if(mirror>0){mi=pair(mi,px);c=mix(c,mi,mk);}
	// --- what hangs in the air
	float far=min(dist,60.);vec3 air=vec3(0.);
	for(int i=0;i<D_LAMPS;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)break;vec4 lc4=texelFetch(d_lamps,ivec2(i,1),0);if(lc4.w<-1.5)continue;vec3 lc=lc4.rgb,o=l.xyz-eye;float b=dot(o,rd),h=sqrt(max(dot(o,o)-b*b,.012));if(h>4.5)continue;
		air+=lc*(atan((far-b)/h)-atan(-b/h))/h*.0013*(exp(-h*1.15)-.0057)*clamp(dot(o,o)*.07,.18,1.);}
	// ground fog: three sheets that drift, each lit by what is near
	if(rd.y!=0.)for(int i=0;i<3;i++){float y=lift+.12+.26*float(i),t=(y-eye.y)/rd.y;if(t<.3||t>far)continue;vec3 w=eye+rd*t;vec2 sx=w.xz;
		float f=d_vn(sx*.55+vec2(d_time*.05,float(i)*7.))*.65+d_vn(sx*1.7+vec2(-d_time*.09,float(i)*3.))*.35;f=smoothstep(.46,.80,f)*(1.-float(i)*.25)*clamp(t*.25,0.,1.);if(f<=0.)continue;
		vec3 lt=fog_colour*2.2;for(int j=0;j<D_LAMPS;j++){vec4 l=texelFetch(d_lamps,ivec2(j,0),0);if(l.w<=0.)break;vec3 dl=l.xyz-w;float qq=dot(dl,dl),a=1.-qq/(l.w*l.w+.001);if(a>0.)lt+=texelFetch(d_lamps,ivec2(j,1),0).rgb*a*a/(1.2+qq)*.10;}
		lt+=texelFetch(d_lamps,ivec2(1,2),0).rgb*d_moonray(w)*.10;f*=min(.34,.10+t*.02);c=mix(c,lt,f);}
	if(bank_k>0.){vec3 oc=(eye-bank.xyz)*vec3(1.,1.9,1.),dr=rd*vec3(1.,1.9,1.);float a=dot(dr,dr),b=dot(oc,dr),D=b*b-a*(dot(oc,oc)-bank.w*bank.w);if(D>0.){float sd=sqrt(D),t0=max((-b-sd)/a,0.),t1=min((-b+sd)/a,far);if(t1>t0){
		vec3 w=eye+rd*mix(t0,t1,.5);float an=atan(rd.x,-rd.z);vec2 sx=vec2(an*9.,rd.y*9.);float n=d_vn(sx*.9+vec2(d_time*.16,-d_time*.05))*.6+d_vn(sx*2.3+vec2(-d_time*.22,d_time*.10))*.4;
		float e=(t1-t0)/(2.*bank.w)*min(1.,sqrt(a)),f=(1.-exp(-3.*bank_k))*smoothstep(.22,.98,e*.95+(n-.5)*1.25)*clamp(1.25-w.y*.45,0.,1.);vec3 lt=fog_colour*3.;for(int j=0;j<D_LAMPS;j++){vec4 l=texelFetch(d_lamps,ivec2(j,0),0);if(l.w<=0.)break;vec3 dl=l.xyz-w;float qq=dot(dl,dl),k=1.-qq/(l.w*l.w+.001);if(k>0.)lt+=texelFetch(d_lamps,ivec2(j,1),0).rgb*k*k/(1.6+qq)*.085;}
		lt+=texelFetch(d_lamps,ivec2(1,2),0).rgb*(.02+.08*d_moonray(w));c=mix(c,lt,f);}}}
	if(abyss.w>0.&&wp.y<-1.4&&rd.y<0.){float t=(-1.4-eye.y)/rd.y;vec3 w=eye+rd*max(t,0.);float n=d_vn(w.xz*.5+vec2(d_time*.05,d_time*.03))*.6+d_vn(w.xz*1.7-vec2(d_time*.08,0.))*.4,f=clamp((-1.4-wp.y)*.16,0.,1.);c=mix(c,abyss.rgb*(.35+1.3*n)*(.5+f),f);}
	// shafts
	vec3 md=texelFetch(d_lamps,ivec2(0,2),0).xyz,mc=texelFetch(d_lamps,ivec2(1,2),0).rgb;
	if(shafts>0.){vec3 a=vec3(0.);float st=0.;vec2 T=vec2(1e4,-1e4);           // only where light can be at all is it looked for, so that few steps lie close together
		vec2 A1=through_window(eye,rd,md),A2=through_hole(eye,rd,md,hole,hole_y.x),A3=through_hole(eye,rd,md,hole2,hole_y.y);if(A1.y>A1.x)T=vec2(min(T.x,A1.x),max(T.y,A1.y));if(A2.y>A2.x)T=vec2(min(T.x,A2.x),max(T.y,A2.y));if(A3.y>A3.x)T=vec2(min(T.x,A3.x),max(T.y,A3.y));
		T=vec2(max(T.x,0.),min(T.y,min(far,26.)));if(rd.y>0.)T.y=min(T.y,(box_hi.y-eye.y)/rd.y);
		if(T.y>T.x){st=(T.y-T.x)/float(steps);float jit=(float(px.x&1)+fract(52.9829189*fract(dot(vec2(float(px.x/2),float(px.y)),vec2(.06711056,.00583715)))))*.5;
		for(int i=0;i<12;i++){if(i>=steps)break;float t=T.x+st*(float(i)+jit);vec3 w=eye+rd*t;if(w.z<wall_z||w.x<box_lo.x||w.x>box_hi.x)continue;
			vec2 mq=d_moonframe(w).xy;float sn=d_vn(mq*vec2(17.,9.)+vec2(d_time*.03,3.))*.62+d_vn(mq*vec2(43.,17.)+7.)*.38;float ray=d_moonray(w);if(ray>0.)a+=d_pane_soft(w)*min(t*.16,1.)*(.10+2.5*smoothstep(.38,.74,sn));}}
		a=pair(a,px);a*=st*.0145*mix(1.,.30,smoothstep(.90,1.,dot(rd,normalize(vec3(-md.x,.22,-md.z)))))*shafts;a/=1.+22.*max(a.x,max(a.y,a.z));air+=mc*a;                 // however long the way through the light: what stands behind it is still seen
		vec2 oc=eye.xz-hole.xy;float aa=dot(rd.xz,rd.xz),bb=dot(oc,rd.xz),cc=dot(oc,oc)-hole.z*hole.z,D=bb*bb-aa*cc;if(D>0.&&hole.w>0.){float sd=sqrt(D),t0=max((-bb-sd)/aa,0.),t1=min((-bb+sd)/aa,far);if(t1>t0)air+=mc*hole.w*(t1-t0)*.0016*(.6+.8*d_vn(vec2(atan(oc.y+rd.z*t0,oc.x+rd.x*t0)*7.,d_time*.05)));}}
	float th=1.-exp(-max(far-1.5,0.)*fog_thick*mix(1.5,.45,clamp(wp.y*.12,0.,1.)));
	c=c*(1.-th)+fog_colour*th+air;
	ALBEDO=d_put(c);ALPHA=1.;}
