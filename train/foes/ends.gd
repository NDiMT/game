extends RefCounted
## What is left of them: everybody goes to pieces in his own way, in a second or so. Star, fire, smoke and splinters round it are fx.kill().     add(foe, own of looks.gd, direction, how)   tick(dt)   all
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const LAST := {"bumpkin": 1.1, "burr": 1.1, "stilter": 1.8, "pufferhen": 1.5, "lightfinger": 1.4, "gatecrasher": 1.6, "bale": 1.3, "bellwether": 1.5, "wirewalker": 1.3}
var L: RefCounted
var pic: Node
var all: Array[Dictionary] = []
func setup(looks: RefCounted) -> void: L = looks; pic = L.pic
func add(f: Object, s: Object, d: Vector3, how: String) -> void:
	if f.kind == "signal" or how == "self" and f.kind != "bale": return
	if f.boss: all.append({"id": f.id, "kind": f.kind, "t": 0.0, "x": s.root, "d": d, "how": how, "c": Color.WHITE, "fig": null, "from": [], "side": f.side, "last": 3.6, "n": 0}); L.boss.fall_begin(all[-1]); return
	if all.size() > 9: all.pop_front()
	var x: Transform3D = s.root if s.root.origin != Vector3.ZERO else Transform3D(Basis(), f.at()); d.y = 0.0; d = d.normalized() if d.length() > 0.01 else L.game.foes.out(f); var g: RefCounted = Fig.new(0.22, 0.5, 0.9); var l: float = 0.9 if how == "fell" else LAST.get(f.kind, 1.1)
	all.append({"kind": f.kind, "t": 0.0, "x": x, "d": d, "how": how, "c": L.tint(f), "fig": g, "from": s.fig.t.duplicate(), "side": f.side, "last": l, "n": 0})
func tick(dt: float) -> void:
	for i in range(all.size() - 1, -1, -1):
		var q := all[i]; if q.t >= q.last: all.remove_at(i); continue
		if q.kind == "aunt_thresher": L.boss.fall(q, dt)
		elif q.how == "fell": _fell(q)
		else: call("_" + q.kind, q, q.fig, q.t)
		q.t += dt
