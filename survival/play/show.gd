extends RefCounted
## What one sees of a blow besides the figures: trails of blades, sparks, rings on the ground, dust, the mark under the foe I lean towards, pins of light (Sounding). Everything is made of ONE small body (a long thin crystal) in one draw and one kind of soft light in another; no shader of its own.
##   tick(dt, game)     everybody's blows are read off their figures (act, item), so friends' blows are seen without a word on the line
##   burst(p, dir, kind, n)   kind = a name of HUE     ring(p, r, kind, secs)   crack(p, dir)   dust(p, n, strong)   flash(p, r, kind)   beam(p, kind, secs)   line(a, b, kind, secs, wide)   mark(p or null, r)
const MOST := 220
const HUE := {
	"flesh": Color(1.5, 1.1, 0.62), "stone": Color(1.0, 1.25, 1.6), "back": Color(1.9, 0.52, 0.34), "catch": Color(1.9, 1.75, 1.35), "guard": Color(0.9, 1.0, 1.35), "ember": Color(1.9, 0.66, 0.16), "brine": Color(0.6, 1.4, 1.3), "yawn": Color(1.15, 0.72, 1.6),
	"wood": Color(1.35, 0.92, 0.5), "leaf": Color(0.72, 1.2, 0.42), "blade": Color(1.25, 1.2, 1.1), "mark": Color(1.5, 1.05, 0.45), "push": Color(1.3, 1.2, 1.0), "sound": Color(0.55, 1.15, 1.25), "buried": Color(1.5, 1.1, 0.4), "trap": Color(1.5, 0.5, 0.35), "earth": Color(0.16, 0.10, 0.10)}
const ARCS := {                                                 # family -> how the blade goes: from and to (degrees round me, + = my left; the next blow comes back the other way), height from and to, radius as a share of the reach, secs before and after the blow lands
	"axe": [78.0, -78.0, 1.15, 0.72, 0.95, 0.10, 0.13], "knife": [38.0, -20.0, 1.15, 0.85, 0.9, 0.05, 0.09], "chop": [95.0, 5.0, 1.6, 1.15, 0.85, 0.07, 0.03], "fists": [60.0, -40.0, 1.15, 0.9, 0.9, 0.06, 0.1]}
var game: Node
var pic: Node
var _node: MultiMeshInstance3D
var _soft: MultiMeshInstance3D
var _band: MultiMeshInstance3D                                   # the swoosh of blades: one ribbon mesh, made anew while there is one
var _bands: Array = []                                          # each {"c", "l": [[outer point, way inwards, width, age], ...]}
var _bits: Array = []                                           # {"k" "spark" "seg" "pin", "p", "v", "t", "secs", "c", "s" (length, width), "d" direction, "g" falls}
var _puffs: Array = []                                          # [p, v, t, secs, size, colour]
var _mark: Variant = null
var _mark_r := 0.6
var _mark_t := 0.0
var _seen := {}                                                 # figure -> [act, t] of the last frame
var _turns := {}                                                # player -> how many acts: every other sweep comes back
var _r := RandomNumberGenerator.new()
func setup(g: Node) -> void:
	game = g; pic = g.picture if g.people.pic else null; _bits.clear(); _puffs.clear(); _bands.clear(); _seen.clear(); _mark = null
	if pic == null or _node: return
	_node = pic.put(_crystal(), PackedFloat32Array(), "thing"); _soft = pic.put(pic.quad(), PackedFloat32Array(), "spark"); _band = _ribbon_node(pic); _band.visible = false; _node.visible = false; _soft.visible = false
func drop() -> void:
	if _node: pic.drop(_node); pic.drop(_soft); pic.drop(_band); _node = null; _soft = null; _band = null
static var _mat: ShaderMaterial
func _ribbon_node(p: Node) -> MultiMeshInstance3D:
	if _mat == null: _mat = ShaderMaterial.new(); _mat.shader = load("res://play/blade.gdshader"); _mat.render_priority = 9
	var n: MultiMeshInstance3D = p.put(_crystal(), game.country.M.one(Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)) if game else preload("res://core/mesh.gd").one(Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.ZERO)), "thing"); n.material_override = _mat; return n
