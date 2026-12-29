extends RefCounted
## The stone of one room in the dark look: jobs() -> small pieces of work for view.gd. Floors, steps and edges from the tiles of world/room.gd, walls and piers from its lists (so that what one sees is what one
## bumps into: the wall's face lies 0.3 m inside the edge of the rock, a pier fills its square of 0.84 m), over them a vault that spans the whole room, and in the far wall the great window.
## What repeats comes ready made out of the kit (kit.gd); only what depends on the room is made here.
const Room := preload("res://world/room.gd")
const Shape := preload("res://dark/nave/shape.gd")
const Look := preload("res://dark/look.gd")
const Kit := preload("res://dark/rooms/kit.gd")
const Vault := preload("res://dark/rooms/vault.gd")
const T := Room.TILE
const FACE := 0.3                                              # as world/solid.gd THICK
const BAY := 3.6                                               # height of a wall piece of the kit
const Dress := preload("res://dark/rooms/dress.gd")
const Grand := preload("res://dark/rooms/grand.gd")
var grand: RefCounted                                          # a large place: its vaults, or its sky
var dress: RefCounted
var v: Node3D                                                   # dark/rooms/view.gd
var r: Dictionary
var place: Dictionary
var stone: ShaderMaterial
var prop: ShaderMaterial
var rng := RandomNumberGenerator.new()
var spring := 7.2                                               # where the vault begins
var rise := 7.0
var box: Rect2                                                  # what it spans (metres)
var cuts: Array = []                                            # z of the great arches
var solid: Array = []; var moon: Array = []                     # boxes for the shadows
var sky := Vector3(5, 27.5, 1)                                 # where the moon stands: see dark/sky.gdshader
var holes: Array = []                                           # in the vault

func _init(view: Node3D, room := {}, where := {}) -> void:
	v = view; r = v.r if v else room; place = v.place if v else where; rng.seed = place.seed; var i: Rect2 = r.inner; box = i.grow(FACE)
	var tall: bool = r.storeys > 1; var king: bool = r.spec.get("kind", "") == "boss"; spring = 7.2 if tall else 4.5; rise = clampf(box.size.x * 0.36, 3.2, 7.6) if tall else clampf(box.size.x * 0.17, 1.8, 3.4)
	if king: spring = 10.8; rise = 8.6
	if r.spec.get("kind", "") == "forge": spring = 4.2; rise = 2.3      # low and close; the hood of the furnace goes up into it
	if r.get("grid", {}): grand = Grand.new(self)
	tops_ = [spring, rise]
	if v == null: return                                            # bake.gd
	stone = Look.shader("world"); prop = Look.shader("prop"); prop.set_shader_parameter("dark_density", 44.0)
	v.light.wet = Vector4(place.wet, _low(), rng.randf() * 40.0, rng.randf() * 40.0)
	for m: ShaderMaterial in [stone, prop]: m.set_shader_parameter("stone_tone", place.stone if m == stone else place.stone * 1.24); m.set_shader_parameter("mossy", place.mossy)
	stone.set_shader_parameter("soot", place.soot); stone.set_shader_parameter("ember", place.ember)

var tops_ := []                                                 # spring and rise as they are for the whole; a large place lends _wall those of one bay
func _low() -> float:                                           # the height the water stands on: the lowest floor
	var y := 0.0
	for h: float in r.hgt: if h > -50.0: y = minf(y, h)
	return y
func jobs() -> Array:
	var o := [_cuts, _end]
	for k: String in ["plain", "blind", "niche", "tomb", "tri", "door", "passage", "pier", "torch", "column", "capital", "clere", "corbel", place.end] + _all(): if not Kit.has(k): o.append(Kit.mesh.bind(k)); if k in Kit.FAR: o.append(Kit.mesh.bind(k + "'"))
	if grand: for y in int(r.h): for x in range(0, r.w, 6): o.append(_floor.bind(y, y + 1, x, mini(x + 6, r.w)))
	else: for y in int(r.h): o.append(_floor.bind(y, y + 1))
	o.append(_floor_done)
	for w in r.walls: if w.in == 0: o.append(_wall.bind(w))
	o.append(_wall_done)
	if grand: o.append(func(): spring = tops_[0]; rise = tops_[1]); o.append_array(grand.jobs())
	o.append_array([_passages, _piers, _vault, _lights, _depths]); dress = Dress.new(self); o.append_array(dress.jobs()); if grand == null: for i in ceili(int(r.h) / 8.0): o.append(_rocks)
	if grand == null: o.append(_shadows)
	return o

func _all() -> Array:
	var o := []
	for k: String in LOWER[place.name]: for p: String in LOWER[place.name][k]: o.append(p)
	return o
