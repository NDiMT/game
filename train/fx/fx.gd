extends Node
## Everything that flies, smokes, flashes and shines for a moment, drawn: 12 pictures a second (rules: looks/kit/LOOK.md). Meshes: fx/make/*.py. Nothing here decides anything.
##   setup(game)  tick(dt)
##   bits(p, v, n, colour, size, spread, life)   puff(p, v, colour, size, life, wind, shine)   flash(p, colour, size, life, kind 0 a round of fire 1 ring 4 star with lines of force)   star(p, size, colour) the same in any colour, without one in fire
##   streak(p, v, colour, size, life)   boom(p, size, colour of the smoke)   mark(p, mesh "splash" "burn", size, colour, secs) what stays on the ground or the deck
##   muzzle(p, dir, ammo, wide) clunk(p, dir) a load is in    hit(p, dir, colour, harm, bullseye) each ammunition its own (known by its colour)   kill(p, dir, no, size, how) land(p, colour) tink(p, dir) shell(q, dt) batted(p, dir)
##   pop(p, colour, n) dust(p) loaded(p) coal() mended(p) doused(p) hooked(p) spark(p) fell(p) coins(n, p)     event(from, word, args)  what the host tells: blow bolt burst zap bell steal spare lit dropped boiler coins ...
##   throw_mesh(how) "fork" "egg" "straw"   _ring_mesh a ring of radius 1 drawn by hand, flat on the ground
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const KINDS := ["doorknob", "hotcoal", "pincushion", "jam", "icepudding", "thunderjar"]
var game: Node
var pic: Node
var shown: Array = []                                           # numbers and words that rise: [text, place, age, colour, size], the face draws them
var _coins: Array = []                                          # [place, speed, age, n]
var bolts: Array = []                                           # [points, age]
var _stars: Array = []                                          # [place, size, born, turn, colour or null]: a star of three drawings, each another shape; null: in the colours of fire
var _light: Array = []                                          # [place, reach, born, life]: a bang lights what stands near it
var _marks: Array = []                                          # [mesh, place, size, turn, born, secs, colour]: splashes and burns; on the ground they go by with the land
var _pins: Array = []                                           # [place, born, radius, seed]: a cushion has burst
var _cases: Array = []                                          # [place, speed, age, turn]: empty cases hop over the deck
var _late: Array = []                                           # [s, what to do]
var _last := ["", 0.0]                                          # what hit last, and when: what dies of jam dies in red
const DEATH := {"pincushion": ["#ff9ab8", "#ffd0dc"], "jam": ["#ff5f8c", "#e8698f"], "icepudding": ["#9fe6ff", "#d6f4ff"], "thunderjar": ["#ffec5a", "#b9a5f0"]}      # star, smoke
var _by := {}                                                   # colour -> which ammunition
var _ring_mesh: ArrayMesh
func setup(g: Node) -> void:
	game = g; pic = g.pic; for k: String in game.data.ids.ammo: _by[Color(str(game.data.ammo(k).colour)).to_html(false)] = k
	if pic == null: return
	for k: String in ["bang0", "bang1", "bang2", "bang_w0", "bang_w1", "bang_c", "force", "swoosh", "spark", "drop", "coin", "straw", "pin", "bolt", "glint", "splash", "burn", "danger", "danger_in", "ring", "meant", "dash"]: _m(k)
	_ring_mesh = _m("ring")
func _m(k: String) -> ArrayMesh: return Mesh_.get_("fx/mesh/" + k)
func throw_mesh(how: String) -> ArrayMesh: return _m("straw") if how == "straw" else Mesh_.get_("foes/mesh/" + ("egg" if how == "egg" else "fork"))
func r(a: float) -> float: return randf_range(-a, a)
func bits(p: Vector3, v: Vector3, n: int, c: Color, size := 0.16, spread := 3.0, life := 1.1, floor_ := -0.15) -> void:
	if pic == null: return
	for i in n: pic.piece(p + Vector3(r(0.15), r(0.15), r(0.15)), v * randf_range(0.5, 1.2) + Vector3(r(spread), randf() * spread, r(spread)), size * randf_range(0.7, 1.6), life * randf_range(0.7, 1.2), c.lightened(randf() * 0.2), 17.0, 0.5, floor_, randf_range(0.35, 1.0))
func puff(p: Vector3, v: Vector3, c: Color, size := 0.5, life := 0.9, wind := 0.5, shine := 0.0) -> void:
	if pic: pic.born(p, v, pic.FIRE if shine > 0.5 else pic.SMOKE, size * 1.5, life * 1.25, c, -0.9, 3.0, wind * 0.5, r(0.6), 0.1)
