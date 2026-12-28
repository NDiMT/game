extends "res://dark/heroes/hero.gd"
## A living human. The bones are those of a hero (dark/heroes), so every weapon, deed and piece of armour of theirs works on him; what is new is the skin over them, a face that moves, hair, and clothes of townsfolk.
##   make(look, clothes)  look = {body, face, mix, skin, age, hair, haircol, beard, scar, eyes} (flesh.gd), clothes = one of CLOTHES or {is, dye}; may be called again at any time (creation)
##   pose(speed, dt)  every frame        look_at_point(p) in the world, Vector3.INF = nothing        say(on)  the mouth moves        mood(name) of MOODS        act(name): GESTURES, or the deeds of heroes/deeds.gd with a weapon
##   wear({helm chest hands feet}, now)  as dark/heroes/armour.gd        arm(id) a weapon of game/items.gd, "" none        anchors.head .hand_r .hand_l .arm        capsules() for light.bodies        near(bool) both levels by hand
const Flesh := preload("res://dark/people/flesh.gd")
const Mesh_ := preload("res://dark/hands/mesh.gd")
const CH := {"blinkl": 0, "blinkr": 1, "wide": 2, "squint": 3, "sorrow": 4, "frown": 5, "browl": 6, "browr": 7, "open": 8, "ee": 9, "oo": 10, "smile": 11, "sad": 12, "press": 13, "sneer": 14, "chin": 15}
const MOODS := {
	"calm": {"press": 0.08}, "sorrow": {"sorrow": 0.75, "sad": 0.45, "squint": 0.15, "press": 0.1}, "anger": {"frown": 0.85, "squint": 0.35, "press": 0.35, "sneer": 0.25}, "fear": {"sorrow": 0.6, "wide": 0.7, "browl": 0.4, "browr": 0.4, "ee": 0.2, "open": 0.12},
	"warm": {"smile": 0.55, "squint": 0.30, "sorrow": 0.12}, "dry": {"browl": 0.65, "smile": 0.18, "press": 0.15, "squint": 0.12}, "tired": {"blinkl": 0.28, "blinkr": 0.30, "sorrow": 0.25, "sad": 0.25}, "pain": {"frown": 0.6, "sorrow": 0.4, "squint": 0.75, "ee": 0.45, "sneer": 0.35}, "stern": {"frown": 0.45, "squint": 0.2, "press": 0.3}}
## what he wears by day: colours of cloth, second and third cloth, leather (linear); which skin shows; hair that a kerchief or a cap leaves
const CLOTHES := {
	"linen": {"dye": [Vector3(0.235, 0.200, 0.150), Vector3(0.150, 0.120, 0.082), Vector3(0.11, 0.09, 0.07), Vector3(0.060, 0.034, 0.018)], "bare": ["collar", "feet"], "stand": "rest", "neck": 0.14},
	"priest": {"dye": [Vector3(0.026, 0.023, 0.028), Vector3(0.300, 0.280, 0.235), Vector3(0.090, 0.010, 0.014), Vector3(0.032, 0.020, 0.014)], "bare": ["collar"], "stand": "clasp"},
	"smith": {"dye": [Vector3(0.052, 0.046, 0.042), Vector3(0.190, 0.160, 0.118), Vector3(0.050, 0.030, 0.020), Vector3(0.080, 0.040, 0.018)], "bare": ["collar"], "stand": "belt"},
	"widow": {"dye": [Vector3(0.032, 0.028, 0.040), Vector3(0.060, 0.052, 0.062), Vector3(0.110, 0.098, 0.088), Vector3(0.028, 0.020, 0.016)], "bare": ["collar"], "stand": "clasp", "hides": true},
	"elder": {"dye": [Vector3(0.066, 0.050, 0.032), Vector3(0.085, 0.030, 0.020), Vector3(0.050, 0.055, 0.060), Vector3(0.050, 0.030, 0.018)], "bare": ["collar"], "stand": "rest", "hides": true},
	"guard": {"dye": [Vector3(0.105, 0.080, 0.050), Vector3(0.040, 0.038, 0.040), Vector3(0.120, 0.014, 0.014), Vector3(0.058, 0.032, 0.016)], "bare": ["collar"], "stand": "rest", "hides": true}}
