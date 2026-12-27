extends "res://game/monster.gd"
## An eye that keeps its distance and shoots. While it glows it is wide open: a hard hit then puts it out. Quiet: looks slowly from side to side.
var _look := 0.0
var _n := 0
var _took := 0.0
func begins() -> void: _look = yaw
func quiet(dt: float) -> void: yaw = _look + sin(play.now() * 0.0007 + id) * 1.1 if suspicious < 0.4 else yaw
func think(dt: float) -> void:
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var d: Vector3 = p - h.p; d.y = 0; var far := d.length(); var sees: bool = play.solid.sees(head(), h.p + Vector3.UP * 1.3); turn_to(h.p, dt, 4.0)
	if play.solid.floor_at(p) < -50.0: walk_to(h.p, k.speed * 1.6, dt, false); return     # over a pit nobody can reach it: it comes back first
	if sees and far < 17.0 and may_strike():
		_n += 1; _took = 0.0; yaw = atan2(p.x - h.p.x, p.z - h.p.z); begin("sweep" if _n % 3 == 0 else "eye", p, [h.id]); return
	var off: float = wrapf(atan2(-d.x, -d.z) - h.yaw, -PI, PI)               # it wants to be looked at
	if absf(off) > 1.0 and far < 12.0: walk_to(about(h, h.p + Vector3(-sin(h.yaw + signf(off) * 0.6), 0, -cos(h.yaw + signf(off) * 0.6)) * maxf(far, 6.0)), k.speed * 1.2, dt, false)
	elif far < 6.0: walk_to(p + d.normalized().rotated(Vector3.UP, 0.6 if id % 2 else -0.6) * 3.0, k.speed * 1.3, dt, false)
	elif not sees or far > 13.0: walk_to(play.nav.toward(p, h.p, 0.4), k.speed, dt, false)
	else: walk_to(p + d.normalized().rotated(Vector3.UP, PI * 0.5 if id % 2 else -PI * 0.5) * 2.0, k.speed * 0.5, dt, false)
func every_tick(dt: float) -> void:                              # it follows its victim with its eye until shortly before
	if not blow.is_empty() and state == "wind" and blow.wind - t > 0.3:
		var q := _victim()
		if q != Vector3.INF: blow.yaw = atan2(p.x - q.x, p.z - q.z); yaw = lerp_angle(yaw, blow.yaw, 0.2)
	super(dt)
func _victim() -> Vector3:
	var who: Variant = Pack.at(blow.x, 0, "")
	if who == play.link.me: return play.me.p
	return play.others[who].p if play.others.has(who) else Vector3.INF
func strikes() -> void:                                         # aimed at where he will be; who changes his mind is missed
	_loud(p); var q := _victim(); var from := head() + Vector3(-sin(blow.yaw), 0, -cos(blow.yaw)) * 0.6
	var dir := Vector3(-sin(blow.yaw), 0, -cos(blow.yaw)); var n: String = blow.what; var s: float = k.moves[n].speed
	if q != Vector3.INF: dir.y = clampf((q.y + 1.1 - from.y) / maxf(1.0, Vector2(q.x - from.x, q.z - from.z).length()), -0.6, 0.6)
	for a in ([0.0] if n == "eye" else [-26.0, -13.0, 0.0, 13.0, 26.0]): play.shots.fire({"kind": "eye", "from": from, "dir": dir.rotated(Vector3.UP, deg_to_rad(a)), "speed": s, "life": 2.2, "dmg": harm(n), "foe": true, "who": id, "r": 0.2})
func head() -> Vector3: return p + Vector3.UP * (up + k.h * 0.85)
func landed() -> void: rest = randf_range(1.2, 2.2)
func felt(dmg: float, _by: String, _bits: int) -> void:
	if state == "wind": _took += dmg; if _took > most * 0.22 and rule == "": halt("stun", 1.3); rest = 1.0
func takes(from: Vector3, bits: int, dmg: float) -> float: return super(from, bits, dmg) * (1.6 if state == "wind" else 1.0)
