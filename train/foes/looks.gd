extends RefCounted
## How a foe looks and moves: the nine of foes/make/foes.py, each with one pose per act; Aunt Thresher is in foes/boss_look.gd, what is left of somebody in foes/ends.gd.
##   setup(game)   prepare()   foe(f, speed, dt) draws one   throw_(throw) a fork, an egg, straw on its way   colours(no) -> ["#..", ...] of the pieces it falls into   end(f, dir, how) it falls apart from now on   tick(dt) what lies about
## What f tells: f.at() place, f.act, f.t, f.aim, f.size, f.side, f.flash 1 = just hit, f.sq squash (+ flat), f.run a clock that runs with its pace, f.has("burning" ...), f.shut(), f.hp / f.life, f.gold, f.took. The ground is y = 0 for the rules and drawn at -.22 (GROUND), the deck 1.2. Meshes are in metres, look along +z, their left is +x.
## A sign ("wind") is told by the whole body: in the first third the foe goes into its strongest pose, holds it, trembles more and more, and turns red in beats. w is 0..1 of the sign, u how far into the pose.
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const Ends := preload("res://foes/ends.gd")
const BossLook := preload("res://foes/boss_look.gd")
const GROUND := -0.22
const AWAY := Vector3(0, -60, 0)
const C := {"bumpkin": ["#ff8a2b", "#ffd24a", "#5f9b3c"], "burr": ["#a6d034", "#6f9a24", "#d44c8a"], "stilter": ["#3f74c9", "#f3cd5c", "#b9743c"], "pufferhen": ["#fff2dc", "#f0503c", "#ffa726"], "lightfinger": ["#a9683a", "#2f4a86", "#c07a45"], "gatecrasher": ["#fff0d6", "#84492f", "#e0322a"], "bale": ["#ecc050", "#c8902c", "#f6d478"], "bellwether": ["#fff6e6", "#cf3d78", "#ffcf4a"], "wirewalker": ["#f2fbf6", "#8fe6ee", "#3a4a78"], "aunt_thresher": ["#c43a2a", "#e0b84a", "#5a5660"], "signal": ["#d8382e", "#f2efe4", "#33405c"]}
const SIZE := {"stilter": 0.86, "bellwether": 0.98, "lightfinger": 1.05, "wirewalker": 1.05, "burr": 1.05}      # how much larger than its mesh one is drawn
const MORE := ["burst", "prickles", "planks", "wisps", "fork", "egg"]
var game: Node
var pic: Node
var boss: RefCounted
var ends: RefCounted
var _ends: Array:
	get: return ends.all
func setup(g: Node) -> void: game = g; pic = g.pic; boss = BossLook.new(); boss.setup(self); ends = Ends.new(); ends.setup(self)
func _kind(no: int) -> String: return "signal" if no == 99 else game.data.id("bosses", no - 100) if no >= 100 else game.data.id("foes", no)
func colours(no: int) -> Array: return C.get(_kind(no), ["#c0a080"])
func mesh(k: String, far := false) -> ArrayMesh: return Mesh_.get_("foes/mesh/" + k + ("_low" if k in C and (pic.tier == 2 or far and _crowd > 4) else ""))      # in a crowd the far ones are made of less
var _crowd := 0
func prepare() -> bool:
	if pic == null: return true
	for k: String in C: if k not in ["signal", "aunt_thresher"]: Mesh_.get_("foes/mesh/" + k); Mesh_.get_("foes/mesh/" + k + "_low")
	for k: String in MORE: Mesh_.get_("foes/mesh/" + k)
	_signal(); _bar(); _ice(); _line(); _jam(); _hook(); boss.prepare(); return true
func _signal() -> ArrayMesh: return Mesh_.get_("land/mesh/signal")       # LAND made it, foot on the ground, looks along +z
func _bar() -> ArrayMesh: return Mesh_.of("foe_bar", [["box", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"code": 4, "ink": 0}]])
func _line() -> ArrayMesh: return Mesh_.of("foe_line", [["box", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"code": 4, "ink": 0}]])
func _jam() -> ArrayMesh: return Mesh_.of("foe_jam", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(2.0, 0.14, 2.0), "d8325c"], ["ball", Vector3(0.7, 0.02, 0.5), Vector3.ZERO, Vector3(0.7, 0.18, 0.6), "ff6a8a", {"ink": 0}]])
func _hook() -> ArrayMesh: return Mesh_.of("foe_hook", [["ball", Vector3.ZERO, Vector3.ZERO, 0.2, "f04030"], ["ball", Vector3(0, -0.12, 0), Vector3.ZERO, Vector3(0.12, 0.16, 0.12), "fff6e0"]])
func _ice() -> ArrayMesh:
	var l := []; for i in 7: var a := i * 0.9; l.append(["cone", Vector3(cos(a) * 0.5, 0, sin(a) * 0.5), Vector3(sin(a) * 24.0, 0, -cos(a) * 24.0), Vector3(0.34, 0.55 + 0.35 * fposmod(i * 0.62, 1.0), 0.34), "c9f1ff" if i % 2 else "8fd4ff", {"code": 4}])
	return Mesh_.of("foe_ice", l)
## a straight thing between two places: a wire, a fishing line
func line(a: Vector3, b: Vector3, w: float, c: Color) -> void: var d := b - a; if d.length() > 0.01: pic.draw(_line(), Transform3D(Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.RIGHT) * Basis.from_scale(Vector3(w, w, d.length())), (a + b) * 0.5), c, Color.BLACK, false)
## a crooked spark between two places, a new one 12 times a second
func zap(a: Vector3, b: Vector3, w: float, c: Color, wild := 0.35) -> void:
	var n := maxi(2, roundi(a.distance_to(b) * 0.9)); var q := a; var k := floorf(pic.t * 12.0)
	for i in range(1, n + 1):
		var e := a.lerp(b, float(i) / n); if i < n: e += Vector3(_r(k + i * 3.1) - 0.5, _r(k + i * 5.3) - 0.5, _r(k + i * 7.7) - 0.5) * wild * 2.0
		line(q, e, w, c); q = e
