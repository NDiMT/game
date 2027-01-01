extends RefCounted
## who and what stands where
var m: Node; var r := RandomNumberGenerator.new(); var tall: Array = []     # what stands round the fire: x, z, radius, height
var V := PackedVector3Array(); var N := PackedVector3Array(); var K := PackedColorArray(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var I := PackedInt32Array()
func begin() -> void: V.clear(); N.clear(); K.clear(); U.clear(); U2.clear(); I.clear()
func corner(p: Vector3, n: Vector3, c: Color, u := Vector2(1, .5), u2 := Vector2.ZERO) -> int: V.append(p); N.append(n); K.append(c); U.append(u); U2.append(u2); return V.size() - 1
func done() -> ArrayMesh:
	var q := []; q.resize(Mesh.ARRAY_MAX); q[Mesh.ARRAY_VERTEX] = V.duplicate(); q[Mesh.ARRAY_NORMAL] = N.duplicate(); q[Mesh.ARRAY_COLOR] = K.duplicate(); q[Mesh.ARRAY_TEX_UV] = U.duplicate(); q[Mesh.ARRAY_TEX_UV2] = U2.duplicate()
	if I.size(): q[Mesh.ARRAY_INDEX] = I.duplicate()
	var a := ArrayMesh.new(); a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); return a
func tube(P: Array, ra: float, c: Color, n := 5) -> void:
	for i in P.size():
		var d: Vector3 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized(); var s := d.cross(Vector3(.1, .2, 1)).normalized(); var t := d.cross(s)
		for k in n: var a := TAU * k / n; var o := s * cos(a) + t * sin(a); corner(P[i] + o * ra, o, Color(c.darkened(.25 * float((i + k) % 2)), 0))
		if i: for k in n: var b := V.size() - 2 * n; var e := (k + 1) % n; I.append_array([b + k, b + n + k, b + e, b + e, b + n + k, b + n + e])
func R(a: float, b: float) -> float: return r.randf_range(a, b)
func build(main: Node) -> void:
	m = main; r.seed = 11
	camp(); people(); giant(); far_things(); green(); air_(); round_fire()
