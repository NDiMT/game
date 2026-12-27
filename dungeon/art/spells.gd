extends RefCounted
## Pictures of what flies, what lies on the floor for a while, and what flashes. Called by game/shots.gd, zones.gd, play.gd.
##   shot(kind) -> node looking along -z, moved by the game, gone(hit) ends it. kinds: arrow pierce knife bolt orb fireball ember bead shield wave trap eye bone gob
##   zone(kind, r) -> node on the floor: age(k 0..1), reach(r) for "ring", gone(). kinds: circle fire frost snare trap volley smoke decoy light ring
##                    warnings: warn (a circle) | cone (r long, opens along -z) | line (r long along -z, 1.6 m wide)
##   flash(play, kind, from, to, size)   hit crit spark burst nova slam heal block shatter take
const Spell := preload("res://art/spell.gd")
const Zone := preload("res://art/zone.gd")
static func _dark() -> GDScript: return load("res://dark/figures.gd").find(load("res://dark/figures.gd").SPELLS) if preload("res://core/look.gd").dark else null
static func shot(kind: String) -> Node3D:
	if _dark(): return _dark().shot(kind)
	var n := Spell.new(); n.fly(kind); return n
static func zone(kind: String, r: float) -> Node3D:
	if _dark(): return _dark().zone(kind, r)
	var n := Zone.new(); n.lie(kind, r); return n
static func flash(play: Node, kind: String, from: Vector3, to: Vector3, size: float) -> void:
	if _dark(): _dark().flash(play, kind, from, to, size); return
	var fx: Node = play.fx; if "solid" in fx: fx.solid = play.solid
	burst(play.view, fx, play.view.light, kind, from, to, size)
static func burst(home: Node, fx: Node, light: Node, kind: String, from: Vector3, to: Vector3, size: float) -> void:
	var way := (from - to); way.y *= 0.3; way = way.normalized() if way.length() > 0.05 else Vector3.UP
	match kind:
		"hit": fx.throw("star", from, 1, Vector3.ZERO, 0.0, 0.2 + 0.1 * size, 0.09); fx.ink(from, way * 2.6 + Vector3.UP, 6); fx.throw("chip", from, 3, way * 2.5 + Vector3.UP * 2.0, 1.6, 0.032, 0.7)
		"crit": fx.throw("star", from, 2, Vector3.ZERO, 0.0, 0.34 + 0.1 * size, 0.12); fx.throw("ring", from, 1, Vector3.ZERO, 0.0, 0.7, 0.2); fx.ink(from, way * 4.0 + Vector3.UP * 1.5, 14); fx.throw("chip", from, 7, way * 3.0 + Vector3.UP * 2.6, 2.4, 0.045, 0.9)
		"block": fx.throw("ring", from, 1, Vector3.ZERO, 0.0, 0.55, 0.18); fx.throw("star", from, 1, Vector3.ZERO, 0.0, 0.32, 0.08); fx.throw("spark", from, 11, -way * 2.6 + Vector3.UP * 1.2, 3.2, 0.022, 0.4)
		"shatter": fx.throw("ice", from, 22, Vector3.UP * 2.2, 3.6 + size, 0.085, 0.9); fx.throw("ring", from, 1, Vector3.ZERO, 0.0, 0.8 * size, 0.22); fx.throw("dust", from, 4, Vector3.UP * 0.3, 0.9, 0.3, 0.7)
		"take": fx.throw("spark", from + Vector3.UP * 0.9, 12, Vector3.UP * 2.4, 1.2, 0.02, 0.6); fx.throw("star", from + Vector3.UP * 1.1, 1, Vector3.ZERO, 0.0, 0.34, 0.14)
		"heal":
			for i in 12: var a := i * 2.4; fx.throw("life", from + Vector3(cos(a), 0.2 + 0.07 * i, sin(a)) * Vector3(0.5, 1, 0.5), 1, Vector3.UP * 1.1, 0.1, 0.062, 1.1)
			light.add(from + Vector3.UP, 1.6, 0.5); _node(home, kind, from, to, size)
		"burst":
			light.add(from + Vector3.UP * 0.6, minf(9.0, 2.5 + size * 2.0), 0.32); fx.throw("ember", from, 20, Vector3.UP * 1.6, 2.4 + size * 1.5, 0.085, 0.7); fx.throw("dust", from, 9, Vector3.UP * 0.9, 1.0 + size * 0.5, 0.42, 1.1); fx.throw("star", from, 1, Vector3.ZERO, 0.0, size * 0.75, 0.12); _node(home, kind, from, to, size)
		"nova", "slam":
			light.add(from + Vector3.UP * 0.9, minf(8.0, 1.5 + size * 0.9), 0.35); _node(home, kind, from, to, size); var n := clampi(int(size * 5), 8, 24)
			for i in n:
				var a := i * TAU / n + randf() * 0.2; var d := Vector3(cos(a), 0, sin(a))
				if kind == "slam": fx.throw("dust", from + d * size * 0.35 + Vector3.UP * 0.12, 1, d * size * 1.5 + Vector3.UP * 0.5, 0.2, 0.26, 0.8); if i % 2: fx.throw("chip", from + d * size * 0.3, 1, d * 1.5 + Vector3.UP * randf_range(3.0, 5.5), 0.6, 0.07, 1.0)
				else: fx.throw("spark", from + d * 0.4 + Vector3.UP * 0.1, 1, d * size * 2.4 + Vector3.UP * 0.8, 0.3, 0.03, 0.45)
		_: _node(home, kind, from, to, size)
static func _node(home: Node, kind: String, from: Vector3, to: Vector3, size: float) -> void: var n := Spell.new(); home.add_child(n); n.burst(kind, from, to, size)