func warm(p: Node) -> Array: return [_ribbon_node(p)]            # once under the title's cover
static func _crystal() -> ArrayMesh:                            # length 1 along z, width 1, thin; shines by itself (code 4)
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	var ring: Array[Vector3] = [Vector3(0.5, 0, 0), Vector3(0, 0.5, 0), Vector3(-0.5, 0, 0), Vector3(0, -0.5, 0)]
	for end: float in [-0.5, 0.5]:
		for i in 4:
			var a := ring[i]; var b := ring[(i + 1) % 4]; var tip := Vector3(0, 0, end); var at := v.size(); var m := (a + b).normalized()
			for q: Vector3 in [a, b, tip]: v.append(q); n.append(m); uv.append(Vector2(1.0, 0.3)); uv2.append(Vector2(0.0, 4.0)); c.append(Color(1, 1, 1, 0.0))
			ix.append_array([at, at + 1, at + 2])
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = uv2; r[Mesh.ARRAY_COLOR] = c; r[Mesh.ARRAY_INDEX] = ix
	var m2 := ArrayMesh.new(); m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); return m2

# ------------------------------------------------------------------ what can be asked for
func _add(b: Dictionary) -> void:
	if pic == null: return
	if _bits.size() >= MOST: _bits.remove_at(0)
	_bits.append(b)
func burst(p: Vector3, dir: Vector3, kind := "flesh", n := 7) -> void:
	for i in n:
		var side := Vector3(_r.randf_range(-1, 1), _r.randf_range(0.0, 1.3), _r.randf_range(-1, 1)); var v := (dir.normalized() * _r.randf_range(0.6, 1.5) + side * 0.75) * _r.randf_range(3.0, 6.5)
		_add({"k": "spark", "p": p, "v": v, "t": -_r.randf() * 0.02, "secs": _r.randf_range(0.2, 0.4), "c": HUE[kind], "s": Vector2(_r.randf_range(0.34, 0.75), _r.randf_range(0.05, 0.095)), "g": 11.0})
const CHIPS := {"wood": [Color(1.25, 0.62, 0.24), Color(0.30, 0.14, 0.10)], "stone": [Color(0.62, 0.60, 0.85), Color(0.22, 0.20, 0.34)], "earth": [Color(0.42, 0.24, 0.14), Color(0.16, 0.10, 0.10)], "leaf": [Color(0.55, 0.95, 0.30), Color(0.25, 0.45, 0.16)]}
func chips(p: Vector3, dir: Vector3, kind: String, n: int) -> void:      # pieces one can see by day: thick, in two colours, they fall
	for i in n:
		var v := dir.normalized() * _r.randf_range(1.2, 3.0) + Vector3(_r.randf_range(-1.6, 1.6), _r.randf_range(1.6, 3.8), _r.randf_range(-1.6, 1.6))
		_add({"k": "spark", "p": p, "v": v, "t": -_r.randf() * 0.03, "secs": _r.randf_range(0.45, 0.75), "c": CHIPS[kind][i % 2], "s": Vector2(_r.randf_range(0.16, 0.3), _r.randf_range(0.11, 0.17)), "g": 13.0})
func ring(p: Vector3, r: float, kind := "push", secs := 0.35, wide := 0.16) -> void:
	var n := clampi(int(r * 9.0), 12, 36)
	for i in n: var a := TAU * i / n; _add({"k": "ring", "p": p + Vector3.UP * 0.12, "a": a, "r": r, "t": 0.0, "secs": secs, "c": HUE[kind], "s": Vector2(TAU * r / n * 1.5, wide)})
func crack(p: Vector3, yaw: float, r := 1.6) -> void:          # a maul: the ground opens in short straight lines away from the blow
	for i in 9: var a := yaw + (i - 4) * 0.42 + _r.randf_range(-0.12, 0.12); var d := Vector3(sin(a), 0, cos(a)); var l := r * _r.randf_range(0.45, 0.95) * (1.0 - 0.1 * absf(i - 4)); _add({"k": "seg", "p": p + d * (0.25 + l * 0.5) + Vector3.UP * 0.1, "d": d, "t": 0.0, "secs": 0.5 + 0.2 * _r.randf(), "c": HUE.earth, "s": Vector2(l, 0.26)})
	game.country.pop(p + Vector3.UP * 0.15, 10, "8a5a4a")
