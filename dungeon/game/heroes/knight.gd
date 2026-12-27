extends "res://game/heroes/base.gd"
## Take the blow, give it back. Gauge: GUARD, five notches on the shield.
## SHIELD: held as long as one likes, nothing from the front gets through, every blow lights a notch. Raised in the last quarter second: PARRY, two notches, and whoever struck reels wide open.
## Let go: BASH, as wide and hard as notches are lit (0 a shove, 5 the room falls over). Heavy blows (Table.HARD) push the shield aside unless parried. LEAP: jump and land with a shock.
const MOST := 5
const IN_TIME := 0.25                                          # so late the shield may come up to parry
const REACH := [2.5, 3.0, 3.6, 4.3, 5.1, 8.5]                  # the bash, by notches: m
const ARC := [38.0, 48.0, 62.0, 80.0, 105.0, 180.0]            # degrees to each side
const DMG := [4.0, 20.0, 36.0, 54.0, 74.0, 96.0]
const PUSH := [0.55, 0.8, 1.05, 1.3, 1.6, 2.0]
const ASIDE := 0.8                                             # s a heavy blow keeps the shield away
const LAST := 8.0                                              # s notches stay lit on a shield that hangs down
var up := false                                                # the shield is raised
var notches := 0
var parried := 0                                               # how often in this room, for lessons and tests
var _up := 0.0
var _aside := 0.0
var _away := false                                             # it is flying
var _dark := 0.0
var _rest := 0.0
var _storm := 0
var _left := INF                                               # s until a blow from the front falls on me
var _hard := false                                             # and it is one that pushes a shield aside

func enter() -> void: up = false; _away = false; _aside = 0.0; notches = 0; parried = 0; if kit.has("sixshields"): charges["skill1"] = 6
func speed() -> float: return 0.55 if up else 1.0
func gauge() -> float: return notches / float(MOST)
func raised() -> bool: return up and _aside <= 0.0
func ready(slot: String) -> bool:
	if slot == "skill1" and kit.has("sixshields"): return charges.get("skill1", 6) > 0 and cool.skill1 <= 0.0
	return super(slot) and not (slot == "skill1" and _away)
func light(n: int) -> void:                                     # notches light up
	var was := notches; notches = mini(MOST, notches + n); _dark = 0.0
	if notches > was: play.feel.emit("notch", gauge())

func attack(dt: float) -> void:
	_rest += dt; _aside = maxf(0.0, _aside - dt); _watch()
	if _rest > 1.1: count = 0
	if notches > 0 and not up: _dark += dt; if _dark > LAST: _dark -= 1.5; notches -= 1
	if up: _hold(dt); return
	if input.held("skill1") and not kit.has("secondsword") and ready("skill1") and calm() and me.held.is_empty(): skill1(); return      # still held: up again as soon as it can be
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

# ------------------------------------------------------------------ the shield
func skill1() -> void:
	if kit.has("secondsword"): _flurry(); return
	up = true; _up = 0.0; act("shieldup")
func _hold(dt: float) -> void:
	_up += dt
	if not me.alive(): up = false; return
	if input.held("skill1") or _up < 0.1: return
	up = false; var n := notches; notches = mini(n, 2) if kit.has("embered") else 0; _dark = 0.0
	if kit.has("sixshields") or kit.has("ricochet") and n > 0: _throw(n)
	else: _bash(n)
func _bash(n: int) -> void:
	act("bash%d" % n)
	if n > 0: spend("skill1", 0.7)
	else: wait.skill1 = 0.4; cool.skill1 = 0.4                    # a shove is no skill: nothing is told
	me.push(me.forward() * (3.5 + n * 0.6), true); play.after(0.11, _falls.bind(n))