func camp() -> void:
	m.put(m.mesh("hearth"), [m.T(m.at(0, 0), 20)], [m.C()]); m.put(m.mesh("stump"), [m.T(m.at(2.6, -1.6), 25)], [m.C(0, .3)]); m.put(m.mesh("leanto"), [m.T(m.at(5, -3.5), -26)], [m.C(0, .5)]); m.put(m.mesh("bed"), [m.T(m.at(-4.5, 1), 8)], [m.C(0, .6)])
	m.put(m.mesh("barrow"), [m.T(m.at(4.55, .15), -140)], [m.C(0, .2)])
	m.put(m.mesh("prop"), [m.T(m.at(-6, -2), 30), m.T(m.at(-1.5, -3.5), 200, .98), m.T(m.at(8.2, -5.0), 80, .75)], [m.C(0, .1), m.C(0, .4), m.C(.5, .7)])
	tall += [[2.6, -1.6, .5, .62], [-6, -2, .07, 2.3], [-1.5, -3.5, .07, 2.3], [-4.5, .6, .5, .3], [-4.5, 1.4, .5, .3], [4.3, -3.2, .5, 1.4], [5.2, -3.9, .6, 1.5], [6.1, -3.6, .5, 1.3], [4.55, .2, .5, .8]]
	# the washing line and what hangs on it
	var A := Vector3(-6, m.h(-6, -2) + 2.25, -2); var B := Vector3(-1.5, m.h(-1.5, -3.5) + 2.22, -3.5); var L := func(t: float) -> Vector3: return A.lerp(B, t) - Vector3(0, .50 * t * (1 - t) + .05 * sin(t * 9.4), 0)
	begin(); var p := []; for i in 15: p.append(L.call(-.02 + i / 14.0 * 1.04))
	tube(p, .016, Color("e0c48a")); p = [B, B + Vector3(.5, -1.1, -.25), B + Vector3(1.05, -2.2, -.5)]; tube(p, .014, Color("c9a86a"), 4); p = [A, A + Vector3(-.55, -1.1, .2), A + Vector3(-1.1, -2.2, .4)]; tube(p, .014, Color("c9a86a"), 4)
	for t: float in [.10, .22, .42, .50, .70, .88]: var q: Vector3 = L.call(t); tube([q + Vector3(0, .07, 0), q - Vector3(0, .09, 0)], .026, Color("e9d2a0"), 4)
	m.put(done(), [m.T(Vector3.ZERO)], [m.C()], "thing")
	begin(); var n := 12
	for j in n + 1: for i in n + 1: corner(Vector3(i / float(n) - .5, -j / float(n), 0), Vector3(0, 0, 1), Color.WHITE, Vector2(i / float(n), j / float(n)))
	for j in n: for i in n: var k := j * (n + 1) + i; I.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	var sheet := done(); var ya := rad_to_deg(atan2(1.5, 4.5)); var ls := []; var cs := []
	for q: Array in [[.155, 1.62, 0.], [.46, 1.50, 1.], [.79, 1.78, 2.]]: ls.append(m.T(L.call(q[0]) + Vector3(0, .04, 0), ya + R(-6, 6), q[1])); cs.append(Color(q[2] / 4., R(0, 1), 0, 0))
	m.put(sheet, ls, cs, "cloth", false, 2)
	# Nobody's Dog: on the grass, or upright by night
	var nt := String(m.a.get("pic", "")) == "night"; begin(); n = 16; var o := Vector3(2.62, 0, 2.45)
	for j in n + 1: for i in n + 1:
		var x := i / float(n) - .5; var y := 1.0 - j / float(n); var w := o + (Vector3(x * 1.9, y * 1.55, -.25 - y * .12) if nt else Vector3(x * 2.25 + y * .18, 0, -y * 2.15)); w.y += m.h(w.x, w.z) + (-.07 if nt else .055); corner(w, Vector3.UP, Color.WHITE, Vector2(i / float(n), j / float(n)))
	for j in n: for i in n: var k := j * (n + 1) + i; I.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	m.put(done(), [m.T(Vector3.ZERO)], [Color(.75, .3, .5 if nt else 1., 0)], "cloth", false, 2)
	# small things worth picking up, stones
	ls = []; cs = []
	for q: Array in [[-7.6, 2.3, .55], [6.9, 1.2, .6], [-9.2, -4.2, .9], [1.9, -5.4, .55], [7.1, -7.9, .8], [-1.0, -9.5, .7], [-12.5, -9.5, 1.3], [10.9, -9.6, .9], [4.0, -14.5, 1.2], [-16, -15, 1.6], [18.5, -11, 1.5], [-3.5, -19, 1.2], [5.4, -21, 1.3], [-6.0, 3.3, .35], [.9, -11.5, .4], [3.9, 1.9, .25], [-3.1, 2.7, .28], [13, -6.0, 1.1]]: ls.append(m.T(m.at(q[0], q[1], -.06 * q[2]), R(0, 360), q[2], R(-10, 10), R(-10, 10))); cs.append(m.C(.8 if q[0] > 8 else 0., R(0, 1), 0, .8))
	m.put(m.mesh("rock"), ls, cs)
	# what grows in the bed
	begin(); for k in 9: var a := k * 2.4; var h := .12 + .30 * float(k < 5); leaf(Vector3.ZERO, Vector3(sin(a), 0, cos(a)), .34 - .012 * k, h, .16)
	var cab := done(); ls = []; cs = []; for j in 3: for i in 5: ls.append(m.T(m.at(-4.5 + (i - 2) * .40 + R(-.05, .05), 1 + (j - 1) * .40, .17), R(0, 360), R(.55, 1.05))); cs.append(Color(.05 + R(0, .15), 0, .7, R(0, 1)))
	m.put(cab, ls, cs, "grass", false)
func leaf(o: Vector3, d: Vector3, len_: float, up: float, w: float) -> void:
	var s := d.cross(Vector3.UP).normalized() * w * .5; var n := (Vector3.UP + d * .5).normalized(); var c := R(.2, 1); var a := o + d * len_ * .15; var b := o + d * len_ * .62 + Vector3(0, up, 0); var t := o + d * len_ + Vector3(0, up * .8, 0)
	var i := corner(a, n, Color(c, 0, 0, .25)); corner(b - s, n, Color(c, 0, 0, .75)); corner(b + s, n, Color(c, 0, 0, .75)); corner(t, n, Color(c, 0, 0, 1)); I.append_array([i, i + 1, i + 2, i + 1, i + 3, i + 2])
func people() -> void:
	m.put(m.mesh("tuck"), [m.T(m.at(-1.8, 1.2, .01), 24)], [m.C(0, .1, .25, 1.4)]); var yaw := 82.0; var bp: Vector3 = m.at(1.5, .2, -.02); m.put(m.mesh("bram"), [m.T(bp, yaw)], [m.C(0, .7, .35, 1.4)]); tall += [[-1.8, 1.2, .30, 1.35], [1.15, .22, .34, 1.45], [-2.35, 1.6, .28, .7]]
	var s := Vector3(3.2, 3.0, -1.4); rock = m.put(m.mesh("boulder"), [m.T(s, 30, 1.03, 6, 8)], [m.C(0, .2, 0, .8)], "thing", false)      # no shadow: it has just been cut off
	var g := Vector3(0, 1.185 + .62 * .20, .605 + .78 * .20) - Vector3(0, .14, 0); var c := cos(.4); var si := sin(.4); hand = bp + Basis(Vector3.UP, deg_to_rad(yaw)) * (Vector3(0, c * g.y + si * g.z, -si * g.y + c * g.z) + Vector3(0, .14, .16))
	begin(); tube([hand, s], .040, Color("d8b676")); rope = m.put(done(), [m.T(Vector3.ZERO)], [m.C()], "thing", false); tug(s, 8)