func air(a: ShaderMaterial) -> void:                            # what hangs in the air here
	a.set_shader_parameter("fog_colour", Vector3(place.fog.r, place.fog.g, place.fog.b)); a.set_shader_parameter("fog_thick", place.thick); a.set_shader_parameter("lift", _low()); a.set_shader_parameter("abyss", Vector4(place.abyss.r, place.abyss.g, place.abyss.b, 1.0))
	a.set_shader_parameter("hole", Vector4(holes[0].x, holes[0].z, holes[0].w, 0.5) if holes and holes[0].w > 1.6 else Vector4(0, 0, 1, 0)); a.set_shader_parameter("bank_k", 0.0); var h2: Vector4 = holes[1] if holes.size() > 1 else holes[0] if holes and holes[0].w <= 1.6 else Vector4.ZERO; a.set_shader_parameter("hole2", Vector4(h2.x, h2.z, h2.w, 1.0 if h2.w > 0.0 else 0.0)); a.set_shader_parameter("hole_y", Vector2.ONE * (spring + rise + 0.2))
	a.set_shader_parameter("shafts", (1.0 if place.kind == "boss" else 1.5 if place.kind == "forge" else 2.1 if spring < 6.0 else 1.5 if place.end == "apse" else 1.0) * (0.75 if place.name == "cistern" else 1.0))      # what falls through a hole has no coloured glass that doubles it
	if grand: grand.hole(a)
	a.set_shader_parameter("wall_z", box.position.y); a.set_shader_parameter("box_lo", Vector3(box.position.x, -99, -99)); a.set_shader_parameter("box_hi", Vector3(box.end.x, spring + rise, 99))

# ------------------------------------------------------------------ the vault as a height
func over(x: float, z: float) -> float:                          # height of the vault over a place
	if grand: return grand.over(x, z)
	var hx := box.size.x * 0.5; var a := absf(x - box.get_center().x) / hx; var b := 1.0
	for i in cuts.size() - 1: if z >= cuts[i] and z <= cuts[i + 1]: b = absf(z - (cuts[i] + cuts[i + 1]) * 0.5) / ((cuts[i + 1] - cuts[i]) * 0.5)
	return spring + Vault.bow(minf(a, b) * hx, hx, rise)
func _cuts() -> void:                                            # bays of two walls (6 m), an odd one in the middle is three
	var i: Rect2 = r.inner; var n := roundi(i.size.y / 3.0); var l := []; var z := i.position.y
	var m := n
	while m > 3: l.append(2); m -= 2
	l.insert(l.size() / 2, m)
	cuts = [box.position.y]
	for k: int in l: z += k * 3.0; cuts.append(z)
	cuts[-1] = box.end.y
	if grand and v == null: for j in grand.zs.size() - 1: grand._bays(j)
	if grand and v == null: return
	if grand: grand.plan_end(); sky = Vector3(rad_to_deg(atan2(-place.dir.x, place.dir.z)), rad_to_deg(asin(-place.dir.y)), 1.0); return
	var c := box.get_center(); var y := spring + rise * 0.8
	if place.mood == "hole": holes = [Vector4(c.x + rng.randf_range(-0.12, 0.12) * box.size.x, y, c.y - box.size.y * 0.22, clampf(box.size.x * 0.145, 1.8, 3.0))]
	if r.has("boss") and r.spec.get("kind", "") == "boss": holes = [Vector4(r.boss[0], y, r.boss[2] - 1.0, 3.7)]; place.dir = Vector3(0.03, -0.97, 0.2).normalized(); place.moon *= 1.4
	elif place.kind == "forge": holes = [Vector4(c.x + (0.30 if rng.randf() < 0.5 else -0.30) * box.size.x, y, c.y - box.size.y * 0.05, 0.95)]      # a smoke hole beside the furnace: one thin cold ray in the red
	elif place.end == "apse": holes = [Vector4(c.x + (0.16 if rng.randf() < 0.5 else -0.16) * box.size.x, y, c.y - box.size.y * 0.16, clampf(box.size.x * 0.11, 1.3, 2.1))]      # no great window: the cold light of the place falls through the vault
	elif spring < 6.0 and place.kind != "forge": holes = [Vector4(c.x + (0.20 if place.dir.x < 0.0 else -0.20) * box.size.x, y, c.y - box.size.y * 0.30, clampf(box.size.x * 0.09, 1.1, 1.6))]      # a low room has a small window: more falls in through the vault, towards who comes in
	if holes: var e := Room.from_door(Room.door(r, 0), Vector3(0, 1.6, -2.0)); var q := Vector3(holes[0].x, y, holes[0].z) - e; sky = Vector3(rad_to_deg(atan2(q.x, -q.z)), rad_to_deg(atan(q.y / Vector2(q.x, q.z).length())), 1.5)       # the moon is seen in it from the door

	if spring > 6.0 and rng.randf() < 0.6: holes.append(Vector4(c.x + (0.30 if rng.randf() < 0.5 else -0.30) * box.size.x, spring + rise * 0.6, c.y + rng.randf_range(-0.35, 0.3) * box.size.y, rng.randf_range(0.9, 1.5)))
	var g := PackedVector4Array(holes); g.resize(4); if stone: stone.set_shader_parameter("gap", g)

# ------------------------------------------------------------------ floors
var _s: Shape
func h(x: int, y: int) -> float: return Room.ROCK if x < 0 or y < 0 or x >= r.w or y >= r.h else r.hgt[y * r.w + x]
func quad(s: Shape, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, tt: Vector3, uv: Array, ao: Array) -> void:     # corners in order round it
	var i := s.v.size(); var out := (b - a).cross(c - a); var up := n.cross(tt); var du := (d - a) if absf((d - a).normalized().dot(tt)) < 0.7 else (b - a); var side := 1.0
	var j := 3 if absf((d - a).normalized().dot(tt)) < 0.7 else 1; side = 1.0 if up.dot(du) * ((uv[j] as Vector2).y - (uv[0] as Vector2).y) >= 0.0 else -1.0
	for k in 4: s.vert([a, b, c, d][k], n, tt, side, uv[k], ao[k])
	if out.dot(n) > 0.0: s.ix.append_array([i, i + 2, i + 1, i, i + 3, i + 2])
	else: s.ix.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
