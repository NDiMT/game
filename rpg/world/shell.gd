extends RefCounted
## The parts of a room that depend on its shape: floor, steps, edges, pits, vault. One mesh, made a little at a time by step().
## Walls, doorways and things are baked meshes and are put by world/view.gd.

const Room := preload("res://world/room.gd")
const T := Room.TILE
const STONE := 7; const FLAG := 8; const VAULT := 10; const MID := 1; const VOID := 4

var r: Dictionary
var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedByteArray(); var u := PackedVector2Array(); var ix := PackedInt32Array()
var _i := 0
var _dist := PackedFloat32Array()                              # to the nearest rock, on the corners of a grid of 0.75 m
var _dw := 0
var _d := 0

func _init(room: Dictionary) -> void:
	r = room

func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, no: Vector3, mat: int, ao: Array, uv := []) -> void:   # corners clockwise seen from the front
	var k := v.size()
	v.append(a); v.append(b); v.append(d); v.append(e)
	for j in 4:
		n.append(no); c.append(mat * 16); c.append(int(clampf(ao[j], 0, 1) * 255)); c.append(0); c.append(255)
		u.append(uv[j] if uv else Vector2.ZERO)
	for j in [0, 1, 2, 0, 2, 3]: ix.append(k + j)

func h(x: int, y: int) -> float: return Room.ROCK if x < 0 or y < 0 or x >= r.w or y >= r.h else r.hgt[y * r.w + x]

## True when done. Give it microseconds.
func step(budget := 1 << 30) -> bool:
	var t := Time.get_ticks_usec(); var all: int = r.w * r.h
	if not _distances(t, budget): return false
	while _i < all and Time.get_ticks_usec() - t < budget:
		var x: int = _i % int(r.w); var y: int = _i / int(r.w)
		if h(x, y) != Room.ROCK: _tile(x, y)
		_i += 1
	return _i >= all

func mesh() -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return m

func _ao(x: float, y: float, z: float) -> float:              # darkness in corners: how much stands higher close by
	var o := 0.0
	for d in [Vector2(0.45, 0.0), Vector2(-0.45, 0.0), Vector2(0.0, 0.45), Vector2(0.0, -0.45)]:
		if Room.height(r, x + d.x, z + d.y) > y + 0.4: o += 1.0
	return 1.0 - minf(o, 2.0) * 0.32

func _tile(x: int, y: int) -> void:
	var i := y * int(r.w) + x; var f: float = r.hgt[i]; var x0 := x * T; var z0 := y * T
	if r.ramp[i]: _stairs(x0, z0, f, r.ramp[i] - 1)
	elif f > -50.0:
		for q in 4:
			var a := x0 + (q & 1) * T * 0.5; var b := z0 + (q >> 1) * T * 0.5; var s := T * 0.5
			quad(Vector3(a, f, b), Vector3(a + s, f, b), Vector3(a + s, f, b + s), Vector3(a, f, b + s), Vector3.UP, FLAG,
				[_ao(a + 0.01, f, b + 0.01), _ao(a + s - 0.01, f, b + 0.01), _ao(a + s - 0.01, f, b + s - 0.01), _ao(a + 0.01, f, b + s - 0.01)])
	if f == Room.PIT: f = -5.0
	# sides that go up from this tile
	for d in 4:
		var w := Room.DIRS[d]; var g := h(x + w.x, y + w.y)
		if g == Room.PIT or (r.ramp[i] and g < 50.0): continue
		var edge := T * 0.5
		var m := Vector3(x0 + edge + w.x * edge, 0, z0 + edge + w.y * edge); var no := Vector3(-w.x, 0, -w.y); var al := Vector3(w.y, 0, -w.x) * edge
		if g == Room.ROCK:                                              # under the wall, where the floor is lower than its foot
			if f < 0.0: _side(m + no * 0.3, al, no, f, 0.02, false)
			continue
		var gr: int = 0 if x + w.x < 0 or x + w.x >= r.w or y + w.y < 0 or y + w.y >= r.h else r.ramp[(y + w.y) * r.w + x + w.x]
		if gr: continue                                                # stairs close their own sides
		if g > f + 0.05: _side(m, al, no, f, g, true)
	if r.pas[i]: _lid(x0, z0, r.hgt[i])
	else: _vault(x, y)

func _side(m: Vector3, al: Vector3, no: Vector3, lo: float, hi: float, lip: bool) -> void:
	var top := hi - (0.11 if lip else 0.0); var deep := clampf(1.0 + lo * 0.2, 0.0, 0.6) if lo < -1.0 else 0.55
	quad(m - al + Vector3.UP * top, m + al + Vector3.UP * top, m + al + Vector3.UP * lo, m - al + Vector3.UP * lo, no, STONE, [1, 1, deep, deep])
	if not lip: return
	var o := no * 0.07; var e := al * 1.047; var up := Vector3.UP * hi; var dn := Vector3.UP * top
	quad(m - e + o + up, m + e + o + up, m + e + o + dn, m - e + o + dn, no, MID, [1, 1, 0.8, 0.8])
	quad(m - e + up, m + e + up, m + e + o + up, m - e + o + up, Vector3.UP, MID, [1, 1, 1, 1])
	quad(m - e + o + dn, m + e + o + dn, m + e + dn, m - e + dn, Vector3.DOWN, MID, [0.4, 0.4, 0.2, 0.2])