func giant() -> void:
	if String(m.a.get("pic", "")) == "night": return
	var o: Vector3 = m.off; var a: Vector3 = m.at(-1 + o.x, -30 + o.z); var b: Vector3 = m.at((8. if o == Vector3.ZERO else 5.6) + o.x, (-33. if o == Vector3.ZERO else -31.4) + o.z)
	var st := o != Vector3.ZERO                                    # by day he stands and looks
	var tint := Color(.46, .50, .74); var c: Color = m.C(0, .1, 0, .20)
	if st: legs = m.put(m.mesh("boot"), [Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(-90), 0)), a), Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(-60), 0)), b)], [c, c], "thing", false, 0, tint)
	else: legs = m.put(m.mesh("boot"), [stride(a, 0, 0, 0), stride(b, 24, .2, 0)], [c, c], "thing", false, 0, tint)
	coat = m.put(m.mesh("coat"), [m.T(Vector3((3.2 if not st else 2.3) + o.x, 8.1, -31.6 + o.z), 6 if not st else 24)], [m.C(0, .3, 0, .13)], "thing", false, 0, tint)
	lan = m.put(m.mesh("lantern"), [m.T(m.lamp, 15, 1.0, 0, 5)], [m.C(0, 0, 0, .8)], "thing", false)
	begin(); var t: Vector3 = m.lamp + Vector3(0, 1.68, 0); tube([t, t + Vector3(-.05, .42, 0)], .05, Color("7b6a62"), 5); var q := []; var e := t + Vector3(-.4, .40, 0); for i in 8: var f := i / 7.0; q.append(e + Vector3(f * 13, f * f * 3.4 + f * 2.1, -5.5 * f))
	tube([e + Vector3(.35, 0, 0), e + Vector3(-.15, .18, 0), e], .07, Color("6a4a3a"), 5); tube(q, .17, Color("8a6547"), 7); pole = m.put(done(), [m.T(Vector3.ZERO)], [m.C(0, 0, 0, .5)], "thing", false)
var legs: MultiMeshInstance3D; var coat: MultiMeshInstance3D; var lan: MultiMeshInstance3D; var pole: MultiMeshInstance3D; var rope: MultiMeshInstance3D; var rock: MultiMeshInstance3D; var hand := Vector3.ZERO
## a boot with its leg: p = where the sole was flat, heel = degrees it has lifted over the toe, up = metres off the ground, lean = of the leg
func stride(p: Vector3, heel: float, up: float, lean: float) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(-90), 0)), p + Vector3(-3.4, up, 0)) * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(heel + lean)), Vector3.ZERO) * Transform3D(Basis(), Vector3(0, 0, -3.4))
## f 0..1 = one half step of the giant; the boulder tugs at its rope
func moving(f: float) -> void:
	var s := Vector3(3.2 + .12 * sin(f * 6.), 3.0 + .16 * sin(f * 7.5), -1.4); tug(s, 8 + 7 * sin(f * 6.)); if legs == null: return
	var a: Vector3 = m.at(-1, -30); var b: Vector3 = m.at(8, -33); var g := smoothstep(.05, 1., f); var go := -5.2 * f
	legs.multimesh.set_instance_transform(0, stride(a, 0, 0, 0)); legs.multimesh.set_instance_transform(1, stride(b + Vector3(-10.5 * g, 0, 0), lerpf(24, -6, smoothstep(.1, .8, f)), .2 + 2.1 * sin(g * PI), 0))
	coat.position.x = go * .8; lan.position.x = go; pole.position.x = go; lan.rotation.z = .05 * sin(f * 5.); var l: Vector3 = m.lamp + Vector3(go, 0, 0); m.glob("g_lamp", Vector4(l.x, l.y, l.z, 1))
func tug(s: Vector3, roll: float) -> void:
	rock.multimesh.set_instance_transform(0, m.T(s, 30, 1.03, 6, roll)); var e := s + Vector3(-.1, -.72, .05); var p := []; for i in 9: var t := i / 8.0; p.append(hand.lerp(e, t) - Vector3(0, .05 * sin(t * PI), 0))
	begin(); tube(p, .040, Color("f0cf8c")); rope.multimesh.mesh = done()
