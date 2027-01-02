extends Node3D
## The Hollow one has freed: walks with the party until the floor ends, strikes what they fight, goes down on his knees when it is too much and gets up again. The host moves him, the others show it.
const Table := preload("res://game/table.gd")
const Pack := preload("res://net/pack.gd")
const Captive := preload("res://dark/events/captive.gd")
const STATES := ["idle", "walk", "wind", "strike", "after", "stun", "loose"]
const LASTS := {"wind": 0.7, "strike": 0.18, "after": 0.8, "stun": 0.9, "loose": 1.5}
const Glow := preload("res://dark/things/glow.gd")
const DMG := 22.0
const REACH := 1.5
var play: Node
var p := Vector3.ZERO
var yaw := 0.0
var state_ := "loose"
var t := 0.0
var floor_ := 0
var visual: Node3D
var hits := 4                                                   # so many blows and he goes down
var struck := 0                                                 # his own, for tests
var _down := 0.0
var _rest := 0.0
var _foe: Node = null
var _seen := {}
var _to := Vector3.ZERO
var _to_yaw := 0.0
var _step := 0.0
var _lamp := 0                                                  # a little light goes with him: one must tell him from those he looks like
var _lit: Object = null

func setup(play_: Node, at: Vector3, yaw_: float) -> void:
	play = play_; p = at; yaw = yaw_; floor_ = play.spec.floor; _to = p; _to_yaw = yaw; name = "Ally"
	visual = play.bare.figure() if play.bare else Captive.new(); add_child(visual)
	if play.bare: visual.setup(7)
	else: visual.setup(7, 1.0); visual.add_to_group("dark_bodies")
	_show()
func leave() -> void:
	if _lamp and is_instance_valid(_lit) and _lit == play.view: Glow.remove(play.view.light, _lamp)
	queue_free()
func enter(s: String) -> void: state_ = s; t = 0.0
func follow() -> void:                                           # a new room: he comes in behind them
	var d: Dictionary = play.room.doors[0]; p = play.Room.from_door(d, Vector3(0.9, 0, -0.9)); p.y = play.solid.floor_at(p); _to = p; hits = 4; _down = 0.0; _foe = null; _seen.clear(); enter("idle")
func up() -> Array: return [{"id": "ally.", "p": p, "yaw": yaw, "bits": 0}] if _foe != null and is_instance_valid(_foe) and state_ != "stun" else []

func host_tick(dt: float) -> void:
	t += dt; _rest -= dt
	if state_ == "loose":
		if t > LASTS.loose: enter("idle")
		return
	if _down > 0.0:
		_down -= dt; if _down <= 0.0: hits = 4; enter("idle")
		return
	_felt()
	if _down > 0.0: return
	if state_ == "wind":
		if _foe == null or not is_instance_valid(_foe) or _foe.hp <= 0.0: enter("idle")
		else:
			_turn(_foe.p, dt)
			if t > LASTS.wind: enter("strike"); _hit(_foe)
		return
	if state_ == "strike": if t > LASTS.strike: enter("after"); return
	if state_ == "after": if t > LASTS.after: enter("idle"); _rest = 0.5; return
	if state_ in ["strike", "after"]: return
	_foe = _whom()
	if _foe:
		if _flat(_foe.p) < _foe.k.r + REACH: _turn(_foe.p, dt); if _rest <= 0.0 and absf(_foe.p.y - p.y) < 1.4: enter("wind"); play.events.sound("hollow_draw", p)
		else: _stand()
		if _flat(_foe.p) >= _foe.k.r + REACH: _go(_foe.p, 4.2, dt)
		return
	var h := _whose()
	if h.is_empty(): _stand(); return
	if _flat(h.p) > 17.0 or absf(h.p.y - p.y) > 6.0: _catch_up(h)
	elif _flat(h.p) > (2.4 if state_ == "walk" else 3.6): _go(h.p, 5.6 if _flat(h.p) > 5.0 else 3.4, dt)
	else: _stand(); _turn(h.p, dt * 0.4)
