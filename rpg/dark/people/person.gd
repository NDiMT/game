extends "res://dark/heroes/hero.gd"
## A living human. The bones are those of a hero (dark/heroes), so every weapon, deed and piece of armour of theirs works on him; what is new is the skin over them, a face that moves, hair, and clothes of townsfolk.
##   make(look, clothes)  look = {body, face, mix, skin, age, hair, haircol, beard, scar, eyes} (flesh.gd), clothes = one of CLOTHES or {is, dye}; may be called again at any time (creation)
##   pose(speed, dt)  every frame        look_at_point(p) in the world, Vector3.INF = nothing        say(on)  the mouth moves        mood(name) of MOODS        act(name): GESTURES, or the deeds of heroes/deeds.gd with a weapon
##   sit(on, seat m)  on a bench behind his knees, his origin stays where his feet would be under him        idle("count" "lean" "work" "")  what he does when nobody speaks        look.rest = his face at rest {channel: k}, look.stoop, look.broad
##   clothes may say {"with": {name of THINGS: dye or null}}: hats, spectacles, what he carries
##   wear({helm chest hands feet}, now)  as dark/heroes/armour.gd        arm(id) a weapon of game/items.gd, "" none        anchors.head .hand_r .hand_l .arm        capsules() for light.bodies        near(bool) both levels by hand
const Flesh := preload("res://dark/people/flesh.gd")
const Mesh_ := preload("res://dark/hands/mesh.gd")
const CH := {"blinkl": 0, "blinkr": 1, "wide": 2, "squint": 3, "sorrow": 4, "frown": 5, "browl": 6, "browr": 7, "open": 8, "ee": 9, "oo": 10, "smile": 11, "sad": 12, "press": 13, "sneer": 14, "chin": 15}
const MOODS := {                                                # laid over the face he has at rest (look.rest, or REST): nobody is stern by nature
	"calm": {}, "sorrow": {"sorrow": 0.70, "sad": 0.35, "squint": 0.10}, "anger": {"frown": 0.80, "squint": 0.35, "press": 0.35, "sneer": 0.10}, "fear": {"sorrow": 0.6, "wide": 0.7, "browl": 0.4, "browr": 0.4, "ee": 0.12, "open": 0.06},
	"warm": {"smile": 0.50, "squint": 0.28, "sorrow": 0.12, "browl": 0.1, "browr": 0.1}, "dry": {"browl": 0.75, "smile": 0.20, "press": 0.12, "squint": 0.12}, "tired": {"blinkl": 0.24, "blinkr": 0.26, "sorrow": 0.30, "sad": 0.15}, "pain": {"frown": 0.6, "sorrow": 0.4, "squint": 0.75, "ee": 0.35, "sneer": 0.2}, "stern": {"frown": 0.40, "squint": 0.2, "press": 0.25}}
const REST := {"smile": 0.10, "sorrow": 0.12, "browl": 0.06, "browr": 0.10, "press": 0.04}
## what one wears on the head, carries and holds: mesh/t_<name>.json (sdf/things.glsl): [where: head chest right left, first dye, hides the hair on top]
const THINGS := {
	"cap": ["head", Vector3(0.200, 0.020, 0.016), true], "pot": ["head", Vector3(0.10, 0.09, 0.08), true], "kerchief": ["head", Vector3(0.09, 0.08, 0.07), true], "rag": ["head", Vector3(0.115, 0.112, 0.108), true], "specs": ["head", Vector3.ONE, false],
	"scales": ["chest", Vector3.ONE, false], "blanket": ["chest", Vector3(0.150, 0.080, 0.040), false],
	"shovel": ["right", Vector3.ONE, false], "pole": ["right", Vector3.ONE, false], "stick": ["right", Vector3.ONE, false], "hammer": ["right", Vector3.ONE, false], "lantern": ["left", Vector3.ONE, false]}
