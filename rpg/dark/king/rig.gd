extends RefCounted
## Bones (up to 64) for one mesh in one draw (dark/beasts/rig.gd with room for a king); dark/king/king.gdshader moves every corner by the two it hangs on.
## Each frame: rest(), then turn/shift/size as goals, reach() for a limb that must get somewhere, then pose(dt, speed). Loose bones (chains, cloth, keys) hang and swing by themselves.
const MOST := 64
var names := {}
var parent := PackedInt32Array(); var joint := PackedVector3Array(); var tip := PackedVector3Array()
var n := 0
var _mat: Array[ShaderMaterial] = []
var _r := PackedVector3Array(); var _p := PackedVector3Array(); var _s := PackedVector3Array()
var _rr: Array[Quaternion] = []; var _pp := PackedVector3Array(); var _ss := PackedVector3Array()
var all: Array[Transform3D] = []
var _out := PackedVector4Array()
var _hang := []
var _reach := {}                                                # upper bone -> what it must do now
var _was := {}                                                  # upper bone -> where it was
var _loose := {}                                                # bone -> {at, old, stiff, drag, floor}
var frame := Transform3D()                                      # where the beast stands in the world, for what swings
var _held := {}                                                 # bone -> Transform3D in the body: put there, whatever its parent does
var _heldnow := {}

func _init(bones: Array, mats: Array[ShaderMaterial]) -> void:
	_mat = mats
	for b in bones: names[b[0]] = n; parent.append(int(b[1])); joint.append(Vector3(b[2], b[3], b[4])); tip.append(Vector3(b[5], b[6], b[7])); n += 1
	for a in [_r, _p, _s, _pp, _ss]: a.resize(n)
	_ss.fill(Vector3.ONE); all.resize(n); _out.resize(MOST * 3); _rr.resize(n); _rr.fill(Quaternion.IDENTITY); rest()

func rest() -> void: _r.fill(Vector3.ZERO); _p.fill(Vector3.ZERO); _s.fill(Vector3.ONE); _reach.clear(); _held.clear()
func turn(b: String, r: Vector3) -> void: _r[names[b]] += r
func shift(b: String, p: Vector3) -> void: _p[names[b]] += p
func size(b: String, s: Vector3) -> void: _s[names[b]] *= s
func kick(b: String, r: Vector3) -> void: _rr[names[b]] = Quaternion.from_euler(r) * _rr[names[b]]
func hold(b: String, t: Transform3D) -> void: _held[names[b]] = t                 # t: where the joint is and how it is turned, in the body
func at(b: String) -> Transform3D: return all[names[b]]
func loose(b: String, stiff := 0.0, drag := 0.03, floor_ := 0.02) -> void: _loose[names[b]] = {"stiff": stiff, "drag": drag, "floor": floor_, "new": true}
func hang(b: String, node: Node3D, place := Vector3.ZERO) -> Node3D: _hang.append([names[b], node, place]); return node
## the joint of `end` goes to `to` (in the body); the middle joint bends towards `pole`; `basis` = how the end piece is turned in the body (null: it follows)
func reach(upper: String, lower: String, end: String, to: Vector3, pole: Vector3, basis: Variant = null, w := 1.0) -> void:
	_reach[names[upper]] = [names[lower], names[end], to, pole, basis, w]

func pose(dt: float, speed := 14.0) -> void:
	var f := 1.0 if speed <= 0.0 else 1.0 - exp(-dt * speed); var fix := {}
	for i in n:
		_rr[i] = _rr[i].slerp(Quaternion.from_euler(_r[i]), f); _pp[i] = _pp[i].lerp(_p[i], f); _ss[i] = _ss[i].lerp(_s[i], f)
		var up := parent[i]; var j := joint[i]
		var t := Transform3D(Basis(_rr[i]).scaled_local(_ss[i]), (j if up < 0 else j - joint[up]) + _pp[i])
		if up >= 0: t = all[up] * t
		if _held.has(i):
			var g: Transform3D = _held[i]; var h: Transform3D = _heldnow.get(i, g); h = Transform3D(Basis(h.basis.get_rotation_quaternion().slerp(g.basis.get_rotation_quaternion(), f)), h.origin.lerp(g.origin, f)); _heldnow[i] = h; t = h
		if _reach.has(i):
			var g: Array = _reach[i]; var lo: int = g[0]; var en: int = g[1]; var to: Vector3 = g[2]; var pole: Vector3 = g[3]; var w: float = g[5]
			var old: Array = _was.get(i, [to, pole]); to = (old[0] as Vector3).lerp(to, f); pole = (old[1] as Vector3).lerp(pole, f); _was[i] = [to, pole]
			var A := joint[lo] - joint[i]; var B := joint[en] - joint[lo]; var a := A.length(); var b := B.length()
			var d := to - t.origin; var l := clampf(d.length(), absf(a - b) * 1.02 + 0.01, (a + b) * 0.998); var u := d.normalized()
			var side := (pole - u * pole.dot(u)); side = side.normalized() if side.length() > 0.001 else Vector3.UP
			var c := clampf((a * a + l * l - b * b) / (2.0 * a * l), -1.0, 1.0); var e := t.origin + (u * c + side * sqrt(1.0 - c * c)) * a
			var q := _to(t.basis * A, e - t.origin); t.basis = Basis(Quaternion.IDENTITY.slerp(q, w)) * t.basis
			fix[lo] = [t.origin + u * l, B, w]; if g[4] != null: fix[en] = g[4]
		if fix.has(i):
			var g: Variant = fix[i]
			if g is Basis: t.basis = Basis(t.basis.get_rotation_quaternion().slerp((g as Basis).get_rotation_quaternion(), 1.0)) * Basis(_rr[i])
			else: var q := _to(t.basis * (g[1] as Vector3), (g[0] as Vector3) - t.origin); t.basis = Basis(Quaternion.IDENTITY.slerp(q, g[2])) * t.basis
		if _loose.has(i): t = _swing(i, t, dt)
		all[i] = t; _put(i)
	_send()
