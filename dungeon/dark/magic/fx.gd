extends Node3D
## Everything small that flies apart in the dark look. Same calls as art/old/fx.gd (art/fx.gd forwards):
##   burst(place, number, speed)   throw(kind, place, number, way, wild, size, seconds)   ink(place, way, number)   stain(place, radius, seconds)
##   kinds: chip ink ember dust ice star spark life ring gold stain; and: ash smoke water cold splinter (wood) clay stone
##   shards(place, thing)   a thing of props.gd breaks      mark(place, radius, seconds, kind)   blood scorch water frost
## Five draws for all of it. Numbers are capped: with four players and eight monsters the oldest go first, the picture stays readable.
const Look := preload("res://dark/look.gd")
const Arc := preload("res://dark/magic/arc.gd")
const MOST := {"line": 200, "bit": 170, "puff": 56, "flash": 14, "stain": 26}
const THIN := [1.0, 0.7, 0.4]                                    # so much of the smoke by tier
#              draw, falls, drag, bounces, tail (seconds of its way that are seen), colour, own light
const WAYS := {"chip": ["bit", 14.0, 0.4, 0.38, 0.0, Color(0.36, 0.31, 0.24), 0.03], "stone": ["bit", 15.0, 0.3, 0.25, 0.0, Color(0.26, 0.25, 0.25), 0.03], "ink": ["bit", 12.0, 0.3, 0.0, 0.035, Color(0.30, 0.012, 0.016), 0.16], "ice": ["bit", 13.0, 0.3, 0.3, 0.0, Color(0.42, 0.72, 0.95), 0.75], "clay": ["bit", 14.0, 0.4, 0.3, 0.0, Color(0.55, 0.42, 0.34), 0.08], "splinter": ["bit", 12.0, 0.7, 0.3, 0.02, Color(0.46, 0.27, 0.14), 0.08], "gold": ["bit", 13.0, 0.3, 0.5, 0.0, Color(1.0, 0.62, 0.18), 0.55],
	"spark": ["line", 9.0, 1.2, 0.35, 0.034, Color(3.6, 2.0, 0.7), 0.0], "ember": ["line", -0.7, 1.7, 0.0, 0.03, Color(3.4, 0.95, 0.14), 0.0], "life": ["line", -0.9, 1.1, 0.0, 0.05, Color(1.5, 2.6, 0.8), 0.0], "cold": ["line", -0.2, 1.8, 0.0, 0.03, Color(0.7, 1.9, 3.2), 0.0], "water": ["line", 10.0, 0.2, 0.0, 0.03, Color(0.42, 0.58, 0.75), 0.0],
	"dust": ["puff", -0.3, 2.6, 0.0, 0.0, Color(0.20, 0.19, 0.18), 0.0], "smoke": ["puff", -0.12, 1.4, 0.0, 0.0, Color(0.95, 0.92, 0.95), 0.0], "ash": ["puff", -0.5, 1.6, 0.0, 0.0, Color(0.07, 0.065, 0.065), 0.0]}
const MARK := {"blood": 0.0, "scorch": 1.0, "water": 2.0, "frost": 3.0}
const THING := {"urn": ["clay", 34, 0.075], "keg": ["splinter", 34, 0.10], "coffin": ["stone", 36, 0.13], "cover": ["stone", 36, 0.13], "pillar": ["stone", 34, 0.09], "bones": ["chip", 24, 0.055], "candles": ["chip", 14, 0.035]}
var solid: RefCounted = null                                     # play.solid: how high the ground is
var wet := true                                                  # what hits the floor hard throws water up
var _all := {"line": [], "bit": [], "puff": [], "flash": [], "stain": []}
var _mm := {}
var _t := 0.0

func _init() -> void:
	var o := 9
	for k: String in ["stain", "puff", "bit", "line", "flash"]:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; var q: Mesh = QuadMesh.new()
		if k == "stain": q = PlaneMesh.new(); q.size = Vector2.ONE
		m.mesh = q; m.instance_count = MOST[k]; m.visible_instance_count = 0
		var x := MultiMeshInstance3D.new(); x.multimesh = m; x.material_override = Look.shader("magic/" + k); x.material_override.render_priority = 2 if k == "stain" else o; o += 1; x.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); add_child(x); _mm[k] = m
	add_to_group("fx")