var _grass := {}
func _floor(from: int, to: int, left := 0, right := 999) -> void:
	if _s == null: _s = Shape.new(); for i: int in r.get("grass", []): _grass[i] = true
	for y in range(from, to): for x in range(left, mini(right, int(r.w))): if h(x, y) != Room.ROCK: _tile(x, y)
func _ao(x: float, z: float, y: float) -> float:
	var o := 0
	for d: Vector2 in [Vector2(0.3, 0.3), Vector2(-0.3, 0.3), Vector2(0.3, -0.3), Vector2(-0.3, -0.3)]: if Room.height(r, x + d.x, z + d.y) > y + 0.4: o += 1
	return 1.0 - o * 0.2
func _tile(x: int, y: int) -> void:
	var f := h(x, y); var x0 := x * T; var z0 := y * T; var i := y * int(r.w) + x; _s.id = 0
	if r.ramp[i]: _stairs(x0, z0, f, r.ramp[i] - 1)
	elif f > -50.0:
		_s.kind = 2; var a := []; var q := T * 0.5; if grand and grand.out != "" and _grass.has(i): _s.kind = 4; _s.id = 10; _s.ao = 0.5
		for j in 3: for k in 3: a.append(_ao(x0 + k * q, z0 + j * q, f))
		if grand and a.min() > 0.99: var o := Vector3(x0, f, z0); var c := Vector2(x0, z0); quad(_s, o, o + Vector3(T, 0, 0), o + Vector3(T, 0, T), o + Vector3(0, 0, T), Vector3.UP, Vector3.RIGHT, [c, c + Vector2(T, 0), c + Vector2(T, T), c + Vector2(0, T)], [1, 1, 1, 1]); a = []
		for j in (2 if a else 0):
			for k in 2:
				var p := Vector3(x0 + k * q, f, z0 + j * q); var u := Vector2(p.x, p.z)
				quad(_s, p, p + Vector3(q, 0, 0), p + Vector3(q, 0, q), p + Vector3(0, 0, q), Vector3.UP, Vector3.RIGHT, [u, u + Vector2(q, 0), u + Vector2(q, q), u + Vector2(0, q)], [a[j * 3 + k], a[j * 3 + k + 1], a[j * 3 + k + 4], a[j * 3 + k + 3]])
	else: f = -12.0
	_s.ao = 1.0
	for d in 4:                                                     # sides that go up from this tile
		var w := Room.DIRS[d]; var g := h(x + w.x, y + w.y); var out := Vector3(w.x, 0, w.y); var al := Vector3(w.y, 0, -w.x) * T * 0.5; var m := Vector3(x0 + T * 0.5, 0, z0 + T * 0.5) + out * T * 0.5
		if g == Room.PIT: continue
		if r.ramp[i] and g < 50.0:                                      # beside the steps, where the ground next to them is higher than their foot
			if d % 2 != (r.ramp[i] - 1) % 2 and g > f + 0.05 and not r.ramp[(y + w.y) * int(r.w) + x + w.x]: _side(m, al, -out, f, g, true)
			continue
		if g == Room.ROCK: if f < 0.0: _side(m - out * FACE, al, -out, f, 0.02, false); continue
		if g == Room.ROCK: continue
		if r.ramp[(y + w.y) * int(r.w) + x + w.x]: continue
		if g > f + 0.05: _side(m, al, -out, f, g, true)
func _side(m: Vector3, al: Vector3, n: Vector3, lo: float, hi: float, lip: bool) -> void:
	var tt := al.normalized(); var u := m.dot(tt); var l := al.length(); var top := hi - (0.16 if lip else 0.0); _s.kind = 0; var y := lo
	while y < top - 0.01:
		var y1 := minf(top, y + 3.0); quad(_s, m - al + Vector3.UP * y, m + al + Vector3.UP * y, m + al + Vector3.UP * y1, m - al + Vector3.UP * y1, n, tt, [Vector2(u - l, y), Vector2(u + l, y), Vector2(u + l, y1), Vector2(u - l, y1)], [0.5 if y == lo else 1.0, 0.5 if y == lo else 1.0, 1, 1]); y = y1
	if not lip: return
	_s.kind = 1; var o := n * 0.09; al *= 1.06                        # a worn, moulded edge
	for q: Array in [[o + Vector3.UP * (hi - 0.03), o + Vector3.UP * (hi - 0.10), n], [Vector3.UP * hi + o * 0.6, o + Vector3.UP * (hi - 0.03), (n + Vector3.UP).normalized()], [o + Vector3.UP * (hi - 0.10), Vector3.UP * (hi - 0.20), (n - Vector3.UP).normalized()], [Vector3.UP * (hi + 0.001) - n * 0.24, Vector3.UP * (hi + 0.001) + o * 0.6, Vector3.UP]]:
		quad(_s, m - al + q[0], m + al + q[0], m + al + q[1], m - al + q[1], q[2], tt, [Vector2(u - l, 0), Vector2(u + l, 0), Vector2(u + l, 0.1), Vector2(u - l, 0.1)], [1, 1, 1, 1])
