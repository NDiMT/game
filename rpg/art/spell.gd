extends Node3D
## One thing that flies, or one flash with a shape of its own; see spells.gd. What crumbles off is art/fx.gd's.
const Mats := preload("res://art/mats.gd")
const Files := preload("res://core/files.gd")
const Arm := preload("res://art/arm.gd")
const LIGHT := {"bolt": 0.9, "orb": 1.5, "fireball": 2.8, "ember": 0.6, "pierce": 0.8, "eye": 0.5, "wave": 0.8, "bead": 0.4}      # the light it carries, if the room has one to spare
const TURN := {"arrow": 9.0, "pierce": 14.0, "orb": 4.0, "fireball": 1.5, "bead": 12.0, "eye": 0.0, "wave": 0.0}
#             what it leaves behind: kind, seconds between, size, seconds, wild
const TRAIL := {"bolt": ["ember", 0.035, 0.04, 0.3, 0.4], "orb": ["ember", 0.05, 0.06, 0.45, 0.6], "fireball": ["ember", 0.022, 0.13, 0.5, 0.9], "ember": ["ember", 0.06, 0.03, 0.25, 0.3], "pierce": ["spark", 0.02, 0.02, 0.22, 0.8], "bead": ["spark", 0.06, 0.014, 0.2, 0.4], "eye": ["ink", 0.05, 0.03, 0.4, 0.4], "gob": ["ink", 0.05, 0.04, 0.5, 0.5], "bone": ["dust", 0.07, 0.09, 0.4, 0.2], "wave": ["spark", 0.03, 0.025, 0.25, 1.4], "arrow": ["dust", 0.05, 0.028, 0.18, 0.0]}
static var _n := 0
var _t := 0.0
var _life := 0.0
var _kind := ""
var _m: Node3D
var _mat: ShaderMaterial
var _leave := 0.0
var _lamp := 0
var _light: Node
var _fx: Node
var _bits: Array = []
var _big := 1.0

static func body(id: String, who := -1) -> MeshInstance3D:       # who: the number of its outline, 0 none
	if who < 0: _n += 1; who = 241 + _n % 12
	var m := MeshInstance3D.new(); m.mesh = Files.mesh(id); m.material_override = Mats.flesh(who); return m
func fly(kind: String) -> void:
	_kind = kind
	match kind:
		"knife": var k := Arm.new(); _m = Node3D.new(); add_child(_m); _m.add_child(k); _n += 1; k.setup("w:knives:-:0", 241 + _n % 12); k.rig.size("grip", Vector3.ONE * 0.001); k.rig.size("arrow", Vector3.ONE * 1500.0); k.rig.pose(0.0, 0.0); k.position.y = -0.1
		"shield": var k := Arm.new(); _m = Node3D.new(); add_child(_m); _m.add_child(k); _n += 1; k.setup("shield:0", 241 + _n % 12); k.rotation.x = -PI * 0.5 + 0.25; k.scale = Vector3.ONE * 1.25
		"ember": _m = body("shots/bolt"); _m.scale = Vector3.ONE * 0.6; add_child(_m)
		"trap": _m = Node3D.new(); add_child(_m); for s in [1.0, -1.0]: var j := body("shots/jaw"); j.scale.z = s; _m.add_child(j); j.rotation.x = -1.1 * s
		_: _m = body("shots/" + (kind if kind in ["arrow", "pierce", "bolt", "orb", "fireball", "bead", "wave", "eye", "bone", "gob"] else "gob")); add_child(_m)
	if kind == "fireball": _m.material_override.set_shader_parameter("wob", 0.04)
func _enter_tree() -> void:
	_fx = get_tree().get_first_node_in_group("fx"); if _life > 0.0: return
	var up: Node = get_parent()
	if up and "play" in up and up.play and up.play.get("view"): _light = up.play.view.light; if LIGHT.has(_kind): _lamp = _light.add(global_position, LIGHT[_kind], 0.0)
func _exit_tree() -> void: if _lamp and is_instance_valid(_light): _light.remove(_lamp); _lamp = 0
func gone(hit := false) -> void:
	if _fx and is_instance_valid(_fx):
		var p := global_position; var back := global_basis.z.normalized() * 2.0
		match _kind:
			"arrow", "knife", "pierce", "shield": if not hit: _fx.throw("spark", p, 6, back + Vector3.UP, 1.6, 0.018, 0.3); _fx.throw("chip", p, 3, back + Vector3.UP * 1.5, 1.2, 0.025, 0.5)
			"bolt", "ember", "bead", "orb": _fx.throw("star", p, 1, Vector3.ZERO, 0.0, 0.3 if _kind != "ember" else 0.18, 0.09); _fx.throw("ember", p, 7, back, 1.8, 0.05, 0.4)
			"eye", "gob": _fx.ink(p, back, 9); _fx.stain(p - Vector3.UP * 0.0, 0.3, 5.0) if p.y < 0.3 else null
			"bone": _fx.throw("chip", p, 8, back + Vector3.UP * 2.0, 2.0, 0.05, 0.7); _fx.throw("dust", p, 3, Vector3.ZERO, 0.6, 0.2, 0.5)
			"wave": _fx.throw("spark", p, 14, -back, 3.0, 0.025, 0.4)
	queue_free()

