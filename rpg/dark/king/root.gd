extends "res://dark/king/base.gd"
## THE ROOT (kind grave): a hand of dead wood and bone out of the floor with a piece of the King's heart in it. "wind" = it feeds him: the fingers press, and what they press out runs down into the floor; "strike" = they let go and something is born.
var _throb := 0.0
var _maw := 0.4
var _pulse := -1.0
func _build(id: int) -> void:
	model("root", AABB(Vector3(-1.5, -2.6, -1.5), Vector3(3.0, 5.2, 3.0))); tall = 2.0; last = 2.4; beat = [1.4, 0.2]; mat.set_shader_parameter("seat", 1.0); mat.set_shader_parameter("wick", 0.0); mat.set_shader_parameter("heart", Vector4(0, 1.38, 0, 1.1)); mat.set_shader_parameter("rim", 1.3)
	tints({9: Vector3(1.75, 1.80, 1.85), 7: Vector3(1.4, 1.36, 1.25)}); rig.names.size(); _lean = Vector3([0.06, -0.08, 0.04][id % 3], id * 1.3, [0.05, 0.03, -0.09][id % 3])
	hang("head", "heart", Vector3(0, 0.3, 0)); hang("mouth", "heart", Vector3(0, 0.25, 0.2)); hang("hand", "f0c", Vector3(0, 0.2, 0))
	solid = [["base", Vector3(0, 0.1, 0), Vector3(0, 1.0, 0), 0.24]]
	for i in 5: for q: String in ["a", "b", "c"]: var n: int = rig.names["f%d%s" % [i, q]]; solid.append(["f%d%s" % [i, q], rig.joint[n], rig.tip[n], 0.05])
var _lean := Vector3.ZERO
func glows() -> Array: return [[global_transform * (rig.at("heart") * Vector3(0, 0.25, 0)), Color(1.0, 0.24, 0.08), 4.0 * _maw, 4.5]] if _maw > 0.1 else []
func _fingers(close: float, sway: float, t: float) -> void:       # 0 wide open .. 1 round the heart .. 1.4 presses it
	for i in 5:
		var w := TAU * i / 5.0; var ax := Vector3(cos(w), 0, -sin(w)); var a := lerpf(0.62, 0.0, close) + 0.05 * sway * sin(t * (1.1 + 0.17 * i) + i * 2.1)              # + = outward
		rig.turn("f%da" % i, ax * a); rig.turn("f%db" % i, ax * (a * 0.75 - 0.14 * maxf(0.0, close - 1.0))); rig.turn("f%dc" % i, ax * (a * 0.9 - 0.50 * maxf(0.0, close - 1.0)))
func _act(s: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var close := 0.82 + 0.10 * sin(t * 1.3); var sway := 1.0; var speed := 8.0; var glow := 0.40 + 0.18 * maxf(0.0, sin(t * 2.6)); var beat_ := 1.0 + 0.05 * maxf(0.0, sin(t * 2.6)); _pulse = -1.0
	r.turn("base", Vector3(_lean.x, 0, _lean.z)); r.turn("wrist", Vector3(0.05 * sin(t * 0.9), 0.10 * sin(t * 0.7), 0.05 * cos(t * 0.8)))
	match s:
		"sleep": close = 1.0; glow = 0.15
		"wind":                                                    # three presses, each harder, each sends its light down
			var b := fposmod(k * 3.0 - 0.001, 1.0) if k > 0.0 else 0.0; var p := smoothstep(0.0, 0.35, b); close = lerpf(0.7, 1.15 + 0.25 * k, p); beat_ = 1.0 + (0.16 + 0.14 * k) * (1.0 - p); glow = 0.6 + 0.7 * k + 0.7 * p; sway = 0.2; speed = 20.0; _pulse = lerpf(1.35, 0.0, clampf((b - 0.18) / 0.82, 0.0, 1.0)) if b > 0.18 else 1.5
			r.turn("wrist", Vector3(0.04 * sin(t * 37.0) * k, 0, 0.04 * sin(t * 31.0) * k)); r.size("base", Vector3(1.0 + 0.05 * p, 1.0 - 0.04 * p, 1.0 + 0.05 * p))
		"strike": close = -0.35; glow = 2.4; beat_ = 1.25; speed = 40.0
		"after": close = lerpf(-0.2, 0.9, smoothstep(0.2, 1.0, k)); glow = lerpf(1.6, 0.3, k); beat_ = lerpf(0.75, 1.0, k)
		"rise": var q := 1.0 - smoothstep(0.0, 0.7, k); r.shift("base", Vector3(0, -2.35 * q * q, 0)); r.turn("base", Vector3(0.12 * sin(t * 40.0) * q, 2.2 * q, 0.12 * cos(t * 33.0) * q)); close = lerpf(1.25, 0.6, smoothstep(0.6, 0.9, k)); speed = 40.0; glow = 0.3 + 0.8 * k
		"stun", "open": r.turn("wrist", Vector3(0.3 * sin(t * 7.0), 0, 0.3 * cos(t * 6.0))); close = 0.3 + 0.2 * sin(t * 9.0)
	_fingers(close, sway, t); r.size("heart", Vector3.ONE * beat_); r.pose(dt, speed); _maw = lerpf(_maw, glow, 1.0 - exp(-dt * 14.0)); mat.set_shader_parameter("maw", _maw); mat.set_shader_parameter("pulse", _pulse)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("wrist", Vector3(-0.2, 0, 0.16 if fmod(clock * 9.0, 1.0) > 0.5 else -0.16)); rig.kick("base", Vector3(-0.05, 0, 0))
func _dying(k: float) -> void:                                   # the fingers lose what they held; it goes out; the hand falls open and dries up
	var r := rig; r.rest(); var a := smoothstep(0.0, 0.22, k); var b := smoothstep(0.18, 0.62, k); r.turn("base", Vector3(_lean.x + 0.10 * b, 0, _lean.z)); r.turn("wrist", Vector3(1.15 * b * b, 0, 0.35 * b)); _fingers(lerpf(1.2 - 1.6 * a, 0.1, b), 0.0, clock)
	r.shift("heart", Vector3(0, -0.20 * b, 0.55 * b)); r.size("heart", Vector3.ONE * maxf(0.02, lerpf(1.0 + 0.3 * a, 0.15, b))); r.pose(dt_, 12.0); _maw = 2.0 * (1.0 - b) * (0.6 + 0.4 * sin(clock * 30.0)); mat.set_shader_parameter("maw", maxf(0.0, _maw)); mat.set_shader_parameter("pulse", -1.0); mat.set_shader_parameter("die", smoothstep(0.62, 1.0, k))