func _stairs(x0: float, z0: float, f: float, d: int) -> void:
	var w := Room.DIRS[d]; var fw := Vector3(w.x, 0, w.y); var rt := Vector3(-w.y, 0, w.x); var mid := Vector3(x0 + T * 0.5, f, z0 + T * 0.5) - fw * T * 0.5; var sd := T / 5; var sh := Room.LEVEL / 5; var e := rt * T * 0.5; var u := mid.dot(rt)
	for k in 5:
		var a := mid + fw * sd * k + Vector3.UP * sh * k; var b := a + Vector3.UP * sh; _s.kind = 1; var ua := Vector2(u - T * 0.5, k * 0.7); var ub := Vector2(u + T * 0.5, k * 0.7)
		quad(_s, a - e, a + e, b + e - Vector3.UP * 0.02, b - e - Vector3.UP * 0.02, -fw, rt, [ua, ub, ub + Vector2(0, sh), ua + Vector2(0, sh)], [0.5, 0.5, 1, 1])
		quad(_s, b - e - Vector3.UP * 0.02, b + e - Vector3.UP * 0.02, b + e + fw * 0.025, b - e + fw * 0.025, (Vector3.UP - fw).normalized(), rt, [ua, ub, ub + Vector2(0, 0.03), ua + Vector2(0, 0.03)], [1, 1, 1, 1])
		quad(_s, b - e + fw * 0.025, b + e + fw * 0.025, b + e + fw * sd, b - e + fw * sd, Vector3.UP, rt, [ua, ub, ub + Vector2(0, sd), ua + Vector2(0, sd)], [1, 1, 0.75, 0.75])
		_s.kind = 0
		for s: float in [-1.0, 1.0]:                                     # cheeks, down to the ground beside
			var q: Vector3 = a + e * s; var p: Vector3 = q + rt * s * 0.1; var g := Room.height(r, p.x + fw.x * 0.05, p.z + fw.z * 0.05)
			if g > b.y - 0.01: continue
			g = maxf(g, -12.0); var t0 := q + Vector3.UP * sh; var t1 := t0 + fw * sd; var l0 := Vector3(t0.x, g, t0.z); var l1 := Vector3(t1.x, g, t1.z); var u0 := q.dot(fw)
			quad(_s, l0, l1, t1, t0, rt * s, fw, [Vector2(u0, g), Vector2(u0 + sd, g), Vector2(u0 + sd, t1.y), Vector2(u0, t0.y)], [0.5, 0.5, 1, 1])
func shape(s: Shape, name_: String, to: Node = null) -> MeshInstance3D:
	if s.v.is_empty(): return null
	var m := MeshInstance3D.new(); m.mesh = s.mesh(); m.name = name_; m.material_override = stone; (to if to else v).add_child(m); return m
func _floor_done() -> void: shape(_s, "Floor"); _s = null

# ------------------------------------------------------------------ walls
var set_ := {}                                                  # piece of the kit -> [[Transform3D, Color], ...]
var end := {}                                                   # the great window or the great niche: {name, x, y, k, from, to}
var has_ := {"niche": [], "tomb": [], "bones": [], "hearth": [], "shelf": [], "shelf_burnt": [], "drain": [], "blind": [], "crack": []}; var bare: Array = []; var tops: Array = []      # for dress.gd: frames of the walls that have them
func put(piece: String, t: Transform3D, c := Color.WHITE) -> void:
	if not set_.has(piece): set_[piece] = []
	set_[piece].append([t, c])
static func frame(w: Dictionary) -> Transform3D: var d := Room.DIRS[w.dir]; var n := Vector3(-d.x, 0, -d.y); return Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), Vector3(w.x, w.base, w.z) + n * FACE)
func outer(w: Dictionary) -> bool: return absf([box.end.x - w.x, box.end.y - w.z, w.x - box.position.x, w.z - box.position.y][w.dir]) < FACE + 0.1
const LOWER := {"nave": {"arch": ["blind", "niche", "tomb", "blind", "niche"], "shelves": ["bones", "tomb"], "plain": ["plain", "window", "crack"]},
	"cistern": {"arch": ["drain", "niche", "blind", "drain"], "shelves": ["bones", "niche"], "plain": ["crack", "plain", "plain"]},
	"forge": {"arch": ["blind", "crack", "blind"], "shelves": ["niche", "blind"], "plain": ["plain", "crack"]},
	"archive": {"arch": ["shelf", "shelf_burnt", "hearth", "niche", "shelf_burnt"], "shelves": ["shelf_burnt", "shelf"], "plain": ["crack", "shelf_burnt", "plain"]}}
var _turn := {}
func _pick(kind: String) -> String:                             # by turns, so that neighbours differ
	var l: Array = LOWER["forge" if place.kind == "forge" else place.name][kind]; if not _turn.has(kind): _turn[kind] = rng.randi() % l.size()
	_turn[kind] += 1; return l[_turn[kind] % l.size()]