func bent(p: Vector3) -> Vector3: return Vector3(p.x + .05 * p.y + .16 * sin(p.y * .52 + .3), p.y - .05 * p.x * smoothstep(2., 5., p.y), p.z + .025 * p.y)
## a beam from a to b: w wide, d deep, out = which way is outside; hewn, so no two corners agree
func beam(a: Vector3, b: Vector3, w: float, d: float, out_: Vector3, c: Color, gloss := .15) -> void:
	var x := (b - a).normalized(); var s := x.cross(out_).normalized(); var q := []; var n := 2 if (b - a).length() < 2.6 else 3
	for i in n: var t := i / float(n - 1); var k := R(.82, 1.18); var o := a.lerp(b, t) + s * (R(-.03, .03) if i > 0 and i < n - 1 else 0.); q.append([bent(o - s * w * k), bent(o - s * w * k * .9 + out_ * d), bent(o + s * w * k * .9 + out_ * d), bent(o + s * w * k)])
	var cc := c.lerp(c.darkened(.45), R(0, 1)); cc.a = 0
	for i in n - 1:
		for f in 3: var nn: Vector3 = [-s, out_, s][f]; var k := corner(q[i][f], nn, cc, Vector2(.55 if f != 1 else .95, .5), Vector2(gloss, 0)); corner(q[i][f + 1], nn, cc, Vector2(.95, .92), Vector2(gloss, 0)); corner(q[i + 1][f], nn, cc, Vector2(.55 if f != 1 else .95, .5), Vector2(gloss, 0)); corner(q[i + 1][f + 1], nn, cc, Vector2(.95, .92), Vector2(gloss, 0)); I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	for e in 2: var qq: Array = q[0] if e == 0 else q[n - 1]; var nn := x * (-1. if e == 0 else 1.); var k := corner(qq[0], nn, cc, Vector2(.8, .5)); corner(qq[1], nn, cc, Vector2(.8, .8)); corner(qq[2], nn, cc, Vector2(.8, .8)); corner(qq[3], nn, cc, Vector2(.8, .5)); I.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
## by night the upper windows glow: supper is still laid
func window(c: Vector3, w: float, hh: float, out_: Vector3, shut: int) -> void:
	var lit_: bool = String(m.a.get("pic", "")) == "night" and c.y > 2.0; var s := Vector3.UP.cross(out_); var oak := Color("7a5a44"); var i := V.size(); for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: corner(bent(c + s * q.x * w + Vector3(0, q.y * hh, 0) + out_ * .09), out_, Color("ffa63a", 0.) if lit_ else Color("141d30", 0.), Vector2(.8, .5), Vector2(.9 if not lit_ else 0., .42 if lit_ else 0.))
	I.append_array([i, i + 2, i + 1, i, i + 3, i + 2, i, i + 1, i + 2, i, i + 2, i + 3]); var u := Vector3(0, hh, 0); var k := s * w
	beam(c - k - u * 1.1, c - k + u * 1.1, .07, .16, out_, oak); beam(c + k - u * 1.1, c + k + u * 1.1, .07, .16, out_, oak); beam(c - k * 1.25 - u, c + k * 1.25 - u, .09, .26, out_, oak); beam(c - k * 1.2 + u, c + k * 1.2 + u, .08, .2, out_, oak); beam(c - u, c + u, .035, .08, out_, oak); beam(c - k + u * .15, c + k + u * .15, .035, .08, out_, oak)
	for e in 2: if shut & (1 << e): var d := (1. if e else -1.); var o := c + s * d * (w * 1.62); var tl := (Vector3(0, -.16, 0) + s * .14 if shut & 4 and e else Vector3.ZERO); for b in 2: var x := o + s * (b - .5) * w * .52; beam(x - u * 1.02 + tl, x + u * 1.0 - tl, w * .24, .07, out_, Color("4b8a80"))
