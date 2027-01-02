extends "res://dark/beasts/horde.gd"
## THE BLOAT (slime). Three or four of the drowned in one skin. It drags itself on arms that were not made for it; before it throws itself it leans back, swells against its rope, and the light in its throat comes up.
## Dies by tearing open from the mouth down: what falls out is dark/beasts/crawler.gd, the game puts it there.
const HANDS := {"l": Vector3(0.636, 0.07, 0.65), "r": Vector3(-0.546, 0.058, 0.726)}      # wrists at rest
var _soft := Vector3.ONE; var _v := Vector3.ZERO; var _lean := Vector3.ZERO; var _lv := Vector3.ZERO
var _gait := 0.0
var _was := Vector3.INF
var _gone := false
var _glow := 0.35
func _build(_id: int) -> void:
	paint([Vector3(0.020, 0.024, 0.052), Vector3(0.052, 0.068, 0.110), Vector3(0.100, 0.160, 0.205), Vector3(0.185, 0.300, 0.370), Vector3(0.330, 0.500, 0.580)])
	tints({6: Vector3(0.6, 0.6, 0.7), 9: Vector3(1.9, 1.75, 1.45), 12: Vector3(0.35, 0.36, 0.40), 8: Vector3(0.9, 0.55, 0.55), 14: Vector3(0.55, 1.1, 0.75)}); put("cloth2", Vector3(0.34, 0.44, 0.66)); put("rim", 1.25); put("twist", 46.0)
	put("core", Vector4(0.03, 0.80, 0.47, 0.20))
	model("bloat", AABB(Vector3(-1.6, -0.2, -1.8), Vector3(3.2, 2.6, 4.2))); tall = 1.5; last = 2.6; beat = [0.7, 0.22]
	solid = [["belly", Vector3(-0.18, 0.40, 0.0), Vector3(0.18, 0.40, 0.05), 0.40], ["mass", Vector3(0, 0.80, 0.0), Vector3(0, 0.95, 0.0), 0.33], ["hump", Vector3(-0.22, 1.10, -0.14), Vector3(-0.27, 1.28, 0.0), 0.20]]
	for b: String in ["la1", "la2", "ra1", "ra2", "ta1", "ta2", "ll1", "ll2"]: var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.055])
	hang("head", "hump", Vector3(-0.1, 0.45, 0.2)); hang("mouth", "head", Vector3(0, -0.30, 0.34)); hang("hand", "la3", Vector3.ZERO)
	for b in ["re1", "re2", "re3"]: rig.loose(b, 0.0, 0.02, 0.02)
## a hand on the floor: moved by off, turned, lifted at the wrist (pitch)
func _hand(s: String, off: Vector3, pitch := 0.0, yaw := 0.0, elbow := 1.0) -> void:
	var d := 1.0 if s == "l" else -1.0
	rig.reach(s + "a1", s + "a2", s + "a3", (HANDS[s] as Vector3) + off, Vector3(0.9 * d, elbow, -0.35), Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch))