func flash(p: Vector3, c: Color, size := 1.0, life := 0.12, kind := 0, _strong := 2.0) -> void:
	if pic == null: return
	match kind:
		4: _star(p, size * 0.6, null)
		1: pic.born(p, Vector3.ZERO, pic.RING, size * 0.9, maxf(life, 0.25) * 1.4, c, 0.0, 0.0, 0.2, randf() * TAU, 0.1)
		_: pic.born(p, Vector3.ZERO, pic.FIRE, size * 0.9, maxf(life, 0.17) * 1.5, c, 0.0, 0.0, 0.2, randf() * TAU, 0.2)
func star(p: Vector3, size: float, c: Color) -> void: _star(p, size * 0.6, c)
func _star(p: Vector3, size: float, c: Variant) -> void: if pic: _stars.append([p, size, pic.t, randf() * TAU, c]); if _stars.size() > 24: _stars.pop_front()
func mark(p: Vector3, mesh: String, size: float, c: Color, secs: float) -> void:
	if pic == null: return
	p.y = 1.222 if absf(p.z) < 2.0 or game.deck.platform else -0.205; _marks.append([mesh, p, size, randf() * TAU, pic.t, secs, c]); if _marks.size() > 14: _marks.pop_front()
func streak(p: Vector3, v: Vector3, c: Color, size := 0.3, life := 0.3, g := 9.0) -> void:
	if pic: pic.born(p, v, pic.STREAK, size * 0.55, life, c, g, 1.5, 0.0)
func light(p: Vector3, reach: float, life := 0.3) -> void: if pic: _light.append([p, reach, pic.t, life])
## star .16 s, fire in lumps to .5 s, brown smoke that tears to .95 s, a ring
func boom(p: Vector3, size := 1.0, c := Color("#f2b08c"), lit: Variant = null) -> void:
	if pic == null: return
	_star(p, 1.62 * size, lit); pic.born(p, Vector3(0, 0.6, 0), pic.RING, 2.1 * size, 0.62, Color("#ffeacb"), 0.0, 0.0, 0.3, randf() * TAU, 0.2); light(p, 3.6 * size + 1.0); var n := 9 if pic.tier < 2 else 6
	for i in n: var e := Vector3(cos(i * 1.05 + 0.2), sin(i * 1.05 + 0.2) * 0.85 + 0.15, 0.3 * sin(i * 2.1)) * (1.0 if i < 6 else 0.34); pic.born(p + e * 0.4 * size, e * 5.2 * size + Vector3(0, 1.0, 0), pic.BANG, randf_range(1.05, 1.6) * size, 0.95, c.lerp(pic.smoke, 0.25), -0.6, 4.2, 0.35, i * 1.3)
func muzzle(p: Vector3, d: Vector3, a: Dictionary, wide: bool) -> void:
	if pic == null: return
	var c := Color(str(a.colour)); var w := 1.3 if wide else 1.0; _star(p + d * 0.22, 1.05 * w, null); light(p + d * 0.5, 4.4)
	for i in 2 if wide else 1: pic.born(p + d * (1.0 + 0.5 * i), d * (3.4 + i), pic.RING, (1.6 + 0.3 * i) * w, 0.62, Color("#ffeacb"), 0.0, 2.2, 0.25, 0.4 + i, 0.05)
	for i in 3: pic.born(p + d * (0.35 + 0.50 * i), d * 5.0, pic.FIRE, (1.15 - 0.28 * i) * w, 0.24, c, 0.0, 3.0, 0.1, i * 2.0, 0.1)
	var side := Vector3(-d.z, 0, d.x); for i in 7 if pic.tier < 2 else 5: var k := (i % 3 - 1) * 1.0; pic.born(p + d * (0.05 + 0.20 * i) + side * k * 0.15, d * randf_range(1.5, 5.5) * w + side * k * 2.0 * w + Vector3(0, 0.4 + randf() * 1.2, 0), pic.SMOKE, randf_range(0.85, 1.45) * w, randf_range(0.8, 1.25), Color("#ffdcb4").lerp(pic.smoke, pic.night), -0.7, 3.4, 0.5, i * 0.4, 0.05)
	for i in 6: streak(p, d * randf_range(9, 18) + Vector3(r(4.0), r(2) + 1.5, r(4.0)), Color("#ffe27a"), 0.34, 0.24)
	_cases.append([p - d * 2.9 + Vector3(0, 0.2, 0), -d * 1.7 + side * r(1.2) + Vector3(0, 4.6, 0), 0.0, randf() * 6.0]); if _cases.size() > 8: _cases.pop_front()
func clunk(p: Vector3, d: Vector3) -> void:                      # the door of the gun falls shut behind a load: this is what one hears
	if pic == null: return
	_star(p - d * 0.35 + Vector3(0, 0.25, 0), 0.5, null); var side := Vector3(-d.z, 0, d.x); for k: float in [-1.0, 1.0]: for i in 2: pic.born(p + side * k * 0.3, side * k * (2.8 - i) - d * 0.8 + Vector3(0, 0.5 + i, 0), pic.SMOKE, 0.5 - 0.1 * i, 0.5, Color("#fff4e2"), -0.5, 4.0, 0.2, i * 2.0, 0.1)
	for i in 5: streak(p, side * r(5.0) - d * randf() * 3.0 + Vector3(0, 2.0 + randf() * 3.0, 0), Color("#ffe08a"), 0.2, 0.22)