func _end() -> void:                                            # the widest stretch of the far wall carries the great window
	if place.get("kind", "") == "forge": return                     # there the furnace stands (dark/things/smithy.gd)
	if grand:
		if grand.out != "": return
		var h: Array = grand.at(box.get_center().x, box.position.y + 1.0); spring = h[0]; rise = h[1]
	var xs := []; for w in r.walls: if w.in == 0 and w.dir == 3 and outer(w): xs.append(w.x)
	xs.sort(); var best := []; var run := []
	for x: float in xs:
		if run and x - run[-1] > 3.1: run = []
		run.append(x); if run.size() > best.size(): best = run.duplicate()
	if best.is_empty(): return
	var a: float = best[0] - 1.5; var b: float = best[-1] + 1.5; var y := BAY + 0.1; var k: float = minf(minf((b - a - 0.5) / 7.04, (spring + rise - 0.25 - y) / 9.45), 1.0); var x := (a + b) * 0.5; if k < 0.3: return
	end = {"name": place.end, "x": x, "y": y, "k": k, "from": x, "to": x}
	for q: float in best: if q + 1.5 > x - 3.52 * k + 0.01 and q - 1.5 < x + 3.52 * k - 0.01: end.from = minf(end.from, q - 1.5); end.to = maxf(end.to, q + 1.5)
	put(end.name, Transform3D(Basis.from_scale(Vector3(k, k, 1.0)), Vector3(x, y, box.position.y)))
	if end.name.begins_with("win"):
		var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(Kit.W * 2.0, 9.45) * k; g.mesh = q; g.position = Vector3(x, y + q.size.y * 0.5, box.position.y - 0.52); g.material_override = Look.shader("glass"); g.name = "Glass"; v.add_child(g)
		v.light.glass(Rect2(x - Kit.W * k, y, Kit.W * 2.0 * k, 9.45 * k), box.position.y - 0.5, "%s_%s" % [end.name, place.name])
var _blank := 0
func _wall(w: Dictionary) -> void:
	if w.in > 0: return                                            # the passages are made as one piece
	var f := frame(w); var piece := "door"
	if w.kind == "torch": piece = "plain"; put("torch", f)
	elif w.kind == "blank": piece = "plain"                          # a scene has something of its own there
	elif w.kind in ["arch", "shelves", "plain"]: piece = _pick(w.kind); if piece == "window" and not outer(w): piece = "blind"
	put(piece, f); if has_.has(piece): has_[piece].append(f)
	if grand and piece in preload("res://dark/rooms/cull.gd").WALLS: put("veil", f)
	if piece == "bones": put("veil_bones", f)                       # is left out from nearer by (cull.gd), but the wall must not have a hole there
	if w.kind != "door": tops.append(f)
	if piece in ["plain", "crack", "blind"] and not w.kind in ["torch", "blank"]: bare.append(f)
	if _s == null: _s = Shape.new()
	_s.kind = 0; _s.id = 0
	if end and w.dir == 3 and outer(w) and w.x > end.from and w.x < end.to: return
	if grand and grand.wall(w, f): return
	var y: float = w.base + BAY; var left := spring - y
	while left > 6.0:
		_blank += 1
		for p: String in ["up", "up", "up", "tri" if _blank % 2 else "up", "" if _blank % 2 else "up", "" if _blank % 2 else "up"]:
			if p == "": continue
			put(p, Transform3D(f.basis, Vector3(f.origin.x, y, f.origin.z))); y += 2.7 if p == "tri" else 0.9; left -= 2.7 if p == "tri" else 0.9
	while left > 2.75 or left > 0.05 and left < 2.65: put("up", Transform3D(f.basis, Vector3(f.origin.x, y, f.origin.z))); y += 0.9; left -= 0.9
	if left > 2.0: put("tri", Transform3D(f.basis, Vector3(f.origin.x, y, f.origin.z))); y += 2.7
	_s.flat(Vector3(f.origin.x, y, f.origin.z) - f.basis.x * 1.5, f.basis.x * 3.0, Vector3.UP * (spring + rise - y + 0.1), f.basis.z, 1, 1, Vector2(w.x + w.z, y))
func _wall_done() -> void:
	if end and (grand == null or grand.out == ""):                                                        # the stone round the great window
		if _s == null: _s = Shape.new()
		if grand: var h: Array = grand.at(end.x, box.position.y + 1.0) if grand.out == "" else []; if h: spring = h[0]; rise = h[1]
		var z := box.position.y; var top := spring + rise + 0.1; var a: float = end.from; var b: float = end.to; var l: float = end.x - 3.52 * end.k; var e: float = end.x + 3.52 * end.k; var hi: float = end.y + 9.9 * end.k; _s.kind = 0
		for q: Array in [[a, b, BAY, end.y], [a, l, end.y, top], [e, b, end.y, top], [l, e, hi, top]]: if q[1] > q[0] + 0.01 and q[3] > q[2] + 0.01: _s.flat(Vector3(q[0], q[2], z), Vector3.RIGHT * (q[1] - q[0]), Vector3.UP * (q[3] - q[2]), Vector3.BACK, 1, 1, Vector2(q[0], q[2]))
	shape(_s, "Walls"); _s = null
