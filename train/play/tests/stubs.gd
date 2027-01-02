extends RefCounted
## What the rules call and nobody needs when nothing is drawn: for bench.gd. So a half built folder of somebody else stops no test.
class Fx extends Node:
	var shown := []
	func setup(_g: Node) -> void: pass
	func bits(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e := 0.0, _f := 0.0, _g := 0.0, _h := 0.0) -> void: pass
	func puff(_a: Variant, _b: Variant, _c: Variant, _d := 0.0, _e := 0.0, _f := 0.0, _g := 0.0) -> void: pass
	func flash(_a: Variant, _b: Variant, _c := 0.0, _d := 0.0, _e := 0, _f := 0.0) -> void: pass
	func streak(_a: Variant, _b: Variant, _c: Variant, _d := 0.0, _e := 0.0, _f := 0.0) -> void: pass
	func muzzle(_a: Variant, _b: Variant, _c: Variant, _d: Variant) -> void: pass
	func hit(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant) -> void: pass
	func kill(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant) -> void: pass
	func land(_a: Variant, _b: Variant) -> void: pass
	func tink(_a: Variant, _b: Variant) -> void: pass
	func shell(_a: Variant, _b: Variant) -> void: pass
	func swipe(_a: Variant, _b: Variant, _c: Variant) -> void: pass
	func batted(_a: Variant, _b: Variant) -> void: pass
	func pop(_a: Variant, _b: Variant, _c: Variant) -> void: pass
	func dust(_a: Variant) -> void: pass
	func loaded(_a: Variant) -> void: pass
	func coal() -> void: pass
	func mended(_a: Variant) -> void: pass
	func doused(_a: Variant) -> void: pass
	func hooked(_a: Variant) -> void: pass
	func spark(_a: Variant) -> void: pass
	func fell(_a: Variant) -> void: pass
	func word(_a: Variant, _b: Variant, _c: Variant, _d: Variant) -> void: pass
	func coins(_a: Variant, _b: Variant) -> void: pass
	func event(_a: Variant, _b: Variant, _c: Variant) -> void: pass
	func tick(_dt: float) -> void: pass
class Train extends Node:
	var game: Node
	var _a := {}
	func setup(g: Node) -> void: game = g
	func kick(_i: int, _k: float) -> void: pass
	func loaded(_i: int) -> void: pass
	func hit(_p: Vector3) -> void: pass
	func spare_kick() -> void: pass
	func angle(i: int) -> float: return _a.get(i, PI / 2)
	func pose(_dt: float) -> void: for q: Dictionary in game.players.values(): if q.at >= 0: _a[q.at] = q.aim
class Crew extends Node:
	func setup(_g: Node) -> void: pass
	func pose(_dt: float) -> void: pass
	func colours(_w: String) -> Array: return [Color.WHITE]
class Land extends Node:
	var tunnel := 0.0
	var bend := 0.0
	func setup(_g: Node) -> void: pass
	func tick(_dt: float) -> void: pass
class Sound extends Node:
	func setup(_g: Variant) -> void: pass
	func play(_n: String, _p: Variant = null, _k := 1.0) -> void: pass
	func loop(_n: String, _a := 0.0, _b := 0.0) -> void: pass
	func has(_n: String) -> bool: return true
class Keep extends "res://save/keep.gd":                          # a page's store that is only remembered
	var _m := {}
	func _init() -> void: super(true); dry = false
	func _read(k: String) -> String: return _m.get(k, "")
	func _write(k: String, t: String) -> void: _m[k] = t
class Looks extends RefCounted:
	func setup(_g: Node) -> void: pass
	func prepare() -> bool: return true
	func foe(_f: Object, _v: Vector3, _dt: float) -> void: pass
	func throw_(_q: Dictionary) -> void: pass
	func colours(_n: int) -> Array: return [Color.WHITE]
class Face extends Node:
	const Run := preload("res://play/run.gd")
	var page := ""
	var who := "gaskell"
	func typing() -> bool: return false
	func spots() -> Dictionary: return {}
## A line between machines in one process: everybody hears everybody after lag + jitter, some words are lost
class Wire extends RefCounted:
	static var all: Array = []
	static var line := {"lag": 60.0, "jitter": 40.0, "loss": 0.03}
	const Link := preload("res://net/link.gd")
	var state := "closed"
	var why := ""
	var me := ""
	var inbox := []
	var most := 2900
	var _come := []
	func _init(name_: String) -> void: me = name_
	func open(_c: String, _n: bool) -> void:
		state = "up"; for o: Object in all: if o != self: inbox.append(["in", o.me]); o.inbox.append(["in", me])
		all.append(self)
	func poll(_dt: float) -> void:
		var l := []; for q: Array in _come: if q[0] <= Link.clock: inbox.append(["msg", q[1], q[2]])
		else: l.append(q)
		_come = l
	func send(b: PackedByteArray) -> void:
		for o: Object in all: if o != self and randf() >= line.loss: o._come.append([Link.clock + line.lag + randf() * line.jitter, me, b])
	func close() -> void: state = "closed"; all.erase(self); for o: Object in all: o.inbox.append(["out", me])
