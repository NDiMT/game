// one flat sheet that goes with the eye, lifted here by the height picture: the ground costs the script nothing
#include "res://picture/light.gdshaderinc"
uniform vec3 soil[9];uniform vec3 path;uniform sampler2D noise:filter_linear_mipmap,repeat_enable;varying vec3 w;varying vec3 n;varying float fog;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;vec2 e=vec2(1.,0.);w.y=land(w.xz);n=normalize(vec3(land(w.xz-e)-land(w.xz+e),2.,land(w.xz-e.yx)-land(w.xz+e.yx)));fog=mist(w);POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(w,1.));}
void fragment(){vec4 s=textureLod(g_soil,(w.xz+HALF)/SIDE,0.);vec3 z=texture(noise,w.xz*.021).rgb,y=texture(noise,w.zx*.11+.37).rgb;vec3 m=normalize(n+vec3(z.g-.5,0.,y.g-.5)*.30);
	float t=clamp(s.b*.80+(z.r-.5)*.9+.22,0.,1.),q=(z.r*.75+z.b*.35+w.y*.07)*6.5,f=fract(q),u=fwidth(q)*1.3;f=mix(f*(1.-smoothstep(1.-u,1.,f)),.5,clamp(u*1.5-.2,0.,1.));        // low plates with a soft lip, as if drawn by a flat hand
	float h=clamp((z.b-.5)*2.6+(n.y-.97)*-3.,0.,1.),r=s.r+(z.g-.5)*.30*s.r*(1.-s.r)*4.,g=s.g+(z.g-.5)*.30*s.g*(1.-s.g)*4.;vec3 k3=vec3(max(1.-r-g,0.),max(r,0.),max(g,0.));k3*=k3;k3*=k3;k3/=k3.x+k3.y+k3.z+.0001;vec3 c=mix(mix(soil[1],soil[0],t),soil[2],h*.75)*k3.x+mix(mix(soil[4],soil[3],t),soil[5],h*.75)*k3.y+mix(mix(soil[7],soil[6],t),soil[8],h*.6)*k3.z;
	c*=(.84+.34*f)*(.90+.20*y.r)*(1.-.24*s.b);
	float d=s.a*4.-1.5+(y.b-.5)*.55+(z.g-.5)*.5,e=smoothstep(.16,-.10,d);c*=1.-.30*smoothstep(.75,.05,d)*(1.-e);c=mix(c,path*(.84+.30*y.r)*(.92+.16*smoothstep(-.2,-1.1,d)),e*.94);               // the sward's edge has a little height over the path
	float k=smoothstep(.20,.62,w.y+(y.r-.5)*.5);c=mix(mix(vec3(.36,.29,.20),vec3(.56,.45,.29),smoothstep(.05,.34,w.y))*(.88+.2*y.r),c,k);
	float st=smoothstep(.86,.72,n.y+(y.g-.5)*.10);c=mix(c,mix(vec3(.30,.20,.19),vec3(.30,.31,.42)*(.72+.5*smoothstep(.35,.65,fract(w.y*1.6+z.g*1.3))),smoothstep(.2,.6,s.g)),st*.9);
	c*=1.-.35*g_wet;c=mix(c,vec3(.78,.84,.95),g_snow*smoothstep(.6,.9,n.y+.15*y.r)*smoothstep(.2,.6,w.y));
	vec3 v=normalize(g_eye-w),o=lit(w,m,v,c,.16*(1.-e)*k,1.-.20*s.b*(1.-e),.10+.5*g_wet,1.);
#ifndef WEAK
	o+=vec3(.03,.30,.26)*g_night*smoothstep(.55,.80,z.b*.6+.4*y.b)*smoothstep(.45,.75,y.r)*(1.-e)*k*(.55+.25*sin(g_time*.7+w.x+w.z));                          // moss that keeps a little of the day
	if(g_ripple>.001){vec2 a=w.xz*.95+vec2(sin(w.z*.9+g_time*.7),cos(w.x*.8-g_time*.6))*.55;float b=abs(sin(a.x+.6*sin(a.y*1.3+g_time*.5))),l=abs(sin(a.y*1.07+.7*sin(a.x*1.1-g_time*.4)));o+=(c*.7+.3)*(g_sunc*.8+g_sky*.5)*(pow(1.-min(b,l),9.)*.9+pow(1.-b*l,22.)*.5)*g_ripple;}
#endif
	ALBEDO=put(mix(o,airc(w.xz),fog));}