## where the fists are when nothing is in them: [middle of the fist, where the thumb points, where the back of the grip looks], right, left
const STANDS := {
	"rest": {"r": [Vector3(-0.214, 0.815, 0.085), Vector3(0.16, 0.16, 1.0), Vector3(-0.04, -1.0, 0.16)], "l": [Vector3(0.206, 0.800, 0.040), Vector3(-0.22, 0.04, 1.0), Vector3(0.05, -1.0, 0.04)]},
	"clasp": {"r": [Vector3(-0.040, 0.985, 0.225), Vector3(0.50, 0.55, 0.60), Vector3(0.62, -0.62, 0.35)], "l": [Vector3(0.030, 0.965, 0.255), Vector3(-0.50, 0.55, 0.60), Vector3(-0.62, -0.62, 0.35)], "c": Vector3(0.03, 0, 0)},
	"meek": {"r": [Vector3(-0.036, 0.880, 0.205), Vector3(0.58, 0.30, 0.76), Vector3(0.45, -0.85, 0.10)], "l": [Vector3(0.022, 0.862, 0.232), Vector3(-0.58, 0.30, 0.76), Vector3(-0.45, -0.85, 0.10)], "c": Vector3(0.05, 0, 0), "n": Vector3(0.05, 0, 0)},
	"belt": {"r": [Vector3(-0.128, 1.012, 0.190), Vector3(0.62, 0.42, 0.66), Vector3(0.55, -0.78, 0.10)], "l": [Vector3(0.206, 0.805, 0.055), Vector3(-0.22, 0.04, 1.0), Vector3(0.05, -1.0, 0.04)]}}
## what hands do while he talks: [seconds, [[from 0 to 1, how it gets there, goals], ..]] as in heroes/deeds.gd
const GESTURES := {
	"offer": [1.9, [[0.28, 0.8, {"r": [Vector3(-0.170, 1.100, 0.330), Vector3(-0.85, 0.35, 0.40), Vector3(0.10, -0.20, 1.0)], "n": Vector3(0.06, 0.05, 0.04)}], [0.70, 0.8, {"r": [Vector3(-0.180, 1.110, 0.335), Vector3(-0.85, 0.35, 0.40), Vector3(0.10, -0.20, 1.0)], "n": Vector3(0.04, 0.03, 0.03)}]]],
	"shrug": [1.3, [[0.35, 0.8, {"r": [Vector3(-0.330, 1.080, 0.220), Vector3(-0.90, 0.30, 0.30), Vector3(-0.2, -0.3, 1.0)], "l": [Vector3(0.330, 1.080, 0.220), Vector3(0.90, 0.30, 0.30), Vector3(0.2, -0.3, 1.0)], "n": Vector3(0.05, 0.10, 0.10)}], [0.6, 0.8, {"r": [Vector3(-0.325, 1.070, 0.220), Vector3(-0.90, 0.30, 0.30), Vector3(-0.2, -0.3, 1.0)], "l": [Vector3(0.325, 1.070, 0.220), Vector3(0.90, 0.30, 0.30), Vector3(0.2, -0.3, 1.0)], "n": Vector3(0.05, 0.10, 0.10)}]]],
	"point": [1.7, [[0.25, 0.8, {"r": [Vector3(-0.250, 1.280, 0.440), Vector3(0.05, 0.95, 0.20), Vector3(0.0, -0.15, 1.0)], "c": Vector3(0.0, 0.16, 0.0)}], [0.72, 0.8, {"r": [Vector3(-0.250, 1.285, 0.450), Vector3(0.05, 0.95, 0.20), Vector3(0.0, -0.15, 1.0)], "c": Vector3(0.0, 0.16, 0.0)}]]],
	"heart": [2.0, [[0.30, 0.8, {"r": [Vector3(0.020, 1.270, 0.200), Vector3(0.35, 0.90, 0.10), Vector3(0.93, -0.30, 0.05)], "n": Vector3(0.16, 0.0, 0.03)}], [0.72, 0.8, {"r": [Vector3(0.020, 1.268, 0.200), Vector3(0.35, 0.90, 0.10), Vector3(0.93, -0.30, 0.05)], "n": Vector3(0.18, 0.0, 0.03)}]]],
	"bow": [1.9, [[0.40, 0.8, {"c": Vector3(0.42, 0, 0), "n": Vector3(0.28, 0, 0), "h": Vector3(0.10, 0, 0)}], [0.60, 0.8, {"c": Vector3(0.42, 0, 0), "n": Vector3(0.28, 0, 0), "h": Vector3(0.10, 0, 0)}]]],
	"nod": [0.8, [[0.30, 0.8, {"n": Vector3(0.20, 0, 0)}], [0.62, 0.8, {"n": Vector3(-0.03, 0, 0)}]]], "shake": [1.1, [[0.22, 0.8, {"n": Vector3(0.05, 0.24, 0)}], [0.52, 0.8, {"n": Vector3(0.05, -0.22, 0)}], [0.78, 0.8, {"n": Vector3(0.03, 0.10, 0)}]]]}