func house_() -> ArrayMesh:
	begin(); var a: Array = m.mesh("house").surface_get_arrays(0); V = a[Mesh.ARRAY_VERTEX]; N = a[Mesh.ARRAY_NORMAL]; K = a[Mesh.ARRAY_COLOR]; U = a[Mesh.ARRAY_TEX_UV]; U2 = a[Mesh.ARRAY_TEX_UV2]; I = a[Mesh.ARRAY_INDEX]; var oak := Color("6e4f3e"); var z := Vector3.BACK; var l := Vector3.LEFT
	for x: float in [-2.42, 2.42]: beam(Vector3(x, 2.7, 2.28), Vector3(x, 5.4, 2.28), .17, .22, z, oak)
	for x: float in [-.72, .72]: beam(Vector3(x, 2.8, 2.3), Vector3(x, 5.35, 2.3), .12, .14, z, oak)
	beam(Vector3(-2.85, 2.84, 2.26), Vector3(2.85, 2.80, 2.26), .19, .34, z, oak); beam(Vector3(-2.95, 5.36, 2.24), Vector3(2.95, 5.40, 2.24), .18, .28, z, oak); beam(Vector3(-1.75, 7.2, 2.28), Vector3(1.75, 7.26, 2.28), .13, .16, z, oak); beam(Vector3(0, 7.2, 2.28), Vector3(0, 10.2, 2.28), .12, .15, z, oak)
	beam(Vector3(-2.2, 5.5, 2.28), Vector3(-1.0, 7.2, 2.28), .11, .13, z, oak); beam(Vector3(2.2, 5.5, 2.28), Vector3(1.0, 7.2, 2.28), .11, .13, z, oak); beam(Vector3(-.95, 7.35, 2.28), Vector3(-.1, 8.7, 2.28), .09, .12, z, oak); beam(Vector3(.95, 7.35, 2.28), Vector3(.1, 8.7, 2.28), .09, .12, z, oak)
	for x: float in [-2.1, -1.05, 0, 1.05, 2.1]: beam(Vector3(x, 2.55, 1.85), Vector3(x, 2.57, 2.75), .11, .18, Vector3.UP, oak)
	for zz: float in [-2.0, -.75, .55, 1.9]: beam(Vector3(-2.46, 2.7, zz), Vector3(-2.46, 5.4, zz + R(-.1, .1)), .13, .18, l, oak)
	beam(Vector3(-2.44, 2.84, -2.3), Vector3(-2.44, 2.84, 2.5), .18, .28, l, oak); beam(Vector3(-2.44, 5.30, -2.3), Vector3(-2.44, 5.34, 2.5), .15, .24, l, oak); beam(Vector3(-2.48, 2.9, -1.95), Vector3(-2.48, 5.3, -.85), .10, .12, l, oak); beam(Vector3(-2.48, 2.9, 1.8), Vector3(-2.48, 5.3, .7), .10, .12, l, oak)
	window(Vector3(-1.52, 4.15, 2.30), .36, .58, z, 1); window(Vector3(1.52, 4.10, 2.30), .36, .58, z, 6); window(Vector3(0, 6.35, 2.30), .32, .46, z, 0); window(Vector3(1.25, 1.45, 1.98), .40, .44, z, 0); window(Vector3(-2.48, 4.1, -.10), .30, .5, l, 3)
	# the door, still on the latch
	for i in 4: beam(Vector3(-1.05 + i * .27, 0, 1.96), Vector3(-1.05 + i * .27, 1.95 + [.0, .22, .24, .04][i], 1.96), .13, .07, z, Color("8e3434"))
	beam(Vector3(-1.28, -.1, 1.94), Vector3(-1.28, 1.95, 1.94), .13, .2, z, Color("8d93a0")); beam(Vector3(-.02, -.1, 1.94), Vector3(-.02, 1.95, 1.94), .13, .2, z, Color("8d93a0")); beam(Vector3(-1.30, 1.9, 1.94), Vector3(-.65, 2.4, 1.94), .14, .2, z, Color("8d93a0")); beam(Vector3(-.65, 2.4, 1.94), Vector3(.0, 1.9, 1.94), .14, .2, z, Color("8d93a0")); beam(Vector3(-1.05, 1.5, 2.03), Vector3(-.3, 1.5, 2.03), .05, .04, z, Color("50505e")); beam(Vector3(-1.05, .5, 2.03), Vector3(-.3, .5, 2.03), .05, .04, z, Color("50505e"))
	return done()
