extends RefCounted
## What armour looks like. Id "a:<helm|chest|hands|feet>:<set>:<rare 0..4>:<seed>" (names, traits and prices: game/gear.gd).
##   figure(model, worn) -> ArrayMesh: the hero of that class with these four pieces instead of what his class wears there, in one draw      hand(id) -> a gloved right hand for his own eyes, on the bones of glove_model(id)
##   dress(material, worn, cls) tells dark/hands/gear.gdshader the colours      piece(id) -> Node3D: the thing alone, about its own middle      ready(model, worn) -> true when figure() costs no more than laying things together; every call reads one piece
## Meshes: dark/heroes/sdf/set_*.glsl, one file a piece (heroes/a_<set>_<slot>), his right side only; the left is made here. The head, the trunk with the upper arms, lower arms with hands, and shins with feet of the class are left out where something is worn.
const Mesh_ := preload("res://dark/hands/mesh.gd")
const Look := preload("res://dark/heroes/looks.gd")
const SLOTS := ["helm", "chest", "hands", "feet"]
## steel, cloth, second cloth, leather, trim, what glows (linear); open: the skull is seen in the helmet
const SETS := {
	"oath": {"c": [Vector3(0.22, 0.24, 0.28), Vector3(0.105, 0.012, 0.012), Vector3(0.045, 0.012, 0.012), Vector3(0.050, 0.028, 0.018), Vector3(0.50, 0.36, 0.17), Vector3(1.0, 0.22, 0.06)], "open": false},
	"siege": {"c": [Vector3(0.40, 0.35, 0.29), Vector3(0.200, 0.110, 0.028), Vector3(0.090, 0.050, 0.020), Vector3(0.060, 0.038, 0.020), Vector3(0.58, 0.30, 0.12), Vector3(1.0, 0.45, 0.10)], "open": false},
	"moss": {"c": [Vector3(0.24, 0.27, 0.20), Vector3(0.040, 0.050, 0.026), Vector3(0.046, 0.066, 0.028), Vector3(0.050, 0.036, 0.018), Vector3(0.46, 0.38, 0.16), Vector3(0.40, 1.0, 0.20)], "open": true},
	"crow": {"c": [Vector3(0.22, 0.23, 0.27), Vector3(0.022, 0.022, 0.030), Vector3(0.030, 0.034, 0.052), Vector3(0.038, 0.025, 0.020), Vector3(0.50, 0.40, 0.24), Vector3(0.9, 0.20, 0.10)], "open": false},
	"ash": {"c": [Vector3(0.24, 0.22, 0.21), Vector3(0.112, 0.102, 0.096), Vector3(0.045, 0.036, 0.034), Vector3(0.050, 0.030, 0.022), Vector3(0.40, 0.24, 0.14), Vector3(1.0, 0.30, 0.05)], "open": true},
	"star": {"c": [Vector3(0.20, 0.23, 0.36), Vector3(0.012, 0.010, 0.030), Vector3(0.034, 0.016, 0.062), Vector3(0.022, 0.018, 0.032), Vector3(0.66, 0.62, 0.48), Vector3(0.55, 0.72, 1.0)], "open": true},
	"candle": {"c": [Vector3(0.24, 0.22, 0.20), Vector3(0.250, 0.205, 0.140), Vector3(0.120, 0.022, 0.018), Vector3(0.080, 0.046, 0.022), Vector3(0.62, 0.42, 0.14), Vector3(1.0, 0.58, 0.16)], "open": true},
	"bone": {"c": [Vector3(0.36, 0.34, 0.30), Vector3(0.150, 0.034, 0.030), Vector3(0.060, 0.018, 0.020), Vector3(0.080, 0.050, 0.030), Vector3(0.62, 0.46, 0.18), Vector3(1.0, 0.30, 0.16)], "open": true},
	"rag": {"c": [Vector3(0.28, 0.26, 0.23), Vector3(0.190, 0.160, 0.112), Vector3(0.105, 0.080, 0.056), Vector3(0.056, 0.034, 0.020), Vector3(0.36, 0.28, 0.18), Vector3(0.7, 0.9, 0.4)], "open": false},
	"king": {"c": [Vector3(0.18, 0.17, 0.22), Vector3(0.080, 0.012, 0.085), Vector3(0.045, 0.010, 0.050), Vector3(0.044, 0.020, 0.024), Vector3(0.80, 0.52, 0.14), Vector3(0.95, 0.10, 0.30)], "open": false},
	"drown": {"c": [Vector3(0.20, 0.36, 0.31), Vector3(0.026, 0.062, 0.062), Vector3(0.024, 0.075, 0.030), Vector3(0.050, 0.048, 0.034), Vector3(0.50, 0.34, 0.16), Vector3(0.25, 1.0, 0.75)], "open": false},
	"gold": {"c": [Vector3(0.36, 0.33, 0.27), Vector3(0.030, 0.030, 0.034), Vector3(0.120, 0.014, 0.020), Vector3(0.044, 0.024, 0.014), Vector3(0.88, 0.60, 0.16), Vector3(1.0, 0.75, 0.25)], "open": true}}