func burst(kind: String, from: Vector3, to: Vector3, size: float) -> void:
	_kind = kind; position = from; _life = 0.3; _big = size
	match kind:
		"nova", "slam", "heal": _plate(1 if kind != "heal" else 7, size + 0.4, 0.06); _life = {"nova": 0.42, "slam": 0.4, "heal": 0.7}[kind]
		"burst": _m = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 22; s.rings = 12; _m.mesh = s; _mat = Mats.shader("blast"); _mat.set_shader_parameter("seed", randf() * 50.0); _m.material_override = _mat; add_child(_m); _m.scale = Vector3.ONE * 0.1; _life = 0.42
		"spark": _bolt(to - from, size); _life = 0.13
		_: _life = 0.03
func _plate(kind: int, r: float, y: float) -> void:
	var n := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(r, r) * 2.0; n.mesh = q; _mat = Mats.shader("spellfloor"); _mat.set_shader_parameter("kind", kind); _mat.set_shader_parameter("r", r); n.material_override = _mat; n.position.y = y; add_child(n)
func _bolt(d: Vector3, size: float) -> void:                      # lightning: one crooked band and two that lose their way
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var eye := get_viewport().get_camera_3d().global_position - global_position if is_inside_tree() and get_viewport().get_camera_3d() else Vector3.UP * 9.0
	for b in 3:
		var n := maxi(4, int(d.length() * 2.2)); var a := Vector3.ZERO; var stop := n if b == 0 else maxi(2, n / 2); var off := Vector3.ZERO
		for i in stop:
			if b > 0: off += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.2
			var e := d * (float(i + 1) / n) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.2 if i < n - 1 or b > 0 else Vector3.ZERO) + off
			var w := (e - a).cross(eye - a).normalized() * (0.045 if b == 0 else 0.022) * (0.7 + 0.3 * size); for v in [a - w, a + w, e + w * 0.7, a - w, e + w * 0.7, e - w * 0.7]: im.surface_add_vertex(v)
			a = e
	im.surface_end(); var m := MeshInstance3D.new(); m.mesh = im; var g := Mats.shader("spell"); g.set_shader_parameter("who", 0.0); m.material_override = g; m.custom_aabb = AABB(Vector3.ZERO, d).abs().grow(1.0); add_child(m); _bits = [m]

func _process(dt: float) -> void:
	_t += dt
	if _life > 0.0:
		var k := clampf(_t / _life, 0.0, 1.0)
		if _mat and _kind != "burst": _mat.set_shader_parameter("k", 1.0 - pow(1.0 - k, 2.0) if _kind != "heal" else k)
		if _kind == "burst": _m.scale = Vector3.ONE * lerpf(0.4, 0.85, ease(k, 0.35)) * maxf(0.5, _big); _mat.set_shader_parameter("k", k)
		if _kind == "spark" and _bits: _bits[0].visible = int(_t * 45.0) % 3 != 1
		if _t >= _life: queue_free()
		return
	match _kind:
		"shield": _m.rotate_object_local(Vector3.UP, 24.0 * dt)
		"bone", "knife": _m.rotate_object_local(Vector3.RIGHT, (-13.0 if _kind == "bone" else -20.0) * dt)
		"trap": _m.rotate_object_local(Vector3.UP, 8.0 * dt)
		_: if _m: _m.rotate_object_local(Vector3.BACK, TURN.get(_kind, 0.0) * dt)
	if _kind == "orb" or _kind == "eye": _m.scale = Vector3.ONE * (1.0 + 0.08 * sin(_t * 22.0))
	if _lamp and is_instance_valid(_light): _light.move(_lamp, global_position)
	if _fx and is_instance_valid(_fx) and TRAIL.has(_kind):
		_leave -= dt; var tr: Array = TRAIL[_kind]
		if _leave <= 0.0: _leave = tr[1]; _fx.throw(tr[0], global_position + global_basis.z * 0.12, 1, Vector3.ZERO, tr[4], tr[2], tr[3])