func _piers() -> void:
	if grand: grand.piers(); return
	var c := box.get_center()
	for p: Array in r.piers:
		if not p[2]: continue
		var y := 0.0; var g := -99.0                                      # the highest floor beside it
		for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: var q := Room.height(r, p[0] + d.x * 0.75, p[1] + d.y * 0.75); if q < 50.0: g = maxf(g, q)
		y = maxf(g, 0.0) if g > -50.0 else 0.0; put("pier", Transform3D(Basis(), Vector3(p[0], y, p[1]))); if g < -0.1: put("pier", Transform3D(Basis(), Vector3(p[0], y - BAY, p[1])))
		var n := Vector3.ZERO; var x: float = p[0]; var z: float = p[1]        # out of which wall it stands
		if absf(x - box.position.x) < 0.4: n = Vector3.RIGHT
		elif absf(x - box.end.x) < 0.4: n = Vector3.LEFT
		var corner := n != Vector3.ZERO and (absf(z - box.position.y) < 0.4 or absf(z - box.end.y) < 0.4)
		if n == Vector3.ZERO: if absf(z - box.position.y) < 0.4: n = Vector3.BACK
		if n == Vector3.ZERO: if absf(z - box.end.y) < 0.4: n = Vector3.FORWARD
		if n == Vector3.ZERO or corner:                                    # a corner: plain stone up to the vault
			var h := y + BAY
			while h < spring + (rise if n == Vector3.ZERO else 0.0): put("pier", Transform3D(Basis(), Vector3(x, h, z))); h += BAY
			continue
		var main := n.x != 0.0 and cuts.any(func(q): return absf(q - z) < 0.4); var b := Basis(Vector3.UP.cross(n), Vector3.UP, n); var at := Vector3(x, 0, z) + n * FACE; var h2 := y + BAY
		if n.z != 0.0 and end and x > end.x - 3.6 * end.k and x < end.x + 3.6 * end.k: continue
		put("corbel", Transform3D(b, at + Vector3.UP * (h2 + 0.5)));
		h2 += 0.5; var stop := spring - 0.1 if main else spring - 1.0
		while h2 < stop - 0.05: put("shaft", Transform3D(b, at + Vector3.UP * minf(h2, stop - 0.9))); h2 += 0.9
		if main and spring > 6.0: put("ring", Transform3D(b, at + Vector3.UP * (spring - 1.9)))
		put("corbel", Transform3D(b, at + Vector3.UP * (stop + 0.1)))
	var hx := box.size.x * 0.5
	if spring > 6.0 and rise > 5.4:
		for i in cuts.size() - 1:
			if cuts[i + 1] - cuts[i] > 7.0: continue
			for sx: float in [-1.0, 1.0]:                                      # windows in the heads of the side bays; the moon does not come through them
				put("clere", Transform3D(Basis(Vector3.UP.cross(Vector3.RIGHT * -sx), Vector3.UP, Vector3.RIGHT * -sx), Vector3(c.x + sx * (hx - 0.02), spring, (cuts[i] + cuts[i + 1]) * 0.5)))
func _passages() -> void:
	for d in r.doors: var m := MeshInstance3D.new(); m.mesh = Kit.mesh("passage"); m.material_override = stone; m.position = Vector3(d.x, d.y, d.z); m.rotation.y = v._face(d.dir) + PI; v.passages[d.id].add_child(m); v.cull.watch(m, Room.from_door(d, Vector3(0, 0, 3.0)), 7.0)
	for w in r.walls: if w.in > 0 and w.kind == "torch": var f := frame(w); f.origin += f.basis.z * 0.0; v.many(Kit.mesh("torch"), stone, [[f, Color.WHITE]], false, v.passages[w.in - 1])

# ------------------------------------------------------------------ vault: webs and ribs of a bay, kept for the next room as wide as this one
static var _bays := {}
func _vault() -> void:
	if grand: return
	var hx := box.size.x * 0.5
	for i in cuts.size() - 1:
		var hz: float = (cuts[i + 1] - cuts[i]) * 0.5; var key := "%.2f %.2f %.2f %.1f" % [hx, hz, rise, spring]
		for k: String in [key, key + "'"]: if not _bays.has(k): var m := Kit.baked(k); _bays[k] = m if m else Vault.bay(k, hx, hz, rise)
		put(key, Transform3D(Basis(), Vector3(box.get_center().x, spring, cuts[i] + hz)))
	var last := "arch %.2f %.2f" % [hx, rise]
	for k: String in [last, last + "'"]: if not _bays.has(k): var m := Kit.baked(k); _bays[k] = m if m else Vault.last(k, hx, rise)
	put(last, Transform3D(Basis(), Vector3(box.get_center().x, spring, box.end.y)))
# ------------------------------------------------------------------ things that are part of the building
func thing(t: Dictionary) -> bool:
	if grand: return grand.thing(t)
	if t.kind != "pillar": return false
	var at := Vector3(t.x, t.y, t.z); var b := Basis(Vector3.UP, float(int(t.id) % 4) * PI / 8); put("base", Transform3D(b, at))
	if place.mood == "hole" and int(t.id) % 3 == 0: put("stump", Transform3D(b, at)); return true
	var y := over(t.x, t.z); put("column", Transform3D(b, at)); put("band", Transform3D(b, at + Vector3.UP * 2.35)); put("capital", Transform3D(b, Vector3(t.x, y - 0.1, t.z))); return true