func kind_of(c: Color) -> String: return _by.get(c.to_html(false), "")
func hit(p: Vector3, d: Vector3, c: Color, harm: float, bull: bool) -> void:
	if pic == null: return
	var k := clampf(harm / 11.0, 0.8, 1.9); var g := Vector3(p.x, 0, p.z) + d * 0.5
	_last = [kind_of(c), pic.t]
	match kind_of(c):
		"hotcoal":
			_star(p, 0.68 * k, null); light(p, 2.6); for i in 4: pic.born(p + Vector3(r(0.4), r(0.3), 0.1), d * 1.5 + Vector3(r(2.2), 1.5 + randf() * 2.0, r(1.0)), pic.BANG, randf_range(0.6, 0.95) * k, 0.7, Color("#a87a80"), -1.5, 3.0, 0.4, i * 1.7)
			for i in 8: streak(p, Vector3(r(6), 2 + randf() * 6, r(4)), Color("#ff9a3a"), 0.22, 0.5, 13.0)
		"pincushion":
			star(p, 1.15 * k, Color("#ff9ab8")); _pins.append([p, pic.t, 1.5, randf() * 99.0]); for i in 4: pic.born(p, Vector3(r(2.6), 1 + randf() * 2.0, r(2.0)) + d, pic.SMOKE, 0.55, 0.6, Color("#ffd9e4"), 0.5, 3.0, 0.4, i * 2.0)
			bits(p, d * 3.0 + Vector3(0, 2.5, 0), 4, Color("#ee5b88"), 0.20, 3.2, 0.9)
		"jam":
			star(p, 1.10 * k, Color("#ff7ca0")); bits(p, d * 2.5 + Vector3(0, 3.0, 0), 9, Color("#c4265e"), 0.19, 3.4, 1.0); bits(p, d * 1.5 + Vector3(0, 2.4, 0), 3, Color("#dff2f4"), 0.15, 3.6, 0.8); mark(g, "splash", 0.85 * k, Color("#d8336c"), 2.6)
			for i in 3: pic.born(p, Vector3(r(2.4), 0.6 + randf(), r(1.5)) + d, pic.SMOKE, 0.5, 0.45, Color("#f0608c"), 7.0, 2.0, 0.3, i * 2.0)
		"icepudding":
			star(p, 1.25 * k, Color("#9fe6ff")); pic.born(p, Vector3.ZERO, pic.RING, 1.3 * k, 0.45, Color("#dff8ff"), 0.0, 0.0, 0.2, randf() * 6.0, 0.1); bits(p, d * 3.0 + Vector3(0, 3.0, 0), 7, Color("#bff0ff"), 0.20, 3.6, 1.0); bits(p, d * 2.0 + Vector3(0, 2.5, 0), 2, Color("#e5402c"), 0.14, 2.0, 1.0)
			for i in 4: pic.born(p, Vector3(r(2.6), 0.8 + randf(), r(1.6)) + d, pic.SMOKE, 0.65, 0.8, Color("#eefbff"), 0.8, 3.0, 0.4, i * 1.3)
			mark(g, "splash", 0.7 * k, Color("#c9f1ff"), 2.2)
		"thunderjar":
			star(p, 1.35 * k, Color("#ffec5a")); light(p, 3.4, 0.2); var q := p + Vector3(r(0.6), 3.4, r(0.3)); bolts.append([[q, p], 0.0]); for i in 3: pic.born(p + Vector3(r(0.5), 0.3, 0), Vector3(r(1.5), 1.2, 0), pic.SMOKE, 0.7, 0.7, Color("#b7a8ee"), -0.8, 3.0, 0.4, i * 2.0)
			for i in 6: streak(p, Vector3(r(8), r(7), r(4)), Color("#fff6a0"), 0.24, 0.22, 0.0)
		_:
			_star(p, 0.60 * k, null); pic.born(p, d * 1.5, pic.BANG, 0.85 * k, 0.5, Color("#ffd9b8"), -0.6, 3.0, 0.4, randf() * 6.0); bits(p, d * 4.0 + Vector3(0, 2.0, 0), roundi(4 * k), c, 0.14, 3.2, 0.8); for i in 4: streak(p, -d * randf_range(2, 8) + Vector3(r(5), randf() * 5, r(5)), Color("#ffe6a0"), 0.22, 0.25)
	if bull: word("BULLSEYE", p + Vector3(0, 1.0, 0), Color("#ffe066"), 17); flash(p, Color("#ffe066"), 2.4, 0.3, 1); for n: String in ["lucky_ticket", "horseshoe"]: game.train.nod(n)