## what stands in for a weapon in an empty hand, so that hero.gd need not know
class Empty extends Node3D:
	const TIP := {}
	var fam := "none"; var grade := 0; var charge := 0.0; var draw := 0.0; var loaded := false; var cock := 0.0; var pump := 0.0; var open := 0.0; var flare := 0.0; var spin := 0.0; var gauge := 0.0
	func setup(_id: String, _seat := 0) -> void: pass
	func pose(_dt: float) -> void: pass
	func lit() -> float: return 0.0
	func tip() -> Vector3: return global_position
	func colour() -> Vector3: return Vector3.ONE
	func blow() -> void: pass

## light for a talk: a candle low at one side, a cold edge from behind, and the light the hero carries steps back. side -1 or 1: where the candle is, seen by the one who looks; k: how bright. talk_over() puts it back
var _talk_light := []
func lit_for_talk(light: Node, eye: Vector3, side := -1.0, k := 1.0) -> void:
	talk_over(); var f: Vector3 = global_position + Vector3(0, 1.66 * _size, 0); var d := eye - f; d.y = 0.0; d = d.normalized() if d.length() > 0.01 else global_basis.z; var r := Vector3.UP.cross(d) * side
	var a: Variant = light.lamp(f + r * 0.62 + d * 0.34 + Vector3(0, -0.10, 0), Color(1.0, 0.55, 0.23), 0.80 * k, 3.4, true, 0.12, false); var b: Variant = light.lamp(f - r * 0.75 - d * 0.60 + Vector3(0, 0.32, 0), Color(0.36, 0.56, 1.0), 1.5 * k, 3.0, false, 0.0, false)
	_talk_light = [light, a, b, light.own]; light.own = light.own * 0.16
func talk_over() -> void:
	if _talk_light and is_instance_valid(_talk_light[0]): var l: Node = _talk_light[0]; l.own = _talk_light[3]; l.remove(_talk_light[1]); l.remove(_talk_light[2])
	_talk_light = []

var look := {}
var clothes := ""
var skin: MeshInstance3D
var hair: MeshInstance3D
var _under: MeshInstance3D                                      # sleeves under armour that has none
var flesh: ShaderMaterial
var does := PackedFloat32Array()                                 # what the face does now
var _want := PackedFloat32Array()
var _mood := {}
var _point := Vector3.INF
var _talk := false; var _say := 0.0; var _syl := 0.0; var _shape := {}
var _blink := 1.5; var _lid := 0.0; var _dart := Vector2.ZERO; var _next := 0.0; var _gaze := Vector2.ZERO; var _turn := Vector2.ZERO; var _woe := 0.0
var _stand: Dictionary = STANDS.rest
var _frame := Vector2.ONE                                       # how broad and deep the chest is, of that of a hero
var _bare := ["collar"]
var _hides := false
var _fist := 0.0
var _size := 1.0
var _made := ""

