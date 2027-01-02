extends RefCounted
## Collects surfaces for dark/world.gdshader: position, normal, tangent, metres along the surface, and what it is.
var v := PackedVector3Array(); var n := PackedVector3Array(); var t := PackedFloat32Array(); var uv := PackedVector2Array(); var c := PackedByteArray(); var ix := PackedInt32Array()
var kind := 0; var id := 0; var ao := 1.0
var holes: Array = []                                           # [middle, radius, softness]: what has fallen in; blocks near the border fall one by one
var rng := RandomNumberGenerator.new()

func gone(p: Vector3) -> float:
	var b := 0.0
	for h: Array in holes: b = maxf(b, clampf(0.5 + (h[1] - p.distance_to(h[0])) / h[2], 0.0, 1.0))
	return b
func vert(p: Vector3, nn: Vector3, tt: Vector3, side: float, u: Vector2, a := 1.0) -> int:
	v.append(p); n.append(nn); t.append_array([tt.x, tt.y, tt.z, side]); uv.append(u)
	c.append_array([kind, clampi(int(a * ao * 255.0), 0, 255), id, int(gone(p) * 255.0)]); return v.size() - 1
func tri(a: int, b: int, d: int) -> void:                        # turns itself to the side of its normal
	var f := (v[b] - v[a]).cross(v[d] - v[a])
	if f.length_squared() < 1e-12: return
	if f.dot(n[a] + n[b] + n[d]) > 0.0: ix.append_array([a, d, b])
	else: ix.append_array([a, b, d])
## a flat piece: corner, two edges, how finely cut. Normal = nn
func flat(o: Vector3, e: Vector3, f: Vector3, nn: Vector3, nu := 1, nv := 1, at := Vector2.ZERO) -> void:
	var tt := e.normalized(); var side := signf(nn.cross(tt).dot(f)); if side == 0.0: side = 1.0
	var s := v.size()
	for j in nv + 1:
		for i in nu + 1: var x := float(i) / nu; var y := float(j) / nv; vert(o + e * x + f * y, nn, tt, side, at + Vector2(e.length() * x, f.length() * y))
	for j in nv:
		for i in nu: var a := s + j * (nu + 1) + i; tri(a, a + 1, a + nu + 2); tri(a, a + nu + 2, a + nu + 1)
## a wall between two curves: for each step along e, from lo to hi over the ground line o
func strip(o: Vector3, e: Vector3, steps: Array, lo: Callable, hi: Callable, nn: Vector3, nv := 2) -> void:
	var tt := e.normalized(); var side := signf(nn.cross(tt).y); var s := v.size()
	for i in steps.size():
		var x: float = steps[i]; var a: float = lo.call(x); var b: float = maxf(hi.call(x), a)
		for j in nv + 1: var y := lerpf(a, b, float(j) / nv); vert(o + tt * x + Vector3.UP * y, nn, tt, side, Vector2(x + 50.0, y))
	for i in steps.size() - 1:
		for j in nv: var a := s + i * (nv + 1) + j; tri(a, a + 1, a + nv + 2); tri(a, a + nv + 2, a + nv + 1)
## a profile [[Vector2, normal Vector2], ...] in pairs (one pair = one face) led along frames [[place, x axis, y axis], ...]
func sweep(prof: Array, path: Array, closed := false) -> void:
	var along := [0.0]
	for i in range(1, path.size()): along.append(along[i - 1] + path[i][0].distance_to(path[i - 1][0]))
	var w := 0.0
	for k in range(0, prof.size(), 2):
		var p0: Vector2 = prof[k][0]; var p1: Vector2 = prof[k + 1][0]; var l := p0.distance_to(p1); var s := v.size()
		for i in path.size():
			var f: Array = path[i]; var a: Vector3 = path[maxi(i - 1, 0)][0]; var b: Vector3 = path[mini(i + 1, path.size() - 1)][0]; var tt := (b - a).normalized()
			for q in 2:
				var pp: Vector2 = prof[k + q][0]; var nn: Vector2 = prof[k + q][1]; var N: Vector3 = (f[1] * nn.x + f[2] * nn.y).normalized(); var out: Vector3 = f[1] * (p1 - p0).x + f[2] * (p1 - p0).y
				vert(f[0] + f[1] * pp.x + f[2] * pp.y, N, tt, 1.0 if N.cross(tt).dot(out) > 0.0 else -1.0, Vector2(along[i], w + l * q))
		for i in path.size() - 1: var a := s + i * 2; tri(a, a + 1, a + 3); tri(a, a + 3, a + 2)
		w += l
