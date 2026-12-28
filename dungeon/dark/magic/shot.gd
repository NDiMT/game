extends Node3D
## One thing that flies along -z; the game moves it. See spells.gd.
const Shape := preload("res://dark/magic/shape.gd")
const Glow := preload("res://dark/things/glow.gd")
const Arm := preload("res://dark/hands/arm.gd")
const ELEM := {1: "fire", 2: "frost", 4: "spark", 8: "rot"}      # bits of Table: what the weapon burns with colours all it sends out
const LEFT_BY := {"fire": "ember", "frost": "cold", "spark": "cold", "rot": "life"}
#             core: kind, radius, tail                 lamp: colour, strength, reach
const CORE := {"fireball": [0, 0.24, 1.5], "ember": [0, 0.085, 0.5], "bolt": [1, 0.11, 1.0], "orb": [2, 0.17, 0.8], "bead": [3, 0.075, 0.75], "pierce": [1, 0.07, 1.7], "eye": [0, 0.10, 0.9], "arrow": [5, 0.026, 2.2], "knife": [5, 0.035, 1.3], "shield": [5, 0.06, 0.9], "bone": [5, 0.04, 0.7]}
const LAMP := {"fireball": [Color(1.0, 0.44, 0.12), 13.0, 8.5], "ember": [Color(1.0, 0.44, 0.12), 5.0, 4.5], "bolt": [Color(0.35, 0.65, 1.0), 6.0, 6.0], "orb": [Color(0.3, 0.55, 1.0), 4.5, 6.0], "bead": [Color(1.0, 0.75, 0.32), 5.0, 4.5], "pierce": [Color(0.4, 0.7, 1.0), 5.0, 5.5], "eye": [Color(1.0, 0.22, 0.10), 5.0, 5.5], "wave": [Color(0.6, 0.8, 1.0), 5.0, 6.0]}      # in dark rooms the stones a shot flies past tell where it is
#             what it leaves behind: kind, seconds between, size, seconds, wild
const TRAIL := {"bolt": ["cold", 0.03, 0.012, 0.35, 0.5], "orb": ["cold", 0.03, 0.02, 0.5, 0.8], "fireball": ["ember", 0.016, 0.03, 0.7, 1.1], "ember": ["ember", 0.05, 0.01, 0.35, 0.4], "pierce": ["cold", 0.02, 0.01, 0.25, 0.7], "bead": ["life", 0.05, 0.01, 0.35, 0.3], "eye": ["ink", 0.05, 0.022, 0.5, 0.4], "gob": ["ink", 0.04, 0.03, 0.6, 0.5], "bone": ["dust", 0.07, 0.16, 0.5, 0.2], "wave": ["cold", 0.02, 0.012, 0.3, 1.4], "chakram": ["spark", 0.05, 0.008, 0.2, 0.6]}
var _kind := ""
var _t := 0.0
var _m: Node3D
var _leave := 0.0
var _ash := 0.0
var _lamp := 0
var _light: Node
var _fx: Node
var _hue := Color.BLACK; var _trail := ""
func fly(kind: String) -> void:
	_kind = kind; _m = Node3D.new(); add_child(_m)
	match kind:
		"arrow", "pierce": _m.add_child(Shape.body("magic/arrow", Color(0.5, 0.06, 0.05)))
		"knife": _m.add_child(Shape.body("magic/knife"))
		"bone", "gob", "eye": _m.add_child(Shape.body("magic/" + kind, Color(0.42, 0.05, 0.05)))
		"shield": var s := Shape.body("arms/shield", Color(0.10, 0.16, 0.34)); _m.add_child(s); var b: AABB = s.mesh.get_aabb(); s.position = -b.get_center(); _m.rotation.x = -PI * 0.5 + 0.2
		"trap": _m.add_child(jaws()[0])
		"wave": _m.add_child(_crescent())
	if CORE.has(kind): var c: Array = CORE[kind]; add_child(Shape.core(c[0], c[1], c[2])); if kind == "eye": get_child(1).position.z = 0.16
	if kind in ["arrow", "knife", "pierce", "shield", "trap", "gob", "bone"]: for x in _m.find_children("*", "MeshInstance3D", true, false): x.material_override.set_shader_parameter("bright", 9.0 if kind == "gob" else 4.0)      # what flies must be seen
	if kind in ["arrow", "knife"]: _m.scale = Vector3.ONE * 1.5
## what it was shot from (id of the weapon, or "") and its bits: before it is put into the world
func dress(arm: String, bits: int) -> void:
	if _kind == "chakram": var w: Node3D = Arm.new(); _m.add_child(w); w.setup(arm if arm.begins_with("w:chakram") else "w:chakram:-:1:0", 0, false); w.rotation = Vector3(0, 0, PI * 0.5); _m.scale = Vector3.ONE * 1.25;      # the ring itself, flat, larger than in the hand
	var e := ""; for b: int in ELEM: if bits & b: e = ELEM[b]; break
	if e == "" or not _kind in ["bolt", "orb", "bead", "ember", "arrow", "pierce", "knife", "chakram"] or (_kind == "ember" and e == "fire"): return
	var v: Vector3 = Arm.SHINE if e == "rot" else Arm.COLOUR[e]; _hue = Color(v.x, v.y, v.z); _trail = LEFT_BY[e]
	if _kind in ["arrow", "knife"]: add_child(Shape.core(1, 0.04, 0.7))
	for x in get_children(): if x is MeshInstance3D and x.material_override is ShaderMaterial: x.material_override.set_shader_parameter("hue", v)
