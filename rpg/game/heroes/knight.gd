extends "res://game/heroes/base.gd"
## Take the blow, give it back. Gauge: five notches on the shield, guard AND power. A room begins with two lit; waiting lights none.
## SHIELD held: a plain blow from the front is stopped and puts out one notch; with none left it breaks the guard (half gets through, BREAK s without a shield). Heavy blows (Table.HARD) break it at once.
## Raised in the last IN_TIME s: PARRY, two notches, whoever struck reels wide open. Lit too by every third blow that hits and by every kill, except what the shield itself kills: a bash never pays for the next one.
## Letting go lowers it, the notches stay. It is a BASH only within ANSWER s after a parry or with all five lit; then all of them go into it. LEAP: jump and land with a shock.
const MOST := 5
const START := 2
const IN_TIME := 0.3                                           # so late the shield may come up to parry
const DULL := 0.35                                             # s after it came down in which a raised shield parries nothing: tapping is no parry
const IDLE := 1.1                                              # and as long if it was raised for nothing: raising it in a steady rhythm without looking was better than fighting
const ANSWER := 0.8                                            # s after a parry in which letting go is a bash
const BREAK := 2.0                                             # s without a shield
const REACH := [2.5, 2.8, 3.2, 3.8, 4.5, 6.5]                  # the bash, by notches: m
const ARC := [38.0, 48.0, 58.0, 72.0, 95.0, 180.0]             # degrees to each side
const DMG := [4.0, 14.0, 24.0, 34.0, 44.0, 56.0]
const PUSH := [0.55, 0.8, 1.05, 1.3, 1.6, 2.0]
var up := false                                                # the shield is raised
var notches := START
var parried := 0                                               # how often in this room, for lessons and tests
var broken := 0                                                # and how often the guard broke
var won := 0.0                                                 # s left to answer a parry
var _up := 0.0
var _sharp := false                                            # this raising may parry
var _dull := 0.0
var _met := false                                              # this raising has stopped something
var _aside := 0.0
var _away := false                                             # it is flying
var _hits := 0
var _kills := 0
var _own := 0                                                  # what the shield has done so far, and how lately
var _own_t := 0.0
var _rest := 0.0
var _storm := 0
var _left := INF                                               # s until a blow from the front falls on me
var _hard := false                                             # and it is one that breaks a guard

func enter() -> void: up = false; _away = false; _aside = 0.0; _dull = 0.0; won = 0.0; notches = START; parried = 0; broken = 0; _hits = 0; _kills = play.tally.kills; if kit.has("sixshields"): charges["skill1"] = 6
func speed() -> float: return 1.7 if rushes else 0.55 if up else 1.0
var rushes := false                                            # shield up and DODGE held: he runs them over (Make Way)
var _ran := {}
func _rush(dt: float) -> void:
	rushes = up and me.hook("rush") and input.held("dodge") and input.move.y > 0.3 and me.rules.bars.pay("rush", dt)
	if not rushes: _ran.clear(); return
	for m: Node in play.monsters.values():
		if m.hp > 0.0 and not m.doomed and not _ran.has(m.id) and m.p.distance_to(me.p) < m.k.r + 1.1 and (m.p - me.p).dot(me.forward()) > 0.0: _ran[m.id] = true; me.strike(m, 12.0 * learned(), me.forward() * 1.4, T.HEAVY | T.STUN, "shield"); me.shake(0.4)
func gauge() -> float: return notches / float(MOST)
func raised() -> bool: return up
func earned() -> bool: return won > 0.0 or notches >= MOST      # letting go now is a bash
func ready(slot: String) -> bool:
	if slot == "skill1" and kit.has("sixshields"): return charges.get("skill1", 6) > 0 and cool.skill1 <= 0.0
	return super(slot) and not (slot == "skill1" and _away)
func light(n: int) -> void:                                     # notches light up, or with n < 0 go out
	var was := notches; notches = clampi(notches + n, 0, MOST)
	if notches > was: play.feel.emit("notch", gauge())
	elif notches < was: play.feel.emit("unnotch", gauge())
func _count_kills(dt: float) -> void:                           # one each, but none for whom the shield has killed (the host says so a frame or two later)
	var k: int = play.tally.kills; var own: int = me.dealt_by.get("skill1", 0); _own_t = 0.15 if own != _own else maxf(0.0, _own_t - dt)
	if k > _kills and _own_t <= 0.0: light(k - _kills)
	_kills = k; _own = own

