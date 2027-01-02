extends "res://game/monster.gd"
## A dead soldier with sword and shield, the common one of a corridor. Shuffles, waits its turn behind the shield, then remembers how it is done: a LUNGE from three metres, a CHOP from near.
## From the front the shield takes nearly everything, until a heavy blow, a bash, a stun or enough of anything opens it. While it strikes and after it, the shield is down.
## One in three gets up again, once, where it fell; not when it burned, froze or was crushed. Quiet: stands bent and forgets what it came for.
const CAUGHT := 0.16                                            # what goes through the shield
const WEARS := 0.4                                              # so much of its life, caught, and the arm gives way
var again := false                                              # it has fallen once already
var _worn := 0.0
var _n := 0
var _side := 1.0
func begins() -> void: _side = 1.0 if id % 2 else -1.0; _n = id
func guards() -> bool: return aware() and state in ["idle", "walk", "guard"] and not on(Table.ON.ice)
func quiet(dt: float) -> void: if fmod(t + id * 1.7, 7.0) < 1.2: yaw += dt * 0.5 * _side      # half a turn, and it has forgotten why
func think(dt: float) -> void:
	_worn = maxf(0.0, _worn - dt * most * 0.03); var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	if not turn:
		if slot != Vector3.INF and _stands: slot = play.host.beside(self, h, _side * dt * 0.22)      # it does not stand still: half a step, and half a step
		wait_for(h, dt, "guard"); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length(); turn_to(h.p, dt, 4.0)
	if may_strike() and absf(h.p.y - p.y) < 1.2 and play.solid.sees(middle(), h.p + Vector3.UP):
		if far < 2.2: _n += 1; yaw = atan2(p.x - h.p.x, p.z - h.p.z); begin("chop"); return
		if far < 3.9 and _n % 3 != 0 and play.nav.clear(p, h.p, 0.3): _n += 1; yaw = atan2(p.x - h.p.x, p.z - h.p.z); begin("lunge"); return
	if far > Table.near(k) + 0.3: walk_to(about(h, h.p), k.speed, dt)
	elif state != "guard": enter("guard")
func landed() -> void: rest = randf_range(0.7, 1.5); _n += int(blow.hit)
func takes(from: Vector3, bits: int, dmg: float) -> float:
	var x := super(from, bits, dmg)
	return x * CAUGHT if guards() and in_front(from, 75.0) and not bits & (Table.HEAVY | Table.STUN | Table.FREEZE) else x
func felt(dmg: float, by: String, bits: int) -> void:          # host: does the shield hold?
	if dmg <= 1.0 or not guards(): return
	var from: Vector3 = play.me.p if by == play.link.me else play.others[by].p if play.others.has(by) else p
	if not in_front(from, 80.0) or from == p: return
	if bits & (Table.HEAVY | Table.STUN | Table.FREEZE): _open(1.5)
	else:
		_worn += dmg / CAUGHT
		if _worn > most * WEARS: _open(1.2)
func _open(s: float) -> void: _worn = 0.0; rest = maxf(rest, 0.4); if state != "open" and ice <= 0.0: halt("open", s)
func died_here() -> void:
	if not again and burn <= 0.0 and ice <= 0.0 and hash([id, play.spec.seed]) % 3 == 0: play.host.comes_back(self)
