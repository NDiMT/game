extends RefCounted
## What a class can do: attack, two skills, what its dodge leaves behind. One file per class extends this. Runs only for the hero of this machine.
##   override attack(dt), skill1(), skill2(), dodged(dir), block(...), enter()
##   cool / wait {slot: s left / s in all}, charges {slot: n} for what is counted, ready(slot)
const T := preload("res://game/table.gd")
const Items := preload("res://game/items.gd")
const SLOTS := ["skill1", "skill2"]
var play: Node
var me: Node
var kit: RefCounted
var input: Node
var cool := {"skill1": 0.0, "skill2": 0.0}
var wait := {"skill1": 1.0, "skill2": 1.0}
var charges := {}
var swing := 0.0                                               # s until the next blow
var count := 0                                                 # blows or shots so far
var _told := 0                                                 # of them, what game/powers.gd knows
var soft := 1.0                                                 # how much of the next blow gets through when block() says no (a shield pushed aside takes half)
var want := {"skill1": 0.0, "skill2": 0.0}                    # pressed a little too early
var early := 0.0                                               # the same for the blow: a quick tap is never lost

func setup(me_: Node) -> void: me = me_; play = me.play; kit = me.kit; input = me.input
func enter() -> void: pass                                      # a new room
func ready(slot: String) -> bool: return cool[slot] <= 0.0
func left(slot: String) -> float: return clampf(cool[slot] / maxf(wait[slot], 0.01), 0.0, 1.0)      # for the buttons: 0 = ready
func spend(slot: String, s: float) -> void: wait[slot] = s * kit.cool(); cool[slot] = wait[slot]; kit.tell("skill")
func speed() -> float: return 1.0                               # what the class does to one's walk now
func dodge_far() -> float: return maxf(0.35, 1.0 + kit.s("dodge"))
func dodged(_dir: Vector3) -> void: pass
func dodging(_dt: float) -> void: pass
func stop() -> void: pass                                       # dead or swallowed: lets go of whatever the hands hold
func block(_from: Vector3, _who: Node, _shot: Dictionary, _dmg: float) -> bool: return false          # true: nothing gets through
func gauge() -> float: return 0.0                                # 0..1 the one thing this class gathers: seen in the hands, on the button and by friends
func word() -> Array: return []                                  # what the first skill's button says now: [word, 0 quiet 1 now 2 at once]
func calm() -> bool: return not me.dodging()                     # may strike now
func strikes() -> bool:                                          # the plain attack falls due in this very frame
	if swing > 0.0 or not calm() or not me.held.is_empty() or not (input.attack or early > 0.0): return false
	early = 0.0; return true

func tick(dt: float) -> void:
	var f := dt * (2.0 if kit.has("borrowed") and me.life < me.most * 0.4 else 1.0)
	swing = maxf(0.0, swing - dt); early = 0.3 if input.pressed("attack") else maxf(0.0, early - dt)
	for s in SLOTS:
		cool[s] = maxf(0.0, cool[s] - f); want[s] = maxf(0.0, want[s] - dt)
		if input.pressed(s): want[s] = 0.3
	if me.held.is_empty():
		for s in SLOTS:
			if want[s] > 0.0 and ready(s) and calm(): want[s] = 0.0; call(s)
	attack(dt)
	if count != _told: _told = count; if count > 0: kit.pow.began()
func attack(_dt: float) -> void: pass
func skill1() -> void: pass
func skill2() -> void: pass

# ------------------------------------------------------------------ helpers
func bits() -> int: return T.ELEMENTS.get(kit.weapon.elem, 0) | int(kit.weapon.get("bits", 0))
func learned() -> float: return kit.weapon.up      # what mage and cleric cast grows with what they hold
func dmg() -> float: return kit.weapon.dmg * kit.weapon.up
func act(n: String) -> void: me.hands.act(n); me.do(n); play.feel.emit("swing", 1.0)
## Direction of a shot: the way one looks, bent towards whoever is nearly in the middle, and ahead of him
func toward(speed_: float, angle := 7.0, far := 24.0) -> Vector3:
	var eye: Vector3 = muzzle(); var dir: Vector3 = me.aim(); var t: Node = play.aimed(me.eye(), dir, far, angle)
	if t == null:
		var k: float = play.solid.ray(me.eye(), me.eye() + dir * 30.0)
		return (me.eye() + dir * maxf(30.0 * k, 3.0) - eye).normalized()
	var to: Vector3 = t.middle(); to += t.vel * minf(eye.distance_to(to) / speed_, 0.6)
	return (to - eye).normalized()
func muzzle() -> Vector3: return me.eye() + Vector3(cos(me.yaw), 0, -sin(me.yaw)) * 0.16 - Vector3.UP * 0.14
func shoot(d: Dictionary) -> Dictionary:
	if not d.has("from"): d.from = muzzle()
	if not d.has("dir"): d.dir = toward(d.speed)
	kit.pow.shape(d)
	return play.shots.fire(d)
func ground(far: float) -> Vector3:                              # the place on the floor one looks at, at most so far away; in front of a wall, never in a pit
	var a: Vector3 = me.eye(); var d: Vector3 = me.aim(); var t: Node = play.aimed(a, d, far, 12.0)
	var to: Vector3
	if t: to = t.p
	else:
		var k: float = play.solid.ray(a, a + d * 26.0, false); to = a + d * 26.0 * k * 0.98
	var flat := Vector3(to.x - me.p.x, 0, to.z - me.p.z).limit_length(far)
	for i in 12:
		var q: Vector3 = me.p + flat * (1.0 - i / 12.0); var f: float = play.solid.floor_at(q)
		if f > -10.0 and f < 50.0: q.y = f; q = play.solid.resolve(q, 0.36); q.y = play.solid.floor_at(q); return q
	return me.p
func turned(d: Vector3, deg: float) -> Vector3: return d.rotated(Vector3.UP, deg_to_rad(deg))
