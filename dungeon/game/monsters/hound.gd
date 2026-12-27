extends "res://game/monster.gd"
## Circles at the edge of what you see, then runs straight through. Into a wall, if you step aside: then it lies there. Quiet: sleeps, but hears well.
var _side := 1.0
var _wait := 0.0
func begins() -> void: _side = 1.0 if id % 2 else -1.0; _wait = 0.6 + fmod(id * 0.7, 1.2)
func think(dt: float) -> void:
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var d: Vector3 = p - h.p; d.y = 0; var far := d.length(); _wait -= dt
	if far < 2.0 and may_strike(): yaw = atan2(p.x - h.p.x, p.z - h.p.z); begin("snap"); return
	if _wait <= 0.0 and far > 3.0 and far < 9.5 and may_strike() and absf(h.p.y - p.y) < 0.6 and play.nav.clear(p, h.p, 0.4):
		yaw = atan2(p.x - h.p.x, p.z - h.p.z); var to: Vector3 = play.solid.move(p, forward() * (far + 3.0), k.r * 0.75); to.y = p.y; var l := p.distance_to(to)
		for i in 6: if play.solid.floor_at(to) < -4.0: to = p.lerp(to, 0.8)
		begin("charge", to, [int(l < far + 2.2)], maxf(0.2, p.distance_to(to) / k.moves.charge.speed)); return
	var off: float = wrapf(atan2(-d.x, -d.z) - h.yaw, -PI, PI)               # to and fro before him, and out of his sight only for a moment
	if absf(off) > 0.85: _side = -signf(off)
	var back := Vector3(-sin(h.yaw + off + _side * 0.7), 0, -cos(h.yaw + off + _side * 0.7)) * 6.0
	if (t > 3.0 or randf() < dt * 0.15) and absf(off) < 0.8: _side = -_side; t = 0.0
	walk_to(h.p + back if far < 9.0 else h.p, k.speed, dt, far > 7.0)
	if far <= 7.0: turn_to(h.p, dt, 6.0)
func strikes() -> void:
	if blow.what == "charge": _loud(p)
	else: super()
func sweeps(_s: float) -> void: if blow.what == "charge" and body_meets_me(0.7): hurt_me("charge", 8.0)
func landed() -> void:
	_wait = randf_range(1.6, 3.2); rest = 0.8
	if blow.what == "charge" and blow.x and blow.x[0] == 1 and not blow.hit: halt("open", 1.5)          # ran into a wall
func takes(from: Vector3, bits: int, dmg: float) -> float: return super(from, bits, dmg) * (1.35 if state == "open" else 1.0)