func line(a: Vector3, b: Vector3, kind := "blade", secs := 0.16, wide := 0.09) -> void: _add({"k": "seg", "p": (a + b) * 0.5, "d": (b - a), "t": 0.0, "secs": secs, "c": HUE[kind], "s": Vector2(a.distance_to(b), wide)})
func beam(p: Vector3, kind := "sound", secs := 1.0, tall := 1.6) -> void: _add({"k": "pin", "p": p, "d": Vector3.UP, "t": 0.0, "secs": secs, "c": HUE[kind], "s": Vector2(tall, 0.13)})
func shot(_kind: String, a: Vector3, b: Vector3, secs: float) -> void:      # a stone on its way, with its streak
	_add({"k": "shot", "p": a, "q": b, "d": b - a, "t": 0.0, "secs": secs, "c": Color(1.1, 1.08, 1.0), "s": Vector2(0.3, 0.17), "up": a.distance_to(b) * 0.05})
func dust(p: Vector3, n := 4, strong := 1.0) -> void:
	if pic == null: return
	for i in n: var a := _r.randf() * TAU; _puffs.append([p + Vector3(cos(a), 0.2, sin(a)) * 0.25, Vector3(cos(a), 0.45, sin(a)) * _r.randf_range(0.7, 1.9) * strong, 0.0, _r.randf_range(0.3, 0.55), _r.randf_range(0.22, 0.42) * strong, Color(0.34, 0.26, 0.19)])
func flash(p: Vector3, r: float, kind := "flesh") -> void: if pic: _puffs.append([p, Vector3.ZERO, 0.0, 0.11, r, HUE[kind] * 0.8])
func mark(p: Variant, r := 0.6) -> void: _mark = p; _mark_r = r

# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	if pic == null or _node == null: return
	for k: String in game.players:
		var f: RefCounted = game.players[k].get("fig"); if f == null: continue
		var was: Array = _seen.get(k, ["", 0.0]); var same: bool = was[0] == f.name and f.t >= was[1]
		if not same and f.name != "": _turns[k] = int(_turns.get(k, 0)) + 1
		_blade(f, was[1] if same else 0.0, k); _seen[k] = [f.name, f.t]
	var o := PackedFloat32Array(); var left: Array = []; var eye: Vector3 = pic.cam.global_position
	for b: Dictionary in _bits:
		b.t += dt; if b.t >= b.secs: continue
		left.append(b); var q := clampf(b.t / b.secs, 0.0, 1.0); var c: Color = b.c; var l: float = b.s.x; var w: float = b.s.y; var d := Vector3.FORWARD; var p: Vector3 = b.p
		match b.k:
			"spark": b.v.y -= b.g * dt; b.v *= 1.0 - minf(1.0, dt * 4.0); b.p += b.v * dt; p = b.p; d = b.v; l *= 1.0 - q * 0.6; w *= 1.0 - q * q
			"seg": d = b.d; w *= (1.0 - q) * (1.0 - q); l *= 1.0 - 0.3 * q
			"ring": var r: float = b.r * (1.0 - (1.0 - q) * (1.0 - q) * 0.75); p = b.p + Vector3(cos(b.a), 0, sin(b.a)) * r; d = Vector3(-sin(b.a), 0, cos(b.a)); w *= (1.0 - q) * (1.0 - q); l *= r / b.r
			"shot":
				p = b.p.lerp(b.q, q) + Vector3.UP * b.up * 4.0 * q * (1.0 - q); d = b.d
				if q > 0.05: o.append_array(_row(p - d.normalized() * 0.55, d, 0.9, 0.05, c * 0.8, eye))
			"pin": d = Vector3.UP; var k2 := sin(q * PI); w *= k2; l *= 0.6 + 0.4 * k2; p = b.p + Vector3.UP * l * 0.5
		if w > 0.022: o.append_array(_row(p, d, l, w, c, eye))
	_bits = left; _ribbons(dt)
	_mark_t = move_toward(_mark_t, 1.0 if _mark is Vector3 else 0.0, dt * 9.0)
	if _mark is Vector3 and _mark_t > 0.0:                      # three short strokes round his feet
		for i in 3: var a := TAU * i / 3.0 + Time.get_ticks_msec() * 0.0012; for j in 3: var e := a + (j - 1) * 0.26; o.append_array(_row(_mark + Vector3(cos(e) * _mark_r, 0.1, sin(e) * _mark_r), Vector3(-sin(e), 0, cos(e)), _mark_r * 0.3, 0.07 * _mark_t * (1.0 if j == 1 else 0.7), HUE.mark, eye))
	pic.set_buf(_node, o); _node.visible = not o.is_empty()
	var s := PackedFloat32Array(); var keep: Array = []
	for u: Array in _puffs:
		u[2] += dt; if u[2] >= u[3]: continue
		keep.append(u); var q: float = u[2] / u[3]; u[0] += u[1] * dt; u[1] *= 1.0 - minf(1.0, dt * 3.5); var still: bool = u[1] == Vector3.ZERO; var z: float = u[4] * (0.6 + 0.9 * q)
		s.append_array(game.country.M.one(Transform3D(Basis.from_scale(Vector3.ONE * z), u[0]), u[5], Color(1.0 if still else 5.0, 0.0, (1.0 - q) * (1.4 if still else 0.8), 0.0)))
	_puffs = keep; pic.set_buf(_soft, s); _soft.visible = not s.is_empty()
