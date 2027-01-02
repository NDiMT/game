extends RefCounted
## A STANCE: what the hands do with what they hold (rules.stance()): attack, OTHER (skill1) and the spell of its own (skill2). One file each extends this; player.gd keeps one of each kind for good. Runs only for the hero of this machine.
##   override attack(dt), skill1(), skill2(), dodged(dir), block(...), enter()
##   With the rules (me.rules) the button skill1 is OTHER of the stance and skill2 the spell chosen for this hand, whoever's it is: rules.cast() says yes or no and what it costs, `harder` what the gauge adds.
##   Without them (rooms of Dead Party): cool / wait {slot: s left / s in all}. charges {slot: n} for what is counted, ready(slot)
const T := preload("res://game/table.gd")
const Items := preload("res://game/items.gd")
const SLOTS := ["skill1", "skill2"]
const Arms := preload("res://rules/arms.gd")
const OWN := {"shield": "skill1", "leap": "skill2", "snare": "skill1", "volley": "skill2", "ring": "skill1", "fireball": "skill2", "circle": "skill1", "light": "skill2"}      # a spell and its place in its stance
const FOREIGN := 0.75                                          # what is held is worth so much to a spell of another stance
var play: Node
var me: Node
var kit: RefCounted
var input: Node
var stance := "knight"
var harder := 1.0                                              # what heat or embers have added to the spell under way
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
func spell_of(slot: String) -> String: return "" if me.rules == null else me.rules.other() if slot == "skill1" else me.rules.spell()      # what this button does now
func ready(slot: String) -> bool: return cool[slot] <= 0.0 and (me.rules == null or me.rules.ready(spell_of(slot)))
func left(slot: String) -> float:                              # for the buttons: 0 = ready
	var x := clampf(cool[slot] / maxf(wait[slot], 0.01), 0.0, 1.0); return x if me.rules == null else maxf(x, me.rules.bars.left(spell_of(slot)))
func secs(slot: String) -> float: return cool[slot] if me.rules == null else maxf(cool[slot], me.rules.bars.wait.get(spell_of(slot), 0.0))      # the same in seconds
func spend(slot: String, s: float) -> void:                    # with the rules only the shield waits by itself; the others have paid already (press)
	if me.rules == null or stance == "knight" and slot == "skill1": wait[slot] = s * kit.cool(); cool[slot] = wait[slot]
	kit.tell("skill")
func lands() -> void: if me.rules and _warmed != count: _warmed = count; me.rules.warm()      # a plain blow has met somebody: heat, embers, once a blow
var _warmed := 0
func strong() -> bool: return me.rules == null or me.rules.strong()      # is there strength in a third blow, a great sweep, a full pull?
func press(slot: String) -> void:
	if me.rules == null: call(slot); return
	var id := spell_of(slot); if id == "shield": call(slot); return
	var c: Dictionary = me.rules.cast(id); if c.is_empty(): return
	var a: RefCounted = me.stance_of(Arms.spell(id).stance); a.harder = 1.0 + c.harder; a.call(OWN[id])
func _poor(slot: String) -> void:                              # pressed, and there is nothing to pay it with
	if me.rules == null or cool[slot] > 0.0 or me.rules.bars.wait.get(spell_of(slot), 0.0) > 0.0: return
	var s := Arms.spell(spell_of(slot)); if s.is_empty() or s.bar == "": return
	play.feel.emit("poor", 0.6); play.said.emit("Out of breath" if s.bar == "stamina" else "Not enough magic")
func speed() -> float: return 1.0                               # what the class does to one's walk now
func dodge_far() -> float: return maxf(0.35, 1.0 + kit.s("dodge"))
func dodged(dir: Vector3) -> void:                             # what belongs to the person, whatever he holds
	if kit.has("ghost"): me.unseen = maxf(me.unseen, 2.0)
	if kit.has("decoy"): play.cast("decoy", me.p, 0.4, 2.2, "", 0.0, 0)
	if kit.has("coldfeet"): play.cast("frost", me.p, 2.0 * kit.area(), 3.5, "", 7.0, 0)
	if kit.has("lefton"): play.cast("fire", me.p, 1.7 * kit.area(), 4.0, "", 5.0, 0)
	if kit.has("halo") and play.now() - _halo_at > 4000: me.halo = 2.5; _halo_at = play.now()      # not at every step: once in four seconds
	if kit.has("mercy"): me.heal(2.5 * T.DEEP_HEAL[clampi(play.spec.floor, 0, 2)])
	if kit.has("blink"): _blink(dir)
func _blink(dir: Vector3) -> void:
	for i in 12:
		var q: Vector3 = me.p + dir * 6.0 * kit.area() * (1.0 - i / 12.0); var f: float = play.solid.floor_at(q)
		if f > -4.0 and f < 50.0 and absf(f - me.p.y) < 2.0 and play.solid.fits(Vector3(q.x, f, q.z), 0.36) and play.nav.reach(me.p, q) and play.Room.passage_at(play.room, q.x, q.z) == play.Room.passage_at(play.room, me.p.x, me.p.z): me.p = me.beside(Vector3(q.x, f, q.z)); play.look.flash = 0.2; return
var _halo_at := -9999
func dodging(_dt: float) -> void:
	if kit.has("ram"):
		for m in play.monsters.values():
			if m.hp > 0.0 and not me.passed.has(m.id) and m.p.distance_to(me.p) < m.k.r + 0.9: me.passed[m.id] = true; me.strike(m, 22.0, (m.p - me.p).normalized(), T.HEAVY, "dodge")
	if kit.has("mercy"):
		for o in play.others.values():
			if o.alive() and not me.passed.has(o.id) and o.p.distance_to(me.p) < 1.6: me.passed[o.id] = true; play.link.tell("mend", [o.p, 0.8, 10.0 * (1.0 + kit.s("heal"))])
func stop() -> void: pass                                       # dead or swallowed: lets go of whatever the hands hold
func block(_from: Vector3, _who: Node, _shot: Dictionary, _dmg: float) -> bool: return false          # true: nothing gets through
func gauge() -> float: return me.rules.bars.gauge if me.rules and stance in ["mage", "cleric"] else 0.0      # 0..1 the one thing these hands gather (notches, the string, heat, embers): seen in the hands, on the button and by friends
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
		if input.pressed(s): want[s] = 0.3; if not me.fists and not ready(s): _poor(s)
	if me.fists: want = {"skill1": 0.0, "skill2": 0.0}; early = 0.0; return
	if me.held.is_empty():
		for s in SLOTS:
			if want[s] > 0.0 and ready(s) and calm(): want[s] = 0.0; press(s)
	attack(dt)
	if count != _told: _told = count; if count > 0: kit.pow.began()
func attack(_dt: float) -> void: pass
func skill1() -> void: pass
func skill2() -> void: pass

# ------------------------------------------------------------------ helpers
func bits() -> int: return T.ELEMENTS.get(kit.weapon.elem, 0) | int(kit.weapon.get("bits", 0))
func learned() -> float: return _up_of(1.0)              # what one casts grows with what one holds, less with a thing of another trade
func cast_up() -> float: return learned() * harder       # a spell: with what heat or embers paid
func _up_of(e: float) -> float: return pow(kit.weapon.up, e) * (1.0 if me.rules == null or me.rules.stance() == stance else FOREIGN)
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
