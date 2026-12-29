extends Node3D
## One's own hands as long as one lives: the skin of the face one chose (dark/people/flesh.gd), from the elbow down. hands.gd shows them on every weapon while no glove is worn, and empty, low in the picture, until somebody has thrown him one (player.gd fists).
##   setup(look)   grip(h, open, elbow) as one hand of hands.gd   empty(...) both without anything in them
const Flesh := preload("res://dark/people/flesh.gd")
const Look := preload("res://dark/heroes/looks.gd")
const Armour := preload("res://dark/heroes/armour.gd")
const Mesh_ := preload("res://dark/hands/mesh.gd")
const Pose := preload("res://dark/heroes/hero.gd")
const WR := Vector3(-0.265, 0.895, 0.03)                        # the right wrist of the resting body
const PALM := Vector3(0.027, -0.084, 0.03)                      # from there to where a fist closes
const STEPS := 4                                                # from open to closed
static var _made := {}
static func look_of(me: Node) -> Dictionary:                     # what the book says of him; nothing = this is not a story with a living hero
	var w: Variant = me.get("play") if me else null; var t: Variant = w.get("tale") if w is Object else null; if t == null: return {}
	var m: Variant = t.get("made"); if not m is Dictionary: return {"body": 0}
	var l: Variant = m.get("look"); return l if l is Dictionary and not (l as Dictionary).is_empty() else {"body": int(str(m.get("body", "man")) == "woman"), "face": 0}
static func mesh(look: Dictionary, i: int) -> ArrayMesh:         # so far closed; each is made when it is first needed (2 ms)
	var key := str([look.get("body", 0), look.get("age", 0.0), i]); if not _made.has(key): _made[key] = Flesh.hand({"body": look.get("body", 0), "age": look.get("age", 0.0), "fists": Vector2.ONE * (float(i) / STEPS)})
	return _made[key]
static func material(look: Dictionary) -> ShaderMaterial:
	var m := Flesh.material(); Flesh.dress(m, look, null); m.set_shader_parameter("near", 1.0); m.set_shader_parameter("dark_density", 288.0); m.set_shader_parameter("grime", 0.9); m.set_shader_parameter("tone", (m.get_shader_parameter("tone") as Vector3) * 0.66); return m      # so near the eye every lamp is bright: darker, and dirt in the folds
## the sleeve of his shirt, with the colour of what he was buried in
static func cloth() -> ShaderMaterial:
	var m := Look.material("cleric"); m.set_shader_parameter("near", 1.0); m.set_shader_parameter("dark_density", 288.0); m.set_shader_parameter("who", 0); m.set_shader_parameter("folk", 1); m.set_shader_parameter("grade", 1); var d := Vector3(0.115, 0.094, 0.068); m.set_shader_parameter("dye", [d, d * 0.5, d, d * 0.3]); return m
## the skin of one hand of hands.gd: a mesh beside that of the skeleton, in the space of what it holds
static func put(h: Dictionary, look: Dictionary, worn := {}, cls := "cleric") -> void:
	if h.has("skin"): return
	var m := MeshInstance3D.new(); m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); m.material_override = material(look); (h.n as Node3D).add_child(m); var c := MeshInstance3D.new(); c.mesh = Mesh_.mesh("people/t_sleeve"); c.material_override = cloth(); c.custom_aabb = m.custom_aabb; m.add_child(c)
	if str(worn.get("hands", "")) != "": Armour.dress(c.material_override, worn, Look.DYE[cls][0], 3)
	h.sleeve = c; h.skin = m; h.look = look; h.fist = STEPS; m.mesh = mesh(look, STEPS)
static func off(h: Dictionary) -> void: if h.has("skin"): (h.skin as Node).queue_free(); h.erase("skin")
static func pose(h: Dictionary, open: float, elbow: Vector3) -> void:      # elbow: in the space of the hand
	var m: MeshInstance3D = h.skin; var i := clampi(roundi((1.0 - clampf(open * 1.15, 0.0, 1.0)) * STEPS), 0, STEPS); if h.fist != i: h.fist = i; m.mesh = mesh(h.look, i)
	var inv := Pose.HOLD.transposed(); var t := Transform3D(inv, inv * -(WR + PALM)); var w := t * WR; var from := (inv * Vector3(0.010, 0.250, -0.070)).normalized(); var to := (elbow - w).normalized(); var a := from.angle_to(to); if a > 1.25: to = from.slerp(to, 1.25 / a)
	var f := Transform3D(Basis(Quaternion(from, to)), Vector3.ZERO); f = Transform3D(f.basis, w - f.basis * w) * t; var out := PackedVector4Array(); out.resize(72)
	for b in 24:
		var x: Transform3D = t if b == 6 or b == 9 else f; var q := x.basis; var o := x.origin
		out[b * 3] = Vector4(q.x.x, q.y.x, q.z.x, o.x); out[b * 3 + 1] = Vector4(q.x.y, q.y.y, q.z.y, o.y); out[b * 3 + 2] = Vector4(q.x.z, q.y.z, q.z.z, o.z)
	(m.material_override as ShaderMaterial).set_shader_parameter("bone", out); (h.sleeve as Node3D).transform = f