func make(l: Dictionary, wears: Variant = "linen") -> void:
	Light.begin(); var c: Dictionary = wears if wears is Dictionary else {"is": wears}; var name_ := str(c.get("is", "linen")); if not CLOTHES.has(name_): name_ = "linen"
	look = l.duplicate(); var w := Flesh.sex(look) == "woman"; _size = (0.935 if w else 1.0) * float(look.get("tall", 1.0)); tall = 1.8 * _size
	if name_ != clothes:
		for k in get_children(): k.queue_free()
		clothes = name_; cls = "cleric"; mat = Look.material(cls); mat.set_shader_parameter("dark_density", 128.0); mat.set_shader_parameter("who", 0); mat.set_shader_parameter("grade", 1); mat.set_shader_parameter("steel", Vector3(0.36, 0.38, 0.40))
		rig = Rig.new("people/" + clothes, mat); _mesh = MeshInstance3D.new(); _mesh.mesh = rig.mesh; _mesh.material_override = mat; _mesh.custom_aabb = AABB(Vector3(-1.3, -0.3, -1.3), Vector3(2.6, 3.0, 2.6)); add_child(_mesh); _under = MeshInstance3D.new(); _under.material_override = mat; _under.custom_aabb = _mesh.custom_aabb; _under.visible = false; add_child(_under)
		flesh = Flesh.material(); skin = MeshInstance3D.new(); hair = MeshInstance3D.new(); for m: MeshInstance3D in [skin, hair]: m.material_override = flesh; m.custom_aabb = _mesh.custom_aabb; add_child(m)
		_r = _place("handr", GRIP, HOLD); _l = _place("handl", GRIP * Vector3(-1, 1, 1), HOLD); anchors = {"hand_r": _r, "hand_l": _l, "head": _place("head", Vector3(0, 0.16, 0.02)), "arm": _place("chest", Vector3(0.33, 0.02, 0.17))}
		_fresh = 0; _made = ""; shield = null; weapon = null; _acts = []; var id := arm_id; arm_id = ""; _take(id); does.resize(16); _want.resize(16); if _mood.is_empty(): mood("calm")
	var o: Dictionary = CLOTHES[clothes]; mat.set_shader_parameter("dye", c.get("dye", o.dye)); _stand = STANDS[c.get("stand", look.get("stand", "meek" if w and clothes == "linen" else o.stand))]; _frame = Vector2(0.88, 0.94) if w else Vector2(0.95, 1.0); scale = Vector3.ONE * _size; _cover(); _dress = not worn.is_empty()
	if _dress: while _dress: _clothe()

func _cover() -> void:                                           # which skin shows, and is it hidden by a piece of armour
	var o: Dictionary = CLOTHES[clothes]; _bare = []; var open := true; var helm: String = Armour.parse(str(worn.get("helm", ""))).get("set", "")
	if helm != "": open = Armour.SETS[helm].open
	if str(worn.get("chest", "")) == "": _bare.append("collar")
	if "feet" in o.bare and str(worn.get("feet", "")) == "": _bare.append("feet")
	_hides = (o.get("hides", false) and helm == "") or helm != ""; look.cap = _hides; look.fist = 1.0 if _armed() else 0.34; look.shorn = 1.0 if _hides or str(look.get("hair", "")) != "" else float(look.get("shorn", 0.0)); var key := str([look, _bare, _hides, open, str(worn.get("hands", ""))]); if key == _made: return
	_made = key; var m := Flesh.body(look, _bare, str(worn.get("hands", "")) == "", o.get("neck", 0.105)); skin.mesh = m; skin.visible = open; var hl := look.duplicate(); if _hides: hl.hair = ""
	hair.mesh = Flesh.hair(hl, m); hair.visible = open and hair.mesh != null; Flesh.dress(flesh, look, m)
