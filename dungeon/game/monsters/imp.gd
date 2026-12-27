extends "res://game/monster.gd"
## Snatches gold and runs with it. Catch it and it gives back more. Quiet: walks up and down and counts.
var _home := Vector3.INF
var _to := Vector3.ZERO
var _hide := Vector3.INF
var _fled := 0.0
func quiet(dt: float) -> void:
	if _home == Vector3.INF: _home = p; _to = p
	if state == "sleep" and t > 1.6: _to = _home + Vector3(cos(t + id), 0, sin(t + id)).normalized() * 1.8 if _to.distance_to(_home) < 0.3 else _home; enter("pace")
	elif state == "pace":
		var q := p; _walk((Vector3(_to.x - p.x, 0, _to.z - p.z)).limit_length(1.0).normalized() * 1.2 * dt); turn_to(_to, dt, 5.0)
		if Vector2(_to.x - p.x, _to.z - p.z).length() < 0.25 or t > 2.5 or q.distance_to(p) < 0.002: enter("sleep")
func think(dt: float) -> void:
	if not bag.is_empty(): _run(dt); return
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length()
	if far < 2.5 and may_strike(): yaw = atan2(p.x - h.p.x, p.z - h.p.z); begin("snatch"); return
	if rest > 0.0 and far < 4.0: walk_to(p + (p - h.p).normalized().rotated(Vector3.UP, 0.9 if id % 2 else -0.9) * 3.0, k.speed * 0.8, dt)       # in and out again
	elif far > Table.near(k) + 0.2: walk_to(about(h, h.p), k.speed, dt)
	else: _idle(); turn_to(h.p, dt, 6.0)
func _run(dt: float) -> void:
	_fled += dt; var near := INF
	for h in play.host.heroes(): near = minf(near, h.p.distance_to(p))
	if _hide == Vector3.INF or (p.distance_to(_hide) < 1.0 and near < 6.0) or t > 4.0:
		var best := -INF; t = 0.0
		for q in play.host.places():
			var d := 99.0
			for h in play.host.heroes(): d = minf(d, h.p.distance_to(q))
			d = minf(d, 14.0) - p.distance_to(q) * 0.25 + randf()
			if d > best: best = d; _hide = q
	walk_to(_hide, k.speed * 1.15, dt)
	if state == "walk": state = "flee"
	if _fled > 11.0 and near > 7.0: play.host.vanish(self)
func strikes() -> void:
	_loud(p); var a: Dictionary = k.moves.snatch; var dir := Vector3(-sin(blow.yaw), 0, -cos(blow.yaw))
	if hits_me(blow.from - dir * 0.3, dir, a.reach + a.leap + 0.3, a.arc) and hurt_me("snatch"): play.steal(self, 12)
func landed() -> void: rest = randf_range(1.3, 2.2)