func _falls(n: int) -> void:
	if not me.alive(): return
	var f: Vector3 = me.forward(); var r: float = REACH[n] * kit.area(); var met := 0
	var b := T.HEAVY | (T.STUN if n > 0 else 0) | (T.LONG if n > 2 else 0) | (T.REEL if n == MOST else 0)
	for m in play.monsters.values():
		var d: Vector3 = m.p - me.p; d.y = 0; var l := d.length()
		if m.hp <= 0.0 or m.doomed or l - m.k.r > r or absf(m.middle().y - me.eye().y) > 2.6: continue
		if n < MOST and l > 0.8 and rad_to_deg(d.angle_to(f)) > ARC[n] + rad_to_deg(atan2(m.k.r, l)): continue
		if not play.solid.sees(me.eye(), m.middle()): continue
		met += 1; me.strike(m, DMG[n] * learned(), (d / l if l > 0.2 else f) * PUSH[n], b, "skill1")
	if play.straw: var d: Vector3 = play.straw.p - me.p; d.y = 0; if d.length() < r + 0.3 and (n == MOST or rad_to_deg(d.angle_to(f)) < ARC[n] + 10.0): play.straw.hit(0.35 + 0.32 * n); met += 1
	play.smash_near(me.p + f * r * (0.4 if n < MOST else 0.0), r * (0.6 if n < MOST else 0.7)); play.feel.emit("bash", n / float(MOST))
	me.shake(0.15 + 0.17 * n + (0.1 if met else 0.0)); var at: Vector3 = me.p + f * (1.0 if n < MOST else 0.0)
	if n == 1: play.flash("hit", me.eye() + f * 1.4, me.eye() + f * 2.0, 1.0, true)
	elif n > 1: play.flash("slam", at + f * r * 0.25, at, r * 0.6 if n < MOST else 5.6, true)
	if n > 2: play.look.flash = maxf(play.look.flash, 0.06 * n)
	if n == MOST: play.after(0.16, func(): play.flash("slam", me.p, me.p, r, true); me.shake(0.9))
func _throw(n: int) -> void:                                    # as a card: one monster for each notch
	act("throw"); var six: bool = kit.has("sixshields")
	if six: charges["skill1"] = charges.get("skill1", 6) - 1; spend("skill1", 0.4)
	else: _away = true; spend("skill1", 0.9)
	shoot({"kind": "shield", "speed": 21.0, "range": 13.0, "dmg": (30.0 + 8.0 * n) * learned(), "bits": T.HEAVY | T.STUN | (T.LONG if n > 2 else 0), "src": "skill1", "r": 0.35, "bounce": n if six else n - 1, "back": not six,
		"end": func(_p, _m): if _away: _away = false; act("catch")})
func _flurry() -> void:
	spend("skill1", 4.5); act("swing")
	for i in 6: play.after(0.09 * i, func():
		if not me.alive(): return
		me.hands.act("swing" if i % 2 else "swing2")
		play.blow(me.eye(), me.forward(), {"reach": 3.2, "arc": 75.0, "dmg": dmg() * 0.75, "bits": bits(), "src": "skill1"}))

func block(from: Vector3, who: Node, shot: Dictionary, dmg_: float) -> bool:
	if not raised(): return false
	var d: Vector3 = -shot.v if shot.has("v") else from - me.p; d.y = 0.0
	if who == null and shot.is_empty() and d.length() < 1.2 and from.y < me.p.y + 0.3: return false      # blades out of the floor
	if d.length() > 0.3 and me.forward().dot(d.normalized()) < 0.1: return false
	d = d.normalized() if d.length() > 0.05 else me.forward(); var rim: Vector3 = me.eye() + me.forward() * 0.7 - Vector3.UP * 0.12
	if _up <= IN_TIME: _parry(d, who, shot, dmg_, rim); return true
	var hard: bool = who != null and shot.is_empty() and T.hard(who); light(1); kit.tell("block"); play.flash("block", rim, from, 1.0, true); play.feel.emit("block", 1.0)
	if hard: _aside = ASIDE; soft = 0.5; act("aside"); me.push(-d * 6.0); return false      # half of it gets through
	act("block"); me.shake(0.45); me.push(-d * 1.6, true)
	if not shot.is_empty(): if kit.has("mirror"): _back(from, who, shot, dmg_ * (1.5 + 0.7 * notches), 0)
	elif who and kit.has("saw"): me.strike(who, (6.0 + 6.0 * notches) * learned(), -d * 0.4, 0, "skill1")
	return true
