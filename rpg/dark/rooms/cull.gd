extends RefCounted
## Leaves out what the camera cannot see of the pieces that repeat in a room. The engine draws a whole MultiMesh as soon as a corner of it is in the picture, and as fine as its nearest copy; here the copies lie sorted by the
## spots of 3 m they stand on, and of each piece only the spots are handed over that are in the picture and not behind an inner wall: near ones as the fine mesh, the others as the coarse one.
## add(...) for each piece, watch(node, place, size) for what stands alone; then tick(cam) every frame: it costs next to nothing while nobody turns.
const Room := preload("res://world/room.gd")
const CELL := 3.0
const NEAR := [6.2, 4.6, 1.8]                                   # up to here fine, by tier
var r: Dictionary
var cells: Array = []                                           # [middle, radius, box, tile x, tile z or -1]
var _of := {}                                                   # place -> number of its spot
var pieces: Array = []                                          # [fine node, coarse node or null, [[cell, numbers], ...], last fine choice, last coarse choice, fine and coarse mesh if one node has to do, name]
var alone: Array = []                                           # [node, cell]
var near := 8.0
var big := false                                                # a large place: what is small and dear is left out from afar on every machine
const BIG := {"bones": 15.0, "ossuary": 20.0, "roots": 24.0, "drowned": 24.0, "candles": 18.0, "wax_small": 20.0, "tuft": 20.0, "rock_a_small": 14.0, "rock_b_small": 14.0, "torch": 36.0, "links": 20.0, "rod": 24.0, "hook": 16.0, "tree": 60.0, "guard": 40.0, "mother": 40.0, "pray": 40.0, "lying": 36.0, "tri": 40.0, "corbel": 45.0, "capital": 50.0, "grave": 50.0, "grave_b": 50.0, "grave_c": 50.0, "fence": 50.0}
const WALLS := ["blind", "niche", "tomb", "shelf", "shelf_burnt", "crack", "drain", "hearth"]; const BARE := 38.0      # rich walls of a large place: farther than this a bare one stands there ("veil", see build.gd), so that no hole is left
var off := false                                                # draw all (tools)
var _inner := false                                             # are there walls to hide behind
var _seen := PackedByteArray()                                  # per tile: how fresh somebody saw it from here
var _at := Vector3(1e9, 0, 0); var _to := Vector3.ZERO; var _turn := 0; var _due := true; var _look_at := Vector2(1e9, 0)
func _init(room: Dictionary) -> void:
	r = room; big = r.get("big", false); _seen.resize(int(r.w) * int(r.h)); _seen.fill(0); var i: Rect2 = r.inner
	for y in range(int(i.position.y / Room.TILE) + 1, int(i.end.y / Room.TILE) - 1):
		for x in range(int(i.position.x / Room.TILE) + 1, int(i.end.x / Room.TILE) - 1): if r.hgt[y * int(r.w) + x] == Room.ROCK: _inner = true
func _cell(p: Vector3, size: float) -> int:
	var k: Variant = Vector3(p.x, p.y, p.z) if size > 4.0 else Vector3i(floori(p.x / CELL), 1 if p.y > 5.0 else 0, floori(p.z / CELL))
	if not _of.has(k): _of[k] = cells.size(); cells.append([p, 0.0, AABB(p, Vector3.ZERO), floori(p.x / Room.TILE) if size <= 4.0 else -1, floori(p.z / Room.TILE)])
	return _of[k]
