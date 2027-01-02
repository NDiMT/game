extends Node
## Everything that flies, smokes, flashes and shines for a moment. Stand-ins of FRAME; the later builder keeps the calls. Nothing here decides anything.
##   setup(game)  tick(dt)  prepare()
##   bits(p, v, n, colour, size, spread, life)   puff(p, v, colour, size, life, wind, shine)   flash(p, colour, size, life, kind 0 halo 1 ring 4 star)   streak(p, v, colour, size, life)
##   muzzle(p, dir, ammo, wide) hit(p, dir, colour, harm, bullseye) kill(p, dir, no, size, how) land(p, colour) tink(p, dir) shell(q, dt) batted(p, dir)
##   pop(p, colour, n) dust(p) loaded(p) coal() mended(p) doused(p) hooked(p) spark(p) fell(p) coins(n, p)     event(from, word, args)  what the host tells: blow bolt burst zap bell steal spare lit dropped boiler coins ...
const Mesh_ := preload("res://core/mesh.gd")
class Pool:                                                     # born once, the rest happens in the shader: picture/bits.gdshader spark.gdshader
	var node: MultiMeshInstance3D; var mm: MultiMesh; var i := 0
	func add(x: Transform3D, c: Color, k: Color) -> void: mm.set_instance_transform(i, x); mm.set_instance_color(i, c); mm.set_instance_custom_data(i, k); i = (i + 1) % mm.instance_count
var game: Node
var pic: Node
var pools := {}
var shown: Array = []                                           # numbers and words that rise: [text, place, age, colour, size], the face draws them
var _smoke := 0.0
var _coins: Array = []                                          # [place, speed, age, n]
var bolts: Array = []                                           # [points, age]
func setup(g: Node) -> void:
	game = g; pic = g.pic; if pic == null: return
	_pool("bits", Mesh_.of("fx_bit", [["box", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"dark": 0.1}]]), "bits", 320); _pool("puff", Mesh_.of("fx_puff", [["lump", Vector3.ZERO, Vector3.ZERO, 1.6, "ffffff", {"dark": 0.0}]]), "puff", 140); _pool("spark", pic.quad(), "spark", 128)
	Mesh_.of("fx_flame", [["ball", Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(0.62, 1.0, 0.62), "ffffff", {"code": 6, "give": 1.0, "dark": 0.0}]])
	Mesh_.of("fx_dot", [["ball", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"code": 4}]]); _ring()
func _pool(k: String, m: Mesh, mat: String, n: int) -> void:
	var b := PackedFloat32Array(); var one := Mesh_.one(Transform3D(Basis(Vector3(0.0, -9.0, 0.001), Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)); for i in n: b.append_array(one)
	var p := Pool.new(); p.node = pic.put(m, b, mat); p.mm = p.node.multimesh; pools[k] = p
var _ring_mesh: ArrayMesh
var _disc: ArrayMesh
func _ring() -> void:                                            # a flat ring and a flat disc of radius 1, shining by themselves
	for q: Array in [[0.84, 1.0], [0.0, 1.0]]:
		var v := PackedVector3Array(); var ix := PackedInt32Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var c := PackedColorArray()
		for i in 33: var a := TAU * i / 32.0; for r: float in q: v.append(Vector3(cos(a) * r, 0, sin(a) * r)); n.append(Vector3.UP); uv.append(Vector2(1, 0)); uv2.append(Vector2(0, 4)); c.append(Color.WHITE)
		for i in 32: var k := i * 2; ix.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
		var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_TEX_UV] = uv; l[Mesh.ARRAY_TEX_UV2] = uv2; l[Mesh.ARRAY_COLOR] = c; l[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); if q[0] > 0.0: _ring_mesh = m
		else: _disc = m
