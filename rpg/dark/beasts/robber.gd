extends "res://dark/beasts/horde.gd"
## THE GRAVE ROBBER (imp). A thin man-like thing under a hood, stooped below its sack, feet in rags so that nobody hears it; keys and rings of the dead at its belt, a hooked knife in the right hand, the left one always open.
## loot(0..1) fills the sack and lets a candlestick, a cup and a dead hand look out of it. how = "flee" (in walk), or the state flee: runs bent double, holds the sack by its neck and keeps looking back.
const LW := Vector3(0.275, 0.830, 0.195)
const RW := Vector3(-0.280, 0.805, 0.175)
const FOOT := Vector3(0.120, 0.100, -0.050)
var _full := 0.0
var _want := 0.0
var _gait := 0.0
var _look := 0.0
var _limp := 0.0
func _build(id: int) -> void:
	var t: float = [1.0, 0.86, 1.1][id % 3]
	paint([Vector3(0.030, 0.030, 0.050), Vector3(0.080, 0.090, 0.115), Vector3(0.150, 0.190, 0.215), Vector3(0.270, 0.340, 0.370), Vector3(0.430, 0.520, 0.540)])
	tints({6: Vector3(1.75, 1.50, 0.22) * t, 5: Vector3(0.80, 0.75, 0.75), 12: Vector3(0.6, 0.6, 0.7), 14: Vector3(1.35, 0.95, 0.25), 4: Vector3(1.25, 1.12, 0.9)})
	put("cloth2", Vector3(0.22, 0.42, 0.95)); put("face", Vector4(0.0, 1.32, 0.33, 0.17)); put("sack", Vector3(0.80, 0.84, 0.92)); put("rim", 2.0); put("veins", 0.5)
	model("robber", AABB(Vector3(-1.3, -0.3, -1.4), Vector3(2.6, 2.6, 2.8))); tall = 1.55; last = 2.2; beat = [0.45, 0.2]; _gait = seed_
	solid = [["chest", Vector3(0, 1.0, -0.02), Vector3(0, 1.2, 0.05), 0.16], ["hips", Vector3(0, 0.62, -0.05), Vector3(0, 0.85, -0.05), 0.15], ["head", Vector3(0, 1.30, 0.20), Vector3(0, 1.38, 0.20), 0.13], ["sack", Vector3(0.03, 0.95, -0.34), Vector3(0.03, 1.10, -0.33), 0.20]]
	for b: String in ["la1", "la2", "ra1", "ra2", "ll1", "ll2", "rl1", "rl2"]: var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.05])
	solid.append(["ra3", Vector3(-0.246, 0.75, 0.27), Vector3(-0.24, 0.92, 0.42), 0.02])
	hang("head", "head", Vector3(0, 0.26, 0.10)); hang("mouth", "head", Vector3(0, 0.02, 0.24)); hang("hand", "ra3", Vector3(0.03, -0.05, 0.08))
	rig.loose("tip", 0.05, 0.08, 0.02); rig.loose("keys", 0.01, 0.03, 0.02); rig.loose("skf", 0.14, 0.12, 0.02); rig.loose("skb", 0.10, 0.12, 0.02); rig.loose("mant", 0.16, 0.12, 0.02)
func loot(v: float) -> void:
	if v > _want: rig.kick("sack", Vector3(-0.35, 0, 0.15))
	_want = v
func _hands(l: Vector3, r: Vector3, lb: Variant = null, rb: Variant = null, up := 0.0) -> void:
	rig.reach("la1", "la2", "la3", l, Vector3(0.9, -0.4 + up, -0.8), lb); rig.reach("ra1", "ra2", "ra3", r, Vector3(-0.9, -0.4, -0.8), rb)
func _feet(l: Vector3, r: Vector3, lp := 0.0, rp := 0.0, open := 0.0) -> void:
	rig.reach("ll1", "ll2", "ll3", FOOT + l, Vector3(0.25 + open, 0, 1), Basis(Vector3.UP, 0.15 + open * 0.5) * Basis(Vector3.RIGHT, lp)); rig.reach("rl1", "rl2", "rl3", FOOT * Vector3(-1, 1, 1) + r, Vector3(-0.25 - open, 0, 1), Basis(Vector3.UP, -0.15 - open * 0.5) * Basis(Vector3.RIGHT, rp))
