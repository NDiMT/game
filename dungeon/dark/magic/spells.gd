extends RefCounted
## Magic in the dark look; same calls as art/spells.gd:  shot(kind)   zone(kind, r)   flash(play, kind, from, to, size)
## Every spell is a small event of light: a core of a few clean steps, sparks, a lamp in its colour, a trace on the floor. Danger is always embers in black stone; help is gold; cold is cold.
const Shot := preload("res://dark/magic/shot.gd")
const Zone := preload("res://dark/magic/zone.gd")
const Flash := preload("res://dark/magic/flash.gd")
static func shot(kind: String) -> Node3D: var n := Shot.new(); n.fly(kind); return n
## the lantern's cone, kept by whoever shines (dark/magic/shine.gd): cone = beam(cone, home, from, dir, far, half its angle, colour, seconds)
static func beam(old: Variant, home: Node, from: Vector3, dir: Vector3, far: float, half: float, hue: Color, hold := 0.2) -> Node3D:
	var n: Node3D = old if is_instance_valid(old) else null
	if n == null: n = load("res://dark/magic/shine.gd").new(); home.add_child(n)
	n.aim(from, dir, far, half, hue, hold); return n
static func zone(kind: String, r: float) -> Node3D: var n := Zone.new(); n.lie(kind, r); return n
static func flash(play: Node, kind: String, from: Vector3, to: Vector3, size: float) -> void:
	var fx: Node = play.fx; if "solid" in fx: fx.solid = play.solid
	burst(play.view, fx, play.view.light, kind, from, to, size)