func _grow(c: int, b: AABB) -> void: var x: Array = cells[c]; x[2] = (x[2] as AABB).merge(b) if x[1] > 0.0 else b; x[0] = (x[2] as AABB).get_center(); x[1] = maxf((x[2] as AABB).size.length() * 0.5, 0.01)
## list: [[Transform3D, Color], ...]; coarse may be null
func add(to: Node3D, name: String, fine: Mesh, coarse: Mesh, mat: Material, list: Array) -> void:
	var own := {}; var box := fine.get_aabb()
	for e: Array in list:
		var t: Transform3D = e[0]; var b := t * box; var c := _cell(b.get_center(), b.size.length()); _grow(c, b); if not own.has(c): own[c] = PackedFloat32Array()
		var q := t.basis; var o := t.origin; var k: Color = e[1]; own[c].append_array(PackedFloat32Array([q.x.x, q.y.x, q.z.x, o.x, q.x.y, q.y.y, q.z.y, o.y, q.x.z, q.y.z, q.z.z, o.z, k.r, k.g, k.b, k.a]))
	var l := []; for c: int in own: l.append([c, own[c]])
	var tris := 0; for i in fine.get_surface_count(): tris += fine.surface_get_array_index_len(i) / 3
	var one := coarse != null and tris * list.size() < 6000; var n := [null, null]      # little in all: one call, fine as soon as one of them is near
	for i in 2:
		if i == 1 and (coarse == null or one): continue
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = coarse if i else fine; mm.instance_count = list.size(); mm.visible_instance_count = 0
		var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = mat; m.name = (name + ("_far" if i else "")).replace(".", "_").replace(" ", "_").replace("'", "_"); m.visible = false; to.add_child(m); n[i] = m
	pieces.append([n[0], n[1], l, "?", "?", fine if one else null, coarse, name]); _due = true
func watch(n: Node3D, p: Vector3, size: float) -> void: var c := _cell(p, minf(size, 4.0)); _grow(c, AABB(p - Vector3(size, 0.1, size) * 0.5, Vector3(size, size, size))); alone.append([n, c]); _due = true
const STATUES := ["pray", "guard", "mother", "lying"]           # they stand at eye level: fine when one stands before them, on every machine
func tier(t: int) -> void:
	near = NEAR[t] * (0.88 if big else 1.0); _due = true; var b: float = [1.0, 0.8, 0.3][t] * (0.55 if big else 1.0)    # how soon the engine takes the coarse mesh of a thing
	for q: Array in alone: if is_instance_valid(q[0]) and not q[0] is GeometryInstance3D: for m in q[0].find_children("*", "MeshInstance3D", true, false): m.lod_bias = maxf(b, 0.8) if q[0].get("kind") == "wheel" else b      # a wheel hangs against the light and has nothing to spare
	for q: Array in pieces: if q[7] in ["bones", "candles", "ossuary", "roots", "drowned"] and q[0]: q[0].lod_bias = b
## what the inner walls leave of the room: rays over the tiles from round about the eye, one place of five a frame, so that a corner is known before one is round it
const FAN := [Vector2.ZERO, Vector2(0.55, 0.55), Vector2(-0.55, 0.55), Vector2(-0.55, -0.55), Vector2(0.55, -0.55)]
func _fan(p: Vector3) -> void:
	var o: Vector2 = Vector2(p.x, p.z) + FAN[_turn % 5]; var w := int(r.w); var h := int(r.h); var g: PackedFloat32Array = r.hgt; _turn += 1
	if _turn % 5 == 0: for i in _seen.size(): if _seen[i] > 0: _seen[i] -= 1
	if o.x < 0.0 or o.y < 0.0 or o.x >= w * Room.TILE or o.y >= h * Room.TILE or g[int(o.y / Room.TILE) * w + int(o.x / Room.TILE)] == Room.ROCK: o = Vector2(p.x, p.z)
	for i in 72:
		var d := Vector2.from_angle(TAU * i / 72.0); var q := o / Room.TILE; d *= 0.6
		for j in 56:
			var x := int(q.x); var y := int(q.y); if q.x < 0.0 or q.y < 0.0 or x >= w or y >= h: break
			var a := y * w + x; if _seen[a] < 3: _seen[a] = 3; _due = true
			if g[a] == Room.ROCK: break
			q += d
func _shown(c: Array) -> bool:                                   # any tile round its middle seen
	if c[3] < 0: return true
	var w := int(r.w); var h := int(r.h); var b: AABB = c[2]
	for y in range(maxi(0, floori(b.position.z / Room.TILE - 0.2)), mini(h - 1, floori(b.end.z / Room.TILE + 0.2)) + 1): for x in range(maxi(0, floori(b.position.x / Room.TILE - 0.2)), mini(w - 1, floori(b.end.x / Room.TILE + 0.2)) + 1): if _seen[y * w + x] > 0: return true
	return false