func _row(p: Vector3, d: Vector3, l: float, w: float, c: Color, eye: Vector3) -> PackedFloat32Array:      # flat side to the eye, as long as l, as wide as w
	if d.length_squared() < 0.0001: d = Vector3.FORWARD
	var z := d.normalized(); var x := z.cross(eye - p); if x.length_squared() < 0.0001: x = Vector3.RIGHT
	x = x.normalized(); var y := z.cross(x); return game.country.M.one(Transform3D(Basis(x * w, y * w * 0.35, z * l), p), c, Color(0, 0, 0, 0))
func _blade(f: RefCounted, from: float, k: String) -> void:     # the trail of a blow: pieces for that part of its way that lies between the last frame and this one
	if f.name not in ["hit", "heavy", "push", "chop", "mine"] or f.dead: return
	var at: float = f.secs * game.people.HIT; var a: Dictionary = game.data.blow(f.item); var reach := float(a.reach); var base: Vector3 = f.p; var fam := str(a.get("family", "fists")); var heavy: bool = f.name == "heavy"
	if f.name == "push": fam = "fists"
	if f.name in ["chop", "mine"]: fam = {"chop": "chop", "mine": "maul"}[f.name]; reach = 1.3
	if fam == "spear" or fam == "knife" and heavy:
		if from < at - 0.03 and f.t >= at - 0.03:
			var d := Vector3(sin(f.yaw), 0, cos(f.yaw)); var s := d.cross(Vector3.UP) * 0.16; line(base + Vector3.UP * 1.0 + d * 0.5 - s, base + Vector3.UP * 0.85 + d * (reach + 0.3) - s, _edge(f), 0.2, 0.15 if not heavy else 0.24)
			if fam == "knife": line(base + Vector3.UP * 0.5 - d * 1.2, base + Vector3.UP * 0.6 + d * 0.6, "push", 0.2, 0.1)
		return
	if fam == "maul" or fam == "axe" and heavy:
		_way(f, from, at, func(q: float) -> Vector3: var e := lerpf(2.5, -0.1, q * q); var d := Vector3(sin(f.yaw), 0, cos(f.yaw)); return base + Vector3.UP * (0.95 + sin(e) * 1.15) + d * (0.15 + cos(e) * reach * 0.72), 0.12, 0.02, (0.24 if f.name != "mine" else 0.1) if fam == "maul" else 0.18); return
	if fam == "sling":
		if f.t < at: var n := 3; for i in n: var e: float = (from + (f.t - from) * i / n) / at * TAU * 2.0 - f.yaw; _add({"k": "seg", "p": base + Vector3(cos(e) * 0.75, 2.15, sin(e) * 0.75), "d": Vector3(-sin(e), 0, cos(e)), "t": 0.0, "secs": 0.1, "c": HUE.blade, "s": Vector2(0.45, 0.05)})
		return
	var h: Array = ARCS.get(fam, ARCS.fists); var wide := clampf(float(a.arc) / 130.0, 0.45, 1.0) if fam == "axe" else 1.0; var side := 1.0 if int(_turns.get(k, 0)) % 2 and fam != "chop" else -1.0
	_way(f, from, at, func(q: float) -> Vector3: var e: float = f.yaw + deg_to_rad(lerpf(h[0], h[1], q) * wide * side); return base + Vector3(sin(e), 0, cos(e)) * reach * h[4] + Vector3.UP * lerpf(h[2], h[3], q), h[5], h[6], 0.19 if reach > 1.5 else 0.11)