func _armed() -> bool: return weapon != null and weapon.fam != "none"
func _take(id: String) -> void:
	if id != "": var was := cls; super._take(id); cls = was; if _made != "": _cover()
	else:
		arm_id = ""; if weapon: weapon.queue_free()
		if shield: shield.queue_free(); shield = null
		weapon = Empty.new(); _r.add_child(weapon); if _made != "": _cover()
func arm(id: String) -> void: if id != arm_id: _take(id)
func _clothe() -> void:
	var m := "people/" + clothes; if not Armour.ready(m, worn): return
	_dress = false; _mesh.mesh = Armour.figure(m, worn); Armour.dress(mat, worn, (mat.get_shader_parameter("dye") as Array)[0]); _sleeves(); _cover()
## armour made for skeletons may have nothing between shoulder and elbow: there the sleeves of the garment stay on
static var _open := {}
static var _cut_sleeves := {}
func _sleeves() -> void:
	var s: String = Armour.parse(str(worn.get("chest", ""))).get("set", "")
	if s != "" and not _open.has(s):
		var a: Array = Armour._piece(s, 1).a; var n := 0; var seen := 0; for i in (a[0] as PackedVector3Array).size(): var v: Vector3 = a[0][i]; if v.y > 1.17 and v.y < 1.27 and absf(v.x) > 0.19: n += 1
		seen = n; _open[s] = seen < 24
	var on: bool = s != "" and _open[s]
	if on and not _cut_sleeves.has(clothes):
		var a: Array = rig.mesh.surface_get_arrays(0); var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var o := PackedInt32Array()
		for i in range(0, ix.size(), 3): if c[ix[i] * 4 + 2] in [rig.names.armr, rig.names.arml]: o.append_array([ix[i], ix[i + 1], ix[i + 2]])
		a[Mesh.ARRAY_INDEX] = o; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Armour.FLAGS); _cut_sleeves[clothes] = m
	_under.visible = on; if on: _under.mesh = _cut_sleeves[clothes]

func say(on: bool) -> void: _talk = on
func mood(n: String) -> void: _mood = MOODS.get(n, MOODS.calm)
func look_at_point(p: Vector3) -> void: _point = p
func act(n: String) -> void:
	if GESTURES.has(n): _acts.append([n, 0.0, GESTURES[n][0], GESTURES[n][1]])
	elif _armed(): super.act(n)

func pose(speed: float, a := 0.0, b := 0.0, c := -1.0) -> void:      # pose(speed, dt), or the hero's pose(speed, side, look_up, dt)
	var dt := a if c < 0.0 else c; var side := 0.0 if c < 0.0 else a; var up := 0.0 if c < 0.0 else b
	if _armed(): _lookout(dt); super.pose(speed, side, up, dt)
	else: _lookout(dt); _at_ease(speed, side, dt)
	_face(dt); var bones: Variant = rig._out; flesh.set_shader_parameter("bone", bones); if _hurt > 0.0 or _woe > 0.0: _woe = _hurt; flesh.set_shader_parameter("hurt", _hurt * _hurt)

## head and eyes go to a point: the eyes at once, the head after them and only as far as a neck goes
func _lookout(dt: float) -> void:
	var goal := Vector2.ZERO
	if _point != Vector3.INF and is_inside_tree():
		var d := (to_local(_point) - Vector3(0, 1.68, 0.05)); var z := maxf(0.05, Vector2(d.x, d.z).length()); goal = Vector2(atan2(d.x, d.z), atan2(d.y, z))
		if absf(goal.x) > 1.75: goal = Vector2.ZERO
	_turn = _turn.lerp(Vector2(clampf(goal.x, -1.15, 1.15) * 0.86, clampf(goal.y, -0.6, 0.6) * 0.80), 1.0 - exp(-dt * 5.0)); _gaze = _gaze.lerp((goal - _turn).clamp(Vector2(-0.52, -0.36), Vector2(0.52, 0.32)), 1.0 - exp(-dt * 22.0))
	_next -= dt; if _next <= 0.0: _next = randf_range(0.5, 2.4); _dart = Vector2(randf_range(-0.05, 0.05), randf_range(-0.03, 0.03)) if randf() < 0.8 or _point != Vector3.INF else Vector2(randf_range(-0.30, 0.30), randf_range(-0.14, 0.06))      # eyes are never still