const HAND := {"oath": "plate", "siege": "plate", "king": "plate", "drown": "plate", "moss": "soft", "crow": "soft", "star": "soft", "gold": "soft", "ash": "wrap", "candle": "wrap", "bone": "wrap", "rag": "wrap"}
## the five, as light: how much of its colour the trim takes, how much of it burns
const HUE := [Vector3(0.17, 0.15, 0.125), Vector3(0.10, 0.42, 0.09), Vector3(0.07, 0.25, 0.80), Vector3(0.78, 0.05, 0.86), Vector3(1.0, 0.26, 0.02)]
const TAKES := [0.62, 0.45, 0.60, 0.72, 0.80]
const BURNS := [0.0, 0.0, 0.16, 0.42, 1.0]
const METAL := [Vector3(1, 1, 1), Vector3(1.18, 1.14, 1.06), Vector3(0.80, 0.84, 0.94), Vector3(1.06, 0.94, 0.80), Vector3(0.90, 1.06, 0.98)]
const DYED := [Vector3(1, 1, 1), Vector3(1.30, 1.22, 1.10), Vector3(0.72, 0.74, 0.80), Vector3(1.12, 0.90, 0.80), Vector3(0.88, 1.02, 1.10)]
const ROOM := [3600, 5100, 2700, 2300]                          # corners kept for each slot, so that triangles never have to be counted anew
const FLAGS := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
const LIST := [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1]
static var _part := {}                                          # what a piece is made of: {a: arrays of ROOM corners, ix: [near, middle, far]}
static var _base := {}                                          # a class: the same, its triangles by what covers them
static var _made := {}                                          # finished figures and hands, the last dozen

static func parse(id: String) -> Dictionary:                    # {} = nothing
	var s := id.split(":"); if s.size() < 4 or s[0] != "a" or not SETS.has(s[2]) or not s[1] in SLOTS: return {}
	return {"slot": s[1], "set": s[2], "rare": clampi(int(s[3]), 0, 4), "seed": int(s[4]) if s.size() > 4 else 0}
static func colours(id: String) -> Array:                       # [steel, cloth, cloth, leather, trim, glow], how much the trim burns
	var p := parse(id); if p.is_empty(): return [[Vector3.ONE, Vector3.ONE, Vector3.ONE, Vector3.ONE, Vector3.ONE, Vector3.ONE], 0.0]
	var c: Array = SETS[p.set].c.duplicate(); var r: int = p.rare; var m: Vector3 = METAL[p.seed % 5]; var d: Vector3 = DYED[(p.seed / 5) % 5]; var dull: float = [0.74, 0.92, 1.0, 1.08, 1.16][r]
	c[0] = c[0] * m * dull; c[1] = c[1] * d * dull; c[2] = c[2] * d * dull; c[3] = c[3] * dull; c[4] = (c[4] as Vector3).lerp(HUE[r], TAKES[r]) * (1.0 if r else 0.8); if r == 4: c[5] = (c[5] as Vector3).lerp(Vector3(1.0, 0.36, 0.06), 0.35)
	return [c, BURNS[r]]