static func jaws() -> Array:                                      # [node, one jaw, the other]
	var n := Node3D.new(); n.add_child(Shape.body("magic/plate")); var a := Shape.body("magic/jaw"); var b := Shape.body("magic/jaw"); b.rotation.y = PI; var h := Node3D.new(); h.add_child(b); n.add_child(a); n.add_child(h); a.position.y = 0.03; h.position.y = 0.03; return [n, a, h]
func _crescent() -> MeshInstance3D:
	var st := ImmediateMesh.new(); st.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var n := 20
	for i in n:
		var p := []
		for j in 2: var u := float(i + j) / n; var a := lerpf(-1.15, 1.15, u); var w := sin(u * PI); for q in 2: p.append([Vector3(sin(a) * (0.95 if q else 0.95 - 0.42 * w), 0.0 if q == 0 else 0.10 * w, -cos(a) * (0.95 if q else 0.95 - 0.55 * w) + 0.5), Vector2(u, q)])
		for x: int in [0, 1, 3, 0, 3, 2]: st.surface_set_uv(p[x][1]); st.surface_add_vertex(p[x][0])
	st.surface_end(); var m := MeshInstance3D.new(); m.mesh = st; m.material_override = Shape.Look.shader("magic/arc"); m.material_override.render_priority = 7; m.material_override.set_shader_parameter("front", 0.0); m.material_override.set_shader_parameter("col", Color(1.3, 2.4, 3.6)); m.rotation.z = 0.35; m.scale = Vector3.ONE * 1.1; return m
func _enter_tree() -> void:
	_fx = get_tree().get_first_node_in_group("fx"); _light = Glow.of(self)
	if (LAMP.has(_kind) or _hue != Color.BLACK) and _lamp == 0: var l: Array = LAMP.get(_kind, [_hue, 1.4, 3.2]); _lamp = Glow.lamp(_light, global_position, l[0] if _hue == Color.BLACK else _hue, l[1], l[2], 0.7, _kind in ["fireball", "orb"])
func _exit_tree() -> void: Glow.remove(_light, _lamp); _lamp = 0
func gone(hit := false) -> void:
	if _fx and is_instance_valid(_fx) and is_inside_tree():
		var p := global_position; var back := global_basis.z.normalized() * 2.0; var own: Node = _fx.n if "n" in _fx and _fx.n else _fx; var up := Vector3.UP
		match _kind:
			"arrow", "knife", "pierce", "shield", "chakram": if not hit: _fx.throw("spark", p, 8, back + up, 1.8, 0.01, 0.35); _fx.throw("chip", p, 4, back + up * 1.5, 1.2, 0.022, 0.7)
			"bolt", "orb", "pierce", "wave": _fx.throw("star", p, 1, Vector3.ZERO, 0.0, 0.34 if _hue == Color.BLACK else 0.2, 0.1); _fx.throw(_trail if _trail else "cold", p, 12, back, 2.6, 0.014, 0.5); _flash(p, 2.0 if _kind != "orb" else 1.0)
			"ember", "bead", "fireball": _fx.throw("star", p, 1, Vector3.ZERO, 0.0, 0.26, 0.09); _fx.throw("ember", p, 9, back, 2.0, 0.02, 0.5); _flash(p, 1.4)
			"eye", "gob": _fx.ink(p, back + up, 14); _fx.throw("chip", p, 2, back, 1.5, 0.03, 0.6); if p.y < 0.6: own.stain(p, 0.42, 9.0)
			"bone": _fx.throw("chip", p, 10, back + up * 2.0, 2.0, 0.045, 0.9); _fx.throw("dust", p, 3, Vector3.ZERO, 0.6, 0.3, 0.6)
	queue_free()
func _flash(p: Vector3, s: float) -> void: if _light and is_instance_valid(_light) and _light.has_method("add") and LAMP.has(_kind): _light.add(p, s, 0.22, LAMP[_kind][0] if _hue == Color.BLACK else _hue, 5.0)
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt
	match _kind:
		"arrow", "pierce": _m.rotation.z += 9.0 * dt
		"bone": _m.rotate_object_local(Vector3.RIGHT, -13.0 * dt)
		"knife": _m.rotate_object_local(Vector3.RIGHT, -22.0 * dt)
		"shield": _m.rotate(Vector3.UP, 22.0 * dt)
		"trap": _m.rotate_object_local(Vector3.UP, 8.0 * dt)
		"chakram": _m.rotate_object_local(Vector3.UP, 26.0 * dt)
		"gob": _m.rotation = Vector3(0.12 * sin(_t * 23.0), 0, _t * 3.0); _m.scale = Vector3.ONE * (1.0 + 0.1 * sin(_t * 19.0))
		"eye": _m.rotation = Vector3(0.10 * sin(_t * 5.0), 0.12 * sin(_t * 4.0), 0)
		"wave": _m.scale = Vector3.ONE * minf(1.0, 0.5 + _t * 5.0)
	Glow.move(_light, _lamp, global_position)
	if _fx and is_instance_valid(_fx) and TRAIL.has(_kind):
		_leave -= dt; var tr: Array = TRAIL[_kind]
		if _leave <= 0.0: _leave = tr[1]; _fx.throw(_trail if _trail else tr[0], global_position + global_basis.z * 0.12, 1, Vector3.ZERO, tr[4], tr[2], tr[3])
		if _kind == "fireball": _ash -= dt; if _ash <= 0.0: _ash = 0.07; _fx.throw("ash", global_position + global_basis.z * 0.9, 1, Vector3.UP * 0.2, 0.2, 0.34, 0.8)
