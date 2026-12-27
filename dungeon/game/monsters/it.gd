extends "res://game/monster.gd"
## IT, the pile with the mouth, wearing pieces of you. Turns slowly: what it eats and what it throws is in front, its soft side is behind. After a bite, a spit or a leap the mouth stays open a moment: then it hurts.
## 1 it hunts whoever hurt it most. 2 it closes up and grows roots in the corners; whoever pulls at them has it on his back, unless somebody else keeps it busy.
## 3 faster, two shocks, and it swallows.
var part := 1
var _n := 0
var _roots := 0
var _threat := {}
func quiet(_dt: float) -> void: pass
func wakes() -> String: return "rise"                           # he gets up from his seat, and there is time to see it
func takes(from: Vector3, bits: int, dmg: float) -> float:
	var x := super(from, bits, dmg)
	if _shut(): return x * 0.12
	if state == "open": return x * 1.7
	return x * (0.8 if in_front(from, 70.0) else 1.35)
func _shut() -> bool: return play.monsters.values().any(func(m): return m.kind == "grave" and m.hp > 0.0)
func felt(dmg: float, by: String, _bits: int) -> void:
	_threat[by] = _threat.get(by, 0.0) + dmg * (6.0 if _shut() else 1.0)
	if part == 1 and hp < most * 0.66: part = 2; _grow()
	elif part == 2 and hp < most * 0.33: part = 3; rest = 0.4; play.link.tell("say", ["It is hungry"])
func root_hit(by: String, dmg: float) -> void: _threat[by] = _threat.get(by, 0.0) + dmg * 1.5
func _grow() -> void:
	_roots = clampi(1 + play.link.seats.size(), 2, 4); play.link.tell("say", ["It grows roots"]); halt("stun", 0.6)
	var l: Array = play.host.places(); l.sort_custom(func(a, b): return a.distance_to(p) > b.distance_to(p)); var got := []
	for far in [9.0, 6.0, 3.0, 0.0]:
		for q in l: if got.size() < _roots and got.all(func(g): return g.distance_to(q) > far) and not got.has(q): got.append(q)
	for q in got: play.host.born("grave", q, self)
func root_gone() -> void: if not _others_left(): halt("open", 6.0); play.link.tell("say", ["Now"])
func _others_left() -> bool: return play.monsters.values().any(func(m): return m.kind == "grave" and m.hp > 0.0)
func prey() -> Dictionary:
	var best := {}; var bd := -INF
	for h in play.host.heroes():
		if h.bits & 17: continue
		var x: float = _threat.get(h.id, 0.0) * 0.02 - h.p.distance_to(p) * 0.45 + (6.0 if h.bits & 2 else 0.0) + (1.5 if h.id == target else 0.0)
		if x > bd: bd = x; best = h
	target = best.get("id", "")
	return best
func think(dt: float) -> void:
	for i in _threat: _threat[i] *= 1.0 - dt * 0.12
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length(); var q := 0.8 if part == 3 else 1.0
	turn_to(h.p, dt, k.turn * (1.25 if part == 3 else 1.0))
	if rest <= 0.0:
		_n += 1; var front := in_front(h.p, 38.0)
		if part == 3 and _n % 4 == 0 and front and far < 9.0 and far > 2.4: begin("swallow", p, [], -1.0, q); return
		if far > 8.5 and (_n % 2 == 0 or part == 2): _jump(h.p, q); return
		if _n % 3 == 0 or (far < 3.6 and not front and _n % 2): begin("stomp", p, [2 if part == 3 else 1], -1.0, q); return
		if far < 5.2 and front: begin("bite", null, [], -1.0, q); return
		if far >= 4.4 and front: begin("spit", p, [2 + 2 * part + play.link.seats.size() / 2], -1.0, q); return
		_n -= 1
	if far > 3.4: walk_to(h.p, k.speed * (1.35 if part == 3 else 1.0), dt, false)
	else: _idle()