static func dress(m: ShaderMaterial, worn: Dictionary, dye := Vector3.ZERO, one := 0) -> void:      # dye: the colour of the class; one: everything on this material is of that slot (1..4)
	var a := PackedVector3Array(); a.resize(24); var b := PackedFloat32Array([0, 0, 0, 0]); var w := PackedFloat32Array([0, 0, 0, 0])
	for i in 4: var id := str(worn.get(SLOTS[i], "")); if id != "": var c := colours(id); for k in 6: a[i * 6 + k] = c[0][k]; b[i] = c[1]; w[i] = 0.24 if parse(id).get("rare", 0) == 0 else 0.0
	m.set_shader_parameter("armour", a); m.set_shader_parameter("wear_burn", b); m.set_shader_parameter("wear_rust", w); m.set_shader_parameter("slot_all", one); if dye != Vector3.ZERO: m.set_shader_parameter("sash", dye)

# ------------------------------------------------------------------ pieces
static func _lists(m: ArrayMesh, n: int) -> Array:              # triangles of the three levels
	var a := m.surface_get_arrays(0); var o: Array = [a[Mesh.ARRAY_INDEX]]; var l: Array = m.get("_surfaces")[0].get("lods", [])
	for i in range(1, l.size(), 2):
		var b: PackedByteArray = l[i]; var wide := n > 65535; var ix := PackedInt32Array(); ix.resize(b.size() / (4 if wide else 2))
		for k in ix.size(): ix[k] = b.decode_u32(k * 4) if wide else b.decode_u16(k * 2)
		o.append(ix)
	while o.size() < 3: o.append(o[-1])
	return [a, o]
static func _piece(set_: String, i: int) -> Dictionary:         # number i of SLOTS, its corners at their place among those of the others
	var key: String = set_ + SLOTS[i]; if _part.has(key): return _part[key]
	var m := Mesh_.mesh("heroes/a_%s_%s" % [set_, SLOTS[i]]); var got := _lists(m, m.surface_get_array_len(0)); var a: Array = got[0]; var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var k: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]; var e: PackedByteArray = a[Mesh.ARRAY_CUSTOM1]
	var n := v.size(); var at := 0; for j in i: at += ROOM[j]
	var o := {"ix": [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]}
	for j in n: e[j * 4 + 3] = i + 1
	var twin := PackedInt32Array(); twin.resize(n)                 # the corner on his left
	if i > 0:
		for j in n:
			var b := c[j * 4 + 2]
			if b < 4: twin[j] = -1; continue                        # the trunk is whole
			twin[j] = v.size(); v.append(v[j] * Vector3(-1, 1, 1)); k.append(k[j] * Vector3(-1, 1, 1)); for q in 2: c.append(c[j * 4 + q])
			c.append(b + 3); c.append(c[j * 4 + 3] + 3); for q in 4: e.append(e[j * 4 + q])
	for l in 3:
		var ix: PackedInt32Array = got[1][l].duplicate(); var s := ix.size()
		if i > 0:
			for t in range(0, s, 3): var p := ix[t]; if twin[p] >= 0: ix.append(twin[p] + at); ix.append(twin[ix[t + 2]] + at); ix.append(twin[ix[t + 1]] + at)
		for t in s: ix[t] += at
		o.ix[l] = ix
	if v.size() > ROOM[i]: push_error("armour: %s has %d corners, there is room for %d" % [key, v.size(), ROOM[i]])
	o.n = v.size(); v.resize(ROOM[i]); k.resize(ROOM[i]); c.resize(ROOM[i] * 4); e.resize(ROOM[i] * 4); o.a = [v, k, c, e]; _part[key] = o; return o
static var _half := {}                                          # work begun: a class, a figure
static func _class(model: String, step := false) -> Dictionary:  # the naked rest of a class: triangles by what covers them, 0 nothing 1..4 the slots 5 the jaw. step: a part of the work, {} until it is done
	while not _base.has(model):
		if not _half.has(model): var m := Mesh_.mesh(model); _half[model] = {"got": _lists(m, m.surface_get_array_len(0)), "lods": m.get("_surfaces")[0].get("lods", []), "ix": []}
		elif _half[model].ix.size() < 3: _half[model].ix.append(_sort(model, _half[model].got, _half[model].ix.size()))
		else: var h: Dictionary = _half[model]; var a: Array = h.got[0]; _base[model] = {"a": [a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_CUSTOM0], a[Mesh.ARRAY_CUSTOM1]], "ix": h.ix, "lods": h.lods}; _half.erase(model)
		if step: return {}
	return _base[model]
