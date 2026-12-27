shader_type spatial;render_mode unshaded,blend_premul_alpha,depth_draw_never,cull_back,shadows_disabled;
// What stays on the floor for a while: blood (0), scorched stone with embers in it (1), water that was thrown out of its place (2), frost (3). INSTANCE_CUSTOM: seed, how much of it is left, kind, how old (seconds)
#include "res://dark/surface.gdshaderinc"
#include "res://dark/floor.gdshaderinc"
varying flat vec4 ic;varying vec3 wp;varying flat vec3 lit;varying vec2 q;varying flat float R;
void vertex(){ic=INSTANCE_CUSTOM;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;q=VERTEX.xz*2.;R=length(MODEL_MATRIX[0].xyz)*.5;vec3 p=MODEL_MATRIX[3].xyz+vec3(0.,.1,0.);vec3 e=texelFetch(d_lamps,ivec2(2,2),0).rgb*2.;
	for(int i=0;i<D_LAMPS;i++){vec4 l=texelFetch(d_lamps,ivec2(i,0),0);if(l.w<=0.)continue;vec3 d=l.xyz-p;float k=dot(d,d),f=1.-k/(l.w*l.w);if(f>0.)e+=texelFetch(d_lamps,ivec2(i,1),0).rgb*f*f*max(d.y,0.)/sqrt(k+.01)/(.5+k);}
	lit=min(e+texelFetch(d_lamps,ivec2(1,2),0).rgb*d_moonray(p)*.7,vec3(2.));}
void fragment(){float s=.0179*exp2(clamp(floor(log2(max(distance(wp,CAMERA_POSITION_WORLD)/274./.0179,1.))+.4),0.,3.));vec2 w=(floor(wp.xz/s)+.5)*s,g=q+(w-wp.xz)/R;float l=length(g),sd=ic.x*50.,h=d_h21(floor(wp.xz/s));
	float n=d_vn(g*2.6+sd)*.62+d_vn(g*6.+sd*2.)*.38,f=.86-l+(n-.5)*1.15;int k=int(ic.z+.5);
	if(k==0){vec2 c=floor(g*4.+sd);float sp=step(.72,d_h21(c))*step(length(fract(g*4.+sd)-.5),.10+.28*d_h21(c+3.))*step(l,1.);f=max(f,sp>.5?.3:-1.);f-=(1.-ic.y)*.9;if(f<.0)discard;vec3 cc=mix(vec3(.085,.003,.005),vec3(.026,.002,.004),smoothstep(.08,.45,f));float sh=step(.84,d_vn(w*21.))*step(.12,f)*exp(-ic.w*.25);ALBEDO=d_put(cc*lit*1.6+lit*sh*.10);ALPHA=f>.10?.88:.55;}
	else if(k==1){f-=(1.-ic.y)*.5;if(f<0.)discard;vec2 g2=w*2.7+sd,c2=floor(g2);float d1=9.,d2=9.;for(int yy=-1;yy<=1;yy++)for(int xx=-1;xx<=1;xx++){vec2 z=c2+vec2(float(xx),float(yy));z+=.5+.45*(vec2(d_h21(z),d_h21(z+17.))*2.-1.);float dd=distance(z,g2);if(dd<d1){d2=d1;d1=dd;}else d2=min(d2,dd);}float cr=smoothstep(.10,.03,d2-d1)*smoothstep(.30,.62,d_vn(w*4.+sd));float hot=exp(-ic.w*.9)*cr*smoothstep(.0,.35,f);hot=floor(hot*4.+h*.8)/4.;ALBEDO=d_put(vec3(3.6,.75,.10)*hot);ALPHA=min(.80,f*2.2)*step(h*.5,f*2.6);}
	else if(k==2){f-=(1.-ic.y)*.8;if(f<0.)discard;ALBEDO=d_put(lit*step(.62,d_vn(w*15.+d_time*.5))*.16);ALPHA=.42;}
	else{float an=atan(g.x,g.y),fe=d_vn(vec2(an*11.+sd,l*2.))*.6+d_vn(vec2(an*29.+sd,l*6.))*.4;f=.92-l+(fe-.5)*1.3-(1.-ic.y)*.9;if(f<0.)discard;float x=1.-abs(d_vn(w*8.+7.)-.5)*2.,v=floor(clamp(f*1.3+(fe-.5)*.9+h*.2,0.,1.)*4.)/4.;ALBEDO=d_put((vec3(.16,.30,.44)*lit*.4+vec3(.012,.042,.085))*(v+1.6*step(.955,x)*step(.2,f)));ALPHA=.30*step(.2,v)+.25*step(.7,v);}}