static func faces(pts: Array) -> Array:                          # an open line of points as flat faces; outside is on the left of the way
	var r := []
	for i in pts.size() - 1: var d: Vector2 = (pts[i + 1] - pts[i]).normalized(); var m := Vector2(-d.y, d.x); r.append([pts[i], m]); r.append([pts[i + 1], m])
	return r
static func bundle(circles: Array, seg: int, from := 0.0, to := TAU) -> Array:  # outline of a bundle of shafts [[middle, radius], ...]
	var r := []
	var hit := func(a: float, only: int) -> Array:
		var d := Vector2(cos(a), sin(a)); var best := 0.0; var who := -1
		for i in circles.size():
			if only >= 0 and i != only: continue
			var m: Vector2 = circles[i][0]; var b := d.dot(m); var q: float = b * b - m.length_squared() + circles[i][1] * circles[i][1]
			if q >= 0.0 and b + sqrt(q) > best: best = b + sqrt(q); who = i
		return [best, who]
	for i in seg:
		var a0 := lerpf(from, to, float(i) / seg); var a1 := lerpf(from, to, float(i + 1) / seg); var who: int = hit.call((a0 + a1) * 0.5, -1)[1]
		for a: float in [a0, a1]:
			var h: Array = hit.call(a, who); if h[0] <= 0.0: h = hit.call(a, -1)
			var p := Vector2(cos(a), sin(a)) * float(h[0]); r.append([p, (p - (circles[who][0] as Vector2)).normalized()])
	return r
## turned on a lathe: [[radius, height], ...] from below
func lathe(at: Vector3, prof: Array, seg := 12, turn := 0.0, sx := 1.0, sz := 1.0) -> void:
	var w := 0.0
	for k in prof.size() - 1:
		var r0: float = prof[k][0]; var y0: float = prof[k][1]; var r1: float = prof[k + 1][0]; var y1: float = prof[k + 1][1]; var l := Vector2(r1 - r0, y1 - y0).length(); var m := Vector2(y1 - y0, r0 - r1).normalized(); var s := v.size()
		for i in seg + 1:
			var a := turn + TAU * i / seg; var d := Vector3(cos(a) * sx, 0, sin(a) * sz); var nn := (Vector3(cos(a) / sx, 0, sin(a) / sz) * m.x + Vector3.UP * m.y).normalized(); var tt := Vector3(-sin(a), 0, cos(a)); var rr := maxf(r0, r1)
			vert(at + d * r0 + Vector3.UP * y0, nn, tt, signf(nn.cross(tt).dot(Vector3.UP) + 0.001), Vector2(a * rr, w)); vert(at + d * r1 + Vector3.UP * y1, nn, tt, signf(nn.cross(tt).dot(Vector3.UP) + 0.001), Vector2(a * rr, w + l))
		for i in seg: var a := s + i * 2; tri(a, a + 1, a + 3); tri(a, a + 3, a + 2)
		w += l
## a block with broken edges; b = its axes with half its size in them
func box(at: Vector3, b: Basis, bev := 0.03) -> void:
	var ax: Array[Vector3] = [b.x, b.y, b.z]; var off := Vector2(rng.randf() * 20.0, rng.randf() * 20.0)
	for k in 3:
		for s: float in [-1.0, 1.0]:
			var nn := ax[k].normalized() * s; var e := ax[(k + 1) % 3]; var f := ax[(k + 2) % 3]; var e2 := e * (1.0 - bev / maxf(e.length(), bev * 1.5)); var f2 := f * (1.0 - bev / maxf(f.length(), bev * 1.5))
			if k == 1: var h := e2; e2 = f2; f2 = h
			flat(at + ax[k] * s - e2 - f2, e2 * 2.0, f2 * 2.0, nn, 1, 1, off)
	if bev <= 0.0: return
	for k in 3:                                                     # twelve narrow slopes
		var e := ax[k]; var f := ax[(k + 1) % 3]; var g := ax[(k + 2) % 3]; var fn := f.normalized(); var gn := g.normalized(); var e2 := e * (1.0 - bev / maxf(e.length(), bev * 1.5))
		for s: float in [-1.0, 1.0]:
			for r: float in [-1.0, 1.0]:
				var p := at + f * s + g * (r - r * bev / maxf(g.length(), bev * 1.5)) - e2; var q := at + g * r + f * (s - s * bev / maxf(f.length(), bev * 1.5)) - e2
				flat(p, e2 * 2.0, q - p, (fn * s + gn * r).normalized(), 1, 1, off)
static var taken: Variant                                       # dark/rooms/bake.gd: a dictionary that gets the arrays of everything that has a name
var name := ""
func mesh() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TANGENT] = t; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_INDEX] = ix
	if taken != null and name != "": taken[name] = a
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); return m
