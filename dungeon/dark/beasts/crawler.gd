extends "res://dark/beasts/horde.gd"
## THE CRAWLER (slimelet). The upper half of somebody, still wet, a caul over its face: pulls itself along by the hands, fast and low; presses itself up on both arms before it throws itself at a knee.
const WRIST := Vector3(0.226, 0.054, 0.488)
var _gait := 0.0
var _lie := 0.0
func _build(id: int) -> void:
	paint([Vector3(0.022, 0.030, 0.060), Vector3(0.062, 0.086, 0.130), Vector3(0.120, 0.190, 0.240), Vector3(0.220, 0.340, 0.410), Vector3(0.380, 0.540, 0.620)]); put("face", Vector4(0.0, 0.42, 0.40, 0.14))
	tints({8: Vector3(0.95, 0.42, 0.38), 7: Vector3(1.0, 0.95, 0.85), 12: Vector3(0.28, 0.38, 0.62), 14: Vector3(0.55, 1.1, 0.75)}); put("rim", 1.9); put("core", Vector4(0.0, 0.34, 0.38, 0.12)); put("power", 0.9); put("dark_density", 72.0); put("thin_", Vector3(0.10, 0.13, 0.12))
	model("crawler", AABB(Vector3(-1.0, -0.2, -1.6), Vector3(2.0, 1.8, 3.2))); tall = 0.6; last = 1.8; beat = [0.55, 0.2]; _gait = seed_
	solid = [["chest", Vector3(0, 0.27, -0.08), Vector3(0, 0.33, 0.12), 0.12], ["head", Vector3(0, 0.45, 0.33), Vector3(0, 0.38, 0.37), 0.08], ["base", Vector3(0, 0.12, -0.36), Vector3(0, 0.17, -0.2), 0.07], ["t2", Vector3(0, 0.03, -0.55), Vector3(0, 0.03, -0.8), 0.05]]
	for b: String in ["la1", "la2", "ra1", "ra2"]: var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.032])
	hang("head", "head", Vector3(0, 0.2, 0.05)); hang("mouth", "head", Vector3(0, -0.02, 0.22)); hang("hand", "ra3", Vector3.ZERO)
	rig.loose("h1", 0.16, 0.12, 0.02); rig.loose("t1", 0.02, 0.10, 0.045); rig.loose("t2", 0.0, 0.12, 0.022)

func _hand(s: String, off: Vector3, pitch := 0.0, yaw := 0.0, elbow := 1.0) -> void:
	var d := 1.0 if s == "l" else -1.0
	rig.reach(s + "a1", s + "a2", s + "a3", Vector3(WRIST.x * d, WRIST.y, WRIST.z) + off, Vector3(0.8 * d, elbow, -0.5), Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch))