func _floor(p: Vector3) -> float: return solid.floor_at(p) if solid else 0.0
func _wild(w: float) -> Vector3: return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * w
func _put(draw: String, x: Dictionary) -> void:
	var a: Array = _all[draw]
	var most: float = MOST[draw]; if draw == "puff": most *= THIN[Look.now.tier if Look.now else 0]      # smoke is the dearest: each puff is painted over the others
	while a.size() >= most: a.pop_front()
	x.l = x.all; a.append(x)

func throw(kind: String, p: Vector3, count: int, way := Vector3.ZERO, wild := 1.0, size := 0.05, life := 0.6) -> void:
	match kind:
		"star", "ring":
			for i in count: _put("flash", {"p": p, "v": Vector3.ZERO, "all": life * (1.0 + 0.3 * i), "s": size * (1.0 + 0.25 * i), "c": Color(1.45, 0.75, 0.26) if kind == "star" else Color(0.62, 0.44, 0.24), "k": 0.0 if kind == "star" else 1.0}); 
			return
		"stain": stain(p, size, life); return
	var w: Array = WAYS.get(kind, WAYS.chip); var low := _floor(p)
	for i in count: _put(w[0], {"p": p + _wild(minf(0.06, size)), "v": way * randf_range(0.6, 1.2) + _wild(wild), "all": life * randf_range(0.6, 1.25), "s": size * randf_range(0.6, 1.35), "c": w[5], "w": w, "low": low, "r": randf(), "ink": kind == "ink"})
func burst(p: Vector3, count: int, speed := 4.0) -> void:         # somebody falls apart
	throw("chip", p, count / 2, Vector3.UP * speed * 0.5, speed * 0.75, 0.045, 1.0); throw("ink", p, count, Vector3.UP * speed * 0.35, speed * 0.6, 0.028, 0.8); throw("dust", p, clampi(count / 5, 2, 5), Vector3.UP * 0.3, 0.7, 0.34, 1.0)
func ink(p: Vector3, way: Vector3, count: int) -> void: throw("ink", p, count, way, 1.5, 0.026, 0.9)
func stain(p: Vector3, r: float, life := 7.0) -> void: mark(p, r, life, "blood")
func mark(p: Vector3, r: float, life: float, kind: String) -> void:
	for x: Dictionary in _all.stain: if x.k == MARK[kind] and x.p.distance_squared_to(p) < r * r * 0.2 and x.s >= r * 0.8 and kind == "blood": x.l = maxf(x.l, x.all * 0.8); return      # no heap of puddles in one place
	_put("stain", {"p": Vector3(p.x, _floor(p) + 0.012 + 0.0004 * (_all.stain.size() % 9), p.z), "v": Vector3.ZERO, "all": life, "s": r, "k": MARK[kind], "r": randf(), "t": 0.0})
var _arcs := {}                                                  # who strikes -> arc.gd
func arc(who: Object, hilt: Vector3, point: Vector3, col := Color(1.6, 1.7, 1.8)) -> void:      # the light a blade draws: called each frame of a blow with the two ends of the blade; when the calls stop it fades and frees itself
	var id := who.get_instance_id(); var a: Variant = _arcs.get(id)
	if not is_instance_valid(a) or a.over(): for k: int in _arcs.keys(): if not is_instance_valid(_arcs[k]): _arcs.erase(k)
	if not is_instance_valid(a) or a.over(): a = Arc.new(); a.col = col; add_child(a); _arcs[id] = a
	a.edge(hilt, point)
func splash(p: Vector3, n: int, strong := 1.0) -> void:            # the floor is wet nearly everywhere
	if not wet: return
	var y := _floor(p) + 0.03
	for i in n: var a := randf() * TAU; throw("water", Vector3(p.x, y, p.z) + Vector3(cos(a), 0, sin(a)) * randf() * 0.25, 1, Vector3(cos(a) * 0.9, 2.2, sin(a) * 0.9) * strong, 0.4, 0.004, 0.42)