func _stairs(x0: float, z0: float, f: float, d: int) -> void:
	var w := Room.DIRS[d]; var fw := Vector3(w.x, 0, w.y); var rt := Vector3(-w.y, 0, w.x); var mid := Vector3(x0 + T * 0.5, f, z0 + T * 0.5) - fw * T * 0.5
	var steps := 5; var sd := T / steps; var sh := Room.LEVEL / steps; var e := rt * T * 0.5
	for k in steps:
		var a := mid + fw * sd * k + Vector3.UP * sh * k; var b := a + Vector3.UP * sh
		quad(b - e, b + e, a + e, a - e, -fw, STONE, [1, 1, 0.55, 0.55])
		var o := b - fw * 0.03
		quad(b + fw * sd - e, b + fw * sd + e, o + e, o - e, Vector3.UP, MID if k == steps - 1 else FLAG, [0.72, 0.72, 1, 1])
		for s in [-1.0, 1.0]:                                             # cheeks, down to the ground beside
			var q: Vector3 = a + rt * s * T * 0.5; var p: Vector3 = q + rt * s * 0.1; var g := Room.height(r, p.x + fw.x * 0.05, p.z + fw.z * 0.05)
			if g > b.y - 0.01: continue
			g = maxf(g, -5.0)
			var t0 := q + Vector3.UP * sh; var t1 := t0 + fw * sd; var l0 := Vector3(t0.x, g, t0.z); var l1 := Vector3(t1.x, g, t1.z)
			if s > 0: quad(t1, t0, l0, l1, rt, STONE, [1, 1, 0.5, 0.5])
			else: quad(t0, t1, l1, l0, -rt, STONE, [1, 1, 0.5, 0.5])

func _lid(x0: float, z0: float, f: float) -> void:              # the flat ceiling of a passage
	var y := f + 3.0
	quad(Vector3(x0, y, z0 + T), Vector3(x0 + T, y, z0 + T), Vector3(x0 + T, y, z0), Vector3(x0, y, z0), Vector3.DOWN, VAULT, [0.4, 0.4, 0.4, 0.4],
		[Vector2(x0, z0 + T), Vector2(x0 + T, z0 + T), Vector2(x0 + T, z0), Vector2(x0, z0)])

func _distances(t: int, budget: int) -> bool:                   # three passes: what is rock, then twice over the grid, exact enough for a vault
	if _dist.is_empty(): _dw = r.w * 2 + 1; _dist.resize(_dw * (r.h * 2 + 1)); _dist.fill(99.0)
	var all := _dist.size(); var w: int = r.w
	while _d < all * 3:
		if _d % 16 == 0 and Time.get_ticks_usec() - t > budget: return false
		var pass_ := _d / all; var k := _d % all; _d += 1
		if pass_ == 0:
			var x := k % _dw; var y := k / _dw
			for q in 4:
				var tx := floori((x - (q & 1)) / 2.0); var ty := floori((y - (q >> 1)) / 2.0)
				if h(tx, ty) == Room.ROCK or r.pas[ty * w + tx]: _dist[k] = 0.0; break
			continue
		var i := all - 1 - k if pass_ == 2 else k; var s := 1 if pass_ == 2 else -1; var x := i % _dw; var m := _dist[i]
		if m == 0.0: continue
		for o in [[s, 0, 0.75], [0, s, 0.75], [s, s, 1.06], [-s, s, 1.06]]:
			var j: int = i + o[1] * _dw + o[0]; var nx: int = x + o[0]
			if nx >= 0 and nx < _dw and j >= 0 and j < all: m = minf(m, _dist[j] + o[2])
		_dist[i] = m
	return true

func _vault(x: int, y: int) -> void:
	var top: float = r.storeys * 3.0
	for q in 4:
		var p := []; var uv := []; var ao := []
		var gx := x * 2 + (q & 1); var gy := y * 2 + (q >> 1)
		for o in [[0, 1], [1, 1], [1, 0], [0, 0]]:
			var a: int = gx + o[0]; var b: int = gy + o[1]; var dd := _dist[b * _dw + a]; var t := minf(dd / 3.6, 1.0)
			p.append(Vector3(a * 0.75, top - 0.06 + 1.7 * sqrt(1.0 - (1.0 - t) * (1.0 - t)), b * 0.75))
			uv.append(Vector2(a * 0.75, b * 0.75)); ao.append(0.35 + 0.5 * t)
		var no: Vector3 = -((p[1] - p[0]).cross(p[3] - p[0]) + (p[3] - p[2]).cross(p[1] - p[2])).normalized()
		if no.y > 0: no = -no
		quad(p[0], p[1], p[2], p[3], no, VAULT, ao, uv)