func kill(p: Vector3, d: Vector3, no: int, size: float, how: String) -> void:
	if pic == null: return
	var l: Array = game.foes.looks.colours(no); var k := clampf(size, 0.8, 3.2); var low := p; p.y += size * 0.45; if how == "fell" or no >= 100: puff(p, Vector3(0, 2, 0), Color("#efe4d2"), 0.5, 0.7); return
	var w: Array = DEATH.get(_last[0] if pic.t - _last[1] < 0.15 else "", []); if w: boom(p, 0.62 + 0.26 * k, Color(w[1]), Color(w[0]))
	else: boom(p, 0.62 + 0.26 * k)
	mark(Vector3(p.x, 0, p.z), "burn", 0.75 * k, Color.WHITE, 3.0)
	for c: String in l: bits(p, d * 4.0 + Vector3(0, 4.5, 0), roundi(5 + 2.0 * k), Color(c), 0.20 * sqrt(k), 4.6, 1.7)
func land(p: Vector3, c: Color) -> void:
	if pic == null: return
	p.y = -0.1; var k := kind_of(c); puff(p, Vector3(0, 1.5, 0), Color("#d9c9a8"), 0.3, 0.5, 1.0); bits(p, Vector3(0, 2.5, 0), 4, c, 0.12, 1.8, 0.6)
	if k in ["jam", "icepudding"]: mark(p, "splash", 0.6, Color("#d8336c") if k == "jam" else Color("#c9f1ff"), 2.0)
func tink(p: Vector3, d: Vector3) -> void: flash(p, Color("#cfe6ff"), 0.9, 0.1, 4, 2.6); for i in 6: streak(p, -d * randf_range(3, 9) + Vector3(r(5), randf() * 5, r(5)), Color("#ffe6a0"), 0.2, 0.3)
func shell(q: Dictionary, dt: float) -> void:                    # in flight: the thing itself, large, and behind it a trail of its own
	q.spin += dt * 15.0; var k: String = KINDS[q.ammo] if q.ammo >= 0 and q.ammo < KINDS.size() else ""; var s: float = (0.74 if q.ammo >= 0 else 0.95) * minf(1.0, 0.6 + q.gone * 0.3) * (1.0 if q.size > 0.9 else 0.62); var side := Vector3(-q.d.z, 0, q.d.x); var long: float = minf(q.gone, 2.1 if q.size > 0.9 else 1.3)
	var b := Basis(Vector3.UP, atan2(q.d.x, q.d.z)) * Basis(Vector3.RIGHT, q.spin); pic.draw(game.train.ammo_mesh(q.ammo, true) if q.ammo >= 0 else throw_mesh(q.get("how", "fork")), Transform3D(b * s, q.p), Color.WHITE, Color(0, 0.0, 0, 0))
	if long > 0.4: pic.dab(q.p - q.d * (long * 0.5 + 0.15), q.d * long, 0.50 * s, {"doorknob": Color("#ffe3a0"), "hotcoal": Color("#ff7a2a"), "pincushion": Color("#ff9ab8"), "jam": Color("#e0487c"), "icepudding": Color("#dff8ff"), "thunderjar": Color("#fff07a")}.get(k, Color("#fff4e0")), fmod(q.spin, 1.0), pic.STREAK)
	q.smoke = q.get("smoke", 0.0) + q.v * dt; if q.smoke < (0.7 if q.size > 0.9 else 1.3): return
	q.smoke = 0.0; var lit: bool = "burning" in q.states; if lit and k != "hotcoal": puff(q.p, q.d * 2.0, Color("#ff9a4a"), 0.34 * q.size, 0.36, 0.3, 0.8)
	match k:
		"hotcoal": pic.born(q.p - q.d * 0.3, q.d * 3.0 + Vector3(0, 0.8, 0), pic.BANG, 0.72 * q.size, 0.46, Color("#a87a80"), -1.0, 3.0, 0.5, q.spin); streak(q.p, Vector3(r(3), 1 + randf() * 3, r(3)), Color("#ffb04a"), 0.18, 0.4, 12.0)
		"pincushion": streak(q.p, side * r(6.0) + Vector3(0, r(3), 0) + q.d * 6.0, Color("#fff6e6"), 0.20, 0.25, 4.0); puff(q.p, q.d * 2.0, Color("#ffdbe6"), 0.24 * q.size, 0.34, 0.3)
		"jam": bits(q.p, q.d * 5.0, 2, Color("#c4265e"), 0.15 * q.size, 1.2, 0.5)
		"icepudding": puff(q.p, q.d * 2.0, Color("#eefbff"), 0.34 * q.size, 0.5, 0.3); bits(q.p, q.d * 4.0, 1, Color("#bff0ff"), 0.14, 1.2, 0.5)
		"thunderjar": if bolts.size() < 10: bolts.append([[q.p - q.d * 1.5 + side * r(0.5) + Vector3(0, r(0.4), 0), q.p], 0.05])
		_: puff(q.p, q.d * 2.0, Color("#fff4e0"), 0.28 * q.size, 0.42, 0.3)