const SMALL := {"bones": 9.0, "ossuary": 11.0, "roots": 14.0, "candles": 11.0, "wax_small": 11.0, "links": 12.0, "torch": 13.0, "rod": 14.0, "hook": 12.0, "stump": 11.0}      # low tier: farther than this it is a pixel or two; the flames stay
const AFAR := {"candles": 20.0, "urn": 24.0, "keg": 32.0}         # single things on the low tier of a large place
func tick(cam: Camera3D) -> void:
	var p := cam.global_position; var f := -cam.global_basis.z
	if _inner and (Vector2(p.x, p.z).distance_squared_to(_look_at) > 0.02 or _turn < 10):
		if Vector2(p.x, p.z).distance_to(_look_at) > 2.5: _turn = 0; for i in 4: _fan(p)           # carried somewhere else at once
		if _turn >= 10 or _turn % 5 == 4: _look_at = Vector2(p.x, p.z)
		_fan(p)
	if not _due and p.distance_squared_to(_at) < 0.04 and f.dot(_to) > 0.9994: return
	_due = false; _at = p; _to = f; var s := cam.get_viewport().get_visible_rect().size; var ty := tan(deg_to_rad(cam.fov * 0.5)) + 0.05; var tx := ty * s.x / maxf(s.y, 1.0); var x := cam.global_basis.x; var y := cam.global_basis.y
	var kx := sqrt(1.0 + tx * tx); var ky := sqrt(1.0 + ty * ty); var see := PackedByteArray(); see.resize(cells.size()); var far := PackedFloat32Array(); far.resize(cells.size())
	for i in cells.size():
		var c: Array = cells[i]; var q: Vector3 = c[0] - p; var e: float = c[1] + 0.25; var z := q.dot(f); var d := q.length() - e; far[i] = d; if off: see[i] = 1; continue
		if z < -e or absf(q.dot(x)) - z * tx > e * kx or absf(q.dot(y)) - z * ty > e * ky: continue
		if _inner and d > 1.0 and not _shown(c): continue
		see[i] = 1 if d < near - 1.5 else 2
	for q: Array in alone:
		if is_instance_valid(q[0]): q[0].visible = see[q[1]] > 0 and not (big and near < 3.0 and far[q[1]] > AFAR.get(q[0].get("kind"), 999.0))
	for q: Array in pieces:
		var most: float = SMALL.get(q[7], BIG.get(q[7], 999.0) * 0.6 if big else 999.0) if near < 3.0 else BIG.get(q[7], 999.0) if big else 999.0
		var least := -999.0
		if big and q[7] in WALLS: most = BARE * (0.6 if near < 3.0 else 1.0)
		elif q[7] == "veil": least = BARE * (0.6 if near < 3.0 else 1.0) - 4.0
		elif q[7] == "veil_bones": least = (SMALL.bones if near < 3.0 else BIG.bones if big else 999.0) - 2.0
		for i in 2:
			var m: MultiMeshInstance3D = q[i]; if m == null: continue
			var key := ""; var box := AABB(); var n := 0; var close := false
			for e: Array in q[2]:
				var v := see[e[0]]; if v == 0 or far[e[0]] > most or far[e[0]] < least or q[1] != null and v != i + 1: continue
				key += char(33 + e[0]); close = close or v == 1
			if q[5]: var want: Mesh = q[5] if close and (near > 4.0 or q[7] in STATUES) else q[6]; if m.multimesh.mesh != want: m.multimesh.mesh = want
			if near < 3.0 and (str(q[7]).begins_with("rock_") or q[7] == "links_far"): key = ""       # low tier: no crumbs on the floor, no chains high up
			if key == q[3 + i]: continue
			q[3 + i] = key; m.visible = key != ""; if key == "": continue
			var out := PackedFloat32Array()
			for e: Array in q[2]:
				var v := see[e[0]]; if v == 0 or far[e[0]] > most or far[e[0]] < least or q[1] != null and v != i + 1: continue
				out.append_array(e[1]); box = (cells[e[0]][2] as AABB) if n == 0 else box.merge(cells[e[0]][2]); n += 1
			var mm := m.multimesh; mm.visible_instance_count = out.size() / 16; out.resize(mm.instance_count * 16); mm.buffer = out; m.custom_aabb = box