func _gape(v: float) -> void: rig.turn("jaw", Vector3(lerpf(-0.42, 0.16, v), 0, 0.06 * (1.0 - v)))       # 0 nearly shut .. 1 further than a jaw goes
func _act(s: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var br := sin(t * 1.7); var goal := Vector3(1.0 + 0.018 * br, 1.0 - 0.012 * br, 1.0 + 0.022 * br); var speed := 12.0; var a := 0.0; var gape := 0.42 + 0.12 * sin(t * 1.7 - 0.8); var glow := 0.85 + 0.22 * sin(t * 1.7 - 0.8)
	r.turn("ta1", Vector3(0.04 * br, 0, 0.05 * sin(t * 0.9))); r.turn("ta2", Vector3(0.10 * sin(t * 0.9 - 0.7), 0, 0)); r.turn("ta3", Vector3(0.16 * sin(t * 0.9 - 1.5), 0, 0.1 * sin(t * 1.3)))
	var l := Vector3.ZERO; var rr := Vector3.ZERO; var lp := 0.0; var rp := 0.0
	match s:
		"sleep":                                                      # sunk into itself, it bubbles
			goal = Vector3(1.14 + 0.03 * br, 0.74 + 0.05 * br, 1.08 + 0.03 * br); r.shift("belly", Vector3(0, -0.12, 0.04)); r.turn("mass", Vector3(0.24 + 0.03 * br, 0, 0.08)); r.turn("hump", Vector3(0.22 + 0.04 * br, 0, -0.10)); r.shift("mass", Vector3(0, -0.10 + 0.02 * br, 0)); r.turn("head", Vector3(0.12 + 0.03 * br, 0.1, 0.16)); gape = 0.10 + 0.14 * maxf(0.0, br); glow = 0.12 + 0.12 * maxf(0.0, br); speed = 4.0
		"idle", "open":
			r.turn("mass", Vector3(0.02 * br, 0.05 * sin(t * 0.6), 0.035 * sin(t * 0.8))); r.turn("hump", Vector3(0, 0, 0.04 * sin(t * 0.8 - 0.8))); r.turn("head", Vector3(0.05 * sin(t * 0.7), 0.16 * sin(t * 0.5), 0.05 * sin(t * 0.9)))
			lp = 0.02 * br
		"walk":
			_gait = fmod(_gait + dt * 1.35, 1.0); var g := _gait * TAU; speed = 26.0
			for q: Array in [["l", _gait], ["r", fmod(_gait + 0.5, 1.0)]]:
				var f: float = q[1]; var o := Vector3.ZERO; var pt := 0.0
				if f < 0.56: o.z = lerpf(0.34, -0.36, f / 0.56); pt = 0.45 * smoothstep(0.35, 0.56, f)
				else: var u := (f - 0.56) / 0.44; o.z = lerpf(-0.36, 0.34, u * u * (3.0 - 2.0 * u)); o.y = 0.30 * sin(PI * u); o.x = 0.10 * sin(PI * u) * (1.0 if q[0] == "l" else -1.0); pt = lerpf(0.45, -0.35, u)
				if q[0] == "l": l = o; lp = pt
				else: rr = o; rp = pt
			var haul := maxf(0.0, sin(g * 2.0 - 0.5)); goal = Vector3(1.0 + 0.05 * haul, 1.0 - 0.07 * haul, 1.0 + 0.08 * haul); r.shift("belly", Vector3(0.03 * sin(g), 0.02 * haul, 0.07 * sin(g * 2.0 - 0.9)))
			r.turn("belly", Vector3(0.06 + 0.07 * haul, 0.10 * sin(g - 0.3), 0.05 * sin(g))); r.turn("mass", Vector3(0.06 - 0.10 * haul, 0.14 * sin(g - 0.6), 0.10 * sin(g - 0.2))); r.turn("hump", Vector3(-0.06 * haul, 0.08 * sin(g - 1.2), -0.12 * sin(g - 0.8))); r.turn("head", Vector3(-0.08 + 0.08 * haul, -0.10 * sin(g - 0.8), 0.10 * sin(g - 1.0))); gape = 0.35 + 0.25 * haul
			r.turn("ll1", Vector3(0, 0.10 * sin(g), 0)); r.turn("rl1", Vector3(0, 0.12 * sin(g + 1.0), 0)); r.turn("ta1", Vector3(0.12 * sin(g - 1.5), 0, 0.10 * sin(g * 2.0 - 1.0))); r.turn("ta2", Vector3(0.22 * sin(g * 2.0 - 2.0), 0, 0)); r.turn("ta3", Vector3(0.35 * sin(g * 2.0 - 2.8), 0, 0))
		"wind": a = k; speed = 18.0; var w := _wind(k, t); goal = w[0]; gape = w[1]; glow = w[2]; l = w[3]; rr = w[4]; lp = w[5]; rp = w[5]
		"strike":
			a = 1.0; speed = 46.0; var u := 1.0 - pow(1.0 - minf(1.0, k * 1.8), 3.0); var hit := smoothstep(0.55, 0.95, k); var up := sin(PI * minf(1.0, k * 1.15))
			goal = Vector3(lerpf(0.86, 1.22, hit), lerpf(1.10, 0.76, hit), lerpf(1.26, 1.14, hit)); _soft = _soft.lerp(goal, 0.35); r.shift("belly", Vector3(0, 0.24 * up, 0.40 * u)); r.turn("belly", Vector3(0.16 * u, 0, 0)); r.turn("mass", Vector3(0.14 * u, 0, 0)); r.turn("hump", Vector3(0.12 * u, 0, 0)); r.turn("head", Vector3(-0.34 * u, 0, 0.05)); r.shift("head", Vector3(0, 0.02, 0.03) * u); gape = lerpf(1.25, 0.35, smoothstep(0.70, 1.0, k)); glow = 2.4
			l = Vector3(0.05, 0.62 * up * (1.0 - hit), lerpf(0.30, 0.62, u)); rr = Vector3(-0.05, 0.50 * up * (1.0 - hit), lerpf(0.30, 0.55, u)); lp = lerpf(-0.9, 0.0, hit); rp = lp
			r.turn("ta1", Vector3(-0.5, 0, 0)); r.turn("ta2", Vector3(-1.4 * u, 0, 0)); r.turn("ta3", Vector3(-0.8, 0, 0))
		"after":
			var u := 1.0 - smoothstep(0.25, 1.0, k); goal = Vector3.ONE.lerp(Vector3(1.24, 0.68, 1.18), u); r.shift("belly", Vector3(0, 0, 0.30 * u)); r.turn("belly", Vector3(0.16 * u, 0, 0)); r.turn("mass", Vector3(0.36 * u, 0, 0.05 * u)); r.turn("hump", Vector3(0.20 * u, 0, -0.1 * u)); r.turn("head", Vector3(0.10 * u, 0.10 * u, 0.18 * u)); gape = 0.35 + 0.3 * u; glow = 0.4 + 0.8 * u; l = Vector3(0.10, 0, 0.42) * u; rr = Vector3(-0.12, 0, 0.36) * u; speed = 14.0
		"rise":                                                       # a wet patch that remembers what it was
			var u := smoothstep(0.0, 0.9, k); goal = Vector3(1.35 - 0.35 * u, 0.12 + 0.88 * u, 1.30 - 0.30 * u); _soft = goal; r.turn("mass", Vector3(0.6 * (1.0 - u), 0, 0)); r.turn("head", Vector3(-0.5 * (1.0 - u), 0, 0)); gape = 1.0 - 0.6 * u; glow = 1.5 - u; l = Vector3(0.05, 0, 0.28) * (1.0 - u); rr = Vector3(-0.05, 0, 0.22) * (1.0 - u)
		"stun":
			var q := sin(t * 7.0); goal = Vector3(1.10, 0.86 + 0.03 * sin(t * 14.0), 1.06); r.turn("belly", Vector3(0, 0, 0.07 * q)); r.turn("mass", Vector3(0.10, 0.12 * sin(t * 5.0), 0.12 * sin(t * 7.0 - 0.7))); r.turn("head", Vector3(0.40, 0.25 * sin(t * 5.0 - 0.6), 0.35 * sin(t * 7.0 - 1.2))); gape = 0.8; glow = 0.15; l = Vector3(0.12, 0, 0.10); rr = Vector3(-0.12, 0, -0.10)
	_spring(goal, dt); _shape(); _gape(gape); _hand("l", l, lp); _hand("r", rr, rp)
	_glow = lerpf(_glow, glow, 1.0 - exp(-dt * 14.0)); put("power", _glow); r.pose(dt, speed); angry(a)
func _wind(k: float, t: float) -> Array:                        # leans back and swells against the rope; then a shudder goes through it
	var u := smoothstep(0.0, 0.62, k); var e := smoothstep(0.55, 1.0, k); var sh := sin(t * 55.0) * e; var r := rig
	r.shift("belly", Vector3(0.008 * sh, 0.05 * u, -0.26 * u)); r.turn("belly", Vector3(-0.20 * u, 0, 0.015 * sh)); r.turn("mass", Vector3(-0.30 * u - 0.05 * e, 0, 0.02 * sh)); r.turn("hump", Vector3(-0.24 * u, 0, 0.03 * sh)); r.turn("head", Vector3(-0.12 * u + 0.24 * e, 0, 0.05 * sh))
	r.turn("ta1", Vector3(-0.35 * u, 0, 0.30 * u)); r.turn("ta2", Vector3(-1.9 * u, 0, 0.1 * sh)); r.turn("ta3", Vector3(-0.6 * u, 0, 0.12 * sh))
	return [Vector3(1.0 + 0.10 * u + 0.08 * e + 0.012 * sh, 1.0 + 0.04 * u + 0.05 * e, 1.0 + 0.06 * u + 0.08 * e), 0.45 + 0.85 * smoothstep(0.1, 0.8, k), 0.5 + 0.9 * u + 1.6 * e, Vector3(0.06, 0, 0.16) * u, Vector3(-0.06, 0, 0.12) * u, 0.0]
func _spring(goal: Vector3, dt: float) -> void:                 # the mass comes after whatever it does
	var h := minf(dt, 0.03); _v += ((goal - _soft) * 240.0 - _v * 13.0) * h; _soft = (_soft + _v * h).clamp(Vector3.ONE * 0.08, Vector3.ONE * 1.6)
	var here := global_position; var pull := (here - _was) / maxf(dt, 0.004) if _was != Vector3.INF else Vector3.ZERO; _was = here; pull = global_basis.orthonormalized().inverse() * pull.limit_length(5.0)
	_lv += (Vector3(-pull.z * 0.055, 0, pull.x * 0.055) - _lean * 11.0 - _lv * 0.9) * h * 12.0; _lean = (_lean + _lv * h * 6.0).limit_length(0.4)
func _shape() -> void:
	var r := rig; var inv := Vector3.ONE / _soft; r.size("belly", _soft); r.size("mass", Vector3.ONE.lerp(inv, 0.45)); var left := Vector3.ONE / (_soft * Vector3.ONE.lerp(inv, 0.45))
	for b in ["head", "la1", "ra1", "hump"]: r.size(b, Vector3.ONE.lerp(left, 0.8))
	r.size("re1", inv); r.turn("mass", _lean * 0.5); r.turn("hump", _lean); r._ss[r.names.belly] = _soft
func hurt(dir := Vector3.ZERO) -> void: super(dir); _v += Vector3(3.2, -4.6, 3.2); rig.kick("head", Vector3(-0.35, 0.25 if seed_ > 0.5 else -0.25, 0.2)); rig.kick("hump", Vector3(-0.15, 0, 0.12)); rig.kick("ta2", Vector3(0.8, 0, 0))
func _dying(k: float) -> void:                                   # the skin gives way from the mouth down, the halves sink to either side, the light goes out over what crawls away
	var r := rig; r.rest(); var up := smoothstep(0.0, 0.10, k); var open := smoothstep(0.07, 0.30, k); var sink := smoothstep(0.16, 0.52, k)
	r.turn("mass", Vector3(-0.22 * up * (1.0 - sink) + 0.25 * sink, 0, 0.10 * sink)); r.turn("head", Vector3(-0.45 * up + 0.5 * sink, 0, 0.35 * sink)); r.turn("hump", Vector3(0.20 * sink, 0, 0.55 * sink)); _gape(0.5 + 1.0 * up); _hand("l", Vector3(0.22, 0, 0.22) * sink, 0.0, 0.3 * sink, 1.0 - 1.1 * sink); _hand("r", Vector3(-0.24, 0, 0.16) * sink, 0.0, -0.3 * sink, 1.0 - 1.1 * sink)
	var g := Vector3(1.0 + 0.16 * up + 0.26 * sink, 1.0 + 0.08 * up - 0.78 * sink, 1.0 + 0.10 * up + 0.16 * sink); _soft = _soft.lerp(g, 1.0 - exp(-dt_ * 20.0)); _shape(); put("tear", Vector2(0.23 * open, 0.02)); put("power", lerpf(3.0, 0.0, smoothstep(0.10, 0.45, k)))
	r.pose(dt_, 22.0); put("die", smoothstep(0.55, 1.0, k)); angry(1.0 - k * 3.0)