func _bag(dt: float, sway := 0.0, lift := 0.0) -> void:              # empty it hangs like a skin, full it stands out over the shoulders
	_full = move_toward(_full, _want, dt * 2.4); var f := _full; var s := Vector3(lerpf(0.66, 1.14, f), lerpf(0.92, 1.10, f), lerpf(0.52, 1.18, f)); rig.size("sack", s); rig.turn("sack", Vector3(lerpf(0.10, -0.02, f) + lift, 0, sway * (0.6 + 0.6 * f)))
	var g := smoothstep(0.35, 1.0, f); var m := lerpf(0.05, 1.0, g); rig.size("loot", Vector3(m / s.x, m / s.y, m / s.z)); rig.shift("loot", Vector3(0, -0.16 * (1.0 - g), 0))
## one step of a walk at phase f: [offset of the ankle, pitch]; long = half a step, high = how far it lifts
static func _step(f: float, long: float, high: float, down := 0.58) -> Array:
	f = fposmod(f, 1.0)
	if f < down: var a := f / down; return [Vector3(0, 0.05 * smoothstep(0.65, 1.0, a), lerpf(long, -long, a)), 0.65 * smoothstep(0.6, 1.0, a) - 0.25 * (1.0 - smoothstep(0.0, 0.15, a))]
	var u := (f - down) / (1.0 - down); var e := u * u * (3.0 - 2.0 * u); return [Vector3(0, 0.05 * (1.0 - u) + high * sin(PI * u), lerpf(-long, long, e)), lerpf(0.65, -0.25, e)]
