extends "res://game/monster.gd"
## Rolls, a long way, over anybody, also its friends. Hard as stone until it has hit a wall. Quiet: is a stone.
func think(dt: float) -> void:
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length(); turn_to(h.p, dt, 3.0)
	if far < 2.6 and may_strike(): begin("drop", p); return
	if far < 12.0 and absf(h.p.y - p.y) < 0.6 and may_strike() and play.nav.clear(p, h.p, 0.5):
		yaw = atan2(p.x - h.p.x, p.z - h.p.z); var far_to: Vector3 = p + forward() * k.moves.roll.leap; var to: Vector3 = play.solid.move(p, far_to - p, k.r * 0.75); to.y = p.y
		var steps := 24
		for i in range(1, steps + 1):                                    # never into a pit, never up or down a step
			var q: Vector3 = p.lerp(to, float(i) / steps)
			if absf(play.solid.floor_at(q) - p.y) > 0.5: to = p.lerp(to, float(i - 1) / steps); break
		begin("roll", to, [int(to.distance_to(p) < k.moves.roll.leap - 0.6)], maxf(0.3, to.distance_to(p) / k.moves.roll.speed)); return
	if far > Table.near(k) + 0.25: walk_to(h.p, k.speed, dt)
	else: _idle()
func strikes() -> void:
	_loud(p)
	if blow.what == "drop": play.shake_near(p, 0.6); play.flash("slam", p, p, k.moves.drop.reach); if hits_me(p, forward(), k.moves.drop.reach, 180.0): hurt_me("drop", 5.0)
func sweeps(_s: float) -> void:
	if blow.what != "roll": return
	play.shake_near(p, 0.15)
	if body_meets_me(k.r + 0.1): hurt_me("roll", 10.0)
	if play.link.is_host():
		play.smash_near(p, 1.1)
		for m in play.monsters.values():
			if m != self and m.hp > 0.0 and not blow.x.has(m.id) and m.p.distance_to(p) < k.r + m.k.r + 0.1: blow.x.append(m.id); m.struck(45.0, (m.p - p).normalized() * 1.6, "", Table.HEAVY)
func landed() -> void:
	rest = randf_range(1.2, 2.0)
	if blow.what == "roll" and blow.x and blow.x[0] == 1: halt("open", 2.1)
func takes(from: Vector3, bits: int, dmg: float) -> float:
	var x := super(from, bits, dmg)
	return x * (1.5 if state in ["open", "stun"] or on(Table.ON.ice) or not aware() else 0.75 if bits & Table.HEAVY else 0.5)
