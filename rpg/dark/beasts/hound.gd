extends "res://dark/beasts/base.gd"
## THE FLAYED HOUND. Prowls with its head low and swinging; before it charges it sinks back on its haunches, the blades of its shoulders rise over the back, the jaw falls open. how: "" the charge, "bite" on the spot.
var _gait := 0.0
var _gone := false
const FEET := {"fl": Vector3(0.275, 0.275, 0.20), "fr": Vector3(-0.275, 0.275, 0.20), "bl": Vector3(0.17, 0.375, -0.86), "br": Vector3(-0.17, 0.375, -0.86)}   # wrist and hock at rest
const TOE := {"f": Vector3(0, -0.245, 0.17), "b": Vector3(0, -0.345, 0.14)}                                  # from there to the ball of the foot
func _build(_id: int) -> void:
	tints({5: Vector3(0.88, 0.94, 1.20), 8: Vector3(1.25, 0.32, 0.28), 7: Vector3(1.25, 1.20, 1.10), 12: Vector3(0.28, 0.27, 0.31), 14: Vector3(1.0, 0.24, 0.05)}); mat.set_shader_parameter("pale", 0.80); mat.set_shader_parameter("grey", 0.5); mat.set_shader_parameter("rim", 1.3); mat.set_shader_parameter("face", Vector4(0, 1.06, 1.20, 0.42))
	model("hound", AABB(Vector3(-1.6, -0.2, -2.2), Vector3(3.2, 2.6, 4.6))); tall = 1.45; last = 3.0; beat = [0.9, 0.42]
	solid = [["hips", Vector3(0, 1.0, -0.8), Vector3(0, 1.1, -0.4), 0.14], ["chest", Vector3(0, 1.05, -0.2), Vector3(0, 1.1, 0.35), 0.24], ["neck", Vector3(0, 1.22, 0.4), Vector3(0, 1.12, 0.95), 0.12], ["head", Vector3(0, 1.1, 1.0), Vector3(0, 0.98, 1.4), 0.09]]
	for q in [["l", 1.0], ["r", -1.0]]: for l in ["fl", "bl"]: for i in ["1", "2", "3"]: var b: String = l[0] + str(q[0]) + i; var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.055])
	hang("head", "head", Vector3(0, 0.2, 0.1)); hang("mouth", "jaw", Vector3(0, -0.1, 0.4)); anchors["hand"] = anchors.mouth
	for b in ["ch1", "ch2", "ch3"]: rig.loose(b, 0.0, 0.012)
	rig.loose("tail2", 0.05, 0.05)
## one foot: where its ball stands (offset from rest), how far the heel is lifted (radians), bones of the chain
func _foot(l: String, off: Vector3, pitch: float, yaw := 0.0) -> void:
	var front := l[0] == "f"; var heel: Vector3 = TOE[l[0]]; var home: Vector3 = FEET[l]; var toe := home + heel; var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	var to: Vector3 = toe + off - b * heel; var s := 1.0 if l[1] == "l" else -1.0
	rig.reach(l + "1", l + "2", l + "3", to, Vector3(0.55 * s, 0.1, -1.0) if front else Vector3(0.25 * s, 0.0, 1.0), b)
func _stand(o := {}) -> void:
	for l in FEET: var p: Array = o.get(l, [Vector3.ZERO, 0.0]); _foot(l, p[0], p[1])