var _swipes: Array = []                                         # [place, yaw, age, reach]
func swipe(p: Vector3, yaw: float, reach: float) -> void: _swipes.append([p, yaw, 0.0, reach])
func batted(p: Vector3, d: Vector3) -> void: star(p, 2.6, Color("#a8ecff")); game.stop(0.05); flash(p, Color("#9fe8ff"), 2.2, 0.3, 1, 1.8); word("BAM!", p + Vector3(0, 1.2, 0), Color("#9ff0ff"), 20); for i in 8: streak(p, d * randf_range(5, 14) + Vector3(r(4), r(4), r(4)), Color("#dffaff"), 0.24, 0.3)
func pop(p: Vector3, c: Color, n: int) -> void: bits(p, Vector3(0, 2.4, 0), n, c, 0.09, 1.5, 0.6, 1.2)
func dust(p: Vector3) -> void: for i in 6: puff(p + Vector3(0, 0.1, 0), Vector3(r(2.6), 0.5, r(2.6)), Color("#e9dcc4"), 0.22, 0.5, 0.1)
func loaded(_p: Vector3) -> void: pass                          # the hand lets go; what one sees comes .16 s later, when the door shuts: clunk()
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
			if a[0] == "egg": bits(p, Vector3(0, 2.5, 0), 9, Color("#fff6e0"), 0.13, 2.4, 0.8, 1.2); mark(p, "splash", 0.6, Color("#ffd24a"), 2.5); game.sound.play("splat", p)
			else: bits(p, Vector3(0, 3.0, 0), 8, Color("#b98a4e"), 0.16, 2.6, 0.9, 1.2); game.sound.play("stab", p); game.train.hit(p)
		"bolt":
			var l := []; for i in range(0, a.size() - 2, 3): l.append(Vector3(a[i], a[i + 1], a[i + 2]))
			if l.size() < 2: return
			for q: Vector3 in l.slice(1): star(q, 1.5, Color("#ffec5a"))
			bolts.append([l, 0.0]); game.sound.play("zap", l[0])
		"burst":
			var p := Vector3(a[0], a[1] + 0.6, a[2]); flash(p, Color("#ffd0e0"), float(a[3]), 0.25, 1, 1.8); star(p, float(a[3]) * 0.8, Color("#ff9ab8")); _pins.append([p, pic.t if pic else 0.0, float(a[3]) * 1.1, randf() * 99.0]); game.sound.play("burst", p)
		"lit": var p := Vector3(a[0], 1.4, a[1]); flash(p, Color("#ffa04a"), 1.4, 0.2, 0, 2.5); game.sound.play("whoosh", p)
		"zap":
			var f: Object = game.foes.get_(int(a[0])); var p := Vector3(a[1], a[2] + 0.7, a[3]); spark(p); game.sound.play("zap", p); if f: bolts.append([[f.p, p], 0.0])
		"bell":
			var f: Object = game.foes.get_(int(a[0])); if f: flash(f.p + Vector3(0, 1.4, 0), Color("#ffe066"), 6.0, 0.6, 1, 1.4); game.sound.play("bell", f.p)
		"steal": word("-%d" % int(a[1]), Vector3(game.deck.tail(), 2.2, 0), Color("#ff9a7a"), 17); game.sound.play("steal", Vector3(game.deck.tail(), 1.2, 0))
		"spare":
			var at: Vector3 = game.deck.mounts.l2.p + Vector3(0, 0.9, 0); var d := (Vector3(a[1], 1.2, a[2]) - at).normalized(); game.train.spare_kick = 1.0; flash(at + d * 0.9, Color("#ffe9a0"), 0.7, 0.08, 4, 2.6); streak(at + d, d * 34.0, Color("#ffe6a8"), 0.34, 0.16, 0.0); game.sound.play("pop", at)
			var f: Object = game.foes.get_(int(a[0])); if f: game.foes.hit_look(f, 0.5, d); bits(f.at() + Vector3(0, 0.6, 0), d * 2.0, 2, Color("#ffe6a8"), 0.1)
		"dropped": _late.append([0.42, _dropped.bind(Vector3(a[0] - 5.0, 1.2, 0))]); game.sound.play("clank", Vector3(a[0] + 3.0, 1.2, 0))      # it rolls away first (train.gd _gone)
		"boiler":
			var p := Vector3(4.4, 2.6, 0); boom(p, 1.8, Color("#f4ecff")); game.eye.shake = 1.1; game.sound.play("bigboom", p)
			for i in 16: puff(p + Vector3(r(1.5), 0, r(0.5)), Vector3(r(4), 3 + randf() * 3, r(4)), Color("#ffffff"), 0.8, 1.1, 0.5)
		"coins": if Vector3(a[1], a[2], a[3]) == Vector3.ZERO: word("+%d" % int(a[0]), game.me.p + Vector3(0, 2.0, 0), Color("#ffd35a"), 19)
		"had": var p := Vector3(a[2], 2.0, a[3]); pop(p, Color("#ffe08a"), 14); flash(p, Color("#ffe08a"), 2.0, 0.3, 1, 1.6); game.sound.play("got", p)
		"gift": game.sound.play("got")