const ODDS := ["hook", "rod", "ring", "band", "base"]          # small things there are few of: all in one mesh, one call
static var _odd := {}
func _odds() -> void:
	var a := []; a.resize(Mesh.ARRAY_MAX); var v0 := PackedVector3Array(); var n0 := PackedVector3Array(); var t0 := PackedFloat32Array(); var u0 := PackedVector2Array(); var c0 := PackedByteArray(); var i0 := PackedInt32Array()
	for k: String in ODDS:
		if not set_.has(k): continue
		if not _odd.has(k): _odd[k] = Kit.mesh(k).surface_get_arrays(0)
		var x: Array = _odd[k]; var ix: PackedInt32Array = x[Mesh.ARRAY_INDEX]; var tt: PackedFloat32Array = x[Mesh.ARRAY_TANGENT]
		for e: Array in set_[k]:
			var t: Transform3D = e[0]; var b := t.basis; var from := v0.size(); v0.append_array(t * (x[Mesh.ARRAY_VERTEX] as PackedVector3Array)); n0.append_array(Transform3D(b, Vector3.ZERO) * (x[Mesh.ARRAY_NORMAL] as PackedVector3Array)); u0.append_array(x[Mesh.ARRAY_TEX_UV]); c0.append_array(x[Mesh.ARRAY_CUSTOM0])
			for i in range(0, tt.size(), 4): var q := b * Vector3(tt[i], tt[i + 1], tt[i + 2]); t0.push_back(q.x); t0.push_back(q.y); t0.push_back(q.z); t0.push_back(tt[i + 3])
			for i in ix: i0.push_back(i + from)
		set_.erase(k)
	if v0.is_empty(): return
	a[Mesh.ARRAY_VERTEX] = v0; a[Mesh.ARRAY_NORMAL] = n0; a[Mesh.ARRAY_TANGENT] = t0; a[Mesh.ARRAY_TEX_UV] = u0; a[Mesh.ARRAY_CUSTOM0] = c0; a[Mesh.ARRAY_INDEX] = i0
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); var o := MeshInstance3D.new(); o.mesh = m; o.material_override = stone; o.name = "Odds"; v.add_child(o)
func _show(part := 0, of := 1) -> void:                         # all pieces of the kit, a call each
	var m := []; for k: String in set_: m.append(k)
	for i in range(part, m.size(), of):
		var k: String = m[i]
		v.cull.add(v, k, _bays[k] if _bays.has(k) else Kit.mesh("veil" if k == "veil_bones" else k), Kit.mesh(k + "'") if k in Kit.FAR else _bays.get(k + "'"), stone, set_[k])

# ------------------------------------------------------------------ light
func _lights() -> void:
	var burn := []; var share: float = {"moon": 0.25, "hole": 0.25, "fire": 0.40, "candle": 0.25}[place.mood] + (0.0 if not grand else 0.60 if grand.r.look == "nave" and grand.out == "" else 0.35); var all: Array = r.torches.filter(func(t): return t.in == 0); all.sort_custom(func(p, q): return p.z < q.z)      # the others went out long ago: dark corners
	for i in all.size(): if fposmod(i * share + rng.randf() * 0.01, 1.0) < share: burn.append(all[i])
	for t in r.torches:
		if t.in == 0 and not burn.has(t): continue
		var id: int = v.light.lamp(Vector3(t.x, t.y + 0.25, t.z), place.fire, 6.5 if t.in == 0 else 3.6, 7.8 if t.in == 0 else 6.5, true)
		if t.in > 0: v.light.lamps[id].door = t.in - 1
		v.flames.append([Vector3(t.x, t.y - 0.03, t.z), 0.36, 0.58, rng.randf(), 22.0, 0.0, t.in - 1])
func _depths() -> void:                                        # what glows far down in the chasms
	var seen := {}
	for y: int in int(r.h):
		for x: int in int(r.w):
			if h(x, y) != Room.PIT or seen.has(Vector2i(x, y)): continue
			var l := [Vector2i(x, y)]; var m := Vector2.ZERO; var n := 0; seen[l[0]] = true
			while l:
				var q: Vector2i = l.pop_back(); m += Vector2(q) + Vector2(0.5, 0.5); n += 1
				for d in Room.DIRS: if h(q.x + d.x, q.y + d.y) == Room.PIT and not seen.has(q + d): seen[q + d] = true; l.append(q + d)
			m = m / n * T; v.light.lamp(Vector3(m.x, -4.2, m.y), place.accent, 10.0, 8.0, false, 0.1)
func block(at: Vector3, size: Vector3, turn := 0.0) -> void: solid.append(Transform3D(Basis(Vector3.UP, turn).scaled_local(size), at))
func beam(a: Vector3, b: Vector3, w: float) -> void:
	var y := b - a; var l := y.length(); y /= l; var x := y.cross(Vector3.BACK).normalized(); if x.length() < 0.5: x = Vector3.RIGHT
	moon.append(Transform3D(Basis(x * w, y * (l + w * 0.5), x.cross(y) * w), (a + b) * 0.5))
var _rock_row := 0; var _seen := {}
func _rocks() -> void:                                           # eight rows of the plan at a time; what is left over _shadows does
	if _rock_row >= int(r.h): return
	var top := spring + rise + 0.5; var glass: bool = end and end.name.begins_with("win") and (grand == null or grand.out == "")
	var seen := _seen; var edge := roundi((box.position.y - FACE) / T)       # rock and raised floors, as few boxes as possible; behind the great window only up to its sill
	for y: int in range(_rock_row, mini(_rock_row + 8, int(r.h))):
		for x: int in int(r.w):
			var g := h(x, y); var back := glass and y < edge
			if seen.has(Vector2i(x, y)) or g < 0.5 and g > -0.5 or g < 0.0: continue
			var x1: int = x; var y1: int = y
			while x1 + 1 < int(r.w) and h(x1 + 1, y) == g and not seen.has(Vector2i(x1 + 1, y)): x1 += 1
			while y1 + 1 < int(r.h) and (not back or y1 + 1 < edge) and range(x, x1 + 1).all(func(q): return h(q, y1 + 1) == g and not seen.has(Vector2i(q, y1 + 1))): y1 += 1
			for j in range(y, y1 + 1): for i in range(x, x1 + 1): seen[Vector2i(i, j)] = true
			var a := Vector3(x * T, -1.0, y * T); var b := Vector3((x1 + 1) * T, minf(g, end.y if back else top), (y1 + 1) * T); var in_ := FACE if g > 50.0 else 0.0
			solid.append(Transform3D(Basis.from_scale(b - a), (a + b) * 0.5))
			if in_ > 0.0: pass
	_rock_row += 8