func lin(c: Color, a := 0.0) -> Color: var l := c.srgb_to_linear(); return Color(sqrt(l.r), sqrt(l.g), sqrt(l.b), a)
func r(a: float) -> float: return randf_range(-a, a)
func bits(p: Vector3, v: Vector3, n: int, c: Color, size := 0.16, spread := 3.0, life := 1.1, floor_ := 0.0) -> void:
	if pic == null: return
	for i in n: var s := size * randf_range(0.6, 1.4); pools.bits.add(Transform3D(Basis(Vector3(s, pic.t, life * randf_range(0.7, 1.2)), v * randf_range(0.5, 1.2) + Vector3(r(spread), randf() * spread, r(spread)), Vector3(17.0, 0.5, floor_)), p + Vector3(r(0.15), r(0.15), r(0.15))), lin(c.lightened(randf() * 0.2)), Color(randf(), 0.0, randf_range(0.35, 1.0), 0.0))
func puff(p: Vector3, v: Vector3, c: Color, size := 0.5, life := 0.9, wind := 0.5, shine := 0.0) -> void:
	if pic: pools.puff.add(Transform3D(Basis(Vector3(size, pic.t, life), v, Vector3(-1.2, 3.0, 0.0)), p), lin(c, shine), Color(randf(), 1.0, 1.0, wind))
func flash(p: Vector3, c: Color, size := 1.0, life := 0.12, kind := 0, strong := 2.0) -> void:
	if pic: pools.spark.add(Transform3D(Basis(Vector3(size, pic.t, life), Vector3.ZERO, Vector3.ZERO), p), lin(c), Color(randf(), kind, strong, 0.0))
func streak(p: Vector3, v: Vector3, c: Color, size := 0.3, life := 0.3, g := 9.0) -> void:
	if pic: pools.spark.add(Transform3D(Basis(Vector3(size, pic.t, life), v, Vector3(g, 1.5, 0.0)), p), lin(c), Color(randf(), 2.0, 2.2, 0.0))
func muzzle(p: Vector3, d: Vector3, a: Dictionary, wide: bool) -> void:
	var c := Color(str(a.colour)); flash(p + d * 0.35, Color("#ffe9a0"), 1.5 if wide else 1.25, 0.09, 4, 3.4); flash(p + d * 0.2, c, 2.0, 0.14, 0, 1.4); flash(p + d * 0.5, Color("#fff2cf"), 1.1, 0.22, 1, 1.0)
	var q := Vector3(-d.z, 0, d.x); var w := 1.35 if wide else 1.0
	for i in 8: var u := TAU * i / 8.0 + 0.3; puff(p + d * 0.35, (q * cos(u) + Vector3(0, sin(u), 0)) * 3.6 * w + d * 3.0, Color("#fff6e6"), 0.19 * w, 0.42, 0.25, 0.25)                                                # a ring of smoke that opens
	for i in 7: var u := i * 2.4; var e := 0.35 + 0.65 * (i / 6.0); puff(p + d * (0.25 + 0.12 * i), d * (6.5 - 0.7 * i) * w + (q * cos(u) + Vector3(0, absf(sin(u)) + 0.25, 0)) * 3.4 * e * w, Color("#ffd58a") if i < 2 else Color("#fff3e0"), (0.72 - 0.05 * i) * w, 0.5 + 0.07 * i, 0.5, 0.7 if i < 2 else 0.2)
	for i in 5: streak(p, d * randf_range(8, 17) + Vector3(r(3.5), r(2) + 1.5, r(3.5)), Color("#ffb84a"), 0.22, 0.24)
	bits(p - d * 1.5 + Vector3(0, 0.2, 0), -d * 1.6 + Vector3(0, 4.4, 0), 1, Color("#d9a441"), 0.17, 0.7, 1.2, 1.2)                   # the case jumps out behind
func hit(p: Vector3, d: Vector3, c: Color, harm: float, bull: bool) -> void:
	var k := clampf(harm / 11.0, 0.6, 1.9); flash(p, Color("#fff6d8"), 0.85 * k, 0.09, 4, 3.0); flash(p, c, 1.1 * k, 0.16, 1, 1.2); bits(p, d * 4.0 + Vector3(0, 2.0, 0), roundi(5 * k), c, 0.13, 3.2, 0.8)
	for i in 3: puff(p, d * 2.0 + Vector3(r(2), 1.0 + randf(), r(2)), Color("#efe4d2"), 0.26 * k, 0.4, 0.7)
	if bull: word("BULLSEYE", p + Vector3(0, 1.0, 0), Color("#ffe066"), 17); flash(p, Color("#ffe066"), 2.4, 0.3, 1, 2.2)