## what he wears by day: colours of cloth, second and third cloth, leather (linear); which skin shows; hair that a kerchief or a cap leaves
const CLOTHES := {
	"linen": {"dye": [Vector3(0.235, 0.200, 0.150), Vector3(0.150, 0.120, 0.082), Vector3(0.11, 0.09, 0.07), Vector3(0.060, 0.034, 0.018)], "bare": ["collar", "feet"], "stand": "rest", "neck": 0.14},
	"priest": {"dye": [Vector3(0.026, 0.023, 0.028), Vector3(0.300, 0.280, 0.235), Vector3(0.090, 0.010, 0.014), Vector3(0.032, 0.020, 0.014)], "bare": ["collar"], "stand": "clasp"},
	"smith": {"dye": [Vector3(0.052, 0.046, 0.042), Vector3(0.190, 0.160, 0.118), Vector3(0.050, 0.030, 0.020), Vector3(0.080, 0.040, 0.018)], "bare": ["collar"], "stand": "belt"},
	"widow": {"dye": [Vector3(0.032, 0.028, 0.040), Vector3(0.060, 0.052, 0.062), Vector3(0.110, 0.098, 0.088), Vector3(0.028, 0.020, 0.016)], "bare": ["collar"], "stand": "clasp", "with": {"kerchief": null}},
	"elder": {"dye": [Vector3(0.066, 0.050, 0.032), Vector3(0.085, 0.030, 0.020), Vector3(0.050, 0.055, 0.060), Vector3(0.050, 0.030, 0.018)], "bare": ["collar"], "stand": "rest"},
	"guard": {"dye": [Vector3(0.105, 0.080, 0.050), Vector3(0.040, 0.038, 0.040), Vector3(0.120, 0.014, 0.014), Vector3(0.058, 0.032, 0.016)], "bare": ["collar"], "stand": "rest", "with": {"pot": null}},
	"vest": {"dye": [Vector3(0.180, 0.155, 0.115), Vector3(0.105, 0.075, 0.045), Vector3(0.125, 0.060, 0.040), Vector3(0.110, 0.085, 0.060)], "bare": ["collar"], "stand": "rest", "with": {"blanket": null}},
	"coat": {"dye": [Vector3(0.100, 0.066, 0.038), Vector3(0.070, 0.066, 0.062), Vector3(0.180, 0.165, 0.140), Vector3(0.050, 0.030, 0.018)], "bare": ["collar"], "stand": "rest"}}
