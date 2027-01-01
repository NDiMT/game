shader_type spatial;render_mode unshaded,cull_disabled;
// the sun's picture: the same copies once more, seen along the light. Keep the swing of thing.gdshader without its tremble
// (not light.gdshaderinc: what draws into the sun's picture must not even declare it, WebGL drops the draws)
global uniform vec3 g_sun;global uniform vec3 g_sunc;global uniform vec3 g_sky;global uniform vec3 g_dn;global uniform vec3 g_fog;global uniform vec2 g_air;global uniform vec4 g_box;global uniform vec3 g_eye;
global uniform float g_time;global uniform float g_night;global uniform float g_snow;global uniform float g_wet;global uniform float g_wind;global uniform float g_mind;
vec3 in_sun(vec3 p){vec3 r=normalize(cross(-g_sun,vec3(0.,1.,0.))),u=cross(r,-g_sun),d=p-g_box.xyz;return vec3(dot(d,r)/g_box.w,dot(d,u)/g_box.w,dot(d,-g_sun)/120.+.5);}
varying float z;
void vertex(){vec3 o=MODEL_MATRIX[3].xyz,p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;p.xz+=vec2(sin(g_time*1.5+o.x*.32+o.z*.21+p.x*.25)+.35,sin(g_time*1.2+o.z*.33+p.z*.3)*.6)*UV2.x*(.5+g_wind);vec3 q=in_sun(p);z=q.z;POSITION=vec4(q.xy,1.-clamp(q.z,0.,1.),1.);}
void fragment(){float v=clamp(z,0.,.999)*255.;ALBEDO=vec3(floor(v)/255.,fract(v),0.);}