# ------------------------------------------------------------------ helpers
static func r(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
## a piece thrown from o with v, in metres of the foe's own space: hops twice on floor y, then lies
static func toss(o: Vector3, v: Vector3, t: float, floor_ := 0.12, pull := 15.0) -> Vector3:
	var h := maxf(o.y - floor_, 0.0); var t1 := (v.y + sqrt(maxf(v.y * v.y + 2.0 * pull * h, 0.0))) / pull; var y := o.y + v.y * t - 0.5 * pull * t * t
	if t > t1: var b := 0.42 * (pull * t1 - v.y); var e := t - t1; y = floor_ + maxf(b * e - 0.5 * pull * e * e, 0.0)
	var s := minf(t, t1) + 0.45 * clampf(t - t1, 0.0, 0.6); return Vector3(o.x + v.x * s, y, o.z + v.z * s)
static func small(t: float, last: float) -> float: return clampf((last - t) / 0.28, 0.001, 1.0)
func show(q: Dictionary, m: String, k := 1.0, lost := 0.0) -> void:      # lost: how much of the land's speed it has taken on
	var x: Transform3D = q.x; x.origin.x -= L.game.speed * lost * q.t * q.t * 0.5; x.basis = x.basis * k; pic.figure(L.mesh(m) if m in L.C else Mesh_.get_("foes/mesh/" + m), q.fig, x, q.c, Color(0, 0.9 if q.t < 0.05 else 0.0, 0, 0))
func to(q: Dictionary) -> Vector3: return (q.x as Transform3D).basis.orthonormalized().inverse() * q.d      # the blow's direction as the foe feels it
func hide(g: RefCounted, l: Array) -> void: for i: int in l: g.p(i, L.AWAY)
func _fell(q: Dictionary) -> void:                               # off the bridge: arms up, down, away
	var t: float = q.t; var g: RefCounted = q.fig; for i in 16: g.bone(i, q.from[i])
	var x: Transform3D = q.x; x.origin += Vector3(-4.0 * t, 1.6 * t - 16.0 * t * t, 0); x.basis = x.basis * Fig.R(t * 260.0, 0, t * 120.0); pic.figure(L.mesh(q.kind), g, x, q.c)
# ------------------------------------------------------------------ the nine
func _bumpkin(q: Dictionary, g: RefCounted, t: float) -> void:   # rind, seeds, feet; the hat comes down last
	var s := 1.0 - exp(-t * 7.0); var k := small(t, 1.1); var d := to(q)
	for i in 20:
		var v := Vector3(r(i) - 0.5, r(i + 40.0) * 0.9 - 0.25, r(i + 80.0) - 0.35); if i < 8: v = Vector3(sin(i * 0.785), cos(i * 0.785) * 0.9 + 0.15, 0.5)
		elif i < 12: v = [Vector3(-0.15, 1.25, 0.1), Vector3(-1.1, 0.25, 0.5), Vector3(1.0, 0.75, 0.5), Vector3(0.45, 1.15, 0.2)][i - 8]
		v = v.normalized() * (1.0 if i < 12 else 1.35); var sp := (r(i + 9.0) - 0.5) * 900.0 * t; var o := Vector3(0, 0.95, 0) + d * 1.6 * s + v * (0.5 + s * 1.7 + t * 0.8); o.y += (4.0 if i == 8 else 1.6) * t - (4.6 if i == 8 else 6.0) * t * t
		g.bone(i, Transform3D((Fig.R(sp, i * 45 if i < 8 else 20, sp * 0.7) if i != 8 else Fig.R(20.0 * sin(t * 9.0), t * 300.0, 20.0 * cos(t * 7.0))) * 1.05 * k, Vector3(o.x, maxf(o.y, 0.1), o.z)))
	show(q, "burst", 1.0, 0.5)
func _burr(q: Dictionary, g: RefCounted, t: float) -> void:      # a dandelion: hooks in all directions, two teeth go up alone
	var k := small(t, 1.1); var d := to(q)
	for i in 14:
		var v := Vector3(cos(i * 2.4), 0.25 + 1.0 * r(i), sin(i * 2.4)) * (3.0 + 2.0 * r(i + 5.0)) + d * 3.0; if i >= 12: v = Vector3(0.5 * (i * 2 - 25), 7.0, 0) + d
		var o := toss(Vector3(0, 0.5, 0), v, t); g.bone(i, Transform3D(Fig.R(t * 700.0 * (r(i + 3.0) - 0.5), i * 50.0, 40.0 + t * 900.0 * (r(i) - 0.5)) * k, o))
	show(q, "prickles", 1.0, 0.5)
func _stilter(q: Dictionary, g: RefCounted, t: float) -> void:   # the coat is empty and sails down, the stilts fall like trees, the bucket comes last
	var d := to(q); var k := small(t, 1.8); hide(g, [1, 6, 7, 8, 9]); var air := 1.0 - exp(-t * 3.0); var c := Vector3(0.3 * sin(t * 6.0), 2.7 + 1.1 * air - 2.3 * t * minf(t, 1.0), 0) + d * 1.4 * air; c.y = maxf(c.y, 0.45)
	var b := Fig.R(18.0 * sin(t * 6.0), t * 60.0, 24.0 * cos(t * 6.0)) * Basis.from_scale(Vector3(1.15, 0.78, 0.7)) * k; var x := Transform3D(b, c); g.bone(0, x); g.bone(12, x * Transform3D(Fig.R(50.0 * sin(t * 9.0), 0, 0), Vector3(0, -0.1, -0.33)))
	for i in 2: var e := 1.0 - 2.0 * i; var a := minf(t * t * 150.0, 84.0); var h := Vector3(0.24 * e, 0, 0) + d * 0.3; g.bone(2 + i, Transform3D(Fig.R(a * (0.5 * e), 0, -a * e) * k, h + Fig.R(a * 0.5 * e, 0, -a * e) * Vector3(0, 2.5, 0) + Vector3(0, 0.1, 0))); g.bone(4 + i, x * Transform3D(Basis() * k, Vector3(0.62 * e, 0.2 + 0.2 * sin(t * 12.0 + i), 0.1)))
	for i in 2: g.bend(6 + i, 0, 4 + i, 0.9, Vector3(0, 0.6, 0)); g.bone(8 + i, x * Transform3D(Basis(), Vector3(0.31 * (1.0 - 2.0 * i), 0.5, 0)))
	g.bone(1, Transform3D(Fig.R(t * 500.0, 0, 0) * maxf(k, 0.001), toss(Vector3(0, 3.6, 0), d * 4.0 + Vector3(0.8, 3.0, 0), t, 0.35))); g.bone(10, Transform3D(Fig.R(t * 400.0 - 30.0, 0, 30) * k, toss(Vector3(-0.7, 2.5, 0), d * 1.5 + Vector3(-2.0, 5.0, 0), t))); g.bone(11, Transform3D(Fig.R(t * 560.0 if t < 1.05 else 0.0, 0, 200.0 if t < 1.05 else 0.0) * k, toss(Vector3(0, 3.8, 0), Vector3(0.5, 7.5, 0.4) + d, t, 0.1)))
	show(q, "stilter", 1.0, 0.35)
func _pufferhen(q: Dictionary, g: RefCounted, t: float) -> void:  # the knot goes: off she whizzes like a balloon
	for i in 9: g.bone(i, q.from[i])
	hide(g, [5]); var k := clampf(1.0 - t / 1.5, 0.05, 1.0); var a := t * 9.0 + 2.0 * sin(t * 5.0); var x: Transform3D = q.x; var p: Vector3 = x.origin + Vector3(sin(a) * 2.2 * (1.0 - exp(-t * 4.0)) + q.d.x * 2.0 * t, 1.4 * t + 0.9 * sin(a * 1.7) * minf(t * 3.0, 1.0), cos(a) * 1.3 - 1.3 + q.d.z * 1.5 * t); var was: Vector3 = q.get("was", p); q.was = p; var v := p - was
	x = Transform3D(Basis(Vector3.BACK, -a * 1.3) * x.basis * Basis.from_scale(Vector3(0.7, 0.75, 1.15) * k), p); pic.figure(L.mesh(q.kind), g, x, q.c, Color(0, 0.9 if t < 0.05 else 0.0, 0, 0)); if int(t * 20.0) != int((t - 0.04) * 20.0) and v.length() > 0.001: pic.born(p, -v.normalized() * 3.0, pic.SMOKE, 0.75 * k + 0.2, 0.5, Color("#fff8ea"), 0.0, 3.0, 0.3, t * 9.0); pic.piece(p, Vector3(r(t) - 0.5, 0.2, r(t + 1.0) - 0.5) * 3.0, 0.24, 1.3, Color("#fff2dc"), 2.0, 2.0, 0.0, 0.5)
func _lightfinger(q: Dictionary, g: RefCounted, t: float) -> void:      # the trolley goes to bits, he flies up, arms and legs all over the place
	for i in 16: g.bone(i, q.from[i])
	var k := small(t, 1.4); var d := to(q); var a := t * 420.0; var c := toss(Vector3(0, 1.2, 0), Vector3(0.6, 6.5, -1.0) + d * 1.6, t, 0.3); var b := Fig.R(-a, 0, 30) * k; var x := Transform3D(b, c); g.bone(2, x); g.bone(1, x * Transform3D(Basis(), Vector3(0, -0.5, -0.1))); g.p(15, x * Vector3(0, -0.25, 0.12)); g.bone(3, x * Transform3D(Fig.R(10.0 * sin(t * 30.0), 0, 0), Vector3(0, 0.36, 0.06)))
	for i in 2: var e := 1.0 - 2.0 * i; g.bone(4 + i, x * Transform3D(Basis(), Vector3(0.55 * e, 0.35 + 0.25 * sin(t * 30.0 + i * 2.0), 0.2))); g.bend(6 + i, 2, 4 + i, 0.6, b * Vector3(e, 0, 0)); g.bone(13 + i, Transform3D(Fig.R(t * 900.0, 50.0 * t * e, 60.0 * t * e) * k, toss(Vector3(0, 0.22, 0.48 * e), Vector3(1.4 * e, 3.6 + e, 3.0 * e), t, 0.2)))
	g.bone(10, x * Transform3D(Basis(), Vector3(0, -0.5, -0.9))); g.p(11, x * Vector3(0, -0.8, -0.5)); g.bone(0, Transform3D(Fig.R(t * 200.0, 20, t * 160.0) * k, toss(Vector3(0, 0.4, 0), Vector3(0, 3.0, 0) + d, t))); g.bone(8, Transform3D(Fig.R(t * 500.0, 0, 40) * k, toss(Vector3(0, 0.8, 0), Vector3(-1.5, 5.0, 1.0), t))); g.bone(9, Transform3D(Fig.R(-40.0 - t * 420.0, 0, 0) * k, toss(Vector3(-0.3, 1.0, 0), Vector3(1.4, 6.0, -0.6), t))); g.bone(12, Transform3D(Fig.R(t * 300.0 if t < 0.8 else 240.0, 0, 0) * 1.1 * k, toss(Vector3(0, 0.6, -0.6), Vector3(0.2, 4.2, -2.0), t, 0.25)))
	show(q, "lightfinger", 1.0, 0.5)
func _gatecrasher(q: Dictionary, g: RefCounted, t: float) -> void:      # the gate in its planks, the sign last; he lands on his back, four legs up
	for i in 9: g.bone(i, q.from[i])
	var d := to(q); var k := small(t, 1.6); var u := clampf(t / 0.5, 0.0, 1.0); var c := toss(Vector3(0, 1.0, 0), d * 3.0 + Vector3(0, 5.0, 0), t, 0.72); var b := Fig.R(0, 0, 180.0 * smoothstep(0.0, 1.0, u)) * k; var x := Transform3D(b, c); g.bone(0, x); g.bone(1, x * Transform3D(Fig.R(-30, 0, 20.0 * sin(t * 12.0)), Vector3(0, 0.0, 0.94))); g.bone(7, x * Transform3D(Fig.R(40, 0, 30.0 * sin(t * 20.0)), Vector3(0, 0.24, -0.98))); hide(g, [6]); for i in 4: g.bone(2 + i, x * Transform3D(Fig.R(30.0 * sin(t * 26.0 + i * 1.7), 0, 12.0 * (1.0 - 2.0 * (i % 2))), Vector3(0.34 * (1.0 - 2.0 * (i % 2)), -0.42, 0.5 if i < 2 else -0.6)))
	show(q, "gatecrasher", 1.0, 0.45)
	if not q.has("planks"): q.planks = Fig.new(0.1, 0.8, 0.9)
	for i in [0, 1, 2, 3, 4, 5, 7]:
		var v := Vector3((r(i) - 0.5) * 9.0, 4.0 + 4.0 * r(i + 2.0), 2.0 + 2.5 * r(i + 7.0)) + d * 2.0; var o := Vector3(0, 0.5 + 0.2 * (i % 4), 1.5)
		if i == 7: v = Vector3(0.3, 8.5, 2.0); q.planks.bone(i, Transform3D(Fig.R(t * 360.0 if t < 1.1 else 396.0 - 486.0, 0, 8) * 1.15 * k, toss(o, v, t, 0.1)))
		else: q.planks.bone(i, Transform3D(Fig.R(t * 800.0 * (r(i + 4.0) - 0.5), t * 300.0 * (r(i) - 0.5), t * 700.0 * (r(i + 1.0) - 0.5)) * k, toss(o, v, t, 0.06)))
	var y: Transform3D = q.x; y.origin.x -= L.game.speed * 0.45 * t * t * 0.5; pic.figure(Mesh_.get_("foes/mesh/planks"), q.planks, y, q.c, Color(0, 0.9 if t < 0.05 else 0.0, 0, 0))
func _bale(q: Dictionary, g: RefCounted, t: float) -> void:      # a harvest
	var k := small(t, 1.3); for i in 8: var a := i * TAU / 8.0; var v := Vector3(cos(a) * 4.5, sin(a) * 3.5 + 4.0, (r(i) - 0.3) * 4.0); g.bone(i, Transform3D(Fig.R(t * 500.0 * (r(i) - 0.5), t * 300.0 * (r(i + 2.0) - 0.5), rad_to_deg(a) - 90.0 + t * 300.0 * (r(i + 5.0) - 0.5)) * 1.5 * k, toss(Vector3(cos(a) * 0.6, 1.3 + sin(a) * 0.6, 0), v, t, 0.25)))
	show(q, "wisps", 1.0, 0.4); if t < 0.3: pic.piece(q.x.origin + Vector3(r(t), 1.5 + r(t + 1.0), r(t + 2.0)), Vector3(r(t + 3.0) - 0.5, r(t + 4.0), r(t + 5.0) - 0.2) * 8.0, 0.34, 1.8, Color("#f6d478"), 5.0, 1.5, 0.0, 0.35)
func _bellwether(q: Dictionary, g: RefCounted, t: float) -> void:      # out of her wool, pink and very surprised; the bell lands on its mouth and rocks
	for i in 16: g.bone(i, q.from[i])
	var k := small(t, 1.5); var d := to(q); var c := toss(Vector3(0, 0.8, 0), d * 2.2 + Vector3(0, 5.6, 0), t, 0.62); var x := Transform3D(Fig.R(0, t * 620.0, 14.0 * sin(t * 14.0)) * k, c); g.bone(0, x); g.bone(1, x * Transform3D(Basis(), Vector3(0, 0.66, 0.1)))
	for i in 2: var e := 1.0 - 2.0 * i; g.bone(4 + i, x * Transform3D(Basis(), Vector3(0.75 * e, 0.45 + 0.2 * sin(t * 34.0), 0))); g.bend(8 + i, 0, 4 + i, 0.9, Vector3(0, -0.3, 0)); g.bone(2 + i, x * Transform3D(Fig.R(40.0 * sin(t * 26.0 + i * PI), 0, 0), Vector3(0.2 * e, -0.78, 0)))
	g.bone(10, Transform3D(Fig.R(t * 200.0, 0, t * 160.0) * (1.0 + 0.5 * minf(t * 4.0, 1.0)) * k, toss(Vector3(0, 1.6, 0), Vector3(-1.4, 6.5, -0.5), t, 0.3, 9.0))); g.bone(11, Transform3D(Fig.R(t * -220.0, 0, 0) * (1.0 + 0.5 * minf(t * 4.0, 1.0)) * k, toss(Vector3(0, 0.9, -0.3), Vector3(1.8, 4.5, -1.6), t, 0.3, 9.0)))
	var b := toss(Vector3(0, 1.0, 0.7), Vector3(0.4, 4.0, 2.2), t, 0.0); var rock := 30.0 * exp(-maxf(t - 0.6, 0.0) * 4.0) * sin(t * 18.0); g.bone(6, Transform3D(Fig.R(0, 0, rock) * k, b + Vector3(0, 0.80, 0))); g.bone(7, Transform3D(Fig.R(0, 0, -rock) * k, b + Vector3(0, 0.80, 0))); show(q, "bellwether", 1.0, 0.4)
func _wirewalker(q: Dictionary, g: RefCounted, t: float) -> void:      # the bulb blows, the arms let go one by one
	for i in 16: g.bone(i, q.from[i])
	var k := small(t, 1.3); var drop := maxf(t - 0.18, 0.0); var c: Vector3 = q.from[0].origin; var f0: float = -q.x.origin.y / maxf(q.x.basis.y.length(), 0.1) + 0.1; c = toss(c, to(q) * 2.0 + Vector3(0, 0.5, 0), drop, f0 + 0.4); var x := Transform3D(Fig.R(drop * 300.0, 0, drop * 420.0) * k, c); g.bone(0, x); g.bone(1, x * Transform3D(Basis() * (1.7 if t < 0.1 else 0.55), Vector3(0, -0.04, 0.2))); g.bone(10, x * Transform3D(Basis() * 0.5, Vector3(0, -0.04, 0.46))); g.bone(11, Transform3D(Fig.R(t * 500.0, 0, 0) * k, toss(q.from[11].origin, Vector3(0.6, 3.0, 2.0), t, f0)))
	for i in 4:
		if t > 0.10 + 0.08 * i: var e := 1.0 - 2.0 * (i % 2); g.bone(2 + i, x * Transform3D(Fig.R(0, 0, 40.0 * e), Vector3(0.9 * e, 0.4 * sin(t * 24.0 + i * 1.9), 0.3 - 0.2 * i))); g.bend(6 + i, 0, 2 + i, 1.2, Vector3(0, 1, 0))
	show(q, "wirewalker", 1.0, 0.4); if t < 0.5 and int(t * 24.0) % 2 == 0: L.zap(q.x * c, q.x * c + Vector3(r(t) - 0.5, r(t + 1.0) - 0.3, r(t + 2.0) - 0.5) * 3.5, 0.08, Color("#8ff2ff"), 0.4)