func _act(s: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var br := sin(t * 1.9); var a := 0.0; var speed := 13.0; var sway := 0.0; var lift := 0.0
	if s == "flee" or (s == "walk" and how == "flee"): s = "flee"
	match s:
		"sleep":                                                       # squats with its back to the world and counts
			speed = 6.0; var c := sin(t * 2.6); r.shift("hips", Vector3(0, -0.42, -0.06)); r.turn("hips", Vector3(0.18, 0, 0)); r.turn("chest", Vector3(0.36 + 0.02 * br, 0.05, 0)); r.turn("head", Vector3(0.30, 0.10 * c - 0.1, 0.12)); _feet(Vector3(0.06, 0, 0.05), Vector3(-0.06, 0, 0.0), 0.0, 0.0, 0.7)
			_hands(Vector3(0.10, 0.50 + 0.03 * c, 0.46), Vector3(-0.12, 0.44, 0.44 + 0.02 * c)); lift = -0.15
		"idle", "open":                                                # never still: weight from foot to foot, fingers, a look over each shoulder
			var w := sin(t * 1.1); var q := pow(absf(sin(t * 0.55)), 6.0) * signf(sin(t * 0.55)); r.shift("hips", Vector3(0.035 * w, -0.05 + 0.012 * br, 0)); r.turn("hips", Vector3(0.05, 0.10 * w, 0.03 * w)); r.turn("chest", Vector3(0.10 + 0.03 * br, 0.08 * w, 0)); r.turn("head", Vector3(-0.60, 0.85 * q, 0.10 * w)); _feet(Vector3(0.02, 0, 0.09), Vector3(-0.02, 0, -0.08))
			_hands(LW + Vector3(-0.02, 0.10 + 0.03 * sin(t * 2.7), 0.13), RW + Vector3(0.02, 0.06 + 0.015 * br, 0.05)); sway = 0.05 * w
		"walk":                                                        # on its toes, knees high, the open hand feels ahead
			_gait += dt * 1.35; speed = 22.0; var g := _gait * TAU; var L := _step(_gait, 0.25, 0.17); var R := _step(_gait + 0.5, 0.25, 0.17); _feet(L[0], R[0], L[1], R[1])
			r.shift("hips", Vector3(-0.03 * sin(g), -0.12 + 0.03 * cos(g * 2.0), 0.02)); r.turn("hips", Vector3(0.14, 0.16 * cos(g), 0.05 * sin(g))); r.turn("chest", Vector3(0.24, -0.22 * cos(g), 0)); r.turn("head", Vector3(-0.62, 0.12 * cos(g) + 0.22 * sin(t * 0.9), 0.06 * sin(g)))
			_hands(LW + Vector3(-0.04, 0.04 + 0.03 * sin(g), 0.19 - 0.05 * cos(g)), RW + Vector3(0.03, 0.02, 0.02 + 0.05 * cos(g))); sway = 0.09 * sin(g)
		"flee":                                                        # bent double under the sack; again and again the face comes round
			_gait += dt * 2.5; speed = 36.0; var g := _gait * TAU; var L := _step(_gait, 0.36, 0.26, 0.42); var R := _step(_gait + 0.5, 0.36, 0.26, 0.42); _feet(L[0], R[0], L[1] * 1.2, R[1] * 1.2)
			var back := smoothstep(-0.25, 0.25, sin(t * 2.6)); r.shift("hips", Vector3(-0.02 * sin(g), -0.13 + 0.06 * absf(sin(g)), 0.04)); r.turn("hips", Vector3(0.34, 0.16 * cos(g), 0.06 * sin(g))); r.turn("chest", Vector3(0.36, -0.12 * cos(g) - 0.50 * back, 0.05)); r.turn("head", Vector3(-0.50 + 0.20 * back, -1.25 * back, 0.20 * back))
			var c := Transform3D(r.all[r.names["chest"]]); var hold_: Vector3 = c * (Vector3(0.075, 1.345, -0.10) - r.joint[r.names["chest"]]); _hands(hold_, RW + Vector3(-0.06, 0.02, 0.05 + 0.20 * cos(g)), null, null, 1.2); sway = 0.16 * sin(g); lift = 0.05 * sin(g * 2.0)
		"wind":                                                        # spreads itself, twisted away: the open hand drawn far back and high, the hook held wide on the other side
			a = k; speed = 24.0; var u := smoothstep(0.0, 0.55, k); var e := smoothstep(0.55, 1.0, k); var sh := sin(t * 55.0) * e * 0.012
			r.shift("hips", Vector3(0.05 * u, -0.13 * u - 0.03 * e, -0.10 * u)); r.turn("hips", Vector3(-0.04 * u, 0.30 * u, 0)); r.turn("chest", Vector3(-0.06 * u, 0.42 * u + 0.10 * e, -0.10 * u)); r.turn("head", Vector3(-0.20 * u, -0.62 * u, 0.16 * u)); _feet(Vector3(0.14, 0, -0.18) * u, Vector3(-0.12, 0, 0.18) * u, 0.45 * u, 0.0, 0.3 * u)
			_hands(LW.lerp(Vector3(0.52, 1.66, -0.10), u) + Vector3(sh, 0.04 * e, -0.04 * e), RW.lerp(Vector3(-0.62, 1.02, 0.14), u), Basis(Vector3.RIGHT, -1.5 * u) * Basis(Vector3.UP, 0.2 * u), null, 0.9 * u)
		"strike":                                                      # the hand goes out flat and shuts; the knife comes after it to cut the strap
			a = 1.0; speed = 60.0; var u := smoothstep(0.0, 0.45, k); var c := smoothstep(0.55, 0.95, k); r.shift("hips", Vector3(0, -0.20, lerpf(-0.10, 0.26, u))); r.turn("hips", Vector3(0.30 * u, lerpf(0.30, -0.32, u), 0)); r.turn("chest", Vector3(0.30 * u, lerpf(0.52, -0.60, u), 0)); r.turn("head", Vector3(-0.80 * u, lerpf(-0.62, 0.70, u), 0)); _feet(Vector3(0.02, 0.05 * sin(PI * u), lerpf(-0.20, 0.40, u)), Vector3(-0.04, 0.0, lerpf(0.20, -0.16, u)), 0.0, 0.5 * u)
			_hands(Vector3(0.52, 1.66, -0.12).lerp(Vector3(0.02, 1.02, 0.86), u) + Vector3(-0.06, -0.04, -0.22) * c, Vector3(-0.62, 1.02, 0.14).lerp(Vector3(-0.26, 0.98, 0.52), c), Basis(Vector3.RIGHT, lerpf(-1.5, -0.45, u)) * Basis(Vector3.UP, -0.2 * u), null, 0.9 * (1.0 - u))
		"after": var u := 1.0 - smoothstep(0.25, 1.0, k); speed = 16.0; r.shift("hips", Vector3(0, -0.08 - 0.14 * u, 0.12 * u)); r.turn("hips", Vector3(0.05 + 0.2 * u, -0.15 * u, 0)); r.turn("chest", Vector3(0.10 + 0.28 * u, -0.10 * u, 0)); r.turn("head", Vector3(0.15 * u - 0.1, 0.3 * u * sin(t * 6.0), 0.1)); _feet(Vector3(0, 0, 0.32 * u + 0.05), Vector3(0, 0, -0.16 * u)); _hands(LW.lerp(Vector3(0.09, 0.90, 0.42), u), RW.lerp(Vector3(-0.22, 0.78, 0.36), u))
		"rise":                                                        # was a heap of rags in the corner; unfolds
			speed = 20.0; var u := smoothstep(0.15, 1.0, k); var v := 1.0 - u; r.shift("hips", Vector3(0, -0.55 * v, -0.04)); r.turn("hips", Vector3(0.35 * v, 0, 0)); r.turn("chest", Vector3(0.10 + 0.70 * v, 0.2 * sin(k * 7.0) * v, 0)); r.turn("head", Vector3(-0.15 + 0.5 * v, 0.4 * sin(k * 8.0), 0.2 * v)); _feet(Vector3(0.05, 0, 0.12) * v, Vector3(-0.05, 0, 0.06) * v, 0.0, 0.0, 0.7 * v); _hands(LW.lerp(Vector3(0.16, 0.30, 0.42), v), RW.lerp(Vector3(-0.18, 0.26, 0.40), v)); put("die", 0.35 * (1.0 - smoothstep(0.0, 0.3, k)))
		"stun": var q := sin(t * 7.0); r.shift("hips", Vector3(0.05 * q, -0.14, 0)); r.turn("hips", Vector3(-0.10, 0, 0.12 * q)); r.turn("chest", Vector3(-0.12, 0.25 * sin(t * 5.0), 0.12 * q)); r.turn("head", Vector3(-0.25, 0.4 * q, 0.4 * sin(t * 6.0))); _feet(Vector3(0.08, 0, 0.08 + 0.05 * q), Vector3(-0.08, 0, -0.05), 0.0, 0.0, 0.3); _hands(Vector3(0.17, 1.30, 0.46), Vector3(-0.42, 0.80, 0.10 + 0.05 * q)); sway = 0.2 * q
	if s != "rise": put("die", 0.0)
	_bag(dt, sway, lift); r.pose(dt, speed); angry(a)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("chest", Vector3(-0.40, 0.3, 0.12)); rig.kick("head", Vector3(-0.5, -0.4, 0.3)); rig.kick("sack", Vector3(-0.3, 0, 0.3))
func _dying(k: float) -> void:                                   # down on its knees, then on its face, and the sack goes flat over it
	var r := rig; r.rest(); var u := smoothstep(0.0, 0.16, k); var v := smoothstep(0.14, 0.32, k); if v > 0.6: _want = 0.0
	r.shift("hips", Vector3(0, -0.36 * u - 0.30 * v, 0.06 * u - 0.10 * v)); r.turn("hips", Vector3(-0.10 * u + 1.35 * v, 0, 0.10 * v)); r.turn("chest", Vector3(0.10 * u + 0.12 * v, 0.1, 0)); r.turn("head", Vector3(0.45 * u - 0.55 * v, 0.7 * v, 0.2))
	_feet(Vector3(0.05, 0.0, -0.36 - 0.20 * v) * u, Vector3(-0.06, 0.0, -0.30 - 0.34 * v) * u, 1.35 * u, 1.35 * u, 0.4 * u); _hands(LW.lerp(Vector3(0.10, 0.62, 0.22), u).lerp(Vector3(0.34, 0.05, 0.78), v), RW.lerp(Vector3(-0.30, 0.50, 0.25), u).lerp(Vector3(-0.40, 0.05, 0.62), v)); _bag(dt_, 0.5 * v, 0.0); r.pose(dt_, 16.0); put("die", smoothstep(0.55, 1.0, k)); angry(0.0)