# ------------------------------------------------------------------ with nothing in them
var _h: Array[Dictionary] = []
var _t := 0.0; var _up := 0.0; var _sway := Vector2.ZERO; var _reach := 0.0; var _first := 0.0
func setup(look: Dictionary) -> void:
	for i in 2: var n := Node3D.new(); add_child(n); _h.append({"n": n}); put(_h[i], look)
## a hand goes out: to a door, to a bell, to a hand that is held out
func reach() -> void: _reach = 1.0
func move(speed: float, bob: float, turn: Vector2, on: bool, dt: float) -> void:
	_t += dt; var w := clampf(speed / 5.0, 0.0, 1.0); _up = lerpf(_up, 1.0 if on else 0.0, 1.0 - exp(-dt * 7.0)); visible = _up > 0.02; _sway = _sway.lerp((turn / maxf(dt, 0.004) * 0.02).limit_length(0.10), 1.0 - exp(-dt * 8.0)); _reach = maxf(0.0, _reach - dt * 1.25); if on: _first += dt
	if not visible: return
	var see := smoothstep(0.3, 1.2, _first) * (1.0 - smoothstep(4.2, 5.2, _first)) * (1.0 - 0.8 * w); var over := smoothstep(2.1, 3.1, _first)      # the first thing one does out of a grave: look at one's hands, the palms, then the backs
	for i in 2:
		var sd := 1.0 if i == 0 else -1.0; var s := sin(bob + (0.0 if i == 0 else PI)); var br := sin(_t * 1.4 + i * 0.6); var go := sin(PI * clampf(1.0 - _reach, 0.0, 1.0)) if i == 0 else 0.0
		var p := Vector3(0.310, -0.395, -0.60) + Vector3(-0.035 * w * maxf(s, 0.0), 0.085 * w * s + 0.065 * w + 0.004 * br, -0.10 * w * s) + Vector3(-_sway.x * sd, -_sway.y, 0.0) - Vector3(0, 0.45 * (1.0 - _up), 0)
		var up := Vector3(-0.78, 0.60, -0.20 + 0.18 * w * s); var fwd := Vector3(-0.22, 0.10 + 0.30 * w * s, -0.97); var open := 0.60 + 0.05 * br - 0.22 * w
		if see > 0.0: p = p.lerp(Vector3(0.150 + 0.012 * sin(_t * 0.9), -0.185 + 0.012 * br + 0.01 * i, -0.52), see); up = up.lerp(Vector3(0.97, 0.18, 0.15).lerp(Vector3(-0.90, 0.35, 0.10), over), see); fwd = fwd.lerp(Vector3(-0.25, 0.72, -0.62), see); open = lerpf(open, 0.90 - 0.55 * smoothstep(3.0, 3.5, _first) * (1.0 - smoothstep(3.7, 4.2, _first)), see)
		if go > 0.0: p = p.lerp(Vector3(0.14, -0.17, -0.74), go); up = up.lerp(Vector3(-0.92, 0.30, -0.10), go); fwd = fwd.lerp(Vector3(-0.05, 0.45, -0.90), go); open = lerpf(open, 0.95, go)
		var z := -fwd.normalized(); var y := (up - z * up.dot(z)).normalized(); var q := Basis(y.cross(z), y, z).get_rotation_quaternion(); if sd < 0.0: q = Quaternion(q.x, -q.y, -q.z, q.w); p.x = -p.x
		var x := Transform3D(Basis(q) * Basis.from_scale(Vector3(sd, 1, 1)), p); (_h[i].n as Node3D).transform = x; pose(_h[i], open, x.affine_inverse() * Vector3(sd * 0.40, -0.66, -0.12))
