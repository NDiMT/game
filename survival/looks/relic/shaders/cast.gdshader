shader_type spatial;render_mode unshaded,cull_disabled;
// what the lamp sees: azimuth across, slope down, way in red and green
global uniform vec4 g_lamp;global uniform float g_az;global uniform float g_night;varying float r_;
void vertex(){vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-g_lamp.xyz;r_=max(length(q.xz),.01);q.y+=2.6*(1.-g_night);vec2 u=vec2((atan(q.x,q.z)-g_az)/3.4,sqrt(clamp((-q.y/r_+.05)/2.05,0.,1.)));POSITION=vec4(u.x*2.-1.,u.y*2.-1.,1.-clamp(r_/100.,0.,1.),1.);}
void fragment(){float v=(1.-clamp(r_/100.,0.,.999))*255.;ALBEDO=vec3(floor(v)/255.,fract(v),0.);}