func _dropped(p: Vector3) -> void:
	boom(p, 3.2); boom(p + Vector3(1.8, 0.8, 0.5), 1.6); flash(p, Color("#ffe0a0"), 9.0, 0.5, 1, 2.0); bits(p, Vector3(-5, 7, 0), 34, Color("#e5a258"), 0.42, 7.0, 2.0); bits(p, Vector3(-3, 8, 0), 12, Color("#e5402c"), 0.36, 6.0, 2.0); mark(p, "burn", 3.0, Color.WHITE, 2.0); game.eye.shake = 1.2; game.sound.play("bigboom", p)
	for i in 10: puff(p + Vector3(r(2), r(1), r(1)), Vector3(r(5), randf() * 5, r(5)), Color("#ffe3b8"), 0.9, 1.1, 0.8)
func tick(dt: float) -> void:
	for i in range(shown.size() - 1, -1, -1): shown[i][2] += dt; if shown[i][2] > 0.9: shown.remove_at(i)
	for i in range(bolts.size() - 1, -1, -1): bolts[i][1] += dt; if bolts[i][1] > 0.26: bolts.remove_at(i)
	for i in range(_late.size() - 1, -1, -1): _late[i][0] -= dt; if _late[i][0] <= 0.0: var c: Callable = _late[i][1]; _late.remove_at(i); c.call()
	if pic == null: _coins.clear(); return
	var home: Vector3 = game.me.p + Vector3(0, 1.0, 0)
	for i in range(_coins.size() - 1, -1, -1):
		var c: Array = _coins[i]; c[2] += dt
		if c[2] < 0.5: c[1].y -= 14.0 * dt; c[0] += c[1] * dt; c[0].y = maxf(c[0].y, 0.15)
		else:
			var d: Vector3 = home - c[0]; c[0] += d.normalized() * minf(d.length(), (8.0 + 40.0 * (c[2] - 0.5)) * dt)
			if d.length() < 0.35: _coins.remove_at(i); game.sound.play("coin", home); flash(home, Color("#ffe08a"), 0.5, 0.12); continue
		pic.draw(_m("coin"), Transform3D(Basis(Vector3.UP, c[2] * 9.0 + i) * Basis(Vector3.RIGHT, 1.2) * Basis.from_scale(Vector3.ONE * 0.46), c[0]))
	for b: Array in bolts: for i in b[0].size() - 1: _zig(b[0][i], b[0][i + 1], i + floorf(pic.t * 12.0) * 3.0)
	for m: Array in game.foes.marks():                           # where something is about to hit: it is red, it turns, it fills up
		var p: Vector3 = m[0]; p.y = 1.235 if absf(p.z) < 2.0 or game.deck.platform else -0.18; var k: float = m[2]; var c := Color(1.0, 0.20, 0.12) if m[3] == 0 else Color(0.4, 1.0, 0.5); var beat := 1.2 + 0.10 * k * sin(pic.t * (9.0 + 14.0 * k)); var x := Basis(Vector3.UP, pic.t * (1.0 + 2.0 * k)) * Basis.from_scale(Vector3(m[1], 1, m[1]) * beat)
		pic.draw(_m("danger"), Transform3D(x, p), c.lerp(Color(1.0, 0.85, 0.4), 0.5 + 0.5 * sin(pic.t * 30.0) if k > 0.7 else 0.0), Color.BLACK, false); pic.draw(_m("danger_in"), Transform3D(Basis.from_scale(Vector3(m[1] * k, 1, m[1] * k) * 0.78), p - Vector3(0, 0.008, 0)), c * 0.80, Color.BLACK, false)
	_lying(dt)
	for i in range(_swipes.size() - 1, -1, -1):                  # the shovel's trail: three drawings, then gone
		var q: Array = _swipes[i]; q[2] += dt; if q[2] > 0.26: _swipes.remove_at(i); continue
		if q[2] > 0.09: pic.draw(Mesh_.get_("fx/mesh/swoosh"), Transform3D(Basis(Vector3.UP, float(q[1]) + 0.35 - 0.5 * floorf(q[2] * 12.0) / 3.0) * Basis(Vector3.RIGHT, PI * 0.5) * Basis.from_scale(Vector3(1, 1, -1) * q[3] * 1.45), q[0] + Vector3(0, 0.95, 0)), Color.WHITE, Color.BLACK, false)
	for i in range(_stars.size() - 1, -1, -1):
		var q: Array = _stars[i]; var n := int((pic.t - q[2]) * 12.0 + 0.01); if n > 3: _stars.remove_at(i); continue
		if n < 3: pic.draw(_m("bang%d" % n if q[4] == null else "bang_w%d" % (n % 2)), pic.bill(q[0], q[1] * [1.0, 1.28, 0.8][n], q[3] + n * 0.6, 1.2), Color.WHITE if q[4] == null else q[4], Color.BLACK, false)
		if n < 3 and q[4] != null: pic.draw(_m("bang_c"), pic.bill(q[0], q[1] * [1.0, 1.15, 0.6][n], q[3] * 2.0 + n, 1.25), Color.WHITE, Color.BLACK, false)
		if q[1] > 0.9: pic.draw(Mesh_.get_("fx/mesh/force"), pic.bill(q[0], q[1] * [1.1, 1.35, 1.6, 1.75][n], q[3] + n * 0.3, 1.0), Color.WHITE, Color.BLACK, false)
	_aim(); _fires(dt); _places()
