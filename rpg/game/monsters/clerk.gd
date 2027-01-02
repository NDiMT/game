extends "res://game/monster.gd"
## An office. FORMS fall where you stand, the STAMP comes down on whoever is near, and at two thirds and at one third it calls the next ones in. Quiet: stamps papers.
var _called := 0
var _n := 0
func think(dt: float) -> void:
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length(); turn_to(h.p, dt, 3.5)
	if _called < 2 and hp < most * [0.67, 0.34][_called] and rest <= 0.0: _called += 1; begin("next", p); return
	if far < 3.2 and may_strike(): begin("stamp"); return
	if rest <= 0.0 and far < 14.0 and (far > 3.6 or _n % 3 == 0) and play.host.turn_for(self):
		_n += 1; var l := []
		for q in play.host.heroes(): l.append(q.p)
		for i in 2 + play.spec.floor: var a := randf() * TAU; var q: Vector3 = h.p + Vector3(cos(a), 0, sin(a)) * randf_range(2.6, 4.5); q.y = play.solid.floor_at(q); if absf(q.y) < 20.0: l.append(q)
		begin("forms", p, l); return
	if far > Table.near(k) + 0.3: walk_to(h.p, k.speed, dt)
	else: _idle()
func told() -> void: if blow.what == "forms": for q in blow.x: play.zones.warn(Pack.vec(q), k.moves.forms.reach, maxf(0.1, (blow.at - play.now()) * 0.001))
func strikes() -> void:
	match blow.what:
		"stamp": super()
		"forms":
			for q in blow.x:
				var c := Pack.vec(q); play.flash("slam", c, c, k.moves.forms.reach); play.shake_near(c, 0.4)
				if play.me.alive() and Vector2(play.me.p.x - c.x, play.me.p.z - c.z).length() < k.moves.forms.reach and absf(play.me.p.y - c.y) < 1.4: hurt_me("forms")
		"next": play.feel.emit("wave", 1.0)
func meant_for_me() -> bool: return blow.x.any(func(q): return play.me.alive() and Pack.vec(q).distance_to(play.me.p) < 2.5) if blow.what == "forms" else super()
func resume() -> void: _called = int(hp < most * 0.67) + int(hp < most * 0.34)
func landed() -> void:
	rest = randf_range(1.0, 1.7)
	if blow.what == "next": play.host.spawn({"slimelet": 2, "imp": 1} if _called == 1 else {"bats": 3}, false)