func _act(s: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var speed := 14.0; var a := 0.0; var t := clock; var br := sin(t * 2.6)
	match s:
		"sleep", "idle":
			var sway := sin(t * 0.7); r.turn("chest", Vector3(0.012 * br, 0.03 * sway, 0.02 * sway)); r.shift("hips", Vector3(0.015 * sway, -0.02 + 0.006 * br, 0))
			r.turn("neck", Vector3(0.10 + 0.02 * br, 0.14 * sin(t * 0.45), 0)); r.turn("neck2", Vector3(0.05, 0.12 * sin(t * 0.45 - 0.5), 0)); r.turn("head", Vector3(-0.06 + 0.03 * br, 0.10 * sin(t * 0.45 - 0.9), 0.10 * sin(t * 0.33)))
			r.turn("jaw", Vector3(0.05 + 0.05 * br, 0, 0)); r.turn("tail1", Vector3(0, 0.15 * sin(t * 0.9), 0)); r.shift("fl0", Vector3(0, 0.008 * br, 0)); r.shift("fr0", Vector3(0, 0.008 * br, 0))
			_stand({"fl": [Vector3(0.03, 0, 0.10), 0.0], "fr": [Vector3(-0.02, 0, -0.06), 0.0], "bl": [Vector3(0, 0, -0.10), 0.05], "br": [Vector3(0, 0, 0.12), 0.0]})
		"walk": _walk(dt); speed = 24.0
		"wind": speed = 20.0; a = k; _wind(k, t)
		"strike": speed = 38.0; a = 1.0; _charge(k)
		"stun":
			r.turn("hips", Vector3(0, 0, 0.08 * sin(t * 6.0))); r.shift("hips", Vector3(0.03 * sin(t * 6.0), -0.12, 0)); r.turn("neck", Vector3(0.35, 0.2 * sin(t * 5.0), 0)); r.turn("head", Vector3(0.1, 0, 0.35 * sin(t * 5.0))); r.turn("jaw", Vector3(0.15, 0, 0))
			_stand({"fl": [Vector3(0.10, 0, 0.05), 0.0], "fr": [Vector3(-0.12, 0, 0.12), 0.0], "bl": [Vector3(0.05, 0, 0), 0.0], "br": [Vector3(-0.05, 0, 0.05), 0.0]})
		"hurt":                                                    # buckles away from the blow, screams at it
			speed = 30.0; r.shift("hips", Vector3(-0.05, -0.12, -0.10)); r.turn("hips", Vector3(0.05, 0.12, 0.08)); r.turn("chest", Vector3(-0.10, -0.16, 0.10)); r.turn("neck", Vector3(-0.30, -0.42, 0)); r.turn("neck2", Vector3(-0.15, -0.25, 0)); r.turn("head", Vector3(0.15, -0.20, 0.42)); r.turn("jaw", Vector3(0.42, 0, 0)); r.turn("tail1", Vector3(0.5, 0.3, 0))
			_stand({"fl": [Vector3(0.10, 0, 0.10), 0.0], "fr": [Vector3(-0.10, 0, -0.04), 0.0]})
		_: _stand()
	r.pose(dt, speed); angry(a)

func _walk(dt: float) -> void:                                  # 1.15 m a stride: a stalking cat's, two feet of one side after each other
	var r := rig; _gait = fmod(_gait + dt * 1.25, 1.0); var g := _gait * TAU
	r.shift("hips", Vector3(0.02 * sin(g), -0.10 + 0.018 * sin(g * 2.0 + 0.6), 0)); r.turn("hips", Vector3(0.02 * sin(g * 2.0), 0.05 * sin(g), 0.05 * sin(g))); r.turn("loin", Vector3(0.0, -0.05 * sin(g + 0.4), 0)); r.turn("chest", Vector3(0.06 + 0.025 * sin(g * 2.0 + 1.0), -0.06 * sin(g + 0.8), -0.05 * sin(g + 0.5)))
	r.turn("neck", Vector3(0.24 + 0.03 * sin(g * 2.0), 0.12 * sin(g - 0.6), 0)); r.turn("neck2", Vector3(-0.22, 0.10 * sin(g - 1.1), 0)); r.turn("head", Vector3(-0.62 + 0.04 * sin(g * 2.0 - 1.0), 0.10 * sin(g - 1.6), 0.16 + 0.10 * sin(g - 0.8))); r.turn("jaw", Vector3(0.10 + 0.05 * sin(g * 2.0 - 1.4), 0, 0)); r.turn("tail1", Vector3(0.1, -0.25 * sin(g), 0))
	for q in [["bl", 0.0, 0.30], ["fl", 0.22, 0.34], ["br", 0.5, 0.30], ["fr", 0.72, 0.34]]:
		var f := fposmod(_gait + float(q[1]), 1.0); var L: float = q[2]; var l: String = q[0]; var o := Vector3.ZERO; var pitch := 0.0
		if f < 0.66: var u := f / 0.66; o.z = lerpf(L, -L, u); pitch = 0.75 * pow(maxf(0.0, u - 0.72) / 0.28, 1.5)
		else: var u := (f - 0.66) / 0.34; var e := u * u * (3.0 - 2.0 * u); o.z = lerpf(-L, L, e); o.y = 0.15 * sin(PI * pow(u, 0.8)); pitch = lerpf(0.75, -0.10, u) + 0.55 * sin(PI * u)
		if l[0] == "f":                                         # the blade over the leg that carries stands highest
			var up := 0.075 * sin((f - 0.08) * TAU); r.shift(l[0] + l[1] + "0", Vector3(0, up, -0.10 * (0.33 - f if f < 0.66 else (f - 0.83) * 1.9)))
		o.x -= (0.07 if l[0] == "f" else 0.04) * (1.0 if l[1] == "l" else -1.0)                                  # sets one foot before the other
		_foot(l, o, pitch)

func _wind(k: float, t: float) -> void:
	var sh := sin(t * 47.0) * 0.006 * k; var q := smoothstep(0.1, 0.72, k); var p: Dictionary
	if how == "bite":                                         # on the spot: it goes up on its haunches, the neck stands straight, the jaws hang open over you
		p = between(k, [[0.0, {}], [0.25, {"+hips": Vector3(0, -0.14, 0.02), "neck": Vector3(0.20, 0, 0), "head": Vector3(0.10, 0.0, 0), "jaw": Vector3(-0.30, 0, 0)}],
			[0.72, {"+hips": Vector3(0, -0.30, -0.30), "hips": Vector3(-0.42, 0, 0), "loin": Vector3(-0.10, 0, 0), "chest": Vector3(-0.16, 0, 0), "neck": Vector3(-0.48, 0, 0), "neck2": Vector3(-0.18, 0, 0), "head": Vector3(0.62, 0, 0.22), "jaw": Vector3(0.62, 0, 0), "tail1": Vector3(-0.4, 0, 0)}],
			[1.0, {"+hips": Vector3(0, -0.32, -0.36), "hips": Vector3(-0.48, 0, 0), "loin": Vector3(-0.12, 0, 0), "chest": Vector3(-0.20, 0, 0), "neck": Vector3(-0.56, 0, 0), "neck2": Vector3(-0.22, 0, 0), "head": Vector3(0.72, 0, 0.30), "jaw": Vector3(0.80, 0, 0), "tail1": Vector3(-0.5, 0, 0)}]])
		apply(p); rig.shift("hips", Vector3(sh, 0, 0)); rig.turn("head", Vector3(sh * 3.0, 0, sh * 5.0))
		_stand({"fl": [Vector3(0.10, 0.20, 0.10) * q, 0.9 * q], "fr": [Vector3(-0.08, 0.0, -0.06) * q, 0.0], "bl": [Vector3(0.06, 0, 0.10) * q, 0.10 * q], "br": [Vector3(-0.06, 0, -0.04) * q, 0.20 * q]}); return
	# the charge: chest to the floor between forelegs thrown wide, the haunches high behind like a drawn spring, the jaws open along the ground. Seen from the front it gets wider and no lower
	p = between(k, [[0.0, {}], [0.28, {"+hips": Vector3(0, -0.10, -0.08), "neck": Vector3(-0.25, 0, 0), "head": Vector3(-0.15, 0.0, 0), "jaw": Vector3(-0.30, 0, 0)}],
		[0.72, {"+hips": Vector3(0, 0.08, -0.30), "hips": Vector3(0.42, 0, 0), "loin": Vector3(0.10, 0, 0), "chest": Vector3(0.10, 0, 0), "neck": Vector3(-0.34, 0, 0), "neck2": Vector3(-0.40, 0, 0), "head": Vector3(-0.42, 0, 0.14), "jaw": Vector3(0.42, 0, 0), "+fl0": Vector3(0.03, 0.15, 0), "+fr0": Vector3(-0.03, 0.15, 0), "tail1": Vector3(-0.9, 0, 0)}],
		[1.0, {"+hips": Vector3(0, 0.10, -0.40), "hips": Vector3(0.47, 0, 0), "loin": Vector3(0.12, 0, 0), "chest": Vector3(0.12, 0, 0), "neck": Vector3(-0.40, 0, 0), "neck2": Vector3(-0.46, 0, 0), "head": Vector3(-0.44, 0, 0.20), "jaw": Vector3(0.70, 0, 0), "+fl0": Vector3(0.04, 0.17, 0), "+fr0": Vector3(-0.04, 0.17, 0), "tail1": Vector3(-1.2, 0, 0)}]])
	apply(p); rig.shift("hips", Vector3(sh, 0, 0)); rig.turn("head", Vector3(sh * 3.0, 0, sh * 5.0))
	_stand({"fl": [Vector3(0.24, 0, 0.16) * q, 0.0], "fr": [Vector3(-0.24, 0, 0.08) * q, 0.0], "bl": [Vector3(0.06, 0, 0.0) * q, 0.12 * q], "br": [Vector3(-0.06, 0, -0.14) * q, 0.25 * q]})
func _charge(k: float) -> void:                                  # one long leap, jaws first; they shut at the end
	var r := rig; var up := sin(PI * clampf(k * 1.08, 0.0, 1.0)); var bite := smoothstep(0.62, 0.74, k)
	if how == "bite": up *= 0.15
	r.shift("hips", Vector3(0, 0.34 * up - 0.12 * smoothstep(0.75, 1.0, k), 0.35 * up)); r.turn("hips", Vector3(lerpf(-0.14, 0.24, smoothstep(0.0, 0.85, k)), 0, 0)); r.turn("chest", Vector3(lerpf(-0.12, 0.10, k), 0, 0))
	r.turn("neck", Vector3(lerpf(0.34, 0.16, k), 0, 0)); r.turn("neck2", Vector3(0.06, 0, 0)); r.turn("head", Vector3(lerpf(-0.62, 0.0, bite), 0, 0.12)); r.turn("jaw", Vector3(lerpf(0.62, -0.34, bite), 0, 0)); r.turn("tail1", Vector3(-0.7, 0, 0))
	var y := 0.42 * up
	_stand({"fl": [Vector3(0.0, y + 0.18 * up, lerpf(0.35, 0.72, smoothstep(0.0, 0.5, k)) - 0.35 * smoothstep(0.6, 1.0, k)), lerpf(0.5, -0.5, k) * up], "fr": [Vector3(0.0, y + 0.10 * up, lerpf(0.25, 0.60, smoothstep(0.0, 0.5, k)) - 0.35 * smoothstep(0.6, 1.0, k)), lerpf(0.6, -0.4, k) * up],
		"bl": [Vector3(0, y * 0.8, lerpf(-0.50, 0.30, smoothstep(0.25, 1.0, k))), 1.0 * up], "br": [Vector3(0, y * 0.75, lerpf(-0.42, 0.18, smoothstep(0.25, 1.0, k))), 1.1 * up]})

func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("neck", Vector3(-0.3, 0.3 if seed_ > 0.5 else -0.3, 0.2)); rig.kick("chest", Vector3(0, 0, 0.14))
func _dying(k: float) -> void:                                  # the forelegs give way first, then it lies down on its side and goes out
	var r := rig; r.rest(); angry(1.0 - k * 2.0); var f := smoothstep(0.0, 0.22, k); var s := smoothstep(0.14, 0.38, k)
	r.shift("hips", Vector3(0.18 * s, lerpf(-0.10 * f, -0.80, s), 0.05 * f)); r.turn("hips", Vector3(0.35 * f * (1.0 - s), 0, -1.35 * s)); r.turn("neck", Vector3(0.45 * f * (1.0 - s), 0.2 * s, 0.1 * s)); r.turn("head", Vector3(-0.3 * f, 0.15 * s, -0.12 * s)); r.turn("jaw", Vector3(0.2 * f, 0, 0))
	for l in ["f", "b"]: for q in ["l", "r"]: var d := 1.0 if q == "l" else -1.0; r.turn(l + q + "1", Vector3((-0.5 if l == "f" else 0.4) * s + 0.2 * d * s, 0, 0.25 * s)); r.turn(l + q + "2", Vector3((-0.5 if l == "f" else 0.3) * s, 0, 0))
	r.pose(dt_, 18.0); mat.set_shader_parameter("die", smoothstep(0.62, 1.0, k))