static func _r(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
# ------------------------------------------------------------------ one foe
class Own:                                                      # what the eyes keep of one foe
	var fig := Fig.new(0.22, 0.5, 0.9)
	var act := ""
	var before := ""                                            # the act before this one
	var since := 9.0                                            # seconds in this act, for the eyes
	var from: Array[Transform3D] = []                           # the pose it goes over from
	var puffs := 0                                              # how many of the little clouds of this act have been blown
	var root := Transform3D()
	var turn := INF
	var up := 0.0                                               # a hop of the whole foe
var _own := {}
func own(f: Object) -> Own:
	var id: int = f.get_instance_id()
	if not _own.has(id):
		_own[id] = Own.new(); if _own.size() > 60: for q: int in _own.keys(): if not is_instance_id_valid(q): _own.erase(q)
	return _own[id]
const TREMBLE := {"bumpkin": 1.0, "burr": 1.0, "gatecrasher": 0.7, "stilter": 0.3, "pufferhen": 0.8, "bellwether": 0.0, "wirewalker": 0.8, "lightfinger": 0.0, "bale": 0.0}
func foe(f: Object, _v: Vector3, dt: float) -> void:
	if pic == null: return
	if f.boss: boss.foe(f, dt); return
	var p: Vector3 = f.at(); if p.y < 0.3: p.y += GROUND
	if f.kind == "signal": pic.draw(_signal(), Transform3D(Basis(Vector3.BACK, 0.06 * sin(pic.t * 9.0)) * (1.0 + 0.06 * sin(pic.t * 9.0)), p), Color.WHITE, Color(0, maxf(f.flash, 0.3 if fmod(pic.t, 0.7) < 0.2 else 0.0), 0, 0)); return
	var s := own(f); var g := s.fig; var frozen: bool = f.has("frozen")
	var fresh := s.act == ""; if s.act != f.act: s.before = s.act; s.act = f.act; s.since = 0.0; s.puffs = 0; s.from = g.t.duplicate() if s.before else ([] as Array[Transform3D])
	s.since += dt; var w := clampf(f.t / maxf(float(f.def.get("sign", 1.2)), 0.1), 0.0, 1.0) if f.act == "wind" and f.kind != "bale" else 0.0; var u := 1.0 - pow(1.0 - minf(w * 3.0, 1.0), 3.0); var sq := clampf(f.sq, -0.4, 0.5); s.up = 0.0
	var want := _yaw(f); if s.turn == INF: s.turn = want
	if not frozen: s.turn = lerp_angle(s.turn, want, 1.0 - exp(-dt * 13.0)); f.turn = s.turn - PI / 2
	if not frozen or fresh: call("_" + f.kind, g, s, f, w, u, sq, dt)
	if f.act == "come": for q: Object in game.foes.all: if q.boss and q != f: s.up += 2.9 * sqrt(maxf(1.0 - Vector2(q.p.x - p.x, q.p.z - p.z).length() / 4.5, 0.0))      # out of the hopper of Aunt Thresher in an arc
	if s.since < 0.11 and s.from: var k := smoothstep(0.0, 0.11, s.since); for i in 16: var a := s.from[i]; var b := g.t[i]; if a.origin.y > -30.0 and b.origin.y > -30.0: g.bone(i, Transform3D(Basis(a.basis.x.lerp(b.basis.x, k), a.basis.y.lerp(b.basis.y, k), a.basis.z.lerp(b.basis.z, k)), a.origin.lerp(b.origin, k)))
	var size: float = float(SIZE.get(f.kind, 1.0)) * f.size / float(f.def.size) * far_(f); var shake := w * w * 0.05 * float(TREMBLE.get(f.kind, 0.0)); var x := Transform3D(Basis(Vector3.UP, s.turn).scaled(Vector3.ONE * size), p + Vector3(shake * sin(f.t * 71.0), s.up + shake * 0.5 * sin(f.t * 89.0), shake * sin(f.t * 83.0))); s.root = x
	pic.figure(mesh(f.kind, f.p.z < -2.5), g, x, tint(f), Color(0.0, maxf(f.flash, 0.0), 0.55 if f.has("burning") else -0.55 if frozen else red(f, w), 0.0))
	_around(f, s, x, size)
## bigger on the far side, where one sees them less well (PLAN 4); foes.gd r() counts it in
static func far_(f: Object) -> float: return 1.15 if f.side == -1 and not f.aboard() else 1.0
func tint(f: Object) -> Color:
	var c := Color(1.12, 0.84, 0.30) if f.gold else Color.WHITE
	if f.has("chilled"): c = c * Color(0.62, 0.86, 1.25)
	if f.has("sticky"): c = c * Color(1.1, 0.62, 0.80)
	return c
static func red(f: Object, w: float) -> float: return 0.0 if w <= 0.0 or float(f.def.get("harm", 0.0)) <= 0.0 else (0.15 + 0.75 * w) * (0.5 + 0.5 * sin(f.t * (14.0 + 16.0 * w)))      # a sign of danger is red, and it moves: hot paint in beats, quicker and quicker
func _around(f: Object, s: Own, x: Transform3D, size: float) -> void:      # what one sees of its state, and how much of it is left
	var p := x.origin; var tall: float = {"stilter": 4.3, "gatecrasher": 2.3, "bale": 2.9, "pufferhen": 1.75, "bellwether": 2.5, "lightfinger": 2.0, "wirewalker": 2.0, "burr": 1.2}.get(f.kind, 2.0) * size
	if f.has("frozen"): pic.draw(_ice(), Transform3D(Basis(Vector3.UP, 1.0).scaled(Vector3(1, 1, 1) * maxf(f.r(), 0.6) * 1.35), p), Color.WHITE, Color.BLACK)
	if f.has("sticky") and p.y < 1.5: pic.draw(_jam(), Transform3D(Basis.from_scale(Vector3.ONE * maxf(f.r(), 0.5)), p + Vector3(0, 0.04, 0)), Color.WHITE, Color.BLACK, false)
	if f.has("driven"): for i in 3: var a: float = pic.t * 9.0 + i * TAU / 3.0; pic.air(p + Vector3(cos(a) * 0.5, tall + 0.1, sin(a) * 0.3), 0.34, pic.STAR, Color.WHITE, i * 0.3, 0.0, a)
	if f.hp < f.life and f.life > 24.0 and f.kind != "bale":       # a small bar over it
		var q := p + Vector3(0, tall + 0.25, 0); var l := 1.0; var h := clampf((f.hp - f.soft) / f.life, 0.0, 1.0); pic.draw(_bar(), Transform3D(Basis.from_scale(Vector3(l + 0.12, 0.22, 0.05)), q), Color("#1d0f2b"), Color.BLACK, false); pic.draw(_bar(), Transform3D(Basis.from_scale(Vector3(l * h, 0.12, 0.07)), q + Vector3(-l * (1.0 - h) * 0.5, 0, 0.03)), Color(1.0, 0.36, 0.22), Color.BLACK, false)
func _yaw(f: Object) -> float:                                   # where it looks: 0 towards us, PI/2 along the train
	var in_: float = -f.side if absi(f.side) == 1 else 0.0; var near: bool = f.side == 1
	if f.kind == "bale": return 0.0
	if f.kind == "gatecrasher": return (2.35 if near else 0.55) if f.act in ["run", "come", "back", "open"] else (2.5 if near and f.act == "wind" else PI if near else 0.5 if f.act == "wind" else 0.0)      # his gate is always between him and the guns
	if f.side == 0 and not f.aboard(): return PI / 2
	match f.act:
		"run", "come", "back", "leave": return 0.75 if near or f.side == 3 or f.def.get("lane", "") == "wire" else 0.45      # beside us they look out of the picture, so that one sees their faces
		"aboard", "gnaw", "stun": var d: Vector3 = f.aim - f.p; return atan2(d.x, d.z) if f.act == "aboard" and d.length() > 0.25 else (own(f).turn if own(f).turn != INF else 0.0)
		"wind": return 1.9 if near and f.def.get("how", "") in ["ram", "gnaw"] else 2.1 if near and f.def.get("how", "") == "fork" else 0.75 if near or f.side == 3 else 0.0
	return (PI * 0.94 if in_ < 0.0 else 0.0) if absi(f.side) == 1 else PI / 2
# ------------------------------------------------------------------ little helpers of the poses
func _leg(g: Fig, hip: Transform3D, foot: int, knee: int, hipb: int, at: Vector3, out: Vector3, l: float, fo: Vector3, pitch: float, dir := Vector3(0, 0.2, 1)) -> void: g.bone(hipb, Transform3D(hip.basis, hip * at)); g.bone(foot, Transform3D(Fig.R(pitch, 0, 0), fo)); g.bend(knee, hipb, foot, l, dir + out)
func puff(f: Object, s: Own, at: Vector3, v: Vector3, size := 0.45, c := Color("#fff4e2")) -> void: if f: pic.born(s.root * at, s.root.basis.orthonormalized() * v, pic.SMOKE, size, 0.6, c, -0.6, 3.0, 0.4, randf() * 6.0, 0.05)
# ------------------------------------------------------------------ the nine. g bones, s what is kept, f the foe, w the sign 0..1, u how far into its pose, sq squash
## Bumpkin: 0 body 1 hat 2 3 feet 4 5 knees 6 7 hips 8 9 hands 10 11 elbows 12 red cheeks.   Sign: he stops, draws himself back on his heels, fists behind, cheeks blown up red, the hat stands off. Then head first.
func _bumpkin(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 1.3; var h := maxf(sin(ph), 0.0); var down := maxf(-sin(ph), 0.0); var lean := -6.0 + 14.0 * cos(ph); var roll := 7.0 * sin(ph * 0.5); var y := 1.0 + 0.50 * h - 0.14 * down; var tall := 1.0 + 0.14 * h - 0.18 * down - sq * 0.8; var ahead := 0.0; var step := 1.0; var hand := Vector3(0.90, 0.25 + 0.26 * sin(ph * 2.0), 0.20); var hop := 0.18 * h; var cheek := 0.01; var wide := 1.0
	match f.act:
		"wind": lean = -30.0 * u; y = 0.98 - 0.10 * u; tall = 1.0 + 0.10 * u - sq; roll = sin(f.t * 40.0) * 3.0 * w; ahead = -0.42 * u; step = 0.0; hand = Vector3(0.62, 0.30, -0.62 * u); cheek = 0.5 + 0.8 * w; wide = 1.0 + 0.10 * w; hop = 0.10 + 0.20 * w
		"blow": lean = 74.0; y = 0.95; tall = 1.25; ahead = 0.5; hand = Vector3(0.52, -0.1, -0.85); step = 0.5; hop = 0.5; cheek = 1.0
		"stun": lean = -16.0; roll = sin(f.t * 12.0) * 22.0; y = 0.80; step = 0.0; hop = 0.34; hand = Vector3(0.95, 0.10, 0.1)
	var b := Fig.R(lean, 0, roll) * Fig.sq(clampf(tall, 0.55, 1.5)) * wide; var o := Vector3(0, y, ahead); var x := Transform3D(b, o); g.bone(0, x); g.bone(1, x * Transform3D(Fig.R(-16.0 - 60.0 * hop, 0, 8), Vector3(0, 0.50 + hop, -0.10))); g.bone(12, x * Transform3D(Basis.from_scale(Vector3.ONE * cheek), Vector3(0, 0.02, 0.06 * cheek)))
	for i in 2:
		var d := 1.0 - 2.0 * i; var q := ph + i * 2.4; var fo := Vector3(0.28 * d, 0.10 + 0.62 * maxf(sin(q), 0.0) * step, -cos(q) * 0.62 * step + ahead * 0.3 - 0.05); if f.act == "blow": fo = Vector3(0.24 * d, 0.55 + 0.1 * d, -0.55)
		_leg(g, x, 2 + i, 4 + i, 6 + i, Vector3(0.24 * d, -0.40, 0), Vector3.ZERO, 0.86, fo, cos(q) * 38.0 * step - (40.0 if f.act == "blow" else 0.0)); g.bone(8 + i, Transform3D(b * Fig.R(0, 0, -50.0 * d), x * Vector3(hand.x * d, hand.y if i == 0 else hand.y + 0.1 * cos(ph), hand.z))); g.bend(10 + i, 0, 8 + i, 1.05, Vector3(0, -0.5, 0))
	if f.act == "wind" and w > 0.3 + 0.3 * s.puffs and s.puffs < 2: s.puffs += 1; for d: float in [-1.0, 1.0]: puff(f, s, Vector3(0.6 * d, 1.2, 0), Vector3(2.4 * d, 1.2, 0), 0.5)
## Burr: 0 ball 1 2 hands 3 4 feet 5 6 elbows 7 8 knees 9 teeth.   Sign: squats, rolls up, spins on the spot. Then it flies.
func _burr(g: Fig, _s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 1.5; var y := 0.56 + 0.30 * absf(sin(ph)); var b := Fig.R(-8.0, 0, 14.0 * sin(ph)) * Fig.sq(clampf(1.0 + 0.14 * absf(sin(ph)) - sq, 0.6, 1.4)); var hand := Vector3(0.62, 0.30 + 0.22 * sin(ph * 2.0), 0.16); var step := 0.26; var jaw := 0.02 * sin(ph * 2.0)
	match f.act:
		"wind": b = Fig.R(w * w * 1500.0, 0, 0) * Fig.sq(1.0 - 0.22 * u + 0.1 * w); y = 0.56 - 0.12 * u + 0.05 * absf(sin(f.t * 30.0)) * w; hand = Vector3(0.44, -0.30 * u, 0.25); step = 0.0
		"blow": b = Fig.R(30, 0, 0) * Fig.sq(1.25); hand = Vector3(0.4, 0.1, 0.5)
		"leap": b = Fig.R(f.t * 900.0, 0, 0) * Fig.sq(1.15); y = 0.55; hand = Vector3(0.66, 0.45, 0.0)
		"gnaw": var k := absf(sin(f.t * 15.0)); b = Fig.R(36.0 + 34.0 * k, 0, 0) * Fig.sq(1.05 - 0.1 * k); y = 0.50 + 0.14 * (1.0 - k); hand = Vector3(0.42, -0.30, 0.42); step = 0.0; jaw = -0.10 + 0.12 * k
		"stun": b = Fig.R(-20, 0, sin(f.t * 12.0) * 28.0) * Fig.sq(0.86); y = 0.44; hand = Vector3(0.66, 0.0, 0.1); step = 0.0
	var x := Transform3D(b, Vector3(0, y, 0)); g.bone(0, x); g.bone(9, x * Transform3D(Basis(), Vector3(0, jaw, 0.01))); var air: bool = f.act == "leap" or (f.act == "wind" and w > 0.35)
	for i in 2:
		var d := 1.0 - 2.0 * i; var q := ph + i * PI; g.bone(1 + i, Transform3D(b * Fig.R(0, 0, -30.0 * d), x * Vector3(hand.x * d, hand.y, hand.z))); g.bend(5 + i, 0, 1 + i, 0.72, b * Vector3(d, -0.4, 0.2)); g.bone(3 + i, Transform3D(b if air else Basis(), x * Vector3(0.30 * d, -0.42, 0.12) if air else Vector3(0.22 * d, 0.07 + maxf(sin(q), 0.0) * step, cos(q) * step))); g.bend(7 + i, 0, 3 + i, 0.62, Vector3(d, 0, 0.6))
## Stilter: 0 coat 1 head 2 3 stilts 4 5 hands 6 7 elbows 8 9 shoulders 10 fork 11 bucket 12 tail of the coat.   Sign: the arm with the fork goes far back, the other one points at you, the bucket hops. Then he throws with his whole body and reaches for the next.
func _stilter(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 0.62; var a := 17.0 * sin(ph); var y := 2.56 * cos(deg_to_rad(a)) + 0.12 * absf(cos(ph)); var lean := 8.0 + 3.0 * sin(ph * 2.0); var turn := 8.0 * sin(ph); var roll := 5.0 * sin(ph); var hl := Vector3(0.62, 0.15 + 0.12 * sin(ph * 2.0), 0.30); var hr := Vector3(-0.66, 0.05, 0.34); var fork := Transform3D(Fig.R(-64, 0, 14), Vector3(-0.66, 0.05, 0.34)); var has := true; var nod := -6.0; var hop := 0.03 * absf(sin(ph * 2.0))
	match f.act:
		"run": if s.before == "wind" and s.since < 1.3:            # thrown: down goes the arm, the whole scarecrow after it
			var k := smoothstep(0.0, 1.0, s.since / 0.09) * (1.0 - smoothstep(0.35, 0.75, s.since)); lean = lerpf(lean, 40.0, k); turn = lerpf(turn, 34.0, k); hr = hr.lerp(Vector3(-0.20, 0.10, 1.05), k); hl = hl.lerp(Vector3(0.50, 0.30, -0.60), k); hop += 0.30 * k; has = s.since > 1.0; if s.since > 0.75: var r := smoothstep(0.75, 1.0, s.since) * (1.0 - smoothstep(1.05, 1.3, s.since)); hr = hr.lerp(Vector3(-0.20, 0.95, -0.35), r)
			if has: fork.origin = hr
		"wind": a = 16.0 * u; y = 2.50; lean = -24.0 * u; turn = -40.0 * u; hr = Vector3(-0.66 - 0.16 * u, 0.5 + 0.86 * u, -0.34 * u) + Vector3(sin(f.t * 50.0), cos(f.t * 43.0), 0) * 0.02 * w; hl = Vector3(0.42, 0.28, 0.90 * u); fork = Transform3D(Fig.R(-4.0 + 10.0 * u, 34.0 * u, 0), hr); nod = 14.0 * u; hop = 0.05 + 0.10 * absf(sin(f.t * 16.0)) * w
		"stun": lean = -14.0; roll = sin(f.t * 9.0) * 16.0; hl = Vector3(0.95, 0.60 + 0.3 * sin(f.t * 22.0), 0); hr = Vector3(-0.95, 0.60 - 0.3 * sin(f.t * 22.0), 0); hop = 0.4; fork = Transform3D(Fig.R(-90, 0, 0), Vector3(-0.95, 0.6, 0.1)); a = 26.0 * sin(f.t * 9.0)
	var b := Fig.R(lean, turn, roll) * Fig.sq(clampf(1.0 - sq, 0.7, 1.3)); var x := Transform3D(b, Vector3(0, y + 0.12, 0)); g.bone(0, x); var hx := x * Transform3D(Fig.R(nod, -turn * 0.8, 0), Vector3(0, 0.98, 0.04)); g.bone(1, hx); g.bone(11, hx * Transform3D(Fig.R(-8.0 - 40.0 * hop, 0, 11), Vector3(0.02, 0.15 + hop, -0.02))); g.bone(12, x * Transform3D(Fig.R(24.0 + 16.0 * sin(f.run * 2.2) + lean * 0.5, 0, 0), Vector3(0, -0.10, -0.33)))
	for i in 2: var d := 1.0 - 2.0 * i; var lift := maxf(cos(ph) * d, 0.0) * 0.34 if f.act != "wind" else 0.0; g.bone(2 + i, Transform3D(Fig.R(-a * d, 0, -3.0 * d), Vector3(0.24 * d, y - 0.10 + lift, 0))); g.bone(8 + i, x * Transform3D(Basis(), Vector3(0.31 * d, 0.50, 0)))
	g.bone(4, x * Transform3D(Basis(), hl)); g.bone(5, x * Transform3D(Basis(), hr)); g.bend(6, 8, 4, 0.98, b * Vector3(0.6, -0.8, -0.3)); g.bend(7, 9, 5, 0.98, b * Vector3(-0.6, -0.5, -0.4)); g.bone(10, x * fork if has else Transform3D(Basis.from_scale(Vector3.ONE * 0.001), x * hr))
	if f.act == "wind" and w > 0.55 and s.puffs == 0: s.puffs = 1; pic.born(s.root * (g.t[10] * Vector3(0, 0, 1.15)), Vector3.ZERO, pic.STAR, 0.9, 0.24, Color.WHITE)      # the fork glints
## Pufferhen: 0 body 1 2 wings 3 4 feet 5 egg 6 tail 7 comb 8 lower beak.   Sign: she swells, goes red, the beak flies open, the egg looks out below. Then plop, and she is so much lighter that she hops.
func _pufferhen(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 0.9; var y := 0.78 + 0.07 * sin(ph * 0.7); var big := 1.0 + 0.02 * sin(ph * 1.4); var tall := 1.0 - sq; var flap := 30.0 * sin(f.run * 5.0); var beak := 10.0 + 8.0 * sin(ph * 0.7); var egg := Vector3(0, 0, 0); var es := 0.01; var lean := 6.0 * sin(ph * 0.5)
	if f.act == "wind": big = 1.0 + 0.22 * u + 0.10 * w; tall = 0.94 - sq + 0.05 * sin(f.t * 40.0) * w; flap = 62.0; beak = 52.0 * u; egg = Vector3(0, -0.45 - 0.42 * w, 0.05); es = 0.5 + 0.6 * w; lean = -12.0 * u
	elif f.act in ["run", "back"] and s.before == "wind" and s.since < 0.6: var k := 1.0 - s.since / 0.6; y += 0.75 * sin(k * PI) * k; big = 1.0 - 0.20 * k; tall = 1.0 + 0.25 * k; flap = 80.0 * sin(s.since * 40.0); beak = 30.0 * k
	elif f.act == "stun": lean = sin(f.t * 12.0) * 25.0; flap = 70.0
	var b := Fig.R(lean, 0, 7.0 * sin(ph)) * Fig.sq(clampf(tall, 0.6, 1.4)) * big; var x := Transform3D(b, Vector3(0, y, 0)); g.bone(0, x); g.bone(8, x * Transform3D(Fig.R(beak, 0, 0), Vector3(0, -0.02, 0.70))); g.bone(7, x * Transform3D(Fig.R(-10, 0, 8.0 * sin(ph * 2.0)), Vector3(0, 0.66, 0.0))); g.bone(6, x * Transform3D(Fig.R(-12.0 + 9.0 * sin(ph * 2.0), 0, 0), Vector3(0, 0.18, -0.70))); g.bone(5, Transform3D(Basis.from_scale(Vector3.ONE * es), x.origin + egg * big))
	for i in 2: var d := 1.0 - 2.0 * i; g.bone(1 + i, x * Transform3D(Fig.R(0, 0, flap * d), Vector3(0.70 * d, 0.08, -0.04))); g.bone(3 + i, x * Transform3D(Fig.R(50.0 * sin(f.run * 2.6 + i * PI) if f.act != "wind" else -30.0, 0, 8.0 * d), Vector3(0.26 * d, -0.58, 0.10)))
## Lightfinger: 0 trolley 1 hips 2 chest 3 head 4 5 hands 6 7 elbows 8 lever 9 rod 10 tail 11 tail's middle 12 sack 13 14 axles 15 belly.   Sign: he lets go of the pump, leans back and casts a line over to your purse.
func _lightfinger(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 1.1; var pump := sin(ph); var cast: bool = f.act == "wind"; var lever := 17.0 * pump if not cast else 6.0; var hip := Vector3(0, 0.62 + 0.05 * pump, -0.34); var chest := Vector3(0, 1.10 + 0.10 * pump, -0.06 + 0.10 * pump); var lean := 12.0 + 14.0 * pump; var hl := Vector3(0.14, 0.84 - 0.16 * pump, 0.46); var hr := Vector3(-0.14, 0.84 - 0.16 * pump, 0.46); var rod := Transform3D(Fig.R(-58, 180, 12), Vector3(-0.30, 0.60, -0.40)); var look := Fig.R(-4, -38, 0)
	if cast: var k := clampf((w - 0.30) / 0.14, 0.0, 1.0); var back := 1.0 - k; hip.z = -0.30; chest = Vector3(0, 1.20, -0.30 + 0.40 * k - 0.12 * back); lean = -22.0 * back + 16.0 * k; hr = Vector3(-0.22, 1.50 * back + 1.25 * k, -0.30 * back + 0.42 * k); hl = Vector3(0.10, hr.y - 0.16, hr.z - 0.10); rod = Transform3D(Fig.R(lerpf(-120.0, -24.0, k) + 3.0 * sin(f.t * 30.0) * k, 0, 0), hr); look = Fig.R(-6, -24, 0)
	elif f.act == "leave": look = Fig.R(-10, -50, 10.0 * sin(ph * 2.0))
	elif f.act == "stun": hl = Vector3(0.6, 1.5 + 0.2 * sin(f.t * 30.0), 0.1); hr = Vector3(-0.6, 1.5 - 0.2 * sin(f.t * 30.0), 0.1); lean = -20.0
	var jolt := 0.03 * absf(sin(ph * 3.0)); g.bone(0, Transform3D(Fig.R(1.5 * sin(ph * 3.0), 0, 0), Vector3(0, 0.40 + jolt, 0))); for i in 2: g.bone(13 + i, Transform3D(Fig.R(f.run * 300.0, 0, 0), Vector3(0, 0.22, 0.48 - 0.96 * i)))
	g.bone(8, Transform3D(Fig.R(lever, 0, 0), Vector3(0, 0.74 + jolt, 0))); var cb := Fig.R(lean, 0, 0) * Fig.sq(clampf(1.0 - sq, 0.7, 1.3)); g.bone(1, Transform3D(Fig.R(lean * 0.3, 0, 0), hip)); g.bone(2, Transform3D(cb, chest)); g.p(15, (hip + chest) * 0.5 + Vector3(0, 0, -0.10)); g.bone(3, Transform3D(look, chest + cb * Vector3(0, 0.36, 0.06))); g.bone(4, Transform3D(Fig.R(60, 0, 0), hl)); g.bone(5, Transform3D(Fig.R(60, 0, 0), hr)); g.bend(6, 2, 4, 0.62, Vector3(0.8, -0.4, -0.3)); g.bend(7, 2, 5, 0.62, Vector3(-0.8, -0.4, -0.3)); g.bone(9, rod)
	var tail := hip + Vector3(0.10 * sin(ph), 0.45 + 0.08 * cos(ph), -0.62); g.bone(10, Transform3D(Fig.R(-30.0 + 12.0 * sin(ph), 0, 0), tail)); g.p(11, hip + Vector3(0, -0.10, -0.62)); g.bone(12, Transform3D(Fig.R(-8.0 + 4.0 * pump, 0, 6) * (0.72 + 0.045 * minf(f.took, 12.0)), Vector3(0.10, 0.45 + jolt, -0.62)))
	if cast and w > 0.36: var tip := s.root * (rod * Vector3(0, 0.1, 1.75)); var to: Vector3 = f.aim + Vector3(0.3, 0.9, 0.4); var k := clampf((w - 0.36) / 0.16, 0.0, 1.0); var e := tip.lerp(to, k); var m := (tip + e) * 0.5 + Vector3(0, -0.5 * (1.0 - w) - 0.05, 0); line(tip, m, 0.035, Color("#fff6e0")); line(m, e, 0.035, Color("#fff6e0")); pic.draw(_hook(), Transform3D(Basis() * (1.0 + 0.3 * sin(f.t * 30.0) * k), e))
## Gatecrasher: 0 body 1 head 2 3 front legs 4 5 back legs 6 gate 7 tail.   Sign: the gate flies open, head down, two snorts, he paws the ground. After the blow he stands there open and sees stars.
func _gatecrasher(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, dt: float) -> void:
	var ph: float = f.run * 1.25; var y := 1.00 + 0.10 * absf(sin(ph)); var pitch := 5.0 * sin(ph); var head := Vector3(0, 0.34 + 0.05 * sin(ph), 0.92); var hb := Fig.R(-4.0 - 5.0 * sin(ph), 0, 0); var swing := 1.0; var gate := 2.0 * sin(ph); var dip := 0.0; var z := 0.0; var open: bool = not f.shut()
	match f.act:
		"wind": swing = 0.0; pitch = 9.0 * u; head = Vector3(0, -0.06 * u, 1.02); hb = Fig.R(-2.0 + 7.0 * sin(f.t * 16.0), 0, 0); z = -0.25 * u; gate = -158.0 * minf(1.0, u * 1.2) + 14.0 * sin(f.t * 20.0) * exp(-f.t * 4.0); dip = 1.0
		"blow": pitch = 3.0; head = Vector3(0, 0.0, 1.14); hb = Fig.R(20, 0, 0); gate = -165.0; z = 0.15; y = 1.08; swing = 1.4; ph = s.since * 30.0
		"open", "back": swing = 0.0 if f.act == "open" else 1.0; var k := clampf(1.0 - s.since / 0.5, 0.0, 1.0); pitch = -16.0 * k; y = 0.98 + 0.3 * k; gate = -150.0 + 10.0 * sin(f.t * 7.0) if open else 0.0; head = Vector3(0.06 * sin(f.t * 6.0), 0.26, 0.94); hb = Fig.R(8, 0, 20.0 * sin(f.t * 6.0))
		"stun": swing = 0.0; gate = -100.0; hb = Fig.R(-10, 0, 24.0 * sin(f.t * 11.0))
	var b := Fig.R(pitch, 0, 3.0 * sin(ph * 0.5) * swing) * Fig.sq(clampf(1.0 - sq, 0.75, 1.25)); var x := Transform3D(b, Vector3(0, y, z)); g.bone(0, x); g.bone(1, x * Transform3D(hb, head)); g.bone(7, x * Transform3D(Fig.R(30.0 + 22.0 * sin(ph * 1.5), 0, 26.0 * sin(ph)), Vector3(0, 0.24, -0.98))); g.bone(8, x)
	for i in 4:
		var d := 1.0 - 2.0 * (i % 2); var q: float = ph + [0.0, 0.6, 2.6, 3.2][i]; var a := 34.0 * sin(q) * swing; if f.act == "wind" and i == 1: a = -38.0 * absf(sin(f.t * 9.0))
		g.bone(2 + i, Transform3D(Fig.R(a, 0, 0), x * Vector3(0.36 * d, -0.40, 0.50 if i < 2 else -0.62) + Vector3(0, 0.10 * maxf(cos(q), 0.0) * swing, 0)))
	s.set_meta("gate", lerpf(s.get_meta("gate", 0.0), gate, 1.0 - exp(-maxf(dt, 0.001) * 22.0))); g.bone(6, Transform3D(Fig.R(pitch * 0.5, 0, 2.0 * sin(ph)) * Fig.R(0, s.get_meta("gate"), 0), x.origin * Vector3(1, 0, 1) + Vector3(-0.98, 0.34 + 0.06 * absf(sin(ph)) * swing, 1.34)))
	if f.act == "wind" and w > 0.34 + 0.32 * s.puffs and s.puffs < 2: s.puffs += 1; for d: float in [-1.0, 1.0]: for k in 2: puff(f, s, Vector3(0.14 * d, 0.55, 1.75), Vector3(2.2 * d, -0.2, 3.4 - k), 0.75 - 0.2 * k)
	if f.act == "open": for i in 3: var a: float = pic.t * 6.0 + i * TAU / 3.0; pic.air(s.root * Vector3(cos(a) * 0.6, 2.05, 0.95 + sin(a) * 0.35), 0.36, pic.STAR, Color.WHITE, i * 0.3, 0.0, a)
## Runaway Bale: 0 the roll 1 2 hands 3 4 elbows.   His sign is that he comes: nine seconds of rolling and screaming.
func _bale(g: Fig, s: Own, f: Object, _w: float, _u: float, sq: float, _dt: float) -> void:
	var hop := absf(sin(f.p.x * 0.9)) * 0.16; var x := Transform3D(Basis(Vector3.BACK, -f.p.x / 1.3) * (1.0 + 0.10 * sq), Vector3(0, 1.30 + hop, 0)); g.bone(0, x)
	for i in 2: var d := 1.0 - 2.0 * i; g.bone(1 + i, x * Transform3D(Fig.R(0, 0, -60.0 * d), Vector3(1.55 * d, 0.35 * sin(f.t * 21.0 + i * 2.0), 0.95))); g.bend(3 + i, 0, 1 + i, 1.9, x.basis * Vector3(0, 0.3, 1))
	if fmod(f.t, 0.16) < fmod(f.t - 0.03, 0.16) and f.p.x < 60.0: pic.born(s.root.origin + Vector3(0.9, 0.3, 0.9), Vector3(3.0, 1.6, 0.6), pic.SMOKE, 0.7, 0.6, Color("#e9cf9a"), -0.3, 2.5, 0.3, randf() * 6.0)
## Bellwether: 0 coat 1 head 2 3 feet 4 5 hands 6 bell 7 clapper 8 9 elbows 10 wool of the head 11 wool behind.   Sign: the bell goes up over the head and swings wider and wider, gold lines run to everybody it will wake.
func _bellwether(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 1.0; var y := 0.84 + 0.07 * absf(sin(ph)); var lean := -8.0; var roll := 6.0 * sin(ph); var at := Vector3(0, 0.12 + 0.05 * sin(ph * 2.0), 0.74); var tip := 13.0 * sin(ph); var step := 0.34; var nod := 4.0 * sin(ph)
	match f.act:
		"wind": var k := sin(w * w * 30.0 + w * 9.0); tip = 180.0 * u + 62.0 * k * w; lean = -8.0 + 2.0 * u; roll = -14.0 * k * w; at = Vector3(0.12 * k * w, 1.30 * u + 0.12 * (1.0 - u), 0.30 + 0.44 * (1.0 - u)); step = 0.0; nod = 10.0 * k * w
		"stun": tip = 50.0 * sin(f.t * 13.0); roll = 14.0 * sin(f.t * 11.0); step = 0.0
	var b := Fig.R(lean, 0, roll) * Fig.sq(clampf(1.0 - sq, 0.7, 1.3)); var x := Transform3D(b, Vector3(0, y, 0)); g.bone(0, x); var h := x * Transform3D(Fig.R(-lean * 0.8, 0, nod), Vector3(0, 0.66, 0.10)); g.bone(1, h); g.bone(10, h); g.bone(11, x * Transform3D(Basis() * (1.0 + 0.05 * sin(ph * 2.0)), Vector3.ZERO))
	var bell := Transform3D(Fig.R(0, 0, tip), x * at); g.bone(6, bell); g.bone(7, bell * Transform3D(Fig.R(0, 0, -tip * 0.5 if f.act != "wind" else -38.0 * cos(w * w * 30.0 + w * 9.0) * w), Vector3.ZERO))
	for i in 2: var d := 1.0 - 2.0 * i; var q := ph + i * PI; g.bone(4 + i, Transform3D(Fig.R(0, 0, tip) * Fig.R(0, 0, -20.0 * d), bell * Vector3(0.14 * d, 0.14, 0.02))); g.bend(8 + i, 0, 4 + i, 1.1, Vector3(1.2 * d, -0.2, 0.2)); g.bone(2 + i, Transform3D(Fig.R(cos(q) * 30.0 * step, 0, 0), Vector3(0.20 * d, 0.06 + maxf(sin(q), 0.0) * step, -cos(q) * step)))
	if f.act == "wind" and w > 0.18:
		var from := s.root * bell.origin; for q: Object in game.foes.all:
			if q != f and not q.dead and q.kind not in ["signal", "bale"] and q.p.distance_to(f.p) < float(f.def.drives.radius): var to: Vector3 = q.at() + Vector3(0, q.size * 0.5, 0); var k := clampf((w - 0.18) / 0.5, 0.0, 1.0); zap(from, from.lerp(to, k), 0.05 + 0.05 * w, Color("#ffd23a"), 0.16)
## Wirewalker: 0 body 1 eye 2 3 4 5 hands 6 7 8 9 elbows 10 pupil 11 jaw. It hangs with its hands on the wire.   Sign: it lets go with two hands, the bulb swells, sparks run to the gun it means.
func _wirewalker(g: Fig, s: Own, f: Object, w: float, u: float, sq: float, _dt: float) -> void:
	var ph: float = f.run * 0.75; var wire := 1.95; var y := 0.78 + 0.08 * sin(ph * 2.0); var roll := 13.0 * sin(ph); var eye := 1.0 + 0.05 * sin(ph * 3.0); var jaw := 0.02; var to := Vector3(0.05, -0.03, 0)
	if f.act == "wind": roll = sin(f.t * 60.0) * 4.0 * w; eye = 1.0 + 0.55 * u + 0.15 * sin(f.t * 50.0) * w; jaw = 0.10 * u; y = 0.70
	elif f.act == "stun": roll = 40.0 * sin(f.t * 9.0); jaw = 0.1
	var b := Fig.R(0, 0, roll) * Fig.sq(clampf(1.0 - sq, 0.7, 1.3)); var x := Transform3D(b, Vector3(0, y, 0)); g.bone(0, x); g.bone(1, x * Transform3D(Basis() * eye, Vector3(0, -0.04, 0.20))); g.bone(10, x * Transform3D(Basis() * eye * (0.7 if f.act == "wind" else 1.0), Vector3(0, -0.04, 0.20) + Vector3(to.x, to.y, 0.21) * eye)); g.bone(11, x * Transform3D(Fig.R(10, 0, 0), Vector3(0, -0.40 - jaw, 0.22)))
	var side := s.root.basis.orthonormalized().inverse() * Vector3.RIGHT                # the wire runs along the line, whichever way he looks
	for i in 4:
		var q := fposmod(ph / TAU * 2.0 + i * 0.25, 1.0); var k := (q / 0.72 * -2.0 + 1.0) if q < 0.72 else ((q - 0.72) / 0.28 * 2.0 - 1.0); var hop := 0.0 if q < 0.72 else 0.28 * sin((q - 0.72) / 0.28 * PI); var h := side * 0.62 * k + Vector3(0, wire - 0.20 + hop, 0)
		if f.act == "wind": h = side * (0.55 if i == 0 else -0.55) + Vector3(0, wire - 0.20, 0) if i < 2 else x * Vector3(0.85 * (5.0 - 2.0 * i), 0.10 + 0.08 * sin(f.t * 44.0 + i), 0.35)
		g.bone(2 + i, Transform3D(Fig.R(0, 0, 0) if f.act != "wind" or i < 2 else Fig.R(60, 0, -50.0 * (5.0 - 2.0 * i)), h)); g.bend(6 + i, 0, 2 + i, 1.5, Vector3(side.x * (1.0 if i % 2 else -1.0), 0.1, 0.5 - 0.3 * i))
	var wy := s.root.origin.y + wire * s.root.basis.y.length(); line(Vector3(-44, wy + 0.5, s.root.origin.z), Vector3(s.root.origin.x, wy, s.root.origin.z), 0.06, Color("#1d0f2b")); line(Vector3(s.root.origin.x, wy, s.root.origin.z), Vector3(44, wy + 0.5, s.root.origin.z), 0.06, Color("#1d0f2b"))
	if f.act == "wind" and w > 0.15:
		var e := s.root * (x * Vector3(0, -0.04, 0.5)); var gun: Vector3 = f.aim + Vector3(0, 0.8, 0); var k := clampf((w - 0.15) / 0.35, 0.0, 1.0); for i in 2: zap(e, e.lerp(gun, k), 0.05 + 0.06 * w, Color("#7ff0ff") if i == 0 else Color("#fffbe0"), 0.5)
		pic.air(e, 0.5 + 0.5 * w, pic.STAR, Color("#9ff4ff"), floorf(pic.t * 12.0) * 0.37, 0.0, floorf(pic.t * 12.0))
# ------------------------------------------------------------------ on their way: turning, large, white when the shovel would meet them
func throw_(q: Dictionary) -> void:
	if pic == null: return
	var k: float = clampf(q.t / q.flight, 0.0, 1.0); var p: Vector3 = game.foes.way_of(q, k); var n: Vector3 = game.foes.way_of(q, minf(k + 0.05, 1.05)) - p; var hot := 1.0 if q.flight - q.t < 0.34 else 0.0; var c := Color(0, hot * (0.35 + 0.35 * sin(q.t * 60.0)), 0, 0)
	match str(q.how):
		"egg": pic.draw(Mesh_.get_("foes/mesh/egg"), Transform3D(Basis(Vector3.RIGHT, q.t * 7.0) * Basis(Vector3.BACK, 0.3) * 0.95, p), Color.WHITE, c)
		"straw": boss.straw(q, p, c)
		_: var b := Basis.looking_at(-n.normalized() if n.length() > 0.001 else Vector3.UP, Vector3.RIGHT); pic.draw(Mesh_.get_("foes/mesh/fork"), Transform3D(b * Basis(Vector3.BACK, q.t * 9.0) * 1.05, p), Color.WHITE, c)
	if hot == 0.0 and int(q.t * 24.0) % 2 == 0: pic.dab(p - n.normalized() * 0.9, -n.normalized() * 1.1, 0.16, Color("#fff6e0"), k, pic.WIND)
# ------------------------------------------------------------------ the end
func end(f: Object, d: Vector3, how: String) -> void: if pic: ends.add(f, own(f), d, how); _own.erase(f.get_instance_id())
func tick(dt: float) -> void: _crowd = game.foes.all.size() + ends.all.size(); if pic: ends.tick(dt)
