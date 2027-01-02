extends RefCounted
## The Gulp: weather with an appetite and one good tooth. It stands behind the last wagon, nearer the fewer stops it is behind (S.run[3]); when the train is lost it closes over the whole picture and lets go again in the depot; in its belly (the fight in_the_gulp) it is on every side. And the storm it brings: rain, gusts, lightning.
##   setup(game)   begin()   tick(dt)      storm 0..1   shut 0..1 how far it has closed over us (fully shut the land may change its place)
const Mesh_ := preload("res://core/mesh.gd")
var game: Node
var pic: Node
var storm := 0.0
var shut := 0.0
var flash := 0.0
var white := false                                               # a run that was won ends in her own steam, not in the Gulp
var _buf := PackedFloat32Array()
var _t := -1.0
var _off := 8.0
var _next := 3.0
var _bite := 0.0
var _rng := RandomNumberGenerator.new()
func setup(g: Node) -> void: game = g; pic = g.pic
func begin() -> void: for n: String in ["tooth", "gulpeye", "bolt"]: Mesh_.get_("land/mesh/" + n)
static func rnd(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
func _puff(p: Vector3, s: float, c: Color, seed_: float, turn: float, age := 0.0) -> void: _buf.append_array(PackedFloat32Array([s, 0, 0, p.x, 0, s, 0, p.y, 0, 0, s, p.z, c.r, c.g, c.b, 1.0, pic.STORM, seed_, age, turn]))
func inside() -> bool: var S: RefCounted = game.S; return S.fight.size() > 0 and S.phase == "fight" and game.data.id("fights", S.fight[0]) == "in_the_gulp"
func tick(dt: float) -> void:
	var S: RefCounted = game.S; var home: bool = S.phase == "home" or game.state != "play"; var gap := 3.0; if S.run and S.run.size() > 3: gap = clampf(float(game.host.column()) - float(S.run[3]), 0.0, 4.0)
	var won: bool = S.phase == "won" and S.t > 5.4; if won or S.phase == "over": white = won
	shut = move_toward(shut, 1.0 if won or S.phase == "over" else 0.0, dt / (2.4 if S.phase == "over" else 1.1)); _off = lerpf(_off, 30.0 if home or S.phase == "stop" and gap > 1.0 else -0.9 if inside() else 0.3 + 2.8 * maxf(gap - 1.0, -0.4), 1.0 - exp(-dt * 0.8)); _bite = maxf(0.0, _bite - dt)
	_storm(dt); var t: float = floorf(pic.t * 12.0) / 12.0
	if _off > 20.0 and shut <= 0.0: _t = -1.0; return
	var x: float = minf(game.deck.tail() - 13.0, -20.3) - _off; if t != _t: _t = t; _make(x, t)
	pic.airs(_buf); if _off > 9.0: return
	_next -= dt; if _next < 0.0: _next = _rng.randf_range(5.0, 9.0); _bite = 0.7      # now and then it snaps at the last wagon; nobody is hurt, everybody looks round
	var j := sin(clampf(_bite / 0.7, 0.0, 1.0) * PI); var q := Vector3(x + 7.9 + j * 1.6, 4.5 - j * 1.1 + 0.12 * sin(t * 1.7), 1.6); pic.draw(Mesh_.get_("land/mesh/tooth"), Transform3D(Basis.from_euler(Vector3(0.1, 0.2, -0.20 + 0.3 * j)) * Basis.from_scale(Vector3.ONE * 0.62), q), Color.WHITE.lerp(Color("#c8d0ff"), pic.night))
	var bl := 0.1 if fposmod(pic.t, 4.3) < 0.14 else 1.0; pic.draw(Mesh_.get_("land/mesh/gulpeye"), Transform3D(Basis(Vector3.UP, 0.25 + 0.2 * sin(pic.t * 0.6)) * Basis.from_scale(Vector3(1.0, bl, 1.0) * 1.05), Vector3(x + 6.4 + j, 4.3 + 0.1 * sin(t * 2.0), 4.6)), Color.WHITE)
func _make(x: float, t: float) -> void:                          # anew 12 times a second: a mouth seen from the side, lips of cloud round a dark throat
	_buf.clear(); var g: Color = pic.gulp; var to := Color("#a04c86").lerp(Color("#5a58a8"), pic.night); var j := sin(clampf(_bite / 0.7, 0.0, 1.0) * PI)
	for i in 9: var a := 1.3 - i * 0.33; _puff(Vector3(x - 2.5, 1.0 - 5.0 * cos(a + 0.5), 5.0 * sin(a)), 7.0, g.darkened(0.45), rnd(i + 260), i)
	for i in 26: var a := 1.62 - i * 0.125 + 0.03 * sin(t * 2.0 + i); var r := 7.6 - j * 1.4 + 1.5 * rnd(i + 200); var c := g.lerp(to, 0.10 + 0.55 * rnd(i + 230)); _puff(Vector3(x + r * sin(a + 0.55) * 0.98 - 1.0 * (i % 3) + j * 1.5, 1.0 + 2.6 * rnd(i + 220) + 0.2 * sin(t * 3.0 + i), 1.0 - r * cos(a + 0.55) * 1.2), 3.6 + 2.6 * rnd(i + 210), c, rnd(i + 240), a)
	if inside(): for i in 17: var c := g.lerp(to, 0.15 + 0.5 * rnd(i + 330)); _puff(Vector3(-34.0 + fposmod(i * 4.3 + t * 0.9, 73.0), 1.6 + 1.8 * rnd(i + 320) + 0.3 * sin(t * 1.3 + i), -15.5 - 2.0 * rnd(i + 340)), 7.0 + 3.5 * rnd(i + 310), c, rnd(i + 340), i * 0.4)
	if shut > 0.0:                                               # it closes: from the left and from both lips, big lumps near the eye
		var k := smoothstep(0.0, 1.0, shut); var f: Vector3 = pic.focus
		for i in 40: var u := (i % 10) / 9.0; var v := (i / 10) / 3.0; var w := clampf(k * 1.9 - u * 0.9, 0.0, 1.0); var c := Color(pic.smoke).lightened(0.5 - 0.3 * rnd(i + 430)) if white else g.lerp(to, 0.05 + 0.6 * rnd(i + 430)); var y := (v - 0.5) * 2.0; _puff(f + pic.cam.basis * Vector3(lerpf(-22.0, -11.5 + u * 23.0, w), y * lerpf(9.5, 4.6, w) + 0.3 * sin(t * 2.0 + i), 3.0 + 1.2 * rnd(i + 420) - (1.6 if i % 2 else 0.0)), (5.6 + 1.6 * rnd(i + 410)) * w + 0.01, c, rnd(i + 440), i + 0.15 * t)
func _storm(dt: float) -> void:
	flash = maxf(0.0, flash - dt); if storm < 0.05 or game.land.tunnel > 0.6: return
	var t: float = pic.t; var n := roundi(34 * storm); var c := Color("#dfeaff").lerp(Color("#a9c4f0"), pic.night); var w: float = 2.6 + 0.16 * game.speed
	for i in n: var k := t * (1.5 + 0.5 * rnd(i)) + rnd(i + 50); var a := fposmod(k, 1.0); var s := floorf(k) * 7.0 + i; var f: Vector3 = pic.focus; pic.dab(Vector3(f.x - 16.0 + 36.0 * rnd(s) - a * w * 2.0, 9.0 - 11.0 * a, f.z - 7.0 + 15.0 * rnd(s + 3.0)), Vector3(-w * 0.35, -1.5, 0), 0.06, c, rnd(s), pic.STREAK)
	if storm < 0.55: return
	_next_bolt -= dt; if _next_bolt < 0.0: _next_bolt = _rng.randf_range(3.5, 9.0); flash = 0.34; _bx = _rng.randf_range(-16.0, 18.0)
	if flash > 0.14: pic.draw(Mesh_.get_("land/mesh/bolt"), Transform3D(Basis.from_scale(Vector3(1.0 if _bx > 0.0 else -1.0, 1, 1) * 1.1) if _bx > 0.0 else Basis(Vector3.UP, PI).scaled(Vector3(1, 1, -1)), Vector3(pic.focus.x + _bx, 13.0, -23.0)), Color.WHITE, Color(0, 0, 0, 0), false)
var _next_bolt := 4.0
var _bx := 0.0
## how much brighter everything is just now: two beats, as real ones do
func beat() -> float: return 0.0 if flash <= 0.0 else 1.0 if flash > 0.26 else 0.25 if flash > 0.20 else 0.8 if flash > 0.14 else flash * 3.0