func _parry(d: Vector3, who: Node, shot: Dictionary, dmg_: float, rim: Vector3) -> void:
	parried += 1; light(2); act("parry"); play.feel.emit("parry", 1.0); kit.tell("block"); kit.tell("parry"); me.shake(0.3); me._stop = 0.16; play.look.flash = maxf(play.look.flash, 0.22)
	play.flash("crit", rim, rim - d, 1.4, true); if not play.bare: for s in [[1.5, 0.3], [2.4, 0.22]]: play.fx.throw("ring", rim + d * 0.5, 1, Vector3.ZERO, 0.0, s[0], s[1])
	if not shot.is_empty(): _back(who.middle() if who else me.eye() + d * 9.0, who, shot, dmg_ * 3.0, T.STUN)
	elif who: who._still = 0.16; me.strike(who, 8.0 + dmg_ * 0.4, d * 0.8, T.HEAVY | T.STUN | T.LONG | T.REEL, "skill1")
	if kit.has("knell"):
		play.flash("slam", me.p, me.p, 5.0, true)
		for m in play.monsters.values(): if m != who and m.hp > 0.0 and not m.doomed and m.p.distance_to(me.p) < 5.0 + m.k.r and play.solid.sees(me.eye(), m.middle()): me.strike(m, 8.0, (m.p - me.p).normalized() * 0.6, T.STUN | T.LONG | T.REEL, "skill1")
func _back(to: Vector3, who: Node, shot: Dictionary, n: float, b: int) -> void: shoot({"kind": shot.kind, "speed": shot.speed * 1.4, "life": 1.6, "dir": ((who.middle() if who else to) - me.eye()).normalized(), "dmg": n, "src": "skill1", "bits": b})

# ------------------------------------------------------------------ what the button says
func _watch() -> void:
	_left = INF; _hard = false
	if kit.has("secondsword"): return
	if play.straw: _left = play.straw.coming()
	for m in play.monsters.values():
		if m.blow.is_empty() or m.hp <= 0.0 or m.doomed: continue
		var s: float = (m.blow.at - play.now()) * 0.001
		if s <= 0.0 or s > 2.0 or s >= _left or not m.meant_for_me() or absf(play.side_of(m.p)) > 1.3: continue
		_left = s; _hard = T.hard(m)
	for s in play.shots.list:
		if not s.foe or s.gone or s.show: continue
		var to: Vector3 = me.p + Vector3.UP - s.p; var v: float = s.v.length(); var along: float = to.dot(s.v / maxf(v, 0.1))
		if along > 0.0 and along / v < minf(_left, 0.9) and (to - s.v / v * along).length() < 0.8: _left = along / v; _hard = false
func coming() -> float: return _left
func _somebody(r: float) -> bool:                                # before me, near enough for the bash
	for m in play.monsters.values(): if m.hp > 0.0 and not m.doomed and m.p.distance_to(me.p) < r + m.k.r and absf(play.side_of(m.p)) < 1.2: return true
	return play.straw != null and play.straw.p.distance_to(me.p) < r + 0.5
func word() -> Array:                                           # [word, 0 quiet 1 now 2 at once]
	if kit.has("secondsword") or _away: return []
	if up:
		if _aside > 0.0 or _hard and _left < 0.7: return ["HEAVY", 2]
		if notches >= MOST or notches > 2 and _left > 0.6 and _somebody(REACH[notches] + 0.5): return ["LET GO", 2]
		return [str(notches), 1] if notches > 0 else ["HOLD", 0]
	if not ready("skill1"): return []
	return ["PARRY", 2] if _left < 0.5 else ["HOLD", 1] if _left < 1.6 else []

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

func dodged(_dir: Vector3) -> void: if kit.has("brace"): light(1)
func dodging(_dt: float) -> void:
	if not kit.has("ram"): return
	for m in play.monsters.values():
		if m.hp > 0.0 and not me.passed.has(m.id) and m.p.distance_to(me.p) < m.k.r + 0.9: me.passed[m.id] = true; me.strike(m, 22.0, (m.p - me.p).normalized(), T.HEAVY, "dodge")