## where the fists are when nothing is in them: [middle of the fist, where the thumb points, where the back of the grip looks], right, left
const STANDS := {
	"rest": {"r": [Vector3(-0.236, 0.800, 0.055), Vector3(0.10, 0.06, 1.0), Vector3(-0.10, -1.0, 0.06)], "l": [Vector3(0.232, 0.795, 0.030), Vector3(-0.14, 0.02, 1.0), Vector3(0.10, -1.0, 0.02)]},
	"clasp": {"r": [Vector3(-0.008, 0.985, 0.215), Vector3(0.50, 0.55, 0.60), Vector3(0.62, -0.62, 0.35)], "l": [Vector3(0.004, 0.965, 0.250), Vector3(-0.50, 0.55, 0.60), Vector3(-0.62, -0.62, 0.35)], "c": Vector3(0.03, 0, 0)},
	"meek": {"r": [Vector3(-0.036, 0.880, 0.205), Vector3(0.58, 0.30, 0.76), Vector3(0.45, -0.85, 0.10)], "l": [Vector3(0.022, 0.862, 0.232), Vector3(-0.58, 0.30, 0.76), Vector3(-0.45, -0.85, 0.10)], "c": Vector3(0.05, 0, 0), "n": Vector3(0.05, 0, 0)},
	"prop": {"r": [Vector3(-0.270, 1.110, 0.235), Vector3(0.05, 1.0, -0.10), Vector3(0.30, 0.10, 1.0)], "l": [Vector3(0.232, 0.795, 0.030), Vector3(-0.14, 0.02, 1.0), Vector3(0.10, -1.0, 0.02)]},      # a shovel or a pole stands beside him
	"cane": {"r": [Vector3(-0.170, 0.885, 0.220), Vector3(0.0, 1.0, -0.06), Vector3(0.35, 0.06, 1.0)], "l": [Vector3(0.150, 0.960, 0.165), Vector3(-0.80, 0.30, 0.50), Vector3(-0.55, -0.80, 0.15)]},
	"lamp": {"r": [Vector3(-0.236, 0.800, 0.055), Vector3(0.10, 0.06, 1.0), Vector3(-0.10, -1.0, 0.06)], "l": [Vector3(0.245, 0.985, 0.215), Vector3(-0.30, 0.10, 1.0), Vector3(0.0, -1.0, 0.10)]},
	"tool": {"r": [Vector3(-0.232, 0.830, 0.090), Vector3(0.10, -0.25, 1.0), Vector3(0.0, -1.0, -0.25)], "l": [Vector3(0.150, 1.010, 0.165), Vector3(-0.72, 0.42, 0.50), Vector3(-0.60, -0.78, 0.10)]},
	"lap": {"r": [Vector3(-0.075, 1.010, 0.250), Vector3(0.62, 0.10, 0.78), Vector3(0.20, -0.95, 0.10)], "l": [Vector3(0.070, 1.000, 0.255), Vector3(-0.62, 0.10, 0.78), Vector3(-0.20, -0.95, 0.10)], "c": Vector3(0.12, 0, 0)},
	"belt": {"r": [Vector3(-0.128, 1.012, 0.190), Vector3(0.62, 0.42, 0.66), Vector3(0.55, -0.78, 0.10)], "l": [Vector3(0.206, 0.805, 0.055), Vector3(-0.22, 0.04, 1.0), Vector3(0.05, -1.0, 0.04)]}}
