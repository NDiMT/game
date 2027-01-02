// What every drawn thing shares: limbs, the land that rolls away on the far side, the sun's picture, the brush
global uniform vec3 g_sun; global uniform vec4 g_box; global uniform float g_time; global uniform float g_hand;
global uniform vec4 g_roll;       // x: behind this z the land rolls down, y: how fast. So a camera that looks down at 38 degrees still has a horizon with barns, hills and sky
global uniform float g_dist;      // metres travelled: paint that lies on the ground runs with it
uniform vec4 B[72]; uniform bool rig = false;
vec3 org(int i){ return vec3(B[i * 3].w, B[i * 3 + 1].w, B[i * 3 + 2].w); }
vec3 mul3(int i, vec4 v){ return vec3(dot(B[i * 3], v), dot(B[i * 3 + 1], v), dot(B[i * 3 + 2], v)); }
void limb(vec4 b, inout vec3 p, inout vec3 n){
	int i = int(b.x + .5), j = int(b.y + .5), c = int(b.w + .5); float t = b.z / 255.;
	if (c == 0) { vec4 q = vec4(p, 1.), m = vec4(n, 0.); p = mix(mul3(i, q), mul3(j, q), t); n = mix(mul3(i, m), mul3(j, m), t); return; }
	vec3 a = org(i), e = org(j), k = org(c - 1); vec3 q = mix(mix(a, k, t), mix(k, e, t), t); vec3 d = normalize(mix(k - a, e - k, t) + vec3(.0001));
	vec3 r = normalize(vec3(B[i * 3].z, B[i * 3 + 1].z, B[i * 3 + 2].z) + vec3(0., .05, .02)); vec3 x = normalize(cross(d, r)), z = cross(x, d);
	p = q + x * p.x + z * p.z + d * p.y; n = x * n.x + z * n.z + d * n.y; }
vec3 roll(vec3 w){ float a = max(g_roll.x - w.z, 0.); w.y -= a * a * g_roll.y; return w; }
