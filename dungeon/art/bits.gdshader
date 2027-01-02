shader_type spatial;
// Everything small that flies apart, in one draw (art/fx.gd). Each is a flat picture that turns to the viewer, along its own way (the y axis of its transform).
// Dust and broken rings are light laid over the picture: art/bitsoft.gdshader, the same MultiMesh drawn a second time.
// INSTANCE_CUSTOM: kind, age 0..1, seed, length against width
render_mode unshaded,cull_disabled,shadows_disabled,ambient_light_disabled,fog_disabled;
#include "shade.gdshaderinc"
varying vec4 k;varying float dist;varying vec2 q;
void vertex(){k=INSTANCE_CUSTOM;vec3 o=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz,way=mat3(MODEL_MATRIX)*vec3(0.,1.,0.);float s=length(way);way/=max(s,1e-5);vec3 to=CAMERA_POSITION_WORLD-o;dist=length(to);s*=smoothstep(.35,1.5,dist);to/=dist;q=VERTEX.xy;
	if(k.x>9.5&&k.x<10.5){VERTEX=o+vec3(VERTEX.x,0.,VERTEX.y)*s;dist-=.1;}                                      // a stain lies on the floor
	else{vec3 r=cross(way,to);float l=length(r);r=l>.08?r/l:normalize(INV_VIEW_MATRIX[0].xyz);vec3 u=normalize(mix(cross(to,r),way,min(l*2.,1.)));VERTEX=o+(r*VERTEX.x+u*VERTEX.y*k.w)*s;}
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(VERTEX,1.);if(k.x>2.5&&k.x<3.5||k.x>7.5&&k.x<8.5)POSITION=vec4(2.,2.,2.,1.);}
void fragment(){float a=k.y,l=length(q),an=atan(q.y,q.x),v=1.;int kind=int(k.x+.5);float n=vnoise(vec3(q*2.2+k.z*9.,k.z*31.+a*1.5));
	if(kind==0){if(max(abs(q.x),abs(q.y))>.8-.3*step(.0,q.x*q.y*(k.z-.5)))discard;v=q.x+q.y>.2?.62:1.;}                       // a chip of bone
	else if(kind==1){if(l>.95-.45*max(q.y,0.)*abs(q.x))discard;v=length(q-vec2(-.3,.35))<.26?.95:0.;}                       // ink
	else if(kind==2){if(l>(1.-a*.7)*(.75+.5*n))discard;v=1.25-.75*a*l;}                                                     // an ember
	else if(kind==4){if(q.y<-.8||abs(q.x)>(1.-q.y)*.5)discard;v=q.x>.1*q.y?.55:1.15;}                                      // a splinter of ice
	else if(kind==5){float s=pow(abs(cos(an*(k.z>.5?4.:3.)+k.z*20.)),9.);if(l>(1.-a*a)*(.28+.72*s))discard;v=1.25;}             // the star of a blow
	else if(kind==6){if(abs(q.x)>1.-abs(q.y))discard;v=1.25;}                                                              // a spark on its way
	else if(kind==7){if(min(abs(q.x),abs(q.y))>.24||max(abs(q.x),abs(q.y))>.9)discard;v=1.25;}                              // a little cross: life
	else if(kind==9){if(l>1.||fract(an*.955*(1.+0.)+.5)<.0)discard;v=length(vec2(abs(q.x)-.36,q.y-.1))<.24||max(abs(q.x)-.3,abs(q.y+.5)-.14)<0.&&fract(q.x*5.)<.7?0.:1.05;}   // a small head: gold
	else{float r=l+.7*(n-.5)+.12*sin(an*7.+k.z*40.);if(r>.85||n<(a-.6)*2.2)discard;v=length(q-vec2(-.2,.2))<.16?.55:.02;}       // a stain
	if(kind==2||kind==5||kind==6||kind==7)v*=mix(fog(dist),1.,.7);else v*=fog(dist);
	ALBEDO=put(v,dist,0.);}