func kill(p: Vector3, d: Vector3, no: int, size: float, how: String) -> void:
	var l: Array = game.foes.looks.colours(no); var k := clampf(size, 0.8, 3.2); p.y += size * 0.45; if how == "fell": puff(p, Vector3(0, 2, 0), Color("#efe4d2"), 0.5, 0.7); return
	flash(p, Color("#fff6d8"), 1.5 * k, 0.11, 4, 3.6); flash(p, Color("#ffcf6a"), 1.7 * k, 0.28, 1, 1.5)
	for c: String in l: bits(p, d * 4.0 + Vector3(0, 4.5, 0), roundi(6 + 2.5 * k), Color(c), 0.20 * sqrt(k), 4.6, 1.7)
	for i in roundi(6 + k * 3): puff(p + Vector3(r(0.3), r(0.3), r(0.3)) * k, d * 2.4 + Vector3(r(3.4), randf() * 3.0, r(3.4)), Color("#fff3dc") if i % 3 else Color(l[0]), randf_range(0.26, 0.44) * sqrt(k), randf_range(0.5, 0.85), 0.7)
func land(p: Vector3, c: Color) -> void: p.y = 0.1; puff(p, Vector3(0, 1.5, 0), Color("#d9c9a8"), 0.3, 0.5, 1.0); bits(p, Vector3(0, 2.5, 0), 3, c, 0.1, 1.6, 0.6)
func tink(p: Vector3, d: Vector3) -> void: flash(p, Color("#cfe6ff"), 0.9, 0.1, 4, 2.6); for i in 6: streak(p, -d * randf_range(3, 9) + Vector3(r(5), randf() * 5, r(5)), Color("#ffe6a0"), 0.2, 0.3)
func shell(q: Dictionary, dt: float) -> void:
	q.spin += dt * 17.0; var s: float = 0.46 * q.size * minf(1.0, 0.5 + q.gone * 0.4); var b := Basis(Vector3.UP, atan2(q.d.x, q.d.z)) * Basis.from_scale(Vector3(0.9, 0.9, 1.35)) * Basis(Vector3.RIGHT, q.spin * 0.7); pic.draw(Mesh_.of("fx_shell", [["ball", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"polish": 0.7, "code": 2}], ["disc", Vector3(0, -0.72, 0), Vector3.ZERO, Vector3(0.5, 0.4, 0.5), "ffffff", {"polish": 0.6}]]), Transform3D(Basis.from_scale(Vector3.ONE * s * 1.15) * b, q.p), lin(q.colour, 1.0), Color(0, 0.25, 0, 0))
	q.smoke = q.get("smoke", 0.0) + q.v * dt; if q.smoke > 0.8: q.smoke = 0.0; puff(q.p, q.d * 2.0, Color("#fff4e0") if "burning" not in q.states else Color("#ff9a4a"), 0.24 * q.size + 0.03, 0.36, 0.3, 0.8 if "burning" in q.states else 0.0)
var _swipes: Array = []                                         # [place, yaw, age, reach]
func swipe(p: Vector3, yaw: float, reach: float) -> void: _swipes.append([p, yaw, 0.0, reach])
func _swipe_mesh() -> ArrayMesh:
	var l := []; for i in 11: var a := deg_to_rad(-70.0 + 14.0 * i); var w := 0.30 * (1.0 - absf(i - 6.0) / 7.0); l.append(["box", Vector3(sin(a), 0, cos(a)) * (1.0 - w * 0.5), Vector3(0, rad_to_deg(a), 0), Vector3(0.27, 0.02, w), "ffffff", {"code": 4}])
	return Mesh_.of("fx_swipe", l)