static func burst(home: Node, fx: Node, light: Node, kind: String, from: Vector3, to: Vector3, size: float) -> void:
	var way := from - to; way.y *= 0.3; way = way.normalized() if way.length() > 0.05 else Vector3.UP; var up := Vector3.UP; var own: Node = fx.n if "n" in fx and fx.n else fx
	if kind == "nova" and from.distance_to(keg) < 0.2: kind = "boom"; keg = Vector3.INF
	if kind in ["hit", "crit"]:                                      # what hits many times a second (lantern, repeater) must not drown the picture: sparks and blood stay, the light comes in turns
		var now := Time.get_ticks_msec(); var soon := now - _last < 260; _last = now if not soon else _last
		if soon: fx.throw("star", from, 1, Vector3.ZERO, 0.0, 0.16, 0.08); fx.ink(from, way * 2.6 + up, 5); fx.throw("spark", from, 5 if kind == "crit" else 2, way * 3.0 + up, 2.2, 0.01, 0.25); return
	match kind:
		"hit": fx.throw("star", from, 1, Vector3.ZERO, 0.0, 0.24 + 0.1 * size, 0.09); fx.ink(from, way * 2.6 + up, 9); fx.throw("chip", from, 3, way * 2.5 + up * 2.0, 1.6, 0.03, 0.8); fx.throw("spark", from, 4, way * 3.0 + up, 2.0, 0.01, 0.25)
		"crit": fx.throw("star", from, 2, Vector3.ZERO, 0.0, 0.42 + 0.12 * size, 0.13); fx.throw("ring", from, 1, Vector3.ZERO, 0.0, 0.75, 0.2); fx.ink(from, way * 4.0 + up * 1.5, 20); fx.throw("chip", from, 6, way * 3.0 + up * 2.6, 2.4, 0.042, 1.0); fx.throw("spark", from, 14, way * 5.0 + up, 3.5, 0.012, 0.4); light.add(from, 2.2, 0.16, Color(1.0, 0.75, 0.45), 4.5)
		"block": fx.throw("star", from, 1, Vector3.ZERO, 0.0, 0.36, 0.08); fx.throw("ring", from, 1, Vector3.ZERO, 0.0, 0.5, 0.16); fx.throw("spark", from, 18, -way * 2.6 + up * 1.2, 3.4, 0.012, 0.5); light.add(from, 2.0, 0.15, Color(1.0, 0.72, 0.4), 4.5)
		"shatter": fx.throw("ice", from, 26, up * 2.2, 3.6 + size, 0.075, 1.1); fx.throw("cold", from, 12, up, 3.0, 0.01, 0.5); fx.throw("star", from, 1, Vector3.ZERO, 0.0, 0.5, 0.1); fx.throw("dust", from, 4, up * 0.3, 0.9, 0.4, 0.8); own.mark(from, 0.9, 6.0, "frost"); light.add(from, 2.4, 0.3, Color(0.4, 0.75, 1.0), 5.0)
		"take": fx.throw("life", from + up * 0.9, 14, up * 2.0, 1.0, 0.02, 0.8); fx.throw("star", from + up * 1.1, 1, Vector3.ZERO, 0.0, 0.4, 0.14); light.add(from + up, 2.0, 0.4, Color(1.0, 0.8, 0.4), 4.5)
		"heal":
			for i in 16: var a := i * 2.4; fx.throw("life", from + Vector3(cos(a) * 0.5, 0.1 + 0.06 * i, sin(a) * 0.5), 1, up * 1.2, 0.15, 0.05, 1.2)
			light.add(from + up, 2.4, 0.7, Color(1.0, 0.85, 0.45), 5.0); _node(home, kind, from, to, 1.0)
		"burst": light.add(from + up * 0.6, minf(5.0, 1.8 + size * 1.0), 0.42, Color(1.0, 0.46, 0.13), 6.0 + size); fx.throw("ember", from, 22, up * 2.0, 2.6 + size * 1.4, 0.05, 0.9); fx.throw("spark", from, 16, up * 2.5, 4.0 + size, 0.01, 0.6); fx.throw("ash", from + up * 0.4, 5, up * 0.9, 0.8 + size * 0.4, 0.55 + 0.1 * size, 1.5); own.mark(from, size * 0.75, 7.0, "scorch"); own.splash(from, 6); _node(home, kind, from, to, size)
		"nova": light.add(from + up * 0.7, minf(3.6, 1.2 + size * 0.4), 0.42, Color(0.35, 0.65, 1.0), 5.0 + size); _node(home, kind, from, to, size); own.mark(from, minf(size * 0.6, 2.2), 4.0, "frost"); _ring(fx, "cold", from, size, clampi(int(size * 6), 10, 26))
		"boom": burst(home, fx, light, "slam", from, to, size * 0.85); burst(home, fx, light, "burst", from + up * 0.8, to, size * 0.62); fx.throw("smoke", from + up, 7, up * 1.1, 1.2, 0.8, 1.8); fx.throw("ember", from + up * 0.5, 30, up * 3.0, 5.0, 0.05, 1.3)      # a keg
		"slam": light.add(from + up * 1.2, minf(3.6, 1.2 + size * 0.4), 0.45, Color(1.0, 0.40, 0.12), 5.0 + size); _node(home, kind, from, to, size); _ring(fx, "dust", from, size, clampi(int(size * 4), 8, 16)); _ring(fx, "chip", from, size, clampi(int(size * 5), 8, 20)); own.splash(from, 14, 1.6)
		_: _node(home, kind, from, to, size); light.add(to, 1.8, 0.14, Color(0.45, 0.75, 1.0), 4.0); fx.throw("cold", to, 6, up, 2.4, 0.01, 0.3)
static var _last := -9999
static var keg := Vector3.INF                                   # where one has just been broken (dark/things/prop.gd): the game asks for the cold "nova" there, a keg is fire
static func _ring(fx: Node, kind: String, from: Vector3, size: float, n: int) -> void:
	for i in n:
		var a := i * TAU / n + randf() * 0.25; var d := Vector3(cos(a), 0, sin(a))
		match kind:
			"dust": fx.throw(kind, from + d * size * 0.45 + Vector3.UP * 0.15, 1, d * size * 1.5 + Vector3.UP * 0.6, 0.2, 0.42, 1.0)
			"chip": fx.throw("stone", from + d * size * 0.3 * randf(), 1, d * 1.8 + Vector3.UP * randf_range(2.6, 5.5), 0.6, 0.06, 1.1)
			_: fx.throw(kind, from + d * 0.4 + Vector3.UP * 0.1, 1, d * size * 2.6 + Vector3.UP * 1.0, 0.4, 0.012, 0.55)
static func _node(home: Node, kind: String, from: Vector3, to: Vector3, size: float) -> void: var n := Flash.new(); home.add_child(n); n.go(kind, from, to, size)