func attack(dt: float) -> void:
	_rest += dt; _aside = maxf(0.0, _aside - dt); _dull = maxf(0.0, _dull - dt); won = maxf(0.0, won - dt); _count_kills(dt); _watch()
	if _rest > maxf(1.1, kit.weapon.every * 1.6): count = 0
	if up: _hold(dt); return
	if input.held("skill1") and not kit.has("secondsword") and ready("skill1") and calm() and me.held.is_empty(): skill1(); _sharp = false; return      # still held: up again as soon as it can be, but that is no parry
	var w: Dictionary = kit.weapon
	if w.has("great"): _sweeps(w); return
	if strikes():
		count += 1; _rest = 0.0; swing = w.every / kit.haste(); var third := count % 3 == 0 and strong()
		if third: swing *= 1.25
		act("heavy" if third and w.act != "poke" else "swing2" if count % 3 == 2 and w.act == "swing" else w.act)
		play.after(w.at, _cut.bind(third, 1.0))
		if kit.has("echo"): play.after(w.at + 0.24, _cut.bind(third, 0.5))
	if swing > 0.0 or input.attack: me.reach_for(w.reach)
func _cut(third: bool, k: float) -> void:
	if not me.alive(): return
	var w: Dictionary = kit.weapon.duplicate(); w.dmg = dmg() * (w.third if third else 1.0) * k; w.bits = bits() | (T.HEAVY if third else 0)
	if third and w.fam == "mace": w.bits |= T.STUN
	if third and w.fam == "axe": w.bits |= 4096                      # Gear.SPLIT
	if third and kit.has("whirl"): w.arc = 180.0; w.reach += 0.5; play.flash("slam", me.p, me.p, w.reach, true)
	var straw: int = play.straw.struck if play.straw else 0
	if (play.blow(me.eye(), me.forward(), w) or play.straw and play.straw.struck > straw) and k == 1.0: _hits += 1; if _hits % 3 == 0: light(1)
	if third and kit.has("wave"):
		for a in ([0, 60, 120, 180, 240, 300] if kit.has("whirl") else [0]):
			shoot({"kind": "wave", "speed": 15.0, "range": 11.0 * kit.area(), "from": me.p + Vector3.UP * 0.9 + turned(me.forward(), a) * 0.6, "dir": turned(me.forward(), a), "dmg": dmg() * 0.9 * k, "bits": bits(), "pierce": 9, "r": 0.7})

	if k >= 1.0: _power(third, w)

# ------------------------------------------------------------------ the greatsword, and what the legendary ones do
var _holds := false                                             # the button has not been let go since the last sweep
func _sweeps(w: Dictionary) -> void:                            # held on, the next sweep is a great one: all around, twice as hard
	if not input.attack: _holds = false
	if strikes():
		var great := _holds and strong(); _holds = true; count += 1; _rest = 0.0; swing = w.every / kit.haste() * (1.35 if great else 1.0)
		act("heavy" if great else "swing2" if count % 2 == 0 else "swing"); play.after(w.at, _sweep.bind(great, 1.0))
		if kit.has("echo"): play.after(w.at + 0.24, _sweep.bind(great, 0.5))
	if swing > w.every * 0.5 or input.attack: me.reach_for(w.reach)
func _sweep(great: bool, k: float) -> void:
	if not me.alive(): return
	var w: Dictionary = kit.weapon.duplicate(); if not w.has("great"): return
	w.dmg = dmg() * k * (w.great if great else 1.0); w.bits = bits() | (T.HEAVY if great else 0)
	if great or kit.has("whirl") and count % 3 == 0: w.arc = 180.0; w.reach += 0.4; play.flash("slam", me.p + me.forward(), me.p, w.reach * 0.8, true); me.shake(0.35)
	play.blow(me.eye(), me.forward(), w)
	if kit.has("wave") and count % 3 == 0: shoot({"kind": "wave", "speed": 15.0, "range": 11.0 * kit.area(), "from": me.p + Vector3.UP * 0.9 + me.forward() * 0.6, "dir": me.forward(), "dmg": dmg() * 0.7 * k, "bits": bits(), "pierce": 9, "r": 0.8})
	if great and w.legend == "funeral" and k >= 1.0: me.area(me.p, 8.5, dmg() * 0.7, T.HEAVY | T.FROST, "item", "slam")