static func _sort(model: String, got: Array, l: int) -> Array:
	var c: PackedByteArray = got[0][Mesh.ARRAY_CUSTOM0]; var of := PackedByteArray(); var at := 0; for r: int in ROOM: at += r
	for b: Array in Mesh_.bones(model): of.append({"head": 1, "plume": 1, "plume2": 1, "chest": 2, "armr": 2, "arml": 2, "forer": 3, "forel": 3, "handr": 3, "handl": 3, "shinr": 4, "shinl": 4, "footr": 4, "footl": 4, "jaw": 5}.get(b[0], 0))
	var g: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]; var s: PackedInt32Array = got[1][l].duplicate(); var last := -1; var run := 0
	for t in range(0, s.size(), 3):
		var p := s[t] * 4; var x := of[c[p + 2]]; if x != of[c[p + 3]]: x = 0
		s[t] += at; s[t + 1] += at; s[t + 2] += at
		if x != last:
			if last >= 0: g[last].append_array(s.slice(run, t))
			last = x; run = t
	if last >= 0: g[last].append_array(s.slice(run))
	return g
static func key_of(worn: Dictionary) -> String: return ",".join(SLOTS.map(func(s): return parse(str(worn.get(s, ""))).get("set", "")))
static func ready(model: String, worn: Dictionary) -> bool:
	var key := key_of(worn); if key == ",,," or _made.has(model + key): return true
	if not _base.has(model): _class(model, true); return false
	for i in 4: var s: String = parse(str(worn.get(SLOTS[i], ""))).get("set", ""); if s != "" and not _part.has(s + SLOTS[i]): _piece(s, i); return false
	if _half.size() > 6: _half.clear()                              # what was begun and never worn
	if not _half.has(model + key): _half[model + key] = _join(model, worn); return false
	return true
static func figure(model: String, worn: Dictionary) -> ArrayMesh:
	var key := key_of(worn); if key == ",,,": return Mesh_.mesh(model)
	if _made.has(model + key): return _made[model + key]
	var j: Array = _half[model + key] if _half.has(model + key) else _join(model, worn); _half.erase(model + key)
	var m: ArrayMesh = _mesh(j[0], j[1], j[2]); if _made.size() > 23: _made.erase(_made.keys()[0])
	_made[model + key] = m; return m
static func _join(model: String, worn: Dictionary) -> Array:
	var b := _class(model); var v := PackedVector3Array(); var k := PackedVector3Array(); var c := PackedByteArray(); var e := PackedByteArray(); var ix: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]; var gone := [false, false, false, false, false, false]
	for i in 4:
		var s: String = parse(str(worn.get(SLOTS[i], ""))).get("set", "")
		if s == "": var n: int = v.size() + ROOM[i]; v.resize(n); k.resize(n); c.resize(n * 4); e.resize(n * 4); continue
		var p := _piece(s, i); v.append_array(p.a[0]); k.append_array(p.a[1]); c.append_array(p.a[2]); e.append_array(p.a[3]); gone[i + 1] = true
		for l in 3: ix[l].append_array(p.ix[l])
		if i == 0: gone[5] = not SETS[s].open
	v.append_array(b.a[0]); k.append_array(b.a[1]); c.append_array(b.a[2]); e.append_array(b.a[3])
	for l in 3: for x in 6: if not gone[x]: ix[l].append_array(b.ix[l][x])
	return [[v, k, c, e], ix, b.lods]
static func _mesh(a: Array, ix: Array, l: Array) -> ArrayMesh:
	var s := []; s.resize(Mesh.ARRAY_MAX); for q in 4: s[LIST[q]] = a[q]
	s[Mesh.ARRAY_INDEX] = ix[0]; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s, [], {float(l[0]): ix[1], float(l[2]): ix[2]} if l.size() > 3 else {float(l[0]): ix[1]} if l.size() > 1 else {}, FLAGS); return m

# ------------------------------------------------------------------ his own hands
static func glove_model(id: String) -> String: var p := parse(id); return "" if p.is_empty() else "hands/g_" + HAND[p.set]
const ARM := Vector3(0.080, -0.225, 0.382)                       # which way the forearm goes from the wrist, as in dark/hands/hands.gd
static var _near := {}
static func hand_ready(id: String) -> bool:                     # as ready(): a mesh a call
	var s: String = parse(id).set; if _made.has("hand" + s): return true
	for f: String in ["hands/g_" + HAND[s], "hands/c_" + s]: if not _near.has(f): var m := Mesh_.mesh(f); _near[f] = _lists(m, m.surface_get_array_len(0)); return false
	return true
