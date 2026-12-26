extends RefCounted
## A bad line on purpose: wraps another transport. lag and jitter in ms (one way, on what comes in), loss 0..1.
var under: RefCounted
var lag := 0.0
var jitter := 0.0
var loss := 0.0
var inbox := []
var most: int: get = _most
var state: String: get = _state
var why: String: get = _why
var me: String: get = _me
var _held := []
func _init(t: RefCounted, lag_: float, jitter_: float, loss_: float) -> void: under = t; lag = lag_; jitter = jitter_; loss = loss_
func _most() -> int: return under.most
func _state() -> String: return under.state
func _why() -> String: return under.why
func _me() -> String: return under.me
func open(code: String, create: bool) -> void: under.open(code, create)
func send(b: PackedByteArray) -> void: under.send(b)
func close() -> void: under.close()
func poll(dt: float) -> void:
	under.poll(dt); var now := Time.get_ticks_msec()
	for m in under.inbox:
		if m[0] == "msg" and randf() < loss: continue
		_held.append([now + (lag + randf() * jitter if m[0] == "msg" else lag), m])
	under.inbox.clear()
	var keep := []
	for h in _held:
		if h[0] <= now: inbox.append(h[1])
		else: keep.append(h)
	_held = keep