func far_things() -> void:
	m.put(house_(), [m.T(m.at(13, -16, -.1), 9, .86), m.T(m.at(19.5, -20.5, -.1), 22, 1.04)], [m.C(1, .2, 0, .42), m.C(1, .8, 0, .38)])
	var tr: Array = [m.T(m.at(-11, -13), 18, .98), m.T(m.at(-14.5, -19.5), -30, 1.12)]; m.put(m.mesh("tree"), tr, [m.C(0, .2, 0, .5), m.C(0, .5, 0, .5)])
	begin(); for i in 12: var d := Vector3(R(-1, 1), R(-.8, 1), R(-1, 1)).normalized(); leaf(d * R(.05, .34), (d + Vector3(0, R(-.7, .2), 0)).normalized(), R(.28, .46), R(-.05, .1), R(.14, .22))
	var cl := done(); var ls := []; var cs := []
	for q: Transform3D in tr:
		for t: Array in [[-3.2, 4.95, .5], [-2.5, 5.3, .5], [-3.3, 6.25, .9], [-2.5, 6.0, .6], [2.9, 6.15, .1], [2.2, 5.6, .2], [3.2, 4.75, .8], [2.5, 4.9, .6], [-2.2, 7.55, -.6], [-1.5, 6.9, -.5], [1.65, 7.95, .6], [1.2, 7.0, .5], [.15, 8.7, .1], [-.2, 7.9, .1], [-.5, 7.2, .1], [-2.5, 3.9, .4], [.9, 5.9, .2], [-1.3, 5.6, .2], [1.9, 7.3, .2], [-2.9, 7.1, -.2]]:
			for k in 2: var p := Vector3(t[0], t[1], t[2]) + Vector3(R(-.35, .35), R(-.25, .25), R(-.35, .35)); ls.append(Transform3D(Basis.from_euler(Vector3(R(0, 6), R(0, 6), 0)).scaled(Vector3.ONE * R(.9, 1.7)), q * p)); cs.append(Color(R(.2, 1), 0, 1, R(0, 1)))
	# low hedges
	for H: Array in [[Vector2(-20, -9), Vector2(-9.6, -6.6), 1.0], [Vector2(1.5, -17.5), Vector2(8.6, -19.5), .9], [Vector2(6.8, 1.9), Vector2(13, -2.4), .95], [Vector2(-13, 2.8), Vector2(-7.4, 1.5), .9]]:
		var l: float = (H[1] - H[0]).length(); for i in int(l * 4.6): var t := R(0, 1); var q: Vector2 = H[0].lerp(H[1], t); var y: float = R(.08, .75) * H[2]; var w: float = .42 * (1 - y * .6); var p: Vector3 = m.at(q.x + R(-w, w), q.y + R(-w, w), y); ls.append(Transform3D(Basis.from_euler(Vector3(R(0, 6), R(0, 6), 0)).scaled(Vector3.ONE * R(.8, 1.25)), p)); cs.append(Color(R(0, 1), 1. if q.x > 11. and r.randf() < .6 else 0., .7, R(0, 1)))
	m.put(cl, ls, cs, "grass", true)
	ls = []; cs = []; for q: Array in [[-7.5, -28.2, 5, 1.1], [-5, -27.9, -4, 1.1], [-2.5, -27.6, 3, 1.1], [1.9, -27.4, 6, 1.1], [4.4, -27.7, -3, 1.1], [-15.5, -27, 12, 1.1], [10.5, -27.2, -12, 1.1], [-2.4, -7.9, 95, 1.0], [-2.7, -10.4, 97, 1.1], [-3.2, -13.0, 99, 1.2], [-3.7, -15.7, 96, 1.2], [-4.1, -18.5, 94, 1.25], [.4, -12.6, 8, 1.1], [3.0, -13.1, 5, 1.1], [5.7, -13.4, -6, 1.1], [-8.9, -7.2, 60, 1.0], [9.8, -13.7, -14, 1.1], [14.5, -9.2, 8, 1.1]]: ls.append(m.T(m.at(q[0], q[1]), q[2], q[3] * R(.92, 1.1), R(-5, 5), R(-8, 8))); cs.append(m.C(.9 if q[0] > 7 and q[1] > -20 else 0., R(0, 1), 0, .8))
	m.put(m.mesh("fence"), ls, cs)
	ls = []; cs = []; for q: Array in [[-5.6, -17.5, 1.0], [2.3, -16.6, 1.15], [.9, -9.9, .78], [4.9, -12.6, .9], [-11.2, -8.3, .9], [-6.6, -24.5, 1.2]]: ls.append(m.T(m.at(q[0], q[1], -.03), R(0, 360), q[2], R(-4, 4), R(-5, 5))); cs.append(m.C(0, R(0, 1), 0, .6))
	m.put(m.mesh("stook"), ls, cs)
	flats()
## painted flats: hills, crooked trees, the Lean Chapel, a mill, a crag with a hook
func flats() -> void:
	begin(); var ly := [[62.0, .95, 1.1], [92.0, .72, 2.4], [135.0, .48, 4.5]]
	for k in 3:
		var D: float = ly[k][0]; var dk: float = ly[k][1]; var z := 9.5 - D; var hh := func(x: float) -> float: return ly[k][2] + (2.0 + k * 2.2) * (.5 + .5 * sin(x * (.055 - .012 * k) + k * 2.1)) + .8 * sin(x * .21 + k) + .3 * sin(x * .9)
		var x := -D * 1.15; var pv := -1
		while x < D * 1.15: var y: float = hh.call(x); var i := corner(Vector3(x, -3, z), Vector3.BACK, Color(dk, 0, 0, 0)); corner(Vector3(x, y, z), Vector3.BACK, Color(dk, .5, 0, .75)); x += 1.4 + k; if_(pv, i); pv = i
		for q in 11 if k == 0 else 9: var tx := R(-D, D); crooked(Vector3(tx, hh.call(tx) - .5, z - .1), R(2.6, 5.6) * (1 + k * .45), dk)
		if k == 1: chapel(Vector3(35, hh.call(35) - 1, z + .2), 21.0, dk); mill(Vector3(-46, hh.call(-46) - 1, z + .2), 15.0, dk)
		if k == 2: shape([[-9, -2], [-5, 6], [-3.5, 13], [-1.5, 16], [-1.2, 20], [0, 23], [1.2, 21], [1.6, 24], [2.3, 25.4], [3.6, 25.2], [4.2, 23.8], [3.8, 22.8], [3.5, 23.9], [2.9, 24.3], [2.2, 23.6], [2.1, 20], [3.4, 15], [6, 9], [11, -2]], Vector3(8, 2, z + .2), 1.0, dk)
	m.put(done(), [m.T(Vector3.ZERO)], [m.C()], "far", false)
func if_(pv: int, i: int) -> void:
	if pv >= 0: I.append_array([pv, pv + 1, i, pv + 1, i + 1, i])