static func hand(id: String, low := false) -> ArrayMesh:        # the hand and the bracer of its set, on the bones of glove_model
	var s: String = parse(id).set; var key: String = "hand" + s + ("#low" if low else ""); if _made.has(key): return _made[key]
	while not hand_ready(id): pass
	var x: Array = _near["hands/g_" + HAND[s]]; var y: Array = _near["hands/c_" + s]; var a := []; var n: int = x[0][Mesh.ARRAY_VERTEX].size()
	for q: int in LIST: var u: Variant = x[0][q].duplicate(); u.append_array(y[0][q]); a.append(u)
	var ix := []; for l in 3: var u: PackedInt32Array = x[1][l].duplicate(); u.append_array(_less(y[1][l].duplicate(), -n)); ix.append(u)
	if low: ix[0] = ix[1]; ix[1] = ix[2]
	var m: ArrayMesh = _mesh(a, ix, [0.053, null] if low else [0.018, null, 0.053, null]); _made[key] = m; return m

# ------------------------------------------------------------------ lying there
const LIES := {"helm": [Vector3(0, 1.68, 0), 1.45], "chest": [Vector3(0, 1.28, 0), 1.10], "feet": [Vector3(0, 0.26, 0.03), 1.45]}      # its middle, how large
static func piece(id: String) -> Node3D:
	var p := parse(id); if p.is_empty(): return null
	if p.slot == "hands": return _gloves(id)
	var i := SLOTS.find(p.slot); var l: Array = LIES[p.slot]; var key: String = "lies" + p.set + p.slot
	if not _made.has(key):
		var d := _piece(p.set, i); var at := 0; for j in i: at += ROOM[j]
		var a := []; for q in 4: a.append(d.a[q].slice(0, d.n * (1 if q < 2 else 4)))
		var ix := []; for q in 3: ix.append(_less(d.ix[q].duplicate(), at))
		_made[key] = _mesh(a, ix, [0.0354, null, 0.0767, null])
	var home := Node3D.new(); var m := MeshInstance3D.new(); m.mesh = _made[key]; var mat := Look.material("knight"); dress(mat, {p.slot: id}, Vector3(0.10, 0.08, 0.06)); m.material_override = mat; m.scale = Vector3.ONE * float(l[1]); m.position = -(l[0] as Vector3) * float(l[1])
	home.add_child(m); return home
static func _gloves(id: String) -> Node3D:                      # a pair standing on its cuffs, the fingers open: the ones he will see on his hands
	var mat := Look.material("knight", true); dress(mat, {"hands": id}, Vector3(0.10, 0.08, 0.06), 3); var r: RefCounted = load("res://dark/hands/rig.gd").new(glove_model(id), mat); var home := Node3D.new(); home.set_meta("rig", r)
	for f in 4: r.turn("a%d" % f, Vector3(0.10 * (1.2 - f), 0.0, 0)); r.turn("b%d" % f, Vector3(0, -1.10 - 0.07 * f, 0)); r.turn("c%d" % f, Vector3(0, -0.80, 0))
	r.turn("t0", Vector3(0.10, 0.25, -0.42)); r.turn("t1", Vector3(0, 0, -0.42)); r.turn("t2", Vector3(0, 0, -0.30)); r.turn("fore", Basis(Quaternion(ARM.normalized(), Vector3(0, -0.10, 1).normalized())).get_euler()); r.pose(0.0, 0.0)
	for sd: float in [1.0, -1.0]: var m := MeshInstance3D.new(); m.mesh = hand(id); m.material_override = mat; m.transform = Transform3D(Basis.from_scale(Vector3(sd, 1, 1)), Vector3.ZERO) * Transform3D(Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0)).rotated(Vector3.BACK, -0.16) * Basis.from_scale(Vector3.ONE), Vector3(0.105, 0.14, 0)); home.add_child(m)
	return home
static func _less(u: PackedInt32Array, at: int) -> PackedInt32Array:
	for t in u.size(): u[t] -= at
	return u
