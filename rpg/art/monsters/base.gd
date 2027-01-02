extends Node3D
## What every monster's picture shares: parts or bones, one flesh material, the flash of a blow, the shadow, falling apart. See art/visuals.gd for what the game calls.
## A kind overrides _build(id), _act(name, k, dt) = the pose of this frame, and _dying(k) = how it goes, k 0..1 over `last` seconds.
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
const Rig := preload("res://art/rig.gd")
var mat: ShaderMaterial
var anchors := {}
var tall := 1.5
var how := ""                                                  # which of its attacks this is, set before "wind": see the kind's file. "" = the usual one
var body: Node3D                                               # everything but the shadow; free for squeezing and leaning
var rig: RefCounted
var last := 1.1                                                # seconds from death to nothing
var seed_ := 0.0                                               # 0..1, so that two of a kind do not move as one
var clock := 0.0
var _hurt := 0.0
var _die := -1.0
var _shadow: MeshInstance3D
var _state := "idle"
var _k := 0.0

func setup(id: int, size: float) -> void:
	seed_ = fmod(id * 0.6180339, 1.0); clock = seed_ * 7.0
	mat = Mats.flesh(Mats.WHO.monster + id % 150)
	body = Node3D.new(); body.scale = Vector3.ONE * size; add_child(body)
	_build(id)
	if not anchors.has("head"): anchor("head", Vector3(0, tall, 0))
	tall *= size
func _build(_id: int) -> void: pass                             # add parts to body, set tall, anchors

func model(name_: String, room := Vector3(1.6, 1.6, 1.6)) -> RefCounted:    # a mesh with bones; room: how far it may reach, for culling
	rig = Rig.new(name_, mat); var m := MeshInstance3D.new(); m.mesh = rig.mesh; m.material_override = mat
	m.custom_aabb = AABB(Vector3(-room.x, -0.3, -room.z), Vector3(room.x * 2, room.y + 0.3, room.z * 2)); body.add_child(m)
	return rig
func hang(name_: String, bone: String, place: Vector3) -> Node3D:
	var n := Node3D.new(); body.add_child(n); rig.hang(bone, n, place); anchors[name_] = n; return n
func part(mesh: String, to: Node3D = null, p := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Files.mesh(mesh); m.material_override = mat; m.position = p
	(to if to else body).add_child(m)
	return m
func anchor(name_: String, p: Vector3, to: Node3D = null) -> Node3D:
	var n := Node3D.new(); n.position = p; (to if to else body).add_child(n); anchors[name_] = n
	return n
func shadow(r: float) -> void:
	_shadow = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(r, r) * 2.0; q.orientation = PlaneMesh.FACE_Y
	_shadow.mesh = q; _shadow.material_override = Mats.plain("blob"); _shadow.position.y = 0.02; add_child(_shadow)

# ------------------------------------------------------------------ what was done to it, and what an elite is
var _marks := 0
var _rule := ""
var _own: Array[Node3D] = []                                   # what shows the rule of an elite
var _eye: MeshInstance3D
var _drip := 0.0
func mark(bits: int) -> void:                                    # 1 burns 2 slow 4 frozen 8 rot 32 has heard something
	if bits == _marks: return
	_marks = bits; mat.set_shader_parameter("marks", bits & 15)
	if bits & 32 and _eye == null: _eye = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.62, 0.42); _eye.mesh = q; _eye.material_override = Mats.plain("sees"); add_child(_eye)
	if _eye: _eye.visible = bits & 32 > 0
func rule(name_: String) -> void:                                # see game/table.gd RULES
	_rule = name_; mat.set_shader_parameter("chief", 1.0)
	match name_:
		"splitting": mat.set_shader_parameter("seam", 0.028)
		"armoured": var m := part("shield_1/all", self); m.rotation.y = PI; m.scale = Vector3.ONE * tall * 1.15; _own.append(m)
		"loud": var m := part("bell_2/all", self); m.scale = Vector3.ONE * 2.3; _own.append(m)
		"thieving": for i in 4: var m := part("shots/coin", self); m.scale = Vector3.ONE * 1.7; _own.append(m)
func _shows(dt: float) -> void:
	var head: Vector3 = global_transform.affine_inverse() * (anchors.head as Node3D).global_position
	if _eye and _eye.visible: _eye.position = head + Vector3(0, 0.62, 0)
	for i in _own.size():
		var m := _own[i]
		match _rule:
			"armoured": m.position = Vector3(0, tall * 0.42 + 0.03 * sin(clock * 2.0), tall * 0.5 + 0.12)
			"loud": m.position = Vector3(0, head.y + 1.05, head.z); m.rotation = Vector3(0, 0, PI + 0.5 * sin(clock * 5.0))
			"thieving": var a := clock * 2.2 + i * TAU / 4; m.position = Vector3(cos(a) * 0.62, tall * 0.55 + 0.12 * sin(clock * 3.0 + i), sin(a) * 0.62); m.rotation = Vector3(PI * 0.5, clock * 5.0 + i, 0)
	if _marks & 9 and _die < 0.0:
		_drip -= dt
		if _drip <= 0.0:
			_drip = 0.07; var fx := get_tree().get_first_node_in_group("fx"); var a := randf() * TAU
			if fx: fx.throw("ember" if _marks & 1 else "ink", global_position + Vector3(cos(a) * 0.3, tall * randf_range(0.3, 1.0), sin(a) * 0.3), 1, Vector3.UP * (1.6 if _marks & 1 else -0.5), 0.2, 0.055 if _marks & 1 else 0.03, 0.55)

func set_state(name_: String, k: float) -> void: _state = name_; _k = k
func _act(_name: String, _k_: float, _dt: float) -> void: pass
func _dying(k: float) -> void: mat.set_shader_parameter("die", k); body.scale.y *= 0.98
func angry(v: float) -> void: mat.set_shader_parameter("angry", v)
func hurt(_dir := Vector3.ZERO) -> void: _hurt = 1.0
func die() -> void: _die = 0.0

func _process(dt: float) -> void:
	clock += dt
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 5.0); mat.set_shader_parameter("hurt", _hurt)
	_shows(dt)
	if _die >= 0.0:
		if _own: for m in _own: m.queue_free()
		_own = []; if _eye: _eye.visible = false
		_die += dt / last
		if _die >= 1.0: queue_free(); return
		if _shadow: _shadow.visible = _die < 0.5
		_dying(_die)
	else: _act(_state, _k, dt)

static func bump(k: float, a: float, b: float) -> float: return smoothstep(a, b, k)      # 0 before a, 1 after b