func _way(f: RefCounted, from: float, at: float, where: Callable, before: float, after: float, wide: float) -> void:
	var a := (from - at + before) / (before + after); var b: float = (f.t - at + before) / (before + after); if b <= 0.0 or a >= 1.0: return
	var first: bool = a <= 0.0 or _bands.is_empty(); a = maxf(a, 0.0); b = minf(b, 1.0); var mid: Vector3 = f.p + Vector3.UP * 0.95
	if first: _bands.append({"c": HUE[_edge(f)], "l": [], "who": f})
	var g: Dictionary = {}
	for x: Dictionary in _bands: if x.who == f: g = x
	if g.is_empty(): return
	var n := maxi(1, ceili((b - a) * 11.0))
	for i in n + (1 if first else 0):
		var q := a + (b - a) * (i + (0 if first else 1)) / n; var p: Vector3 = where.call(q); var r := mid - p; g.l.append([p, r.normalized(), minf(wide * 4.2, r.length() * 0.85) * (0.25 + 0.75 * sin(clampf(q * 1.15, 0.0, 1.0) * PI * 0.62)), 0.0])
func _ribbons(dt: float) -> void:
	var v := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array(); var keep: Array = []
	for g: Dictionary in _bands:
		for e: Array in g.l: e[3] += dt
		while g.l and g.l[0][3] > 0.22: g.l.pop_front()
		if g.l.size() < 2: if g.l and g.l[0][3] < 0.05: keep.append(g)
		if g.l.size() < 2: continue
		keep.append(g); var k: int = g.l.size()
		for i in k:
			var e: Array = g.l[i]; var age: float = e[3] / 0.22; var on: float = minf(1.0, (i + 0.1) / (k * 0.6)); var w: float = e[2] * (1.0 - 0.6 * age); var at := v.size(); v.append(e[0]); v.append(e[0] + e[1] * w); var hot: Color = g.c; hot = hot * 0.5; hot.a = (1.0 - age) * on; c.append(hot); hot.a = 0.0; c.append(hot)
			if i < k - 1: ix.append_array([at, at + 1, at + 2, at + 1, at + 3, at + 2])
	_bands = keep; _band.visible = not ix.is_empty(); if ix.is_empty(): return
	var n := PackedVector3Array(); n.resize(v.size()); n.fill(Vector3.UP); var uv := PackedVector2Array(); uv.resize(v.size()); uv.fill(Vector2(1.0, 0.3)); var u2 := PackedVector2Array(); u2.resize(v.size()); u2.fill(Vector2(0.0, 4.0))
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = u2; r[Mesh.ARRAY_COLOR] = c; r[Mesh.ARRAY_INDEX] = ix
	var m: ArrayMesh = _band.multimesh.mesh; m.clear_surfaces(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); pic.set_buf(_band, game.country.M.one(Transform3D(), Color(1.9, 1.9, 1.9), Color(0, 0, 0, 0)))
func _edge(f: RefCounted) -> String:
	if f == game.me.fig and game.me.oil(): return {"ember_oil": "ember", "brine": "brine", "yawn_oil": "yawn"}.get(game.me.oiled_with(), "blade")
	return "blade"
