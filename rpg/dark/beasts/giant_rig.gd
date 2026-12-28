extends "res://dark/beasts/rig.gd"
## The bones of the two large ones: dark/beasts/rig.gd and two more ways to say where a bone is.
##   tie(bone, other, place in it, goal, w)      the bone rides on another one (place: a Transform3D in that bone's space); w 0..1 takes it from there to `goal`, a place in the body. For plates that leave a back and become a ball
##                                               other = "": from its own pose
##   grab(upper, lower, end at rest, bone, spot at rest, pole)      an arm whose wrist sits on a spot of another bone, whatever both do. The other bone must stand earlier in the list
var _tied := {}
var _grab := {}
var _gave := Transform3D()
func rest() -> void: super(); _tied.clear(); _grab.clear()
func tie(b: String, to: String, place: Transform3D, goal := Transform3D(), w := 0.0) -> void: _tied[names[b]] = [names[to] if to != "" else -1, place, goal, w]
func grab(upper: String, lower: String, end: Vector3, b: String, spot: Vector3, pole: Vector3) -> void: _grab[names[upper]] = [names[lower], end, names[b], spot, pole]
static func _between(a: Transform3D, b: Transform3D, w: float) -> Transform3D:
	return Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), w)).scaled_local(a.basis.get_scale().lerp(b.basis.get_scale(), w)), a.origin.lerp(b.origin, w))
func _reach_now(i: int, t: Transform3D, lo: int, end: Vector3, to: Vector3, pole: Vector3, fix: Dictionary) -> void:
	var A := joint[lo] - joint[i]; var B := end - joint[lo]; var a := A.length(); var b := B.length(); var d := to - t.origin; var l := clampf(d.length(), absf(a - b) * 1.02 + 0.01, (a + b) * 0.998); var u := d.normalized()
	var side := pole - u * pole.dot(u); side = side.normalized() if side.length() > 0.001 else Vector3.UP; var c := clampf((a * a + l * l - b * b) / (2.0 * a * l), -1.0, 1.0); var e := t.origin + (u * c + side * sqrt(1.0 - c * c)) * a
	t.basis = Basis(_to(t.basis * A, e - t.origin)) * t.basis; fix[lo] = [t.origin + u * l, B, 1.0]; _gave = t
func pose(dt: float, speed := 14.0) -> void:
	var f := 1.0 if speed <= 0.0 else 1.0 - exp(-dt * speed); var fix := {}
	for i in n:
		_rr[i] = _rr[i].slerp(Quaternion.from_euler(_r[i]), f); _pp[i] = _pp[i].lerp(_p[i], f); _ss[i] = _ss[i].lerp(_s[i], f)
		var up := parent[i]; var j := joint[i]
		var t := Transform3D(Basis(_rr[i]).scaled_local(_ss[i]), (j if up < 0 else j - joint[up]) + _pp[i])
		if up >= 0: t = all[up] * t
		if _held.has(i):
			var g: Transform3D = _held[i]; var h: Transform3D = _heldnow.get(i, g); h = Transform3D(Basis(h.basis.get_rotation_quaternion().slerp(g.basis.get_rotation_quaternion(), f)), h.origin.lerp(g.origin, f)); _heldnow[i] = h; t = h
		if _tied.has(i):                                           # part of something else for now
			var g: Array = _tied[i]; var u: Transform3D = all[g[0]] * (g[1] as Transform3D) if int(g[0]) >= 0 else t; var w: float = g[3]
			t = u if w <= 0.0 else g[2] if w >= 1.0 else _between(u, g[2], w)
		if _grab.has(i):                                            # this limb ends where another bone is
			var g: Array = _grab[i]; var h: int = g[2]; _reach_now(i, t, g[0], g[1], all[h] * ((g[3] as Vector3) - joint[h]), g[4], fix); t = _gave
		elif _reach.has(i):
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