func _shadows() -> void:
	var top := spring + rise + 0.5; var glass: bool = end and end.name.begins_with("win") and (grand == null or grand.out == "")
	for t in r.things:                                              # what stands in the way of light
		var k: Dictionary = Room.THINGS[t.kind]; if k.r <= 0.0 or k.h < 0.7: continue
		if grand and (t.kind == "pillar" or grand.OWN.has(t.kind)): continue
		if t.kind == "pillar": var ph: float = 3.2 if place.mood == "hole" and int(t.id) % 3 == 0 else over(t.x, t.z) - t.y; block(Vector3(t.x, t.y + ph * 0.5, t.z), Vector3(0.86, ph, 0.86)); block(Vector3(t.x, t.y + ph * 0.5, t.z), Vector3(0.86, ph, 0.86), PI / 4); continue
		var w: float = k.r * 1.7; solid.append(Transform3D(Basis(Vector3.UP, t.yaw).scaled_local(Vector3(w + float(k.get("long", 0.0)) * 2.0, k.h * 0.92, w)), Vector3(t.x, t.y + k.h * 0.46, t.z)))
	solid.append_array(r.get("blocks", []))                         # what a scene has brought along (game/events/forge.gd)
	for p in r.piers: if p[2]: var ph: float = 8.0 if grand == null or grand.out == "" else 4.0; block(Vector3(p[0], ph * 0.5, p[1]), Vector3(0.84, ph, 0.84))
	while _rock_row < int(r.h): _rocks()
	if glass:                                                      # the wall round the window, stepped along its arch, and its bars
		var z := box.position.y - 0.45; var x: float = end.x; var k: float = end.k; var w: float = Kit.W * k; var a := box.position.x - 6.0; var b := box.end.x + 6.0
		for q: Array in [[a, x - w], [x + w, b]]: block(Vector3((q[0] + q[1]) * 0.5, (end.y + top) * 0.5, z), Vector3(q[1] - q[0], top - end.y, 0.9))
		for i in 10: var s0 := -w + w * 2.0 * i / 10; var m := s0 + w * 0.1; var y0: float = end.y + (4.95 + Kit.arch(m / k, Kit.W, 4.3)) * k; block(Vector3(x + m, (y0 + top) * 0.5, z), Vector3(w * 0.2, maxf(top - y0, 0.05), 0.9))
		for q: Array in Kit.bars[end.name]: beam(Vector3(x + q[0].x * k, end.y + q[0].y * k, z - 0.05), Vector3(x + q[1].x * k, end.y + q[1].y * k, z - 0.05), maxf(0.06, q[2] * 2.0 * k))
	for d in r.doors:                                              # the passages have roofs, and their doors are shut
		var n := Room.DIRS[d.dir]; var m := Room.from_door(d, Vector3(0, 0, 3.0)); var s := Vector3(3.0, 0, 6.0) if n.x == 0 else Vector3(6.0, 0, 3.0); var up: float = end.y if glass and n.y == -1 and d.z < box.position.y + 1.0 else top
		block(Vector3(m.x, (d.y + 3.1 + up) * 0.5, m.z), Vector3(s.x, up - d.y - 3.1, s.z)); moon.append(Transform3D(Basis.from_scale(Vector3(s.x, 3.2, 0.2) if n.x == 0 else Vector3(0.2, 3.2, s.z)), Vector3(d.x, d.y + 1.6, d.z)))
	_roof(); v.light.moon_at = Vector3(box.get_center().x, spring * 0.5, box.get_center().y); v.light.moon_wide = maxf(box.size.x, box.size.y) * 0.62 + 1.0; v.light.moon_dir = place.dir
	v.light.solid(solid, moon)
func _roof() -> void:                                          # the vault as slabs; where it has fallen in, none
	if grand: return
	var n := 9; var c := box.get_center(); var y := spring + rise + 0.2
	if holes.is_empty(): moon.append(Transform3D(Basis.from_scale(Vector3(box.size.x + 2.0, 0.3, box.size.y + 2.0)), Vector3(c.x, y, c.y))); return
	for q: Vector4 in holes:                                         # what is left of the rafters: the shaft falls in streaks and not as one slab
		for i in 3: moon.append(Transform3D(Basis(Vector3.UP, 0.5 + i * 0.35 + q.x).scaled_local(Vector3(q.w * (0.16 + 0.07 * i), 0.3, q.w * 2.6)), Vector3(q.x + (i - 1) * q.w * 0.62, y, q.z)))
	n = 22; var s := box.size / n
	for j in n:
		var from := -1
		for i in n + 1:
			var p := box.position + Vector2(i + 0.5, j + 0.5) * s; var gone: bool = i == n or holes.any(func(q): return Vector2(q.x, q.z).distance_to(p) < q.w * (0.82 + 0.25 * sin(p.angle() * 9.0 + p.x * 3.0)))
			if gone and from >= 0: var a := box.position.x + from * s.x; var b := box.position.x + i * s.x; moon.append(Transform3D(Basis.from_scale(Vector3(b - a, 0.3, s.y + 0.02)), Vector3((a + b) * 0.5, y, p.y))); from = -1
			elif not gone and from < 0: from = i

func leaf() -> Node3D: return load("res://dark/things/door.gd").leaf()
func bars() -> Node3D: return Node3D.new()