## what hands do while he talks: [seconds, [[from 0 to 1, how it gets there, goals], ..]] as in heroes/deeds.gd
const GESTURES := {
	"offer": [1.9, [[0.28, 0.8, {"r": [Vector3(-0.170, 1.100, 0.330), Vector3(-0.85, 0.35, 0.40), Vector3(0.10, -0.20, 1.0)], "n": Vector3(0.06, 0.05, 0.04)}], [0.70, 0.8, {"r": [Vector3(-0.180, 1.110, 0.335), Vector3(-0.85, 0.35, 0.40), Vector3(0.10, -0.20, 1.0)], "n": Vector3(0.04, 0.03, 0.03)}]]],
	"shrug": [1.3, [[0.35, 0.8, {"r": [Vector3(-0.330, 1.080, 0.220), Vector3(-0.90, 0.30, 0.30), Vector3(-0.2, -0.3, 1.0)], "l": [Vector3(0.330, 1.080, 0.220), Vector3(0.90, 0.30, 0.30), Vector3(0.2, -0.3, 1.0)], "n": Vector3(0.05, 0.10, 0.10)}], [0.6, 0.8, {"r": [Vector3(-0.325, 1.070, 0.220), Vector3(-0.90, 0.30, 0.30), Vector3(-0.2, -0.3, 1.0)], "l": [Vector3(0.325, 1.070, 0.220), Vector3(0.90, 0.30, 0.30), Vector3(0.2, -0.3, 1.0)], "n": Vector3(0.05, 0.10, 0.10)}]]],
	"point": [1.7, [[0.25, 0.8, {"r": [Vector3(-0.250, 1.280, 0.440), Vector3(0.05, 0.95, 0.20), Vector3(0.0, -0.15, 1.0)], "c": Vector3(0.0, 0.16, 0.0)}], [0.72, 0.8, {"r": [Vector3(-0.250, 1.285, 0.450), Vector3(0.05, 0.95, 0.20), Vector3(0.0, -0.15, 1.0)], "c": Vector3(0.0, 0.16, 0.0)}]]],
	"heart": [2.0, [[0.30, 0.8, {"r": [Vector3(0.020, 1.270, 0.200), Vector3(0.35, 0.90, 0.10), Vector3(0.93, -0.30, 0.05)], "n": Vector3(0.16, 0.0, 0.03)}], [0.72, 0.8, {"r": [Vector3(0.020, 1.268, 0.200), Vector3(0.35, 0.90, 0.10), Vector3(0.93, -0.30, 0.05)], "n": Vector3(0.18, 0.0, 0.03)}]]],
	"bow": [1.9, [[0.40, 0.8, {"c": Vector3(0.42, 0, 0), "n": Vector3(0.28, 0, 0), "h": Vector3(0.10, 0, 0)}], [0.60, 0.8, {"c": Vector3(0.42, 0, 0), "n": Vector3(0.28, 0, 0), "h": Vector3(0.10, 0, 0)}]]],
	"count": [3.4, [[0.16, 0.8, {"r": [Vector3(-0.215, 1.660, 0.330), Vector3(0.05, 0.55, -0.80), Vector3(0.05, 0.80, 0.55)], "n": Vector3(-0.42, 0.10, 0.0), "c": Vector3(-0.08, 0.06, 0)}], [0.36, 0.8, {"r": [Vector3(-0.120, 1.690, 0.340), Vector3(0.05, 0.55, -0.80), Vector3(0.05, 0.80, 0.55)], "n": Vector3(-0.44, -0.04, 0.0), "c": Vector3(-0.08, 0.02, 0)}], [0.56, 0.8, {"r": [Vector3(-0.030, 1.670, 0.345), Vector3(0.05, 0.55, -0.80), Vector3(0.05, 0.80, 0.55)], "n": Vector3(-0.42, -0.18, 0.0), "c": Vector3(-0.08, -0.04, 0)}], [0.74, 0.8, {"r": [Vector3(-0.060, 1.720, 0.340), Vector3(0.05, 0.55, -0.80), Vector3(0.05, 0.80, 0.55)], "n": Vector3(-0.50, -0.10, 0.0), "c": Vector3(-0.10, 0, 0)}]]],
	"laugh": [1.5, [[0.16, 0.8, {"c": Vector3(-0.09, 0, 0), "n": Vector3(-0.16, 0, 0.05)}], [0.32, 0.8, {"c": Vector3(-0.02, 0, 0), "n": Vector3(-0.06, 0, 0.05)}], [0.48, 0.8, {"c": Vector3(-0.08, 0, 0), "n": Vector3(-0.14, 0, 0.05)}], [0.64, 0.8, {"c": Vector3(-0.01, 0, 0), "n": Vector3(-0.04, 0, 0.04)}]]],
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
	k *= lerpf(1.12, 0.70, clampf((float((flesh.get_shader_parameter("tone") as Vector3).x) - 0.10) / 0.35, 0.0, 1.0)) if flesh else 1.0      # a pale face needs less of it
	talk_over(); var f: Vector3 = global_position + Vector3(0, _eyes() + 0.03 - 0.15 * smoothstep(0.0, 1.0, _down), 0); var d := eye - f; d.y = 0.0; d = d.normalized() if d.length() > 0.01 else global_basis.z; var r := Vector3.UP.cross(d) * side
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
var _things := {}                                               # name -> what he has with him
var _lamp: Node3D; var _lamp_v := Vector2.ZERO; var _lamp_a := Vector2.ZERO
var _sits := false; var _seat_h := 0.46; var _down := 0.0
var _idle := ""; var _idle_t := 4.0
var _with := {}

func make(l: Dictionary, wears: Variant = "linen") -> void:
	Light.begin(); var c: Dictionary = wears if wears is Dictionary else {"is": wears}; var name_ := str(c.get("is", "linen")); if not CLOTHES.has(name_): name_ = "linen"
	look = l.duplicate(); var w := Flesh.sex(look) == "woman"; _size = (0.935 if w else 1.0) * float(look.get("tall", 1.0)); tall = 1.8 * _size
	if name_ != clothes:
		for k in get_children(): k.queue_free()
		clothes = name_; cls = "cleric"; mat = Look.material(cls); mat.set_shader_parameter("dark_density", 128.0); mat.set_shader_parameter("who", 0); mat.set_shader_parameter("folk", 1); mat.set_shader_parameter("grade", 1); mat.set_shader_parameter("steel", Vector3(0.36, 0.38, 0.40))
		rig = Rig.new("people/" + clothes, mat); _mesh = MeshInstance3D.new(); _mesh.mesh = rig.mesh; _mesh.material_override = mat; _mesh.custom_aabb = AABB(Vector3(-1.3, -0.3, -1.3), Vector3(2.6, 3.0, 2.6)); add_child(_mesh); _under = MeshInstance3D.new(); _under.material_override = mat; _under.custom_aabb = _mesh.custom_aabb; _under.visible = false; add_child(_under)
		flesh = Flesh.material(); skin = MeshInstance3D.new(); hair = MeshInstance3D.new(); for m: MeshInstance3D in [skin, hair]: m.material_override = flesh; m.custom_aabb = _mesh.custom_aabb; add_child(m)
		_r = _place("handr", PALM, HOLD); _l = _place("handl", PALM * Vector3(-1, 1, 1), HOLD); anchors = {"hand_r": _r, "hand_l": _l, "head": _place("head", Vector3(0, 0.16, 0.02)), "arm": _place("chest", Vector3(0.33, 0.02, 0.17))}
		_fresh = 0; _made = ""; _things = {}; _lamp = null; shield = null; weapon = null; _acts = []; var id := arm_id; arm_id = ""; _take(id); does.resize(16); _want.resize(16); if _mood.is_empty(): mood("calm")
	var o: Dictionary = CLOTHES[clothes]; mat.set_shader_parameter("dye", c.get("dye", o.dye)); _stand = STANDS[c.get("stand", look.get("stand", _stands_with(c.get("with", {}), "meek" if w and clothes == "linen" else o.stand)))]; _frame = Vector2(0.88, 0.94) if w else Vector2(0.95, 1.0); _frame = _frame / _wide(); scale = Vector3(_wide(), 1.0, _wide()) * _size; _have((c.get("with", o.get("with", {})) as Dictionary)); _cover(); _dress = not worn.is_empty()
	if _dress: while _dress: _clothe()

func _wide() -> float: return float(look.get("broad", 1.0))
static func _stands_with(w: Dictionary, else_: String) -> String: return "prop" if w.has("shovel") or w.has("pole") else "cane" if w.has("stick") else "lamp" if w.has("lantern") else "tool" if w.has("hammer") else else_
func _have(w: Dictionary) -> void:                               # hats and tools: each a small mesh of its own that hangs on a bone
	if w == _with and not _things.is_empty() or w.is_empty() and _things.is_empty(): _with = w; return
	for k: String in _things: var n: Node3D = _things[k]; rig._hang = rig._hang.filter(func(h: Array) -> bool: return h[1] != n); n.queue_free()
	_things = {}; _lamp = null; _with = w.duplicate()
	for k: String in w:
		if not THINGS.has(k): continue
		var t: Array = THINGS[k]; var m := Look.material("cleric"); m.set_shader_parameter("dark_density", 128.0); m.set_shader_parameter("who", 0); m.set_shader_parameter("folk", 2 if k == "blanket" else 1); m.set_shader_parameter("grade", 1); m.set_shader_parameter("steel", Vector3(0.36, 0.38, 0.40)); m.set_shader_parameter("spell", Vector3(1.0, 0.56, 0.20)); m.set_shader_parameter("lit", 3.2)
		var d: Variant = w[k]; var one: Vector3 = d[0] if d is Array else d if d is Vector3 else t[1]; m.set_shader_parameter("dye", [one, d[1] if d is Array else one * 0.4, one, Vector3(0.050, 0.030, 0.018)])
		var i := MeshInstance3D.new(); i.mesh = Mesh_.mesh("people/t_" + k); i.material_override = m
		match t[0]:
			"head", "chest": var h: Node3D = _place(t[0], -rig.joint[rig.names[t[0]]]); h.add_child(i); _things[k] = h
			_:
				var h: Node3D = _place("handr" if t[0] == "right" else "handl", PALM * Vector3(1 if t[0] == "right" else -1, 1, 1), HOLD); h.add_child(i); _things[k] = h
				if k == "lantern": _lamp = i
func sit(on := true, seat := 0.46) -> void: _sits = on; _seat_h = seat
const BENCH := 0.50                                              # who stands at a spot called bench sits down on what is so far behind him
func _benched() -> bool: var a: Variant = get_parent().get("at") if get_parent() else null; return a is String and (a as String).get_slice(".", (a as String).get_slice_count(".") - 1) == "bench"
var eyes: float: get = _eyes                                     # how high his eyes are now
func _eyes() -> float: return 1.63 * _size - ((0.815 * _size - _seat_h) - 0.15) * smoothstep(0.0, 1.0, _down) - 0.07 * float(look.get("stoop", 0.0))      # 0.15: the bench is further away than his spot, so one must aim higher
func idle(what := "") -> void: _idle = what if what != "" else str(look.get("idle", "")); _idle_t = randf_range(1.0, 5.0)
func thing(name_: String) -> Node3D: return _things.get(name_)     # to hide the shovel while he digs, say
func _cover() -> void:                                           # which skin shows, and is it hidden by a piece of armour
	var o: Dictionary = CLOTHES[clothes]; _bare = []; var open := true; var helm: String = Armour.parse(str(worn.get("helm", ""))).get("set", "")
	if helm != "": open = Armour.SETS[helm].open
	if str(worn.get("chest", "")) == "": _bare.append("collar")
	if "feet" in o.bare and str(worn.get("feet", "")) == "": _bare.append("feet")
	var hat := false; for k: String in _things: var on: bool = helm == "" or not THINGS[k][0] == "head"; (_things[k] as Node3D).visible = on and (THINGS[k][0] in ["head", "chest"] or not _armed()); hat = hat or on and THINGS[k][2]
	_hides = helm != "" or hat; look.cap = _hides; var both := 1.0 if _armed() else float(look.get("open", REST_FIST)); look.fists = Vector2(1.0 if _with.keys().any(func(k: String) -> bool: return THINGS[k][0] == "right") else both, 1.0 if _with.has("lantern") else both); var key := str([look, _bare, _hides, open, str(worn.get("hands", ""))]); if key == _made: return
	_made = key; var m := Flesh.body(look, _bare, str(worn.get("hands", "")) == "", o.get("neck", 0.105), not clothes in ["linen", "smith"] and str(worn.get("chest", "")) == ""); skin.mesh = m; skin.visible = open; var hl := look.duplicate(); if _hides: hl.hair = "" if helm != "" or not hl.get("hair", "") else _under_hat(str(hl.hair))
	hair.mesh = Flesh.hair(hl, m); hair.visible = open and hair.mesh != null; Flesh.dress(flesh, look, m)
const REST_FIST := 0.35
const PALM := Vector3(0.027, -0.084, 0.03)                      # where a living fist closes, from the wrist
func _under_hat(h: String) -> String:                            # what a cap leaves: hair at the temples and the neck
	var s: String = "undershort" if h in ["crop", "swept", "tight", "curls", "mop", "parted"] else "under" if h in ["long", "bob", "tail", "braid"] else ""; return s if Flesh.hairs().has(s) and not _with.has("kerchief") else ""
func _armed() -> bool: return weapon != null and weapon.fam != "none"
func _take(id: String) -> void:
	if id != "": var was := cls; cls = "knight" if ":sword:" in id else was; super._take(id); cls = was; if _made != "": _cover()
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
func _free(keys: Array) -> Array:                                # a hand that carries something does not wave: the other one does it, or none
	var full := {"r": _with.keys().any(func(k: String) -> bool: return THINGS[k][0] == "right"), "l": _with.has("lantern")}; if not full.r and not full.l: return keys
	var o := []; var both: bool = keys.any(func(k: Array) -> bool: return k[2].has("r") and k[2].has("l")); var turn_: bool = full.r and not full.l and not both
	for k: Array in keys:
		var d := {}
		for ch: String in k[2]:
			var g: Variant = k[2][ch]
			if g is Array: var to := ("l" if ch == "r" else "r") if turn_ else ch; if not full[to]: d[to] = g.map(func(v: Vector3) -> Vector3: return v * Vector3(-1, 1, 1)) if turn_ else g
			else: d[ch] = g * Vector3(1, -1, -1) if turn_ else g
		o.append([k[0], k[1], d])
	return o
func look_at_point(p: Vector3) -> void: _point = p
func act(n: String) -> void:
	if GESTURES.has(n): _acts.append([n, 0.0, GESTURES[n][0], _free(GESTURES[n][1])])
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
	var st := float(look.get("stoop", 0.0)); _cur.c += Vector3(0.20, 0, 0) * st; _cur.n -= Vector3(0.10, 0, 0) * st
	var here_ := _sits or _benched(); _down = move_toward(_down, 1.0 if here_ and w < 0.02 else 0.0, dt * 1.1); if not _sits and (here_ or _down > 0.0): position = Vector3(0, 0, -BENCH * smoothstep(0.0, 1.0, _down))
	var dn := smoothstep(0.0, 1.0, _down)
	if dn > 0.0:                                                 # sits down: the hips go back and low, the feet stay before the bench
		var hip := Vector3(0, _seat_h / _size + 0.115 - 0.93, -0.30); _cur.hp = (_cur.hp as Vector3).lerp(hip, dn) + Vector3(0, 0, -0.08 * sin(PI * dn)); _cur.h = (_cur.h as Vector3) * (1.0 - dn) + Vector3(0.10 * sin(PI * dn), 0, 0); _cur.c += Vector3(0.42 * sin(PI * dn), 0.03 * sin(_t * 0.17) * dn, 0); _cur.n -= Vector3(0.30 * sin(PI * dn), 0, 0)
		_cur.fr = (_cur.fr as Vector3).lerp(Vector3(-0.055, 0, 0.16), dn); _cur.fl = (_cur.fl as Vector3).lerp(Vector3(0.050, 0, 0.11), dn); var lap: Dictionary = STANDS.lap; for h: String in ["r", "l"]: _cur[h] = mix(_cur[h], _grip(lap[h]), dn)
	if _idle != "" and w < 0.02 and not _talk and _acts.is_empty():
		_idle_t -= dt; if _idle_t <= 0.0: _idle_t = randf_range(3.0, 8.0); act({"count": "count", "lean": "", "work": "point"}.get(_idle, _idle))
	if w > 0.02: var rest: Dictionary = STANDS.rest if not _with.has("shovel") and not _with.has("pole") and not _with.has("stick") and not _with.has("lantern") else _stand; var u := minf(1.0, w * 4.0); for h: String in ["r", "l"]: _cur[h] = mix(_cur[h], _grip(rest[h]), u)
	if w > 0.02: _run(w, s, c2, per, {"swing": 1.5}); if _with.has("stick") or _with.has("pole") or _with.has("shovel"): _cur.r = [(_cur.r[0] as Vector3) + Vector3(-0.01, 0.05 * maxf(0.0, s), 0.05 * c2 * 0.3), _cur.r[1]]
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
	if dn > 0.0: r.turn("robr", Vector3(-0.80 * dn, 0, -0.10 * dn)); r.turn("robl", Vector3(-0.80 * dn, 0, 0.10 * dn)); r.turn("robb", Vector3(-0.15 * dn, 0, 0))
	r.pose(dt, 9.0 if _fresh > 2 else 400.0, 9.0 if _fresh > 2 else 400.0)
	if _lamp: _hang_lamp(dt)
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 4.0); mat.set_shader_parameter("hurt", _hurt * _hurt)

