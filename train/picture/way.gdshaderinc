// The land that moves past. Shared by what is drawn and by its shadow (cast.gdshader), which must not include light.gdshaderinc
#ifndef WAY
#define WAY
#ifdef CAST
global uniform float g_dist;
#endif
global uniform vec4 g_cut;                                       // from, to (m of the line): +h a hill cut open for a tunnel, or a gorge under a bridge; z height of it (> 0 tunnel, < 0 gorge), w from where the other ends (unused)
const float LAP=120.;
float way_h(vec2 p){                                              // height of the ground at p.x metres of the line, p.y beside it: flat where things run, hills further off, the open hill of a tunnel, the gorge of a bridge
	float a=abs(p.y),h=smoothstep(11.,22.,a)*(1.6+1.5*sin(p.x*.071+p.y*.2)+1.1*sin(p.x*.033-1.+p.y*.1));
	float q=smoothstep(g_cut.x-.35,g_cut.x+.35,p.x)*(1.-smoothstep(g_cut.y-.35,g_cut.y+.35,p.x));
	if(g_cut.z>0.)h=mix(h,g_cut.z,q*smoothstep(2.75,2.95,a));else if(g_cut.z<0.){float r=smoothstep(g_cut.x,g_cut.x+5.,p.x)*(1.-smoothstep(g_cut.y-5.,g_cut.y,p.x));h=mix(h,g_cut.z,r);}
	return h;}
vec3 way(vec3 w,vec3 o,float fixed_){                            // a thing's corner w, its foot o
	if(fixed_>.5){w.x-=g_dist;return w;}
	float x=o.x-g_dist,r=floor((x+LAP*.5)/LAP);x-=r*LAP;vec2 q=fract(vec2(r*.37+o.x*.13,r*.71+o.z*.19));                  // each time round it is a little another one
	vec3 d=w-o;float s=.78+.5*q.x;d*=s;float a=q.y*6.28;if(abs(o.z)>3.2)d.xz=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*d.xz;
	float z=o.z+(abs(o.z)>6.?(q.x-.5)*2.6:0.);vec2 at=vec2(x+g_dist,z);float in_=step(g_cut.x-2.,at.x)*step(at.x,g_cut.y+2.)*step(2.,abs(z));
	w=vec3(x,o.y+way_h(at),z)+d*(1.-in_);return w;}
#endif