func batted(p: Vector3, d: Vector3) -> void: flash(p, Color("#ffffff"), 1.9, 0.14, 4, 4.0); flash(p, Color("#9fe8ff"), 2.2, 0.3, 1, 1.8); word("BAM!", p + Vector3(0, 1.2, 0), Color("#9ff0ff"), 20); for i in 8: streak(p, d * randf_range(5, 14) + Vector3(r(4), r(4), r(4)), Color("#dffaff"), 0.24, 0.3)
func pop(p: Vector3, c: Color, n: int) -> void: bits(p, Vector3(0, 2.4, 0), n, c, 0.09, 1.5, 0.6, 1.2)
func dust(p: Vector3) -> void: for i in 6: puff(p + Vector3(0, 0.1, 0), Vector3(r(2.6), 0.5, r(2.6)), Color("#e9dcc4"), 0.22, 0.5, 0.1)
func loaded(p: Vector3) -> void: flash(p + Vector3(0, 0.7, 0), Color("#fff0b0"), 0.9, 0.14, 1, 1.2); puff(p + Vector3(0, 0.8, 0), Vector3(r(0.6), 1.2, r(0.6)), Color("#f2e9d8"), 0.2, 0.4, 0.2); for i in 4: streak(p + Vector3(0, 0.7, 0), Vector3(r(3), randf() * 3.5 + 1, r(3)), Color("#ffe08a"), 0.16, 0.22)
func coal() -> void: var p := Vector3(2.35, 1.9, 0); flash(p, Color("#ff8a3a"), 1.4, 0.2, 0, 2.4); puff(p, Vector3(-0.8, 1.6, 0), Color("#ffb36a"), 0.28, 0.5, 0.1, 0.7); for i in 9: streak(p, Vector3(-randf() * 4.0, randf() * 4.5, r(3.0)), Color("#ffb04a"), 0.16, 0.45)
func mended(p: Vector3) -> void: flash(p + Vector3(0, 0.3, 0), Color("#a8ffb0"), 1.3, 0.3, 1, 1.4); dust(p); word("+", p + Vector3(0, 0.9, 0), Color("#a8ffb0"), 22)
func doused(p: Vector3) -> void: for i in 8: puff(p + Vector3(r(0.3), 0, r(0.3)), Vector3(r(1.2), 2.2 + randf(), r(1.2)), Color("#dfe8ee"), 0.3, 0.8, 0.5)
func hooked(p: Vector3) -> void: flash(p + Vector3(0, 0.8, 0), Color("#ffe08a"), 1.6, 0.25, 1, 1.5); bits(p + Vector3(0, 0.6, 0), Vector3(0, 3, 0), 9, Color("#b98a4e"), 0.17, 2.5, 0.9)
func spark(p: Vector3) -> void: flash(p, Color("#9fd8ff"), 0.9, 0.12, 4, 3.0); for i in 6: streak(p, Vector3(r(5), randf() * 5, r(5)), Color("#a8e0ff"), 0.16, 0.25)
func fell(p: Vector3) -> void: word("AAAH!", p + Vector3(0, 1.8, 0), Color("#ffffff"), 18); dust(p)
func word(s: String, p: Vector3, c: Color, size: int) -> void: shown.append([s, p, 0.0, c, size]); if shown.size() > 14: shown.pop_front()
func coins(n: int, p: Vector3) -> void: for i in mini(n, 10): _coins.append([p + Vector3(r(0.4), 0.8, r(0.4)), Vector3(r(2.5), 5.0 + randf() * 2.0, r(2.5)), -randf() * 0.15, 0])
func event(_from: String, w: String, a: Array) -> void:
	match w:
		"blow":
			var p := Vector3(a[2], 1.3, a[3]); var big: bool = a[1] in ["reel", "bale", "gate"]; flash(p, Color("#fff0c8"), 1.8, 0.12, 4, 3.0); dust(p); bits(p, Vector3(0, 4.0, 0), 24 if big else 12, Color("#b98a4e"), 0.22, 4.0, 1.3)
			game.eye.shake = maxf(game.eye.shake, 1.0 if big else 0.55); game.eye.nudge(Vector3(0, 0, -signf(p.z) * 0.2)); game.train.hit(p); game.sound.play("crash" if big else "crunch" if a[1] == "gnaw" else "ram", p)
		"landed":
			var p := Vector3(a[1], 1.25, a[3]); dust(p)
			if a[0] == "egg": bits(p, Vector3(0, 2.5, 0), 9, Color("#fff6e0"), 0.13, 2.4, 0.8, 1.2); game.sound.play("splat", p)
			else: bits(p, Vector3(0, 3.0, 0), 8, Color("#b98a4e"), 0.16, 2.6, 0.9, 1.2); game.sound.play("stab", p); game.train.hit(p)
		"bolt":
			var l := []; for i in range(0, a.size() - 2, 3): l.append(Vector3(a[i], a[i + 1], a[i + 2]))
			if l.size() < 2: return
			for q: Vector3 in l.slice(1): flash(q, Color("#fff6a0"), 1.2, 0.15, 4, 3.0)
			bolts.append([l, 0.0]); game.sound.play("zap", l[0])
		"burst":
			var p := Vector3(a[0], a[1] + 0.6, a[2]); flash(p, Color("#ffd0e0"), float(a[3]), 0.25, 1, 1.8); flash(p, Color("#fff0e0"), float(a[3]) * 0.8, 0.1, 4, 2.6); game.sound.play("burst", p)
			for i in 12: streak(p, Vector3(r(9), randf() * 5, r(9)), Color("#ffd8e4"), 0.2, 0.35)
		"lit": var p := Vector3(a[0], 1.4, a[1]); flash(p, Color("#ffa04a"), 1.4, 0.2, 0, 2.5); game.sound.play("whoosh", p)
		"zap":
			var f: Object = game.foes.get_(int(a[0])); var p := Vector3(a[1], a[2] + 0.7, a[3]); spark(p); game.sound.play("zap", p); if f: bolts.append([[f.p, p], 0.0])
		"bell":
			var f: Object = game.foes.get_(int(a[0])); if f: flash(f.p + Vector3(0, 1.4, 0), Color("#ffe066"), 6.0, 0.6, 1, 1.4); game.sound.play("bell", f.p)
		"steal": word("-%d" % int(a[1]), Vector3(game.deck.tail(), 2.2, 0), Color("#ff9a7a"), 17); game.sound.play("steal", Vector3(game.deck.tail(), 1.2, 0))
		"spare":
			var at: Vector3 = game.deck.mounts.l2.p + Vector3(0, 0.9, 0); var d := (Vector3(a[1], 1.2, a[2]) - at).normalized(); game.train.spare_kick = 1.0; flash(at + d * 0.9, Color("#ffe9a0"), 0.7, 0.08, 4, 2.6); streak(at + d, d * 34.0, Color("#ffe6a8"), 0.34, 0.16, 0.0); game.sound.play("pop", at)
			var f: Object = game.foes.get_(int(a[0])); if f: game.foes.hit_look(f, 0.5, d); bits(f.at() + Vector3(0, 0.6, 0), d * 2.0, 2, Color("#ffe6a8"), 0.1)
		"dropped":
			var p := Vector3(a[0], 1.5, 0); flash(p, Color("#ffcf7a"), 7.0, 0.3, 4, 4.0); flash(p, Color("#ffe0a0"), 10.0, 0.5, 1, 2.0); bits(p, Vector3(-5, 6, 0), 40, Color("#9a6a44"), 0.4, 7.0, 2.0); game.eye.shake = 1.2; game.sound.play("bigboom", p)
			for i in 14: puff(p + Vector3(r(2), r(1), r(1)), Vector3(r(5), randf() * 5, r(5)), Color("#ffe3b8"), 0.9, 1.1, 0.8)
		"boiler":
			var p := Vector3(4.4, 2.6, 0); flash(p, Color("#ffffff"), 4.0, 0.2, 4, 3.0); game.eye.shake = 1.1; game.sound.play("bigboom", p)
			for i in 16: puff(p + Vector3(r(1.5), 0, r(0.5)), Vector3(r(4), 3 + randf() * 3, r(4)), Color("#ffffff"), 0.8, 1.1, 0.5)
		"coins": if Vector3(a[1], a[2], a[3]) == Vector3.ZERO: word("+%d" % int(a[0]), game.me.p + Vector3(0, 2.0, 0), Color("#ffd35a"), 19)
		"had": var p := Vector3(a[2], 2.0, a[3]); pop(p, Color("#ffe08a"), 14); flash(p, Color("#ffe08a"), 2.0, 0.3, 1, 1.6); game.sound.play("got", p)
		"gift": game.sound.play("got")