func shards(p: Vector3, thing: String) -> void:
	var w: Array = THING.get(thing, ["chip", 20, 0.06])
	for i in int(w[1]): var a := randf() * TAU; var h := randf(); throw(w[0], p + Vector3(cos(a) * 0.22, 0.1 + h * 0.8, sin(a) * 0.22), 1, Vector3(cos(a) * 2.4, 1.6 + 2.2 * h, sin(a) * 2.4), 0.7, w[2], 1.5)
	throw("dust", p + Vector3.UP * 0.35, 6, Vector3.UP * 0.4, 0.9, 0.55, 1.3); splash(p, 8)
	match thing:
		"urn": throw("ash", p + Vector3.UP * 0.3, 6, Vector3.UP * 0.3, 0.6, 0.6, 1.8); throw("chip", p + Vector3.UP * 0.3, 5, Vector3.UP * 2.0, 1.4, 0.035, 1.2)
		"coffin": throw("chip", p + Vector3.UP * 0.4, 10, Vector3.UP * 2.0, 1.6, 0.05, 1.4)
		"candles": throw("ember", p + Vector3.UP * 0.4, 10, Vector3.UP, 1.2, 0.01, 0.7)
		"keg": mark(p, 1.6, 9.0, "scorch")

func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt; var late: Array = []
	for draw: String in ["line", "bit", "puff"]:
		var a: Array = _all[draw]; if a.is_empty(): _mm[draw].visible_instance_count = 0; continue
		for x: Dictionary in a:
			var w: Array = x.w; x.v.y -= w[1] * dt; x.v *= maxf(0.0, 1.0 - w[2] * dt); x.p += x.v * dt; x.l -= dt
			if x.p.y < x.low + 0.015 and x.v.y < 0.0 and draw != "puff":
				x.p.y = x.low + 0.015
				if x.ink: x.l = 0.0; if x.r < 0.22: late.append(x.p)
				elif w[3] <= 0.0: x.l = 0.0
				else: x.v = Vector3(x.v.x * 0.5, -x.v.y * w[3] if x.v.y < -0.8 else 0.0, x.v.z * 0.5)
		a = a.filter(func(x): return x.l > 0.0); _all[draw] = a; var m: MultiMesh = _mm[draw]; var i := 0
		for x: Dictionary in a:
			var f: float = x.l / x.all; var w: Array = x.w; var c: Color = x.c
			if draw == "puff": var s: float = x.s * (0.5 + 1.0 * sqrt(1.0 - f)); m.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), x.p)); m.set_instance_custom_data(i, Color(c.r, c.g, c.b, f * 0.95))
			else:
				var tail: Vector3 = x.v * w[4] * minf(1.0, f * 1.6) + Vector3(0.0001, 0, 0)
				if draw == "line": var g := minf(1.0, f * 1.5); m.set_instance_transform(i, Transform3D(Basis(tail, Vector3(0, minf(x.s * 0.28, 0.022), 0), Vector3(0, 0, 0.001)), x.p)); m.set_instance_custom_data(i, Color(c.r * g, c.g * g * g, c.b * g * g, 1.0) if c.r > c.b else Color(c.r * g * g, c.g * g, c.b * g, 1.0))
				else: m.set_instance_transform(i, Transform3D(Basis(tail, Vector3(0, x.s * (0.22 if x.ink else 0.5) * minf(1.0, f * 4.0), 0), Vector3(0, 0, 0.001)), x.p)); m.set_instance_custom_data(i, Color(c.r, c.g, c.b, w[6]) * Color(1, 1, 1, 1))
			i += 1
		m.visible_instance_count = i
	for p: Vector3 in late: stain(p, randf_range(0.10, 0.24), 9.0)
	var n := 0; var fl: MultiMesh = _mm.flash; var a2: Array = _all.flash
	for x: Dictionary in a2: x.l -= dt
	a2 = a2.filter(func(x): return x.l > 0.0); _all.flash = a2
	for x: Dictionary in a2: fl.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * x.s), x.p)); fl.set_instance_custom_data(n, Color(x.c.r, x.c.g, x.c.b, x.k + clampf(1.0 - x.l / x.all, 0.0, 0.99))); n += 1
	fl.visible_instance_count = n; n = 0; var st: MultiMesh = _mm.stain; var a3: Array = _all.stain
	for x: Dictionary in a3: x.l -= dt; x.t += dt
	a3 = a3.filter(func(x): return x.l > 0.0); _all.stain = a3
	for x: Dictionary in a3: st.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(x.s * 2.0, 1, x.s * 2.0) * (0.75 + 0.25 * minf(1.0, x.t * 5.0))), x.p)); st.set_instance_custom_data(n, Color(x.r, minf(1.0, x.l / minf(3.0, x.all * 0.5)), x.k, x.t)); n += 1
	st.visible_instance_count = n