func _at_ease(speed: float, side: float, dt: float) -> void:
	if _dress: _clothe()
	_t += dt; _fresh += 1; _since = 0.0; _speed = lerpf(_speed, speed, minf(1.0, dt * 10.0)); _side = lerpf(_side, side, minf(1.0, dt * 8.0)); var r := rig; r.rest(); var home := _stand
	var w := clampf(_speed / 5.0, 0.0, 1.0); var still := 1.0 - minf(1.0, w * 3.0); var per := lerpf(1.02, 0.60, w); _walk = fposmod(_walk + dt / per * minf(1.0, _speed * 1.2), 1.0); var br := sin(_t * 1.35); var s := sin(_walk * TAU); var c2 := cos(_walk * TAU * 2.0)
	var lean := sin(_t * 0.21 + _seat); lean = clampf(lean * 2.2, -1.0, 1.0)      # the weight rests on one leg, for a while on the other
	_cur = {"r": _grip(home.r), "l": _grip(home.l), "hp": Vector3(0.030 * lean * still, -0.014 - 0.006 * absf(lean) * still, 0.0), "h": Vector3(0, 0.07 * lean, 0.050 * lean) * still, "c": home.get("c", Vector3.ZERO) + Vector3(0.012 * br, -0.09 * lean, -0.075 * lean) * still, "n": home.get("n", Vector3.ZERO) * still + Vector3(-0.010 * br, 0.03 * sin(_t * 0.31), 0.040 * lean) * still, "fr": Vector3(0.022 - 0.012 * lean, 0, 0.055 - 0.05 * lean), "fl": Vector3(-0.022 - 0.012 * lean, 0, 0.055 + 0.05 * lean), "b": Vector3.ZERO, "j": Vector3.ZERO}
	for h: String in ["r", "l"]: _cur[h] = [_cur[h][0] + Vector3(0.0, 0.005 * br, 0.003 * br) * still, _cur[h][1]]
	if w > 0.02: var rest := STANDS.rest; var u := minf(1.0, w * 4.0); for h: String in ["r", "l"]: _cur[h] = mix(_cur[h], _grip(rest[h]), u)
	if w > 0.02: _run(w, s, c2, per, {"swing": 1.5})
	_cur.n += Vector3(-_turn.y * 0.75, _turn.x * 0.72, 0.0); _cur.c += Vector3(-_turn.y * 0.12, _turn.x * 0.28, 0.0)
	if _talk: _cur.n += Vector3(0.030 * sin(_t * 3.1) * sin(_t * 1.3), 0.030 * sin(_t * 1.9), 0.022 * sin(_t * 2.3 + 1.0)); _cur.c += Vector3(0.010 * sin(_t * 1.7), 0, 0)
	for g in _acts: g[1] += dt; _keys(clampf(g[1] / g[2], 0.0, 1.0), g[3])
	_acts = _acts.filter(func(g): return g[1] < g[2])
	var yaw := global_rotation.y if is_inside_tree() else 0.0; var spin := clampf(angle_difference(_yaw, yaw) / maxf(dt, 0.001), -6.0, 6.0); _yaw = yaw; var h := minf(dt, 0.03)
	_clv += ((0.55 * w + 0.04 * sin(_t * 1.1) + 0.10 * absf(s) * w - _cl) * 60.0 - _clv * 7.0) * h; _cl += _clv * h; _swv += ((-spin * 0.09 - _side * 0.35 + 0.02 * sin(_t * 0.9) - _sw) * 55.0 - _swv * 6.0) * h; _sw += _swv * h; _cl = clampf(_cl, -0.4, 1.4); _sw = clampf(_sw, -0.8, 0.8); _drape(w, s)
	r.shift("hips", _cur.hp + _cur.b); r.turn("hips", _cur.h); r.turn("chest", _cur.c); r.turn("head", _cur.n); r.size("chest", Vector3(_frame.x, 1.0, _frame.y)); r.size("head", Vector3(1.0 / _frame.x, 1.0, 1.0 / _frame.y)); var cj: Vector3 = r.joint[r.names.chest]
	for i in 2:
		var sd := -1.0 if i == 0 else 1.0; var n: String = "rl"[i]; var g: Array = _cur[n]; var q: Quaternion = g[1]; var p: Vector3 = g[0]; r.shift("arm" + n, Vector3(-sd * 0.013, -0.016, 0.004) * still)      # shoulders let go
		r.reach("arm" + n, "fore" + n, "hand" + n, p - cj - q * (GRIP * Vector3(-sd, 1, 1)), q, Vector3(sd * 0.45, -0.30, -0.90), "chest"); var ft: Array = _foot(_cur["f" + n], sd); r.reach("leg" + n, "shin" + n, "foot" + n, ft[0], ft[1], Vector3(sd * 0.22, 0.0, 1.0), "", Vector3(0, 0, 1))
	r.pose(dt, 9.0 if _fresh > 2 else 400.0, 9.0 if _fresh > 2 else 400.0)
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 4.0); mat.set_shader_parameter("hurt", _hurt * _hurt)

