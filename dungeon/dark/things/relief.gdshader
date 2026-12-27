shader_type spatial;
// A flat thing with a carved picture on it (dark/things/bake/relief.mjs). UV = its place on the picture; the picture has one texel for each texel of the thing.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform sampler2D pic:filter_nearest,repeat_disable;
uniform float heat=0.;          // light behind the cracks: it can be opened
varying vec3 wp;varying vec3 wn;varying vec3 wt;varying vec3 wb;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;wt=mat3(MODEL_MATRIX)*vec3(NORMAL.z,0.,-NORMAL.x);wb=mat3(MODEL_MATRIX)*vec3(0.,1.,0.);}
void fragment(){vec2 s=vec2(textureSize(pic,0))*vec2(.5,1.),g=UV*s,ux=dFdx(g),uy=dFdy(g);float a=dot(ux,ux),b=dot(uy,uy),l=clamp(floor(log2(max(sqrt(pow(max(a,b),.65)*pow(min(a,b)+1e-12,.35)),1e-4))+.35),0.,4.),q=exp2(l);
	float ld=log2(max(sqrt(pow(max(a,b),.6)*pow(min(a,b)+1e-12,.4)),1e-4));vec2 gg=clamp(g-.5,vec2(0.),s-1.001),gi=floor(gg),gf=clamp((gg-gi-.5)*1.35+.5,0.,1.);ivec2 t0=ivec2(gi),t1=min(t0+1,ivec2(s)-1),ox=ivec2(int(s.x),0);
	#define FOUR(o) mix(mix(texelFetch(pic,t0+o,0).rgb,texelFetch(pic,ivec2(t1.x,t0.y)+o,0).rgb,gf.x),mix(texelFetch(pic,ivec2(t0.x,t1.y)+o,0).rgb,texelFetch(pic,t1+o,0).rgb,gf.x),gf.y)
	vec3 A=FOUR(ivec2(0)),B=FOUR(ox);// the four round about vote what it is made of, so that a border runs slanting and not in stairs
	vec2 gb=clamp(gg-gi+(vec2(d_vn(g*1.3),d_vn(g*1.3+40.))-.5)*.35,0.,1.);vec4 vw=vec4((1.-gb.x)*(1.-gb.y),gb.x*(1.-gb.y),(1.-gb.x)*gb.y,gb.x*gb.y),vi=floor(vec4(texelFetch(pic,t0+ox,0).r,texelFetch(pic,ivec2(t1.x,t0.y)+ox,0).r,texelFetch(pic,ivec2(t0.x,t1.y)+ox,0).r,texelFetch(pic,t1+ox,0).r)*255./16.);
	vec4 vs=vec4(dot(vw,vec4(equal(vi,vi.xxxx))),dot(vw,vec4(equal(vi,vi.yyyy))),dot(vw,vec4(equal(vi,vi.zzzz))),dot(vw,vec4(equal(vi,vi.wwww))));float vm=max(max(vs.x,vs.y),max(vs.z,vs.w));int id=int((vs.x==vm?vi.x:vs.y==vm?vi.y:vs.z==vm?vi.z:vi.w)+.5);if(id==15)discard;
	vec2 m=g/dark_density;vec4 dice=d_dice(vec3(m,0.),vec3(0.,0.,1.));float cell=dice.x,big=dice.z,wear=(B.g-.5)*2.+(cell-.5)*.24;if(id==2&&B.b>.38+d_vn(m*9.)*.45+cell*.10)id=3;
	vec4 k,bm;d_look(m*dark_density/D_SIZE,vec2(0.),float(id),ld+1.,k,bm);vec3 al=d_paint(k.rgb);float ro=bm.z,me=bm.w,gw=0.;
	vec2 n2=A.rg*2.-1.+bm.xy*(id==9?.7:.35);
	if(id==4){float pat=B.b*.62+(1.-A.b)*.8+d_vn(m*11.)*.45+cell*.10-wear*.8;al=mix(vec3(.24,.125,.050),al*.62,.35);if(pat>.80){al=mix(al*.5,mix(vec3(.030,.066,.058),vec3(.075,.135,.112),d_vn(m*23.)),pat>.93?1.:.55);ro=.9;me=.1;}else if(wear>.24){al=vec3(.86,.54,.22);ro=.34;me=.85;}}
	else if(id==2||id==3){al=mix(d_paint(textureLod(d_skin,vec3(.5,.5,float(id)),7.).rgb),al,.5)*(id==2?vec3(.36,.46,.62):vec3(.55,.5,.5));if(wear>.34){al=vec3(.40,.46,.54);ro=.38;}}
	else if(id==9){al*=vec3(.95,.88,.84);if(wear>.36)al*=1.5;}
	if(wear<-.34)al*=.5;
	vec3 n=normalize(normalize(wn)*sqrt(max(1.-dot(n2,n2),.12))+normalize(wt)*n2.x+normalize(wb)*n2.y);
	vec3 o=dark_shade(wp,n,normalize(CAMERA_POSITION_WORLD-wp),al,ro,me,gw,A.b);
	if(heat>0.)o+=vec3(1.,.42,.12)*heat*smoothstep(.62,.2,A.b)*.35;
	ALBEDO=d_put(o);}