func _stand() -> void: if state_ != "idle": enter("idle")
func _flat(q: Vector3) -> float: return Vector2(q.x - p.x, q.z - p.z).length()
func _turn(q: Vector3, dt: float) -> void: yaw = rotate_toward(yaw, atan2(p.x - q.x, p.z - q.z), dt * 6.0)
func _go(q: Vector3, speed: float, dt: float) -> void:
	if state_ != "walk": enter("walk")
	var way: Vector3 = play.nav.toward(p, q, 0.3); var d := Vector3(way.x - p.x, 0, way.z - p.z); _turn(way, dt)
	if d.length() > 0.02: p = play.solid.move(p, d.normalized() * minf(speed * dt, d.length()), 0.34)
	var f: float = play.solid.floor_at(p); p.y = f if f >= p.y else maxf(f, p.y - 9.0 * dt)
	if p.y < -4.0: var h := _whose(); if not h.is_empty(): _catch_up(h)
func _catch_up(h: Dictionary) -> void:                            # out of a hole, or from far behind: to their backs
	var q: Vector3 = play.solid.resolve(h.p + Vector3(sin(h.yaw), 0, cos(h.yaw)) * 2.4, 0.4); q.y = play.solid.floor_at(q); p = q if absf(q.y - h.p.y) < 1.0 and play.solid.sees(h.p + Vector3.UP, q + Vector3.UP) else h.p
func _whose() -> Dictionary:
	var o := {}; var bd := INF
	for h in play.host._real(play.host.heroes()): if _flat(h.p) < bd: bd = _flat(h.p); o = h
	return o
func _whom() -> Node:                                            # who is awake and near, for he wakes nobody
	var best: Node = null; var bd := 10.0; var h := _whose()
	if h.is_empty() or _flat(h.p) > 14.0: return null
	for m in play.monsters.values():
		if m.hp <= 0.0 or not m.aware() and m.kind != "grave" or m.state == "rise" or m.low() > p.y + 1.6: continue
		var d := _flat(m.p); if d < bd and play.solid.sees(p + Vector3.UP * 1.4, m.middle()): bd = d; best = m
	return best
func _hit(m: Node) -> void:
	play.events.sound("swing", p)
	if _flat(m.p) > m.k.r + REACH + 0.7: return
	var x: float = DMG * Table.tougher(1, play.spec.at, play.spec.floor) * m.takes(p, 0, DMG); struck += 1; m.struck(x, Vector3(m.p.x - p.x, 0, m.p.z - p.z).normalized() * 0.5, ""); play.events.sound("hit", m.p)
	if m.hp <= 0.0: pass
func _felt() -> void:                                            # a blow meant for him
	for m in play.monsters.values():
		if m.target != "ally." or m.blow.is_empty() or play.now() < m.blow.at or _seen.get(m.id, 0) == m.blow.at: continue
		_seen[m.id] = m.blow.at
		if _flat(m.p) > m.k.r + 3.0: continue
		hits -= 1; play.events.sound("hollow_groan", p)
		if hits <= 0: _down = 8.0; _foe = null; enter("stun"); play.events.sound("rattle", p)

func state() -> Array: return [snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01), roundi(yaw * 100), STATES.find(state_), snappedf(t, 0.02)]
func hear(a: Array) -> void:
	_to = Pack.vec(a); _to_yaw = Pack.num(a[3]) * 0.01; var s: String = STATES[clampi(Pack.whole(a[4]), 0, STATES.size() - 1)]
	if s != state_ or absf(Pack.num(a[5]) - t) > 0.5: state_ = s; t = Pack.num(a[5])
func tick(dt: float) -> void:
	if not play.link.is_host():
		t += dt; if p.distance_to(_to) > 5.0: p = _to
		p = p.lerp(_to, minf(1.0, dt * 9.0)); yaw = lerp_angle(yaw, _to_yaw, minf(1.0, dt * 9.0))
	else: _to = p; _to_yaw = yaw
	if state_ == "walk": _step += dt; if _step > 0.42: _step = 0.0; play.events.sound("rattle", p, -6.0)
	_show()
func _show() -> void:
	position = p; rotation.y = yaw + PI; visual.visible = p.distance_to(play.me.p) > 0.6
	if not play.bare and play.view:
		if _lit != play.view: _lit = play.view; _lamp = Glow.lamp(play.view.light, p, Color(1.0, 0.86, 0.56), 1.5, 2.8, 0.3, true)
		Glow.move(play.view.light, _lamp, p + Vector3(-sin(yaw) * 0.35, 1.25, -cos(yaw) * 0.35))
	var l: float = LASTS.get(state_, 0.0); visual.set_state(state_, clampf(t / l, 0.0, 1.0) if l > 0.0 else t * 1.5)