func _zig(a: Vector3, b: Vector3, seed_: float) -> void:          # lightning: bent pieces end to end, new ones 12 times a second, a little branch
	var n := clampi(roundi(a.distance_to(b) / 1.1), 2, 7); var o := a; for k in n:
		var q := a.lerp(b, float(k + 1) / n); if k < n - 1: q += Vector3(_rnd(seed_ + k) - 0.5, _rnd(seed_ + k + 31.0) - 0.5, _rnd(seed_ + k + 57.0) - 0.5) * 0.9
		pic.draw(_m("bolt"), pic.wedge(o, q - o, o.distance_to(q) * 1.04, 0.78 - 0.2 * k / n), Color.WHITE, Color.BLACK, false); if k == 1: var e := q + Vector3(_rnd(seed_ + 7.0) - 0.5, _rnd(seed_ + 9.0) - 0.3, 0.2) * 1.8; pic.draw(_m("bolt"), pic.wedge(q, e - q, q.distance_to(e), 0.36), Color.WHITE, Color.BLACK, false)
		o = q
func _lying(dt: float) -> void:
	for i in range(_marks.size() - 1, -1, -1):
		var q: Array = _marks[i]; var a: float = pic.t - q[4]; if a > q[5]: _marks.remove_at(i); continue
		if q[1].y < 0.5: q[1].x -= game.speed * dt
		var s: float = q[2] * minf(1.0, 0.5 + a * 9.0) * (1.0 - smoothstep(0.7, 1.0, a / q[5])); pic.draw(_m(q[0]), Transform3D(Basis(Vector3.UP, q[3]) * Basis.from_scale(Vector3(s, 1, s)), q[1] + Vector3(0, 0.003 * i, 0)), q[6], Color.BLACK, false)
	for i in range(_pins.size() - 1, -1, -1):
		var q: Array = _pins[i]; var a: float = (pic.t - q[1]) / 0.34; if a > 1.0: _pins.remove_at(i); continue
		var e: float = 1.0 - (1.0 - a) * (1.0 - a); for k in 14: var h: float = k * 2.4 + q[3]; var v := Vector3(cos(h), sin(k * 1.7) * 0.55, sin(h)); pic.draw(_m("pin"), pic.wedge(q[0] + v * (0.3 + q[2] * e), v, 0.95, 0.95), [Color("#ffd23e"), Color("#39c3c0"), Color("#fff2d0")][k % 3], Color.BLACK, false)
	for i in range(_cases.size() - 1, -1, -1):
		var q: Array = _cases[i]; q[2] += dt; if q[2] > 1.15: _cases.remove_at(i); continue
		q[1].y -= 17.0 * dt; q[0] += q[1] * dt; var floor_ := 1.34 if absf(q[0].z) < 2.0 else -0.1; if q[0].y < floor_: q[0].y = floor_; q[1].y = absf(q[1].y) * 0.42; q[1].x *= 0.8; q[1].z *= 0.8
		pic.draw(Mesh_.get_("train/mesh/shell"), Transform3D(Fig.R(q[2] * 700.0 * (1.0 - q[2] * 0.5), q[3] * 50.0, 30.0) * (0.44 * (1.0 - smoothstep(0.85, 1.15, q[2]))), q[0]), Color.WHITE, Color.BLACK, false)