func shape(P: Array, o: Vector3, s: float, dk: float) -> void:
	var q := PackedVector2Array(); for p: Array in P: q.append(Vector2(p[0], p[1]) * s)
	var t := Geometry2D.triangulate_polygon(q); var b := V.size(); for p in q: corner(o + Vector3(p.x, p.y, 0), Vector3.BACK, Color(dk, 1, 0, clampf(.45 + p.y * .03, 0, 1)))
	for i in t: I.append(b + i)
func crooked(o: Vector3, h: float, dk: float) -> void:
	var s := R(-.2, .2); var w := h * .045; shape([[-w * 2, 0], [-w, .25], [s - w, .55 * h], [s * 2 - w * .5, h * .8], [s * 2, h], [s * 2 + w * .6, h * .8], [s + w, .55 * h], [w, .25], [w * 2, 0]], o, 1, dk)
	for k in 5: var y := h * R(.45, .85); var d := -1. if k % 2 else 1.; var L := h * R(.25, .5); shape([[s, y - w], [d * L * .5, y + L * .22], [d * L, y + L * R(.1, .6)], [d * L * .5, y + L * .22 + w * .9], [s, y + w]], o, 1, dk)
	for k in 9:
		var c := Vector2(R(-.40, .40), R(.55, 1.08)) * h; var q := []; var n := 13; var w2 := h * R(.07, .15)
		for i in n: var a := -TAU * i / n; var rr := w2 * R(.55, 1.35); q.append([c.x + cos(a) * rr * 1.5, c.y + sin(a) * rr * .75])
		shape(q, o, 1, dk)
func chapel(o: Vector3, h: float, dk: float) -> void:     # two towers that lean on each other: a pair of shears, if one looks twice
	for d: float in [-1., 1.]:
		var q := []
		for p: Array in [[-1.5, 0], [-1.1, .55], [-1.45, .57], [-1.2, .62], [-.55, .92], [-.35, .93], [0, 1.08], [.35, .93], [.55, .92], [1.2, .62], [1.45, .57], [1.1, .55], [1.5, 0]]: var y: float = p[1] * h; var x: float = p[0] * .95 * (1. - .1 * p[1]); q.append([d * (4.2 - y * .33) + x, y])
		shape(q, o, 1, dk)
	shape([[-5.8, 0], [-5.4, h * .22], [0, h * .34], [5.4, h * .22], [5.8, 0]], o, 1, dk * .95)
func mill(o: Vector3, h: float, dk: float) -> void:
	shape([[-3, 0], [-1.9, h * .7], [-2.2, h * .72], [0, h * .95], [2.2, h * .72], [1.9, h * .7], [3, 0]], o, 1, dk)
	for k in 4:
		var a := .5 + k * PI / 2; var d := Vector2(cos(a), sin(a)); var n := Vector2(-d.y, d.x); var c := Vector2(0, h * .75); var P := []
		for w: Vector2 in [Vector2(0, -.15), Vector2(h * .6, -.12), Vector2(h * .6, .9), Vector2(h * .15, .8), Vector2(h * .14, .15), Vector2(0, .15)]: var q := c + d * w.x + n * w.y; P.append([q.x, q.y])
		shape(P, o, 1, dk)
func tuft(n: int, sp: float, seg: int) -> ArrayMesh:
	begin()
	for i in n:
		var a := i * 2.4 + R(-.4, .4); var d := Vector3(sin(a), 0, cos(a)); var s := Vector3(d.z, 0, -d.x) * R(.0065, .0120); var o := d * R(.0, sp); var h := R(.55, 1.); var b := R(.15, .55); var c := R(0, 1); var e := o + d * b * .38 * h + Vector3(0, h * .62, 0); var t := o + d * b * h + Vector3(0, h * R(.86, 1.), 0)
		var k := corner(o - s, d, Color(c, 0, 0, 0)); corner(o + s, d, Color(c, 0, 0, 0))
		if seg > 1: corner(e + s * .55, d, Color(c, 0, 0, .62)); corner(t, d, Color(c, 0, 0, 1)); I.append_array([k, k + 2, k + 1, k, k + 3, k + 2])
		else: corner(t, d, Color(c, 0, 0, 1)); I.append_array([k, k + 2, k + 1])
	return done()