static func _to(a: Vector3, b: Vector3) -> Quaternion:
	a = a.normalized(); b = b.normalized(); return Quaternion.IDENTITY if a.dot(b) > 0.99999 or a.dot(b) < -0.9999 else Quaternion(a, b)
func _swing(i: int, t: Transform3D, dt: float) -> Transform3D:
	var o: Dictionary = _loose[i]; var g := frame * t; var L := tip[i] - joint[i]; var len_ := L.length(); var want := g * L; var root := g.origin
	if o.new: o.new = false; o.at = want; o.old = want
	var at_: Vector3 = o.at; var old: Vector3 = o.old
	if at_.distance_to(root) > len_ * 6.0: at_ = want; old = want
	var steps := clampi(roundi(dt * 120.0), 0, 8)
	for s in steps:
		var v := (at_ - old) * (1.0 - float(o.drag)); old = at_; at_ += v.limit_length(0.12) + Vector3(0, -9.8 / 14400.0, 0) * 1.6
		at_ = at_.lerp(want, float(o.stiff)); at_ = root + (at_ - root).normalized() * len_
		if at_.y < float(o.floor): at_.y = o.floor; old = old.lerp(at_, 0.35)
	o.at = at_; o.old = old
	var to := frame.basis.inverse() * (at_ - root)
	t.basis = Basis(_to(t.basis * L, to)) * t.basis
	return t
func _put(i: int) -> void:
	var b := all[i].basis; var o := all[i].origin - b * joint[i]
	_out[i * 3] = Vector4(b.x.x, b.y.x, b.z.x, o.x); _out[i * 3 + 1] = Vector4(b.x.y, b.y.y, b.z.y, o.y); _out[i * 3 + 2] = Vector4(b.x.z, b.y.z, b.z.z, o.z)
func _send() -> void:
	for m in _mat: m.set_shader_parameter("bone", _out)
	for h in _hang: h[1].transform = all[h[0]] * Transform3D(Basis(), h[2])

# ------------------------------------------------------------------ falling: every loose piece goes its own way
var _v := PackedVector3Array(); var _w := PackedVector3Array()
func part_with(away: Vector3, force: float, free: Array) -> void:
	_v.resize(n); _w.resize(n)
	for i in n:
		if not (names.find_key(i) in free) and parent[i] >= 0: _v[i] = Vector3(INF, 0, 0); continue
		var o := (all[i].origin * Vector3(1, 0.2, 1)).limit_length(0.6)
		_v[i] = (o + away * randf_range(0.5, 1.1) + Vector3(randf_range(-0.6, 0.6), randf_range(0.2, 0.9), randf_range(-0.6, 0.6)) * 0.6) * force; _w[i] = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 3.0 * force
func fall(dt: float, floor_ := 0.10) -> void:
	for i in n:
		if _v[i].x == INF:
			var up := parent[i]; all[i] = all[up] * Transform3D(Basis(_rr[i]), joint[i] - joint[up] + _pp[i])
			if _loose.has(i): all[i] = _swing(i, all[i], dt)
		else:
			_v[i].y -= 13.0 * dt; var t := all[i]; t.origin += _v[i] * dt; t.basis = (Basis.from_euler(_w[i] * dt) * t.basis).orthonormalized()
			if t.origin.y < floor_: t.origin.y = floor_; _v[i] = Vector3(_v[i].x * 0.5, -_v[i].y * 0.25 if _v[i].y < -1.0 else 0.0, _v[i].z * 0.5); _w[i] *= 0.4
			all[i] = t
		_put(i)
	_send()