func tick(dt: float) -> void:
	for i in range(shown.size() - 1, -1, -1): shown[i][2] += dt; if shown[i][2] > 0.9: shown.remove_at(i)
	for i in range(bolts.size() - 1, -1, -1): bolts[i][1] += dt; if bolts[i][1] > 0.16: bolts.remove_at(i)
	if pic == null: _coins.clear(); return
	var home: Vector3 = game.me.p + Vector3(0, 1.0, 0)
	for i in range(_coins.size() - 1, -1, -1):
		var c: Array = _coins[i]; c[2] += dt
		if c[2] < 0.5: c[1].y -= 14.0 * dt; c[0] += c[1] * dt; c[0].y = maxf(c[0].y, 0.15)
		else:
			var d: Vector3 = home - c[0]; c[0] += d.normalized() * minf(d.length(), (8.0 + 40.0 * (c[2] - 0.5)) * dt)
			if d.length() < 0.35: _coins.remove_at(i); game.sound.play("coin", home); flash(home, Color("#ffe08a"), 0.5, 0.12); continue
		pic.draw(Mesh_.of("fx_coin", [["disc", Vector3(0, -0.09, 0), Vector3.ZERO, Vector3(1, 0.18, 1), "ffcf4a", {"polish": 0.8, "code": 2, "dark": 0.1}]]), Transform3D(Basis(Vector3.UP, c[2] * 9.0 + i) * Basis(Vector3.RIGHT, 1.2) * Basis.from_scale(Vector3.ONE * 0.34), c[0]), Color.WHITE, Color(0, 0.1, 0, 0))
	for b: Array in bolts:                                       # lightning: little balls of light along a crooked line, new every frame
		for i in b[0].size() - 1:
			var p: Vector3 = b[0][i]; var q: Vector3 = b[0][i + 1]; var n := maxi(3, roundi(p.distance_to(q) * 2.2)); for k in n: var o := p.lerp(q, float(k) / n) + Vector3(r(0.28), r(0.28), r(0.28)); pic.draw(Mesh_.of("fx_dot", []), Transform3D(Basis.from_scale(Vector3.ONE * randf_range(0.09, 0.26)), o), Color(1.0, 0.97, 0.6), Color(0, 0.5, 0, 0), false)
	for m: Array in game.foes.marks():
		var p: Vector3 = m[0]; p.y = 1.2 + 0.035 if absf(p.z) < 2.0 or game.deck.platform else 0.06; var k: float = m[2]; var c := Color(1.0, 0.16 + 0.1 * k, 0.08) if m[3] == 0 else Color(0.4, 1.0, 0.5); var beat := 1.0 + 0.05 * sin(pic.t * 22.0) * k
		pic.draw(_ring_mesh, Transform3D(Basis.from_scale(Vector3(m[1], 1, m[1]) * beat), p), c, Color(0, 0.0, 0, 0), false); pic.draw(_disc, Transform3D(Basis.from_scale(Vector3(m[1] * k, 1, m[1] * k)), p - Vector3(0, 0.012, 0)), c * 0.62, Color.BLACK, false)
	for i in range(_swipes.size() - 1, -1, -1):                  # the shovel's trail: runs round and thins out
		var q: Array = _swipes[i]; q[2] += dt; var k: float = q[2] / 0.17; if k >= 1.0: _swipes.remove_at(i); continue
		var wide := 1.0 - pow(1.0 - k, 3.0); pic.draw(_swipe_mesh(), Transform3D(Basis(Vector3.UP, float(q[1]) + lerpf(0.9, -0.25, wide)) * Basis.from_scale(Vector3(q[3], 1.0 - k, q[3]) * Vector3(0.82 + 0.25 * wide, 1, 0.82 + 0.25 * wide)), q[0] + Vector3(0, 0.75, 0)), Color(1.0, 0.98, 0.9).lerp(Color(1.0, 0.8, 0.35), k), Color(0, 0.3 * (1.0 - k), 0, 0), false)
	_aim(); _fires(dt); _places()