const SOUNDS := [{"open": 0.62}, {"open": 0.30, "ee": 0.55}, {"open": 0.34, "oo": 0.75}, {"open": 0.16, "ee": 0.35}, {"press": 0.55}, {"open": 0.45, "oo": 0.25}, {"open": 0.10, "chin": 0.35}]
func _face(dt: float) -> void:
	_want.fill(0.0); for k: String in _mood: _want[CH[k]] = _mood[k]
	_want[6] += 0.10 * sin(_t * 0.23 + 1.0); _want[7] += 0.10 * sin(_t * 0.19); _want[13] += 0.05 * sin(_t * 0.31)      # a face at rest is never still
	if _talk:                                                    # syllables, four or five in a second, with a rest now and then
		_syl -= dt
		if _syl <= 0.0: _syl = randf_range(0.11, 0.22); _shape = SOUNDS[randi() % SOUNDS.size()] if randf() > 0.12 else {}; if randf() < 0.10: _syl += 0.25; _shape = {}
		if randf() < dt * 0.8: _say = randf_range(0.2, 0.6)
		_say = maxf(0.0, _say - dt * 0.7); _want[6] += _say * 0.6; _want[7] += _say * 0.6; _want[13] *= 0.3
		for k: String in _shape: _want[CH[k]] += _shape[k]
	else: _shape = {}
	_want[2] += clampf(_gaze.y * 0.9, 0.0, 0.4); var down := clampf(-_gaze.y * 1.5, 0.0, 0.5); _want[0] += down; _want[1] += down      # lids follow the eyes
	_blink -= dt
	if _blink <= 0.0: _blink = randf_range(0.12, 0.3) if randf() < 0.15 else randf_range(1.8, 5.5); _lid = 0.19
	_lid = maxf(0.0, _lid - dt); var shut := sin(PI * clampf(_lid / 0.19, 0.0, 1.0)); var q := 1.0 - exp(-dt * 9.0); var lips := 1.0 - exp(-dt * 24.0)
	for i in 16: does[i] = lerpf(does[i], _want[i], lips if i >= 8 and i <= 13 and _talk else q)
	var o := does.duplicate(); o[0] = clampf(maxf(o[0], shut), 0.0, 1.0); o[1] = clampf(maxf(o[1], shut), 0.0, 1.0); flesh.set_shader_parameter("does", o); flesh.set_shader_parameter("gaze", _gaze + _dart)
func _process(dt: float) -> void:
	_since += dt
	if _since > 0.25 and is_visible_in_tree() and rig: pose(0.0, dt); _since = 0.3