func _power(third: bool, w: Dictionary) -> void:                # of a legendary one, see Gear.LEGEND
	var d: float = dmg(); var f: Vector3 = me.forward()
	match w.legend:
		"promise": if third: for i in 3: play.after(0.16 * (i + 1), func(): if me.alive(): var g: Dictionary = w.duplicate(); g.merge({"dmg": d * 0.75, "reach": w.reach + 0.8, "arc": w.arc + 15.0, "bits": bits(), "src": "item"}, true); play.blow(me.eye(), me.forward(), g); play.flash("spark", me.eye() + me.forward().rotated(Vector3.UP, 0.8) * 2.4, me.eye() + me.forward().rotated(Vector3.UP, -0.8) * 2.4, 0.8, true))
		"landlord": if third: for i in 3: var at: Vector3 = me.p + f * (3.4 + 2.3 * i); play.after(0.13 * (i + 1), func(): if me.alive(): me.area(at, 1.9, d * 0.8, T.HEAVY | T.STUN, "item", "slam"))
		"goodbye": if count % 2 == 0: shoot({"kind": "wave", "speed": 34.0, "range": 12.0, "from": me.p + Vector3.UP * 1.0 + f, "dir": f, "dmg": d * 0.8, "bits": bits(), "pierce": 9, "r": 0.35, "src": "item"})
		"reunion": if third: play.flash("nova", me.p, me.p, 6.5, true); for m in play.monsters.values(): if m.hp > 0.0 and not m.doomed and m.p.distance_to(me.p) < 7.0 and m.p.distance_to(me.p) > 2.0: me.strike(m, d * 0.4, (m.p - me.p).normalized() * 1.7, T.PULL | T.HEAVY, "item")

# ------------------------------------------------------------------ the shield
func skill1() -> void:
	if kit.has("secondsword"): _flurry(); return
	up = true; _up = 0.0; _met = false; _sharp = _dull <= 0.0; act("shieldup")
func _hold(dt: float) -> void:
	_up += dt; _rush(dt)
	if not me.alive(): up = false; return
	if input.held("skill1") or _up < 0.1: return
	var n := notches if earned() else 0; up = false; _dull = DULL if _met else IDLE
	if n > 0: notches = mini(n, 2) if kit.has("embered") else 0; won = 0.0
	if kit.has("sixshields") or n > 0 and kit.has("ricochet"): _throw(n)
	elif n > 0: _bash(n)
	else: act("shielddn")
func _bash(n: int) -> void:
	act("bash%d" % n)
	spend("skill1", 0.7)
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
		met += 1; me.strike(m, DMG[n] * learned(), (d / l if l > 0.2 else f) * PUSH[n], b, "shield")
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
	shoot({"kind": "shield", "speed": 21.0, "range": 13.0, "dmg": (26.0 + 6.0 * n) * learned(), "bits": T.HEAVY | T.STUN | (T.LONG if n > 2 else 0), "src": "shield", "r": 0.35, "bounce": maxi(0, n - 1), "back": not six,
		"end": func(_p, _m): if _away: _away = false; act("catch")})
func _flurry() -> void:
	spend("skill1", 4.5); act("swing")
	for i in 6: play.after(0.09 * i, func():
		if not me.alive(): return
		me.hands.act("swing" if i % 2 else "swing2")
		play.blow(me.eye(), me.forward(), {"reach": 3.2, "arc": 75.0, "dmg": dmg() * 0.75, "bits": bits(), "src": "shield"}))

func block(from: Vector3, who: Node, shot: Dictionary, dmg_: float) -> bool:
	if not up: return false
	var d: Vector3 = -shot.v if shot.has("v") else from - me.p; d.y = 0.0
	if who == null and shot.is_empty() and d.length() < 1.2 and from.y < me.p.y + 0.3: return false      # blades out of the floor
	if d.length() > 0.3 and me.forward().dot(d.normalized()) < 0.1: return false
	_met = true; d = d.normalized() if d.length() > 0.05 else me.forward(); var rim: Vector3 = me.eye() + me.forward() * 0.7 - Vector3.UP * 0.12
	if _up <= IN_TIME and _sharp: _parry(d, who, shot, dmg_, rim); return true
	play.flash("block", rim, from, 1.0, true); play.feel.emit("block", 1.0)
	var great: bool = who != null and shot.is_empty() and T.hard(who) and not (notches > 0 and me.hook("stand"))
	if great or notches < 1 and not (me.rules and me.rules.bars.stopped(dmg_, me.rules.skill("shield"))): _break(d, rim); return false      # no notch left: his own strength holds it, as long as there is any
	if me.rules and who: me.rules.stopped(who.foe(), false)
	var had := notches; if had > 0: light(-1)
	kit.tell("block"); act("block"); me.shake(0.45); me.push(-d * 1.6, true)
	if not shot.is_empty():
		if kit.has("mirror"): _back(from, who, shot, dmg_ * (1.5 + 0.7 * had), 0)
	elif who and kit.has("saw"): me.strike(who, (6.0 + 6.0 * had) * learned(), -d * 0.4, 0, "shield")
	return true
