shader_type spatial;
// A flat thing with a carved picture on it (dark/things/bake/relief.mjs). UV = its place on the picture; the picture has one texel for each texel of the thing.
render_mode unshaded,cull_back,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "res://dark/surface.gdshaderinc"
uniform sampler2D pic:filter_nearest,repeat_disable;
uniform float heat=0.;          // light behind the cracks: it can be opened
varying vec3 wp;varying vec3 wn;varying vec3 wt;varying vec3 wb;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;wt=mat3(MODEL_MATRIX)*vec3(NORMAL.z,0.,-NORMAL.x);wb=mat3(MODEL_MATRIX)*vec3(0.,1.,0.);}
void fragment(){vec2 s=vec2(textureSize(pic,0))*vec2(.5,1.),g=UV*s,ux=dFdx(g),uy=dFdy(g);float a=dot(ux,ux),b=dot(uy,uy),l=clamp(floor(log2(max(sqrt(pow(max(a,b),.65)*pow(min(a,b)+1e-12,.35)),1e-4))+.35),0.,4.),q=exp2(l);
	ivec2 t=ivec2(min((floor(g/q)+.5)*q,s-1.));vec3 A=texelFetch(pic,t,0).rgb,B=texelFetch(pic,t+ivec2(int(s.x),0),0).rgb;int id=int(B.r*255./16.);if(id==15)discard;
	vec2 m=(vec2(t)+.5)/dark_density;float cell=d_h21(vec2(t)),big=d_h21(floor(vec2(t)*.25)+9.),wear=(B.g-.5)*2.+(cell-.5)*.24;if(id==2&&B.b>.38+d_vn(m*9.)*.45+cell*.10)id=3;
	vec4 k=textureLod(d_skin,vec3(m*dark_density/D_SIZE,float(id)),l),bm=textureLod(d_bump,vec3(m*dark_density/D_SIZE,float(id)),l);vec3 al=d_paint(k.rgb);float ro=bm.z,me=bm.w,gw=0.;
	vec2 n2=A.rg*2.-1.+(bm.xy*2.-1.)*(id==9?.6:.25);
	if(id==4){float pat=B.b*.62+(1.-A.b)*.8+d_vn(m*11.)*.45+cell*.10-wear*.8;al=mix(vec3(.24,.125,.050),al*.62,.35);if(pat>.80){al=mix(al*.5,mix(vec3(.030,.066,.058),vec3(.075,.135,.112),d_vn(m*23.)),pat>.93?1.:.55);ro=.9;me=.1;}else if(wear>.24){al=vec3(.86,.54,.22);ro=.34;me=.85;}}
	else if(id==2||id==3){al=mix(d_paint(textureLod(d_skin,vec3(.5,.5,float(id)),7.).rgb),al,.5)*(id==2?vec3(.36,.46,.62):vec3(.55,.5,.5));if(wear>.34){al=vec3(.40,.46,.54);ro=.38;}}
	else if(id==9){al*=vec3(.95,.88,.84);if(wear>.36)al*=1.5;}
	if(wear<-.34)al*=.5;
	vec3 n=normalize(normalize(wn)*sqrt(max(1.-dot(n2,n2),.12))+normalize(wt)*n2.x+normalize(wb)*n2.y);
	vec3 o=dark_shade(wp,n,normalize(CAMERA_POSITION_WORLD-wp),al,ro,me,gw,A.b);
	if(heat>0.)o+=vec3(1.,.42,.12)*heat*smoothstep(.62,.2,A.b)*.35;
	ALBEDO=d_put(o);}