func _act(s: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock * 1.15; var br := sin(t * 2.4); var l := Vector3.ZERO; var rr := Vector3.ZERO; var lp := 0.0; var rp := 0.0; var speed := 14.0; var a := 0.0; var jaw := -0.12 + 0.10 * br; var glow := 0.45
	match s:
		"sleep": speed = 5.0; r.shift("base", Vector3(0, -0.06, 0)); r.turn("chest", Vector3(0.10, 0, 0.08 + 0.02 * br)); r.shift("chest", Vector3(0, -0.08, 0)); r.turn("head", Vector3(0.45, 0.1, 0.5)); jaw = -0.25; glow = 0.15; l = Vector3(0.05, -0.01, 0.10); rr = Vector3(0.02, -0.01, -0.12)
		"idle", "open": r.turn("chest", Vector3(0.02 * br, 0.10 * sin(t * 0.8), 0.03 * br)); r.turn("head", Vector3(-0.05 + 0.05 * br, 0.35 * sin(t * 0.8 - 0.5), 0.22 * sin(t * 1.3))); l = Vector3(0, 0, 0.05); rr = Vector3(0, 0, -0.04)
		"walk":
			_gait = fmod(_gait + dt * 2.25, 1.0); var g := _gait * TAU; speed = 34.0
			for q: Array in [["l", _gait], ["r", fmod(_gait + 0.5, 1.0)]]:
				var f: float = q[1]; var o := Vector3.ZERO; var pt := 0.0; var d := 1.0 if q[0] == "l" else -1.0
				if f < 0.54: o.z = lerpf(0.20, -0.30, f / 0.54); pt = 0.6 * smoothstep(0.30, 0.54, f)
				else: var u := (f - 0.54) / 0.46; o.z = lerpf(-0.30, 0.20, u * u * (3.0 - 2.0 * u)); o.y = 0.17 * sin(PI * u); o.x = 0.10 * sin(PI * u) * d; pt = lerpf(0.6, -0.6, u)
				if q[0] == "l": l = o; lp = pt
				else: rr = o; rp = pt
			r.shift("base", Vector3(0.03 * sin(g), 0.015 * absf(sin(g)), 0)); r.turn("base", Vector3(0, 0.26 * sin(g + 0.4), 0.10 * sin(g))); r.shift("chest", Vector3(0, -0.02 + 0.03 * absf(sin(g)), 0)); r.turn("chest", Vector3(0.05, 0.10 * sin(g - 0.2), 0.22 * sin(g))); r.turn("head", Vector3(-0.05 + 0.06 * sin(g * 2.0), -0.30 * sin(g), -0.26 * sin(g + 0.3))); jaw = 0.05 + 0.12 * sin(g * 2.0); glow = 1.0
		"wind":
			a = k; speed = 22.0; var u := smoothstep(0.0, 0.6, k); var e := smoothstep(0.5, 1.0, k); var sh := sin(t * 60.0) * e
			r.shift("base", Vector3(0, 0.02 * u, -0.16 * u)); r.turn("base", Vector3(-0.30 * u, 0, 0)); r.shift("chest", Vector3(0, 0.10 * u, -0.04 * u)); r.turn("chest", Vector3(-0.42 * u - 0.08 * e, 0, 0.02 * sh)); r.turn("head", Vector3(0.36 * u - 0.25 * e, 0.06 * sh, 0.30 * u + 0.08 * sh)); jaw = lerpf(-0.12, 0.38, u); glow = 0.45 + 1.6 * e
			l = Vector3(0.05, 0, -0.10) * u; rr = Vector3(-0.05, 0, -0.10) * u
		"strike":
			a = 1.0; speed = 55.0; var u := 1.0 - pow(1.0 - minf(1.0, k * 1.8), 3.0); var up := sin(PI * minf(1.0, k * 1.1)); r.shift("base", Vector3(0, 0.26 * up, 0.30 * u)); r.turn("base", Vector3(lerpf(-0.45, 0.10, k), 0, 0)); r.turn("chest", Vector3(-0.10 * u, 0, 0.10)); r.turn("head", Vector3(-0.10, 0, 0.12)); jaw = lerpf(0.45, -0.30, smoothstep(0.65, 0.95, k)); glow = 2.0
			l = Vector3(-0.02, 0.42 * up, 0.42 * u); rr = Vector3(0.02, 0.36 * up, 0.36 * u); lp = lerpf(-0.8, 0.3, k); rp = lp
		"after": var u := 1.0 - smoothstep(0.3, 1.0, k); r.shift("base", Vector3(0, -0.05, 0.14) * u); r.shift("chest", Vector3(0, -0.12, 0.04) * u); r.turn("chest", Vector3(0.14, 0, 0.10) * u); r.turn("head", Vector3(0.10, 0.2, 0.35) * u); l = Vector3(0.10, 0, 0.18) * u; rr = Vector3(-0.08, 0, 0.12) * u; jaw = 0.2 * u
		"rise":                                                        # up from the wet: a hand, another hand, then the rest follows
			speed = 18.0; var u := smoothstep(0.35, 1.0, k); var v := 1.0 - u; r.shift("base", Vector3(0, -0.20, -0.10) * v); r.shift("chest", Vector3(0, -0.13, 0) * v); r.turn("chest", Vector3(0.25, 0, 0.25 * sin(k * 9.0)) * v); r.turn("head", Vector3(0.7, 0.2, 0.4) * v); jaw = 0.4 * sin(PI * k)
			l = Vector3(0.0, 0.20 * sin(PI * clampf(k / 0.35, 0.0, 1.0)), 0.18 * v); rr = Vector3(0.0, 0.18 * sin(PI * clampf((k - 0.25) / 0.35, 0.0, 1.0)), 0.10 * v); put("die", 0.5 * (1.0 - smoothstep(0.0, 0.4, k)))
		"stun": var q := sin(t * 9.0); r.turn("chest", Vector3(0.10, 0.2 * q, 0.2 * sin(t * 7.0))); r.shift("chest", Vector3(0, -0.08, 0)); r.turn("head", Vector3(0.3, 0.5 * sin(t * 8.0), 0.5 * q)); l = Vector3(0.12, 0, 0.06); rr = Vector3(-0.12, 0, 0.02); jaw = 0.3; glow = 0.2
	if s != "rise": put("die", 0.0)
	r.turn("jaw", Vector3(jaw, 0, 0.10)); _hand("l", l, lp); _hand("r", rr, rp); put("power", glow); r.pose(dt, speed); angry(a)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("chest", Vector3(-0.25, 0.3, 0.3)); rig.kick("head", Vector3(-0.6, 0.4, 0.3))
func _dying(k: float) -> void:                                   # the arms give way, the face goes down on the stone, the light in it last
	var r := rig; r.rest(); var u := smoothstep(0.0, 0.18, k); r.shift("base", Vector3(0, -0.10 * u, 0)); r.shift("chest", Vector3(0, -0.13 * u, 0.02 * u)); r.turn("chest", Vector3(0.12 * u, 0, 0.30 * u)); r.turn("head", Vector3(0.55 * u, 0.2 * u, 0.55 * u)); r.turn("jaw", Vector3(0.25 * u, 0, 0))
	_hand("l", Vector3(0.12, 0.0, 0.12) * u, 0.0, 0.4 * u, 1.0 - 1.0 * u); _hand("r", Vector3(-0.10, 0.0, -0.16) * u, 0.0, 0.5 * u, 1.0 - 1.0 * u); put("power", 1.2 * (1.0 - smoothstep(0.1, 0.5, k))); r.pose(dt_, 24.0); put("die", smoothstep(0.45, 1.0, k)); angry(1.0 - k * 2.0)