func _break(d: Vector3, rim: Vector3) -> void:                   # the guard is gone, and with it what was lit; half of the blow gets through
	up = false; broken += 1; notches = 0; won = 0.0; soft = 0.5; _aside = BREAK; cool.skill1 = BREAK; wait.skill1 = BREAK; act("aside"); me.push(-d * 6.0); me.shake(0.9); play.flash("crit", rim, rim + d, 1.0, true)
func _parry(d: Vector3, who: Node, shot: Dictionary, dmg_: float, rim: Vector3) -> void:
	parried += 1; won = ANSWER; light(2); if me.rules and who: me.rules.stopped(who.foe(), true)
	soft = 1.0; act("parry"); play.feel.emit("parry", 1.0); kit.tell("block"); kit.tell("parry"); me.shake(0.3); me._stop = 0.16; play.look.flash = maxf(play.look.flash, 0.22)
	play.flash("crit", rim, rim - d, 1.4, true); if not play.bare: for s in [[1.5, 0.3], [2.4, 0.22]]: play.fx.throw("ring", rim + d * 0.5, 1, Vector3.ZERO, 0.0, s[0], s[1])
	if not shot.is_empty(): _back(who.middle() if who else me.eye() + d * 9.0, who, shot, dmg_ * 3.0, T.STUN)
	elif who: who._still = 0.16; me.strike(who, 8.0 + dmg_ * 0.4, d * 0.8, T.HEAVY | T.STUN | T.LONG | T.REEL, "shield")
	if who and shot.is_empty() and me.hook("disarm") and who.k.get("tough", 0.0) < 0.8:
		if who.kind in ["clerk", "watcher"] and not who.unarmed: who.unarmed = true; play.said.emit("It has lost its weapon")
		else: who.halt("stun", 2.4)
	if kit.has("knell"):
		play.flash("slam", me.p, me.p, 5.0, true)
		for m in play.monsters.values(): if m != who and m.hp > 0.0 and not m.doomed and m.p.distance_to(me.p) < 5.0 + m.k.r and play.solid.sees(me.eye(), m.middle()): me.strike(m, 8.0, (m.p - me.p).normalized() * 0.6, T.STUN | T.LONG | T.REEL, "shield")
func _back(to: Vector3, who: Node, shot: Dictionary, n: float, b: int) -> void: shoot({"kind": shot.kind, "speed": shot.speed * 1.4, "life": 1.6, "dir": ((who.middle() if who else to) - me.eye()).normalized(), "dmg": n, "src": "shield", "bits": b})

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
func word() -> Array:                                           # [word, 0 quiet 1 now 2 at once]
	if kit.has("secondsword") or _away: return []
	if _aside > 0.0: return ["BROKEN", 0]
	if up: return ["LET GO", 2] if earned() else ["HEAVY", 2] if _hard and _left < 0.9 else [str(notches), 1] if notches > 0 else ["EMPTY", 1]
	if not ready("skill1"): return []
	if _left < IN_TIME + 0.12 and _dull <= 0.0: return ["PARRY", 2]
	if notches >= MOST: return ["BASH", 2]
	return [] if _left > 1.6 else ["HEAVY", 1] if _hard else ["HOLD", 1] if notches > 0 else []

func skill2() -> void:
	var to := ground(8.0); act("leap"); spend("skill2", 8.0); play.feel.emit("dodge", 1.0)
	if to.distance_to(me.p) < 1.5: to = me.p + me.forward() * 1.5 if play.solid.fits(me.p + me.forward() * 1.5, 0.34) and play.solid.floor_at(me.p + me.forward() * 1.5) > -4.0 else me.p
	to = me.beside(to); me.fly(to, 0.32 + me.p.distance_to(to) * 0.03, 1.5, _land)
func _land() -> void:
	act("slam"); var r: float = 3.2 * kit.area(); me.shake(0.9); _storm += 1; var wave := _storm
	if kit.has("drag"): for m in play.monsters.values(): if m.p.distance_to(me.p) < r + 3.5: me.strike(m, 3.0, (m.p - me.p).normalized() * 1.6, T.PULL, "leap")
	var slam := func():
		var got: Array = me.area(me.p, r, 36.0 * learned(), T.HEAVY | T.STUN | (T.LONG if kit.has("anvil") else 0), "leap", "slam")
		if kit.has("again") and got.any(func(m): return m.doomed) and _storm == wave: cool.skill2 = minf(cool.skill2, 0.3)
	if kit.has("drag"): play.after(0.16, slam)
	else: slam.call()
	if kit.has("quake"): play.after(0.55, func(): me.area(me.p, r + 2.6, 30.0 * learned(), T.HEAVY, "leap", "slam"))

func dodged(dir: Vector3) -> void:
	if kit.has("brace") and notches < 3 and _left < 0.5: light(1)      # out of a blow, and never enough for a bash
	super(dir)