func green() -> void:
	var nr := []; var nc := []; var fr := []; var fc := []; var i := 0
	while i < 16000 and nr.size() < 820:
		i += 1; var z := R(-11, 4.2 if String(m.a.get("pic", "")) != "above" else 6.4); var hw := (10.5 - z) * 1.05; var x := R(-hw, hw); var g: float = m.msk(x, z, 3); if absf(x) < 3.3 and z > -2.6 and z < 3.4: g *= .22
		if r.randf() > g * g * 1.1: continue
		if Vector2(x - 2.6, z - 1.4).length() < 1.25: continue
		var f: float = m.msk(x, z, 2); var s := R(.26, .5) * (1. + .6 * g) * (1. if z < 2. else .8); nr.append(Transform3D(Basis(Vector3.UP, R(0, TAU)).scaled(Vector3(1.05, s / .8, 1.05)), m.at(x, z, -.02))); nc.append(Color(R(0, 1) * R(.3, 1), clampf(f * 1.4, 0, 1), 0, R(0, 1)))
	i = 0
	while i < 30000 and fr.size() < 1700:
		i += 1; var z := R(-44, -10); var hw := (10.5 - z) * 1.0; var x := R(-hw, hw); var g: float = m.msk(x, z, 3); if r.randf() > g * .95: continue
		var f: float = m.msk(x, z, 2); var s := R(.42, .85); fr.append(Transform3D(Basis(Vector3.UP, R(0, TAU)).scaled(Vector3(2.3 - z * .035, s, 2.3 - z * .035)), m.at(x, z, -.03))); fc.append(Color(R(0, 1) * R(.3, 1), clampf(f * 1.4, 0, 1), 0, R(0, 1)))
	m.put(tuft(11, .20, 2), nr, nc, "grass", false); m.put(tuft(6, .17, 1), fr, fc, "grass", false)
func air_() -> void:
	begin(); for p: Array in [[-.5, 0, 0, 1], [.5, 0, 1, 1], [.5, 1, 1, 0], [-.5, 1, 0, 0]]: corner(Vector3(p[0], p[1], 0), Vector3.BACK, Color.WHITE, Vector2(p[2], p[3]))
	I.append_array([0, 2, 1, 0, 3, 2]); var q := done(); var ls := []; var cs := []; var f := func(p: Vector3, w: float, hh: float, c: Color) -> void: ls.append(Transform3D(Basis.from_scale(Vector3(w, hh, 1)), p)); cs.append(c)
	for b: Array in [[4, -46, 46, 5.5, .8], [-14, -40, 34, 4, .65], [20, -33, 30, 5, .75], [-4, -35.5, 30, 2.6, .7], [13, -24, 20, 2.6, .6], [-8, -21, 18, 1.5, .42], [5, -15, 15, 1.3, .36], [-16, -12.5, 12, 1.2, .4], [12, -8, 11, 1.1, .36]]: f.call(Vector3(b[0], m.h(b[0], clampf(b[1], -74, 20)) - .25, b[1]), b[2], b[3], Color(1, R(0, 1), b[4], 0))
	if String(m.a.get("pic", "")) != "night": f.call(Vector3(5.5 + m.off.x, 6.3, -28.5 + m.off.z), 13., 2.0, Color(1, .3, .42, 0)); f.call(Vector3(-3.5 + m.off.x, 7.4, -27.5 + m.off.z), 9., 1.5, Color(1, .7, .35, 0))
	m.put(q, ls, cs, "fire", false, 3); ls.clear(); cs.clear()
	var nt := 1.3 if String(m.a.get("pic", "")) == "night" else 1.; f.call(Vector3(0, .12 + m.h(0, 0), .02), .95 * nt, 1.05 * nt, Color(0, .2, 0, 0)); f.call(Vector3(-.10, .14 + m.h(0, 0), .12), .62 * nt, .72 * nt, Color(0, .6, 0, 0)); f.call(Vector3(.14, .12 + m.h(0, 0), .16), .55 * nt, .60 * nt, Color(0, .9, 0, 0))
	for i in 46: f.call(Vector3(R(-.2, .2), .5, R(-.2, .2)), .035, .035, Color(.5, R(0, 1), R(0, 1), 0))
	for g: Array in [[2.72, 1.02, -1.45, .34, .16], [3.75, .16, 1.95, .26, .0], [-4.2, .62, 1.3, .28, .30], [-5.0, .60, .8, .22, .75], [4.5, .78, .1, .30, .08], [3.62, .42, -2.75, .28, .22], [-2.35, .30, -5.6, .30, .2]]: f.call(Vector3(g[0], m.h(g[0], g[2]) + g[1], g[2]), g[3] * 1.7, g[3] * 1.7, Color(.5, g[4], 0, 1))      # what a hand could take
	m.put(q, ls, cs, "fire", false, 4)
func round_fire() -> void:
	var w := PackedFloat32Array(); w.resize(512 * 2); var f := Vector2(0, 0)
	for i in 512: w[i * 2] = 99.0
	for q: Array in tall:
		var d := Vector2(q[0], q[1]) - f; var l := d.length(); var c := atan2(d.y, d.x); var s := asin(clampf(q[2] / l, 0, 1))
		for i in 512:
			var an := (i + .5) / 512.0 * TAU - PI; var df := absf(wrapf(an - c, -PI, PI)); if df < s and l < w[i * 2]: w[i * 2] = l; w[i * 2 + 1] = m.h(q[0], q[1]) + q[3]
	m.glob("g_round", ImageTexture.create_from_image(Image.create_from_data(512, 1, false, Image.FORMAT_RGF, w.to_byte_array())))
