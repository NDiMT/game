extends RefCounted
## Empty stand-ins for everything one sees, a clock that runs as fast as the machine can, and a line inside one process: for tools/sim.gd and tests.
const W := preload("res://tools/sim_world.gd")

class Figure extends Node3D:                                    # any picture: takes every call, shows nothing
	var anchors := {}
	var tall := 1.5
	func _init() -> void: anchors = {"head": self, "arm": self, "mouth": self, "hand": self}
	func setup(_a: Variant = null, _b: Variant = null) -> void: pass
	func act(_a: Variant, _b: Variant = null) -> void: pass
	func set_state(_a: String, _k: float) -> void: pass
	func hurt(_d := Vector3.ZERO) -> void: pass
	func die() -> void: queue_free()
	func gone(_h := false) -> void: queue_free()
	func age(_k: float) -> void: pass
	func reach(_r: float) -> void: pass
	func burst(_p: Vector3, _n: int, _s := 4.0) -> void: pass
	func bite() -> void: pass
	func arm(_i: String) -> void: pass
	func carry(_o: bool) -> void: pass
	func pose(_a: float, _b: float, _c: float, _d: float) -> void: pass
	func move(_a: float, _b: float, _c: Vector2, _d: float, _e: float) -> void: pass
	func show_hands(_o: bool) -> void: pass
	func smash() -> void: queue_free()

class Lamp extends RefCounted:
	func add(_p: Vector3, _s: float, _t := 0.0) -> int: return 0
	func move(_i: int, _p: Vector3) -> void: pass
	func remove(_i: int) -> void: pass
	func tick(_d: float, _e: Vector3) -> void: pass

class View extends Node3D:
	var things := {}
	var light := Lamp.new()
	func setup(_r: Dictionary) -> void: pass
	func fill(r: Dictionary) -> void: for t in r.things: var f := Figure.new(); add_child(f); things[t.id] = f
	func step(_b := 0) -> bool: return true
	func activate() -> void: pass
	func door(_i: int, _o: bool) -> void: pass
	func far(_i: int, _o: bool) -> void: pass
	func bars(_d: bool) -> void: pass
	func smash(i: int) -> void: if things.has(i): things[i].queue_free(); things.erase(i)

class Bare extends RefCounted:
	func figure() -> Node3D: return Figure.new()
	func view(r: Dictionary) -> Node3D: var v := View.new(); v.fill(r); return v

class Look extends Node:
	var world := Node3D.new()
	var cam := Camera3D.new()
	var hud := Control.new()
	var pain := 0.0
	var fade := 0.0
	var flash := 0.0
	var fov := 60.0
	var art := Vector2i(422, 195)
	func _init() -> void: cam.rotation_order = EULER_ORDER_YXZ; add_child(world); world.add_child(cam); add_child(hud)
	func theme(_f: int) -> void: pass

class Line extends RefCounted:                                  # a transport, see net/offline.gd
	var state := "closed"
	var why := ""
	var me := ""
	var inbox := []
	var most := 2900
	var lag := 0.0
	var jitter := 0.0
	var loss := 0.0
	var held := []
	func _init(id: String, lag_: float, jitter_: float, loss_: float) -> void: me = id; lag = lag_; jitter = jitter_; loss = loss_
	func open(_c: String, _n: bool) -> void:
		state = "up"
		for o in W.bus.values(): o.inbox.append(["in", me]); inbox.append(["in", o.me])
		W.bus[me] = self
	func send(b: PackedByteArray) -> void:
		for o in W.bus.values(): if o != self and randf() >= loss: o.held.append([W.clock + int(lag + randf() * jitter), me, b])
	func poll(_d: float) -> void:
		var keep := []
		for h in held:
			if h[0] <= W.clock: inbox.append(["msg", h[1], h[2]])
			else: keep.append(h)
		held = keep
	func close() -> void:
		state = "closed"; W.bus.erase(me)
		for o in W.bus.values(): o.inbox.append(["out", me])

class SimLink extends "res://net/link.gd":
	func now() -> int: return W.clock
