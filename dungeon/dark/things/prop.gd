extends Node3D
## Picture of one thing (see props.gd). Brings its flames and its lamp along.
const Mesh_ := preload("res://dark/arms/mesh.gd")
const Look := preload("res://dark/look.gd")
const Glow := preload("res://dark/things/glow.gd")
const CANDLE := Color(1.0, 0.58, 0.24)
const COLD := Color(0.42, 0.78, 1.0)
#            lamp: where, colour, strength, reach, flicker
const LAMP := {"candles": [Vector3(0, 0.75, 0.15), CANDLE, 2.6, 5.0, 0.6], "wheel": [Vector3(0, 0.45, 0), CANDLE, 9.0, 9.0, 0.5], "shrine": [Vector3(0, 1.50, 0.42), COLD, 5.5, 6.5, 0.8], "keg": [Vector3(0, 0.95, 0.35), Color(1.0, 0.24, 0.05), 3.0, 4.0, 1.6], "stall": [Vector3(-0.50, 1.55, 0.30), CANDLE, 6.0, 6.0, 0.5], "spikes": [Vector3(0, 0.25, 0), Color(1.0, 0.18, 0.03), 0.0, 3.2, 0.6]}
static var _flat: Dictionary = {}
var kind := ""
var mat: ShaderMaterial
var lid: Node3D
var who: Node3D                                                 # somebody who belongs to it
var _light: Node
var _lamp := 0
var _power := 0.0
var _near := 0.0
var _want := 0.0
var _k := 0.0
var _t := 0.0

static func h11(n: float) -> float: return fposmod(sin(n * 127.1) * 43758.5453, 1.0)
static func wicks(kind_: String) -> Array:                       # [place of the flame's foot, width, height, squares across, calm]  as in sdf/rooms.glsl
	var o := []
	match kind_:
		"candles":
			for i in 13:
				var r := 0.066 * sqrt(float(i)) * 1.15; var a := i * 2.4 + 0.5; var h := 0.10 + 0.44 * h11(i * 1.7 + 0.6) * (1.0 - r * 1.9)
				if i not in [3, 6, 10]: o.append([Vector3(cos(a) * r, h - 0.012, sin(a) * 0.85 * r), 0.062, 0.13, 7.0, 1.0])
		"wheel":
			for i in 8:
				if i == 5: continue
				var a := (i - 4 + 0.5) * PI / 4; o.append([Vector3(cos(a) * 0.92, 0.08 + 0.15 + 0.09 * h11(i - 4 + 3.0), sin(a) * 0.92), 0.075, 0.15, 7.0, 1.0])
		"shrine":
			o.append([Vector3(0, 1.05, 0.13), 0.62, 0.95, 26.0, 2.0])
			for i in 3: var j := i - 1.5; var l: float = [0.80, 1.0, 0.95][i]; o.append([Vector3(j * 0.208, 1.24 + 0.61 * l + 0.115, -0.03 + 0.02 * absf(j)), 0.060, 0.13, 7.0, 1.0])
			for i in 7:
				var a := -1.35 + i * 0.45; var r := 0.70 + 0.12 * h11(i * 3.0)
				if i not in [2, 5]: o.append([Vector3(sin(a) * r, 0.07 + 0.17 * h11(i * 1.9), cos(a) * r - 0.05), 0.058, 0.12, 7.0, 1.0])
		"keg": o.append([Vector3(0.04, 0.86, 0.03), 0.24, 0.40, 13.0, 0.0])
		"stall": o.append([Vector3(-0.72, 1.36, 0.06), 0.075, 0.15, 7.0, 1.0])
	return o

func setup(t: Dictionary) -> void:
	kind = t.kind; mat = Look.shader("things/thing"); mat.set_shader_parameter("dark_density", 56.0); if not t.get("laid", false): part(kind)      # laid: the room draws it (dark/rooms/view.gd), here are only its flames
	match kind:
		"chest": lid = part("chest_lid"); lid.position = Vector3(0, 0.47, -0.275)
		"spikes": lid = part("spike"); lid.position.y = -0.92; lid.visible = false; mat.set_shader_parameter("heat", 0.0)
		"stall": if not t.has("later"): guest()
	var w := wicks(kind); if not w.is_empty(): add_child(flames(w))
	set_process(kind in ["chest", "spikes", "keg", "shrine", "stall"])