func _aim() -> void:
	var me: RefCounted = game.me; if me.at < 0 or me.at >= game.S.guns.size() or game.S.guns[me.at][2].is_empty(): return
	var m: Array = me.mark(); var far: float = m[0].distance_to(m[1]); var d: Vector3 = (m[1] - m[0]) / far; var stop_ := far; var c: Color = me.ammo_colour(game.S.guns[me.at][2][0][0]); var hit_: Object = null; var y1 := 1.0; var wait: float = me.ready_in()
	for f: Object in game.foes.all:
		if f.dead: continue
		var to: Vector3 = f.at() - m[0]; var along := to.x * d.x + to.z * d.z; if along > 0.0 and along < stop_ and absf(to.x * d.z - to.z * d.x) < f.r() + 0.3: stop_ = along - f.r() * 0.5; hit_ = f; y1 = f.at().y + f.size * 0.45
	var step := 0.95; var n := int(stop_ / step) + 1; for i in n:
		var k := (i + fmod(pic.t * 2.6, 1.0)) * step; if k > stop_ or k < 0.25: continue
		var p: Vector3 = m[0] + d * k; p.y = lerpf(m[0].y, y1, k / stop_); var w: float = (0.34 - 0.12 * k / far) * (1.0 if wait <= 0.0 else 0.62); pic.draw(_m("dash"), pic.wedge(p, d, 0.52 * (1.0 if wait <= 0.0 else 0.6), w), c.lerp(Color.WHITE, 0.55) if wait <= 0.0 else Color("#b9a8c8"), Color.BLACK, false)
	if hit_: var p: Vector3 = hit_.at(); p.y = -0.17; var s: float = (hit_.r() + 0.55) * (1.0 + 0.06 * sin(pic.t * 9.0)) + 0.25 * wait; pic.draw(_m("meant"), Transform3D(Basis(Vector3.UP, pic.t * 0.8) * Basis.from_scale(Vector3(s, 1, s)), p), Color("#fff2b8") if wait <= 0.0 else Color("#b9a8c8"), Color.BLACK, false)
func _flame(p: Vector3, s: float, seed_: float) -> void:         # fire that stays: three lumps and a whiff of dark smoke, a new shape 12 times a second
	for i in 3: var k: float = pic.t * 2.4 + i * 0.33 + seed_; var a := fposmod(floorf(k * 5.0) / 5.0, 1.0); pic.air(p + Vector3(sin(seed_ * 9.0 + i * 2.1) * 0.22 * s, 0.25 * s + a * 0.9 * s, 0.1 * i), s * (0.85 - 0.45 * a), pic.FIRE, Color("#ffb05a"), _rnd(floorf(k) + i * 7.0 + seed_), a * 0.5, a * 2.0 + i)
	var a: float = fposmod(pic.t * 1.1 + seed_, 1.0); pic.air(p + Vector3(-a * 0.8, (1.1 + 1.2 * a) * s, 0), s * (0.5 + 0.5 * a), pic.SMOKE, Color("#7a5a78"), seed_, 0.2 + 0.8 * a, seed_ * 6.0)
func _fires(_dt: float) -> void:                                 # what shines: [place, reach, colour]; at most four, so the strongest first
	var l := [[Vector3(2.15, 1.95, 0.9), 2.4 + 1.2 * game.train._heat + maxf(pic.night, game.land.tunnel), Color(1.0, 0.52, 0.16)]]; var dark: float = maxf(pic.night, game.land.tunnel); var lamps: Array = game.land.lamps if "lamps" in game.land else []
	for i in range(_light.size() - 1, -1, -1):
		var q: Array = _light[i]; var k: float = 1.0 - (pic.t - q[2]) / q[3]; if k <= 0.0: _light.remove_at(i)
		elif l.size() < 2: l.append([q[0] + Vector3(0, 0.3, 0), q[1] * sqrt(k) * (1.0 + 0.6 * dark), Color(1.0, 0.86, 0.46)])
	for f: Array in game.S.fires: var p := Vector3(f[1], 1.2, f[2]); _flame(p, 1.45, _rnd(f[0])); l.append([p + Vector3(0, 0.6, 0), 3.4, Color(1.0, 0.62, 0.22)])
	for f: Object in game.foes.all: if f.has("burning") and not f.dead: _flame(f.at() + Vector3(0, f.size * 0.25, 0.2), f.size * 0.6, _rnd(f.size + f.get_instance_id() % 97))
	for q: Array in lamps: if l.size() < 4: l.append(q)
	if dark > 0.05 and lamps.is_empty(): l.append([Vector3(game.deck.nose() + 1.5, 1.6, 1.2), 6.0 * dark, Color(1.0, 0.80, 0.38)]); l.append([Vector3(-4.0, 2.2, 1.2), 5.4 * dark, Color(1.0, 0.74, 0.36)])
	pic.fires(l)
func _places() -> void:                                          # a soft ring under what the big button means now
	var t: Dictionary = game.me.target; if game.state != "play" or t.is_empty() or game.me.at >= 0 or game.me._hold > 0.0: return
	var p: Vector3 = t.p; p.y = 1.235; var s := 0.62 + 0.05 * sin(pic.t * 6.0); pic.draw(_m("meant"), Transform3D(Basis(Vector3.UP, PI / 4) * Basis.from_scale(Vector3(s, 1, s)), p), Color("#ffe066"), Color.BLACK, false)
func _rnd(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