func _hang_lamp(dt: float) -> void:                              # a lantern hangs whatever the hand does, and swings after it
	var h := minf(dt, 0.04); _lamp_v += (-_lamp_a * 38.0 - _lamp_v * 2.2 + Vector2(_speed * 1.6 * cos(_walk * TAU * 2.0), _speed * 1.1 * sin(_walk * TAU)) + Vector2(0.10 * sin(_t * 0.9), 0.08 * sin(_t * 1.3))) * h; _lamp_a = (_lamp_a + _lamp_v * h).clamp(Vector2(-0.6, -0.6), Vector2(0.6, 0.6))
	var up: Basis = (_lamp.get_parent() as Node3D).transform.basis.orthonormalized(); _lamp.basis = up.inverse() * Basis.from_euler(Vector3(_lamp_a.x, 0, _lamp_a.y))

const SOUNDS := [{"open": 0.20}, {"open": 0.11, "ee": 0.30}, {"open": 0.15, "oo": 0.42}, {"open": 0.07, "ee": 0.20}, {"press": 0.30}, {"open": 0.24, "oo": 0.15}, {"open": 0.05, "chin": 0.22}, {"open": 0.13}]      # small: lips part, they do not gape
func _face(dt: float) -> void:
	_want.fill(0.0); var rest: Dictionary = look.get("rest", REST); for k: String in rest: _want[CH[k]] = rest[k]
	for k: String in _mood: _want[CH[k]] += _mood[k]
	_want[6] += 0.10 * sin(_t * 0.23 + 1.0); _want[7] += 0.10 * sin(_t * 0.19); _want[13] += 0.05 * sin(_t * 0.31)      # a face at rest is never still
	if _talk:                                                    # syllables, four or five in a second, with a rest now and then
		_syl -= dt
		if _syl <= 0.0: _syl = randf_range(0.11, 0.22); _shape = SOUNDS[randi() % SOUNDS.size()] if randf() > 0.12 else {}; if randf() < 0.10: _syl += 0.25; _shape = {}
		if randf() < dt * 0.8: _say = randf_range(0.2, 0.6)
		_say = maxf(0.0, _say - dt * 0.7); _want[6] += _say * 0.9; _want[7] += _say * 0.7; _want[4] += _say * 0.25; _want[13] *= 0.3; _want[11] *= 0.8
		for k: String in _shape: _want[CH[k]] += _shape[k]
	else: _shape = {}
	_want[2] += clampf(_gaze.y * 0.9, 0.0, 0.4); var down := clampf(-_gaze.y * 1.5, 0.0, 0.5); _want[0] += down; _want[1] += down      # lids follow the eyes
	_blink -= dt
	if _blink <= 0.0: _blink = randf_range(0.12, 0.3) if randf() < 0.15 else randf_range(1.8, 5.5); _lid = 0.19
	_lid = maxf(0.0, _lid - dt); var shut := sin(PI * clampf(_lid / 0.19, 0.0, 1.0)); var q := 1.0 - exp(-dt * 9.0); var lips := 1.0 - exp(-dt * 17.0)
	for i in 16: does[i] = lerpf(does[i], _want[i], lips if i >= 8 and i <= 13 and _talk else q)
	var o := does.duplicate(); o[0] = clampf(maxf(o[0], shut), 0.0, 1.0); o[1] = clampf(maxf(o[1], shut), 0.0, 1.0); flesh.set_shader_parameter("does", o); flesh.set_shader_parameter("gaze", _gaze + _dart)
func _process(dt: float) -> void:
	_since += dt
	if _since > 0.25 and is_visible_in_tree() and rig: pose(0.0, dt); _since = 0.3