func guest() -> void: who = load("res://dark/things/merchant.gd").new(); add_child(who); who.position = Vector3(0, 0, -0.80)      # the merchant; a piece of work of its own when a room is made (later)
static func flames(w: Array) -> MultiMeshInstance3D:
	var q: QuadMesh = _flat.get_or_add("q", QuadMesh.new()); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = w.size(); var box := AABB()
	for i in w.size(): var p: Vector3 = w[i][0]; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(w[i][1], w[i][2], 1)), p)); mm.set_instance_custom_data(i, Color(fmod(i * 0.618 + 0.13, 1.0), w[i][3], w[i][4], 0)); box = AABB(p, Vector3.ZERO) if i == 0 else box.expand(p)
	if not _flat.has("m"): _flat.m = Look.shader("things/fire")
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = _flat.m; m.custom_aabb = box.grow(1.0); return m
func part(id: String) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Mesh_.mesh("things/" + id); m.material_override = mat; add_child(m); return m

func _ready() -> void:
	_light = Glow.of(self); if not LAMP.has(kind): return
	var l: Array = LAMP[kind]; _power = l[2]; _lamp = Glow.lamp(_light, global_transform * (l[0] as Vector3), l[1], _power, l[3], l[4], kind != "spikes")
func _exit_tree() -> void: Glow.remove(_light, _lamp); _lamp = 0

func act(name_: String, k: float) -> void:
	if who: who.act(name_, k)
	if name_ == "lift": _want = k; set_process(true)
	match [kind, name_]:
		["spikes", "up"]:                                             # up to .18: they are coming
			_k = k; lid.visible = k > 0.001; var warn := clampf(k / 0.18, 0.0, 1.0); lid.position.y = lerpf(-0.90, 0.0, k) if k >= 0.18 else -0.90 + 0.10 * warn
		["chest", "open"]:
			lid.rotation.x = -1.95 * smoothstep(0.0, 1.0, k)
			if k > 0.0 and _lamp == 0: _lamp = Glow.lamp(_light, global_transform * Vector3(0, 0.85, 0.15), Color(1.0, 0.70, 0.26), 0.0, 5.0, 0.5)
			Glow.power(_light, _lamp, 7.0 * k)
		["shrine", "used"]: _k = 1.0
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt; _near = move_toward(_near, _want, dt * 4.0); mat.set_shader_parameter("lift", _near)
	match kind:
		"keg": mat.set_shader_parameter("heat", 2.0 + 0.9 * sin(_t * 3.1)); Glow.power(_light, _lamp, _power * (1.0 + 0.45 * sin(_t * 3.1) + 0.2 * sin(_t * 7.7)))
		"spikes":
			var warn := clampf(_k / 0.18, 0.0, 1.0) if _k < 0.9 else 0.35; mat.set_shader_parameter("heat", 2.8 * warn); Glow.power(_light, _lamp, 6.0 * warn)
			if _k > 0.0 and _k < 0.18: lid.position.x = 0.006 * sin(_t * 71.0); lid.position.z = 0.006 * sin(_t * 57.0)
		"shrine": _k = maxf(0.0, _k - dt * 0.4); Glow.power(_light, _lamp, _power * (1.0 + _k * 2.5))
	if _near == _want and kind not in ["keg", "spikes", "shrine", "stall"]: set_process(false)

func smash() -> void:                                            # shards of its own stuff, then nothing is left standing
	var fx := get_tree().get_first_node_in_group("fx")
	if fx and "n" in fx and fx.n: fx = fx.n                             # art/fx.gd carries dark/magic/fx.gd
	if fx and fx.has_method("shards"): fx.shards(global_position, kind)
	if kind == "keg": preload("res://dark/magic/spells.gd").keg = global_position
	queue_free()
