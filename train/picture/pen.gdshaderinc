// What every drawn thing shares: limbs, the land that rolls away on the far side, the curve, the sun's picture, things that go by with the land
global uniform vec3 g_sun; global uniform vec4 g_box; global uniform float g_time; global uniform float g_hand; global uniform float g_speed;
global uniform vec4 g_roll;       // x: behind this z the land rolls down, y: how fast. So a camera that looks down at 40 degrees still has a horizon with barns, hills and sky
global uniform float g_bend;      // a curve of the line: z += bend x x, only for the eye
global uniform vec4 g_cut;        // from, to (metres of the line), kind: > 0 tunnel, < 0 gorge under a bridge: nothing that goes by stands there
global uniform float g_dist;      // metres travelled: what lies on the ground runs with it
global uniform vec4 g_eye;        // where the camera stands, and how wide a pixel is one metre away from it
global uniform vec3 g_ahead;      // where it looks
float pixel(vec3 p){ return max(dot(p - g_eye.xyz, g_ahead), 1.) * g_eye.w; }      // how many metres a pixel is there
uniform highp sampler2D bones : filter_nearest, repeat_disable;      // a row for every figure (picture.gd figure()): 24 bones of 3 texels, then how it is drawn: lift, hatch, line
uniform int way = 0;              // 0 a thing that stands where its matrix says   1 goes by with the land   2 a piece that flies (born once, its matrix is not a matrix)
mat4 bone_(int r, int i){ return mat4(texelFetch(bones, ivec2(i * 3, r), 0), texelFetch(bones, ivec2(i * 3 + 1, r), 0), texelFetch(bones, ivec2(i * 3 + 2, r), 0), vec4(0.)); }
void limb(int r, vec4 b, inout vec3 p, inout vec3 n){
	int i = int(b.x + .5), j = int(b.y + .5), c = int(b.w + .5); float t = b.z / 255.; mat4 A = bone_(r, i);
	if (c == 0) { vec4 q = vec4(p, 1.), m = vec4(n, 0.); p = (q * A).xyz; n = (m * A).xyz; if (j != i) { mat4 Q_ = bone_(r, j); p = mix(p, (q * Q_).xyz, t); n = mix(n, (m * Q_).xyz, t); } return; }
	mat4 Q_ = bone_(r, j), C = bone_(r, c - 1); vec3 a = vec3(A[0].w, A[1].w, A[2].w), e = vec3(Q_[0].w, Q_[1].w, Q_[2].w), k = vec3(C[0].w, C[1].w, C[2].w); vec3 q = mix(mix(a, k, t), mix(k, e, t), t); vec3 d = normalize(mix(k - a, e - k, t) + vec3(.0001));
	vec3 u = normalize(vec3(A[0].z, A[1].z, A[2].z) + vec3(0., .05, .02)); vec3 x = normalize(cross(d, u)), z = cross(x, d);
	p = q + x * p.x + z * p.z + d * p.y; n = x * n.x + z * n.z + d * n.y; }
vec3 roll(vec3 w){ w.z += g_bend * w.x * w.x; float a = max(g_roll.x - w.z, 0.); w.y -= a * a * g_roll.y; return w; }
// a turn of less than .8 degrees moves nothing by a whole pixel, but lets every edge flicker: it is left out
mat4 steady(mat4 M){ vec3 a = abs(M[0].xyz), b = abs(M[1].xyz), c = abs(M[2].xyz); if (max(max(a.y, a.z), max(max(b.x, b.z), max(c.x, c.y))) < .014 * min(a.x, min(b.y, c.z))) { M[0].yz = vec2(0.); M[1].xz = vec2(0.); M[2].xy = vec2(0.); } return M; }
// custom: x its own number, y after how many metres it comes round again, z how fast it goes by (1 = with the ground)
// (a lap of 65,000 m and more arrives as infinity, and infinity times 0 is nothing at all in a browser: hence the min)
// it goes by in whole pixels: all that stands equally far away takes the same step, so nothing flickers inside and nothing comes apart
vec3 passing(mat4 M, vec3 p, vec4 k){ vec3 o = M[3].xyz; float x = o.x - g_dist * k.z, e = pixel(roll(vec3(0., o.yz))), run = g_dist * k.z + g_eye.x; x += run - floor(run / e + .5) * e; k.y = min(k.y, 4e4); x -= k.y * floor(x / k.y + .5); float m = x + g_dist, hide = step(g_cut.x - 3., m) * step(m, g_cut.y + 3.) * step(.9, k.z) * step(2.2, abs(o.z)) * step(.001, abs(g_cut.z));
	return mat3(M) * p * (1. - hide) + vec3(x, o.y - 30. * hide, o.z); }

// What the last pass (ink.gdshader) has to know of each pixel travels in the lowest bits of its colour (5 6 5 bits stay for the colour): whose it is.
//   0 ground, sky, whatever has no line   1 takes no line and gives none (streaks, flashes)   2..31 land   32..95 things   96..111 smoke   112..127 stars and fire   128.. figures: 3 bits which one, 4 bits which part of it
vec3 mark(vec3 c, int who){ ivec3 q = ivec3(clamp(c, 0., 1.) * vec3(31., 63., 31.) + .5) * ivec3(8, 4, 8) + ivec3(who >> 5 & 7, who >> 3 & 3, who & 7); return vec3(q) / 255.; }