func _aim() -> void:
	var me: RefCounted = game.me; if me.at < 0 or me.at >= game.S.guns.size() or game.S.guns[me.at][2].is_empty(): return
	var m: Array = me.mark(); var far: float = m[0].distance_to(m[1]); var d: Vector3 = (m[1] - m[0]) / far; var stop_ := far; var c: Color = me.ammo_colour(game.S.guns[me.at][2][0][0]); var hit_ := false; var y1 := 1.0; var wait: float = me.ready_in()
	for f: Object in game.foes.all:
		if f.dead: continue
		var to: Vector3 = f.at() - m[0]; var along := to.x * d.x + to.z * d.z; if along > 0.0 and along < stop_ and absf(to.x * d.z - to.z * d.x) < f.r() + 0.3: stop_ = along - f.r() * 0.5; hit_ = true; y1 = f.at().y + f.size * 0.45
	var n := int(stop_ / 0.75); for i in n: var k := (i + fmod(pic.t * 3.0, 1.0)) * 0.75; if k < stop_: var p: Vector3 = m[0] + d * k; p.y = lerpf(m[0].y, y1, k / stop_); pic.draw(Mesh_.of("fx_dot", []), Transform3D(Basis.from_scale(Vector3.ONE * (0.15 - 0.05 * k / far) * (1.0 if wait <= 0.0 else 0.6)), p), c.lerp(Color.WHITE, 0.45) * (1.0 if wait <= 0.0 else 0.6), Color(0, 0.1, 0, 0), false)
	if hit_: var p: Vector3 = m[0] + d * stop_; p.y = 0.08; pic.draw(_ring_mesh, Transform3D(Basis.from_scale(Vector3.ONE * (1.05 + 0.08 * sin(pic.t * 9.0))), p), Color(1.0, 0.95, 0.6), Color.BLACK, false)