func _jump(to: Vector3, q: float) -> void:
	var d := Vector3(to.x - p.x, 0, to.z - p.z); d = d.limit_length(clampf(d.length() - 1.4, 0.0, 11.0)); var e := p + d                    # down before him, not on his head
	for i in 10:
		if absf(play.solid.floor_at(e)) < 20.0 and play.solid.fits(Vector3(e.x, play.solid.floor_at(e), e.z), 1.0): break
		e = p + d * (1.0 - (i + 1) * 0.1)
	e.y = play.solid.floor_at(e); begin("leap", e, [], -1.0, q)
func told() -> void: if blow.what == "leap": play.zones.warn(blow.to, k.moves.leap.reach, maxf(0.1, (blow.at - play.now()) * 0.001 + blow.dur))
func strikes() -> void:
	var f := Vector3(-sin(blow.yaw), 0, -cos(blow.yaw))
	match blow.what:
		"bite": super()
		"stomp":
			_loud(p); play.shake_near(p, 0.8)
			for i in Pack.whole(Pack.at(blow.x, 0), 1): play.waves.append({"p": p, "t": -0.75 * i, "speed": k.moves.stomp.speed, "far": k.moves.stomp.reach, "dmg": harm("stomp"), "who": id, "done": false})
		"spit":
			_loud(p); var n: int = clampi(Pack.whole(Pack.at(blow.x, 0), 5), 1, 13)
			for i in n: play.shots.fire({"kind": "bone", "from": p + Vector3.UP * 2.1 + f * 1.8, "dir": (f + Vector3.DOWN * 0.12).rotated(Vector3.UP, deg_to_rad((i - (n - 1) * 0.5) * 64.0 / n)), "speed": k.moves.spit.speed * (1.0 + 0.12 * (i % 2)), "life": 2.4, "dmg": harm("spit"), "foe": true, "who": id, "r": 0.25})
		"swallow":
			_loud(p); play.flash("spark", p + Vector3.UP * 2.3, p + f * k.moves.swallow.far + Vector3.UP, 2.0); var d: Vector3 = play.me.p - p; d.y = 0; var a := d.dot(f)
			if play.me.alive() and a > 0.0 and a < k.moves.swallow.far and (d - f * a).length() < k.moves.swallow.reach and hurt_me("swallow"): play.me.swallowed(id)
func sweeps(s: float) -> void:
	if blow.what == "leap":
		up = sin(PI * clampf(s / blow.dur, 0.0, 1.0)) * 2.5
		if s >= blow.dur - 0.02 and not blow.has("down"):
			blow.down = true; up = 0.0; play.shake_near(blow.to, 1.0); play.flash("slam", blow.to, blow.to, k.moves.leap.reach)
			if play.me.alive() and Vector2(play.me.p.x - blow.to.x, play.me.p.z - blow.to.z).length() < k.moves.leap.reach: hurt_me("leap", 9.0)
func meant_for_me() -> bool:
	if blow.what != "swallow": return super()
	var d: Vector3 = play.me.p - p; d.y = 0; return play.me.alive() and d.dot(forward()) > 0.0 and (d - forward() * d.dot(forward())).length() < 2.0
func resume() -> void:                                          # another machine goes on with it
	part = 1 if hp >= most * 0.66 else 2 if _shut() or hp >= most * 0.33 else 3
func every_tick(dt: float) -> void:
	if "rage" in visual: visual.rage = move_toward(visual.rage, 0.0 if hp >= most * 0.66 else 0.35 if hp >= most * 0.33 else 1.0, dt * 0.5)
	if "shut" in visual: visual.shut = move_toward(visual.shut, 1.0 if _shut() else 0.0, dt * 1.5)      # he feeds: nothing gets between his ribs
	super(dt)
func landed() -> void:
	up = 0.0; rest = randf_range(0.7, 1.2) * (0.6 if part == 3 else 1.0)
	if blow.what == "bite": halt("open", 1.7 if part < 3 else 1.3)
	elif blow.what == "spit": halt("open", 1.2)                       # those who stand far off get their moment too
	elif blow.what == "leap": halt("open", 1.4 if part < 3 else 1.0)
