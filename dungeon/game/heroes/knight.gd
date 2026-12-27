extends "res://game/heroes/base.gd"
## Stands in front. SHIELD: tap = throw it, hold = block, let go = push. LEAP: jump and land with a shock.
var up := false                                                # the shield is raised
var _up := 0.0
var _away := false                                             # it is flying
var _rest := 0.0
var _storm := 0

func enter() -> void: up = false; _away = false; if kit.has("sixshields"): charges["skill1"] = 6
func speed() -> float: return 0.55 if up else 1.0
func ready(slot: String) -> bool:
	if slot == "skill1" and kit.has("sixshields"): return charges.get("skill1", 6) > 0 and cool.skill1 <= 0.0
	return super(slot) and not (slot == "skill1" and _away)

func attack(dt: float) -> void:
	_rest += dt
	if _rest > 1.1: count = 0
	if up: _hold(dt); return
	var w: Dictionary = kit.weapon
	if input.attack and swing <= 0.0 and calm() and me.held.is_empty():
		count += 1; _rest = 0.0; swing = w.every / kit.haste(); var third := count % 3 == 0
		if third: swing *= 1.25
		act("heavy" if third and w.act != "poke" else "swing2" if count % 3 == 2 and w.act == "swing" else w.act)
		play.after(w.at, _cut.bind(third, 1.0))
		if kit.has("echo"): play.after(w.at + 0.24, _cut.bind(third, 0.5))
	if swing > 0.0 or input.attack: me.reach_for(w.reach)
func _cut(third: bool, k: float) -> void:
	if not me.alive(): return
	var w: Dictionary = kit.weapon.duplicate(); w.dmg = dmg() * (w.third if third else 1.0) * k; w.bits = bits() | (T.HEAVY if third else 0)
	if third and w.fam == "mace": w.bits |= T.STUN
	if third and kit.has("whirl"): w.arc = 180.0; w.reach += 0.5; play.flash("slam", me.p, me.p, w.reach, true)
	play.blow(me.eye(), me.forward(), w)
	if third and kit.has("wave"):
		for a in ([0, 60, 120, 180, 240, 300] if kit.has("whirl") else [0]):
			shoot({"kind": "wave", "speed": 15.0, "range": 11.0 * kit.area(), "from": me.p + Vector3.UP * 0.9 + turned(me.forward(), a) * 0.6, "dir": turned(me.forward(), a), "dmg": dmg() * 0.9 * k, "bits": bits(), "pierce": 9, "r": 0.7})

func skill1() -> void:
	if kit.has("secondsword"): _flurry(); return
	up = true; _up = 0.0; act("shieldup")
func _hold(dt: float) -> void:
	_up += dt
	if input.held("skill1") and _up < 2.6 and me.alive(): return
	up = false
	if not me.alive(): return
	if _up < 0.24: _throw()
	else: _bash()
func _bash() -> void:
	act("bash"); spend("skill1", 3.2 if not kit.has("sixshields") else 1.2)
	play.blow(me.eye(), me.forward(), {"reach": 3.3 * kit.area(), "arc": 60.0, "dmg": 17.0, "bits": T.HEAVY | T.STUN, "src": "skill1"}); me.push(me.forward() * 5.0, true)
func _throw() -> void:
	act("throw"); var six: bool = kit.has("sixshields")
	if six: charges["skill1"] = charges.get("skill1", 6) - 1; spend("skill1", 0.4)
	else: _away = true; spend("skill1", 5.0)
	shoot({"kind": "shield", "speed": 21.0, "range": 13.0, "dmg": 38.0, "bits": T.HEAVY | T.STUN, "src": "skill1", "r": 0.35, "bounce": 2 if kit.has("ricochet") else 0, "stay": 1.0 if kit.has("saw") else 0.0, "back": not six,
		"end": func(_p, _m): if _away: _away = false; me.hands.act("catch")})
func _flurry() -> void:
	spend("skill1", 4.5); act("swing")
	for i in 6: play.after(0.09 * i, func():
		if not me.alive(): return
		me.hands.act("swing" if i % 2 else "swing2")
		play.blow(me.eye(), me.forward(), {"reach": 3.2, "arc": 75.0, "dmg": dmg() * 0.75, "bits": bits(), "src": "skill1"}))

func block(from: Vector3, who: Node, shot: Dictionary, dmg_: float) -> bool:
	if not up: return false
	var d := Vector3(from.x - me.p.x, 0, from.z - me.p.z)
	if d.length() > 0.3 and me.forward().dot(d.normalized()) < 0.2: return false
	play.flash("block", me.eye() + me.forward() * 0.6, from, 1.0, true); play.feel.emit("block", 1.0); kit.tell("block"); me.shake(0.4)
	var well := _up < 0.3                                          # raised at the last moment: it staggers
	if not shot.is_empty() and (kit.has("mirror") or well): shoot({"kind": shot.kind, "speed": shot.speed * 1.4, "life": 1.6, "dir": (from - me.eye()).normalized() if who == null else (who.middle() - me.eye()).normalized(), "dmg": dmg_ * (3.0 if kit.has("mirror") else 2.0), "src": "skill1"})
	elif who and (kit.has("mirror") or well): me.strike(who, dmg_ * (2.4 if kit.has("mirror") else 0.4), d.normalized() * -1.0, T.HEAVY | (T.STUN if well else 0), "skill1")
	return true

func skill2() -> void:
	var to := ground(8.0); act("leap"); spend("skill2", 8.0); play.feel.emit("dodge", 1.0)
	if to.distance_to(me.p) < 1.5: to = me.p + me.forward() * 1.5 if play.solid.fits(me.p + me.forward() * 1.5, 0.34) and play.solid.floor_at(me.p + me.forward() * 1.5) > -4.0 else me.p
	to = me.beside(to); me.fly(to, 0.32 + me.p.distance_to(to) * 0.03, 1.5, _land)
func _land() -> void:
	act("slam"); var r: float = 3.2 * kit.area(); me.shake(0.9); _storm += 1; var wave := _storm
	if kit.has("drag"): for m in play.monsters.values(): if m.p.distance_to(me.p) < r + 3.5: me.strike(m, 3.0, (m.p - me.p).normalized() * 1.6, T.PULL, "skill2")
	var slam := func():
		var got: Array = me.area(me.p, r, 36.0, T.HEAVY | T.STUN | (T.LONG if kit.has("anvil") else 0), "skill2", "slam")
		if kit.has("again") and got.any(func(m): return m.doomed) and _storm == wave: cool.skill2 = minf(cool.skill2, 0.3)
	if kit.has("drag"): play.after(0.16, slam)
	else: slam.call()
	if kit.has("quake"): play.after(0.55, func(): me.area(me.p, r + 2.6, 30.0, T.HEAVY, "skill2", "slam"))

func dodging(_dt: float) -> void:
	if not kit.has("ram"): return
	for m in play.monsters.values():
		if m.hp > 0.0 and not me.passed.has(m.id) and m.p.distance_to(me.p) < m.k.r + 0.9: me.passed[m.id] = true; me.strike(m, 22.0, (m.p - me.p).normalized(), T.HEAVY, "dodge")