func _fires(dt: float) -> void:
	var l := []; _smoke -= dt
	for f: Array in game.S.fires:
		var p := Vector3(f[1], 1.2, f[2]); l.append([p + Vector3(0, 0.6, 0), 4.0]); for i in 4: var a: float = i * 1.7 + f[0]; pic.draw(Mesh_.of("fx_flame", [["ball", Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(0.62, 1.0, 0.62), "ffffff", {"code": 6, "give": 1.0, "dark": 0.0}]]), Transform3D(Basis.from_scale(Vector3.ONE * (0.85 + 0.18 * sin(pic.t * 11.0 + a * 3.0)) * (1.0 if i else 1.35)), p + Vector3(cos(a), 0, sin(a)) * (0.34 if i else 0.0)), Color.WHITE, Color(0, 0, 0, 0), false)
		if _smoke <= 0.0: puff(p + Vector3(0, 1.0, 0), Vector3(0, 2.2, 0), Color("#4a4048"), 0.32, 1.0, 0.5)
	if _smoke <= 0.0: _smoke = 0.16
	if game.foes.all.any(func(f: Object) -> bool: return f.has("burning")): for f: Object in game.foes.all: if f.has("burning") and not f.dead: pic.draw(Mesh_.of("fx_flame", []), Transform3D(Basis.from_scale(Vector3.ONE * f.size * 0.6), f.at() + Vector3(0, f.size * 0.7, 0)), Color.WHITE, Color(0, 0, 0, 0), false)
	if game.land.tunnel > 0.05: l.append([Vector3(game.deck.nose() - 1.0, 2.6, 0), 9.0]); l.append([Vector3(-3.6, 3.0, 0), 7.0]); l.append([Vector3(2.0, 2.2, 0), 5.0])
	pic.fires(l)
func _places() -> void:                                          # a soft ring under what the big button means now
	var t: Dictionary = game.me.target; if game.state != "play" or t.is_empty() or game.me.at >= 0 or game.me._hold > 0.0: return
	var p: Vector3 = t.p; p.y = 1.235; var s := 0.62 + 0.05 * sin(pic.t * 6.0); pic.draw(_ring_mesh, Transform3D(Basis.from_scale(Vector3(s, 1, s)), p), Color(1.0, 0.98, 0.8), Color.BLACK, false)
