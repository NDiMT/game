extends RefCounted
## What the things one wears do at the moments of a fight: traits of a weapon, powers of legendary ones, sets of four, named armour. Which there are and what they are called: game/gear.gd.
## One for each hero, on his own machine, kept by game/kit.gd (kit.pow). It is asked at fixed moments:
##   told(when) every kit.tell      began() a plain attack has started      shape(d) before a shot leaves      power(src) vs(m) haste() more damage, more speed
##   landed(m, n) a plain hit has landed      kill(m)      saves(who) this blow does nothing      eased(dmg) what is left of it      hurt(dmg, from, who) it reached him      dies() -> true: he does not      tick(dt)
## Nothing here may feed itself: what it does itself is struck as "item" and counts as no hit; "every fifth hit" counts one hit in GAP seconds, however many a cone meets.
const T := preload("res://game/table.gd")
const Gear := preload("res://game/gear.gd")
const GAP := 0.16
const HOUSE := 0.007                                           # so much of his whole life a second at most comes back through hits and kills, all sources together (mend)
const PURSE := 0.03                                            # and so much of it at once
var kit: RefCounted
var has := {}                                                   # keys of traits, legends, named armour and sets of four that are worn
var hits := 0                                                   # plain hits, counted by GAP
var swings := 0
var bones := 0                                                  # of the Bone Saint: each stops one blow
var crown := 0
var twice := 0.0                                                # s in which every hit falls twice (the Oath)
var wide := 0                                                   # hits left that hit all around (Starless Night)
var still := 0.0                                                # s he has not moved
var idle := 0.0                                                 # s since the last blow
var _gap := 0.0
var _streak := 0.0
var _streak_t := 0.0
var _prey := -1
var _again := 0
var _budget := PURSE                                           # share of his life that fighting may still give back
var _kills := 0
var _sent := {}                                                 # monster -> when an arrow of mine hit it last
var _cold := 0.0
var _used := {}                                                 # once a room
var _clock := 0.0
var _warm := 0.0
var _shy := 0.0

func _init(kit_: RefCounted) -> void: kit = kit_
func refresh(sets: Dictionary) -> void:                          # after the kit has changed
	has.clear()
	for k in kit.weapon.get("traits", []): has[k] = true
	if kit.weapon.get("legend", "") != "": has[kit.weapon.legend] = true
	for s in kit.worn: if kit.worn[s] != "": var l: String = Gear.piece(kit.worn[s]).legend; if l != "": has[l] = true
	for s in sets: if sets[s] >= 4: has["4" + s] = true
	if not has.has("4bone"): bones = 0
func _me() -> Node: return kit.me
func _dmg() -> float: return kit.me.arts.dmg()
func _elem() -> int: return T.ELEMENTS.get(kit.weapon.elem, 0)
func _near(p: Vector3, r: float) -> Array: return _me().play.monsters.values().filter(func(m): return m.hp > 0.0 and not m.doomed and m.state != "rise" and m.p.distance_to(p) < r + m.k.r)
func _next_to(m: Node, r: float) -> Node: return _me().play.shots.nearest(m.middle(), r, {m.id: true})
func _again_at(m: Node, s: float, dmg: float, bits := 0) -> void:
	var me := _me(); me.play.after(s, func(): if is_instance_valid(m) and m.hp > 0.0: me.strike(m, dmg, Vector3.ZERO, bits, "item", true); me.play.flash("crit", m.middle(), m.middle(), 0.8))

# ------------------------------------------------------------------ time
func tick(dt: float) -> void:
	var me := _me(); _clock += dt; _gap -= dt; idle += dt; twice = maxf(0.0, twice - dt); _cold -= dt; _shy -= dt; _budget = minf(PURSE, _budget + (HOUSE * 1.4 if has.has("debts") else HOUSE) * dt)
	still = still + dt if Vector2(me.v.x, me.v.z).length() < 0.4 and not me.dodging() else 0.0
	_streak_t -= dt; if _streak_t <= 0.0: _streak = maxf(0.0, _streak - dt * 6.0)
	if has.has("patient") and idle > maxf(1.3, kit.weapon.every * 1.5 + 0.3): kit.next = maxf(kit.next, 1.0)
	if has.has("4moss") and still > 1.2 and _shy <= 0.0: me.unseen = maxf(me.unseen, 0.25); kit.next = maxf(kit.next, 2.0)
	if has.has("vigil"):
		_warm += dt
		if _warm > 1.0: _warm = 0.0; var n := _near(me.p, 8.0).filter(func(m): return m.on(T.ON.burns)).size(); if n > 0: me.heal(me.most * minf(n * 0.004, 0.01), true, true)
func told(when: String) -> void:
	var me := _me()
	match when:
		"kill": if me.hook("killtwice"): twice = maxf(twice, 3.0)
		"enter": crown = 0; _used.clear(); _sent.clear(); _prey = -1; still = 0.0
		"parry": if has.has("4oath"): twice = 4.0
		"skill":
			if has.has("4oath"): twice = 4.0
			if has.has("4star"): wide = 5
			if has.has("4candle"): me.play.cast("fire", me.p, 2.4, 5.0, me.play.link.me, minf(40.0, 6.0 * me.arts.learned()), 0)
		"dodge":
			if has.has("errand"): me.play.cast("fire", me.p, 1.8, 3.5, "", minf(40.0, 7.0 * me.arts.learned()), 0)
			if has.has("guest"): me.area(me.p, 2.8, 14.0 * me.arts.learned(), T.HEAVY | T.STUN, "item", "slam")
func began() -> void:
	var me := _me(); swings += 1; idle = 0.0; _shy = 2.5
	if has.has("windy") and swings % 4 == 0: me.play.after(kit.weapon.get("at", 0.1), func(): if me.alive(): me.arts.shoot({"kind": "wave", "speed": 15.0, "range": 9.0, "from": me.p + Vector3.UP * 0.9 + me.forward() * 0.6, "dir": me.forward(), "dmg": _dmg() * 0.8, "bits": _elem(), "pierce": 9, "r": 0.6, "src": "item"}))

# ------------------------------------------------------------------ how hard
func power(src: String) -> float:
	var x := 0.04 * mini(crown, 10); var me := _me()
	if has.has("4siege") and still > 0.8: x += 0.3
	if has.has("oldking") and me.life < me.most * 0.3: x += 1.0
	if src != "attack": return x
	if has.has("crowded"): x += minf(0.4, 0.07 * _near(me.p, 7.0).size())
	if has.has("desperate"): x += 0.7 * clampf(1.0 - me.life / me.most, 0.0, 1.0)
	if has.has("proud") and me.life >= me.most * 0.97: x += 0.3
	if has.has("dramatic") and swings % 3 == 0: x += 0.7
	return x
func haste() -> float: return minf(0.36, _streak * 0.045) if has.has("frantic") else 0.0
func vs(m: Node) -> float: return 0.07 * mini(_again, 7) if has.has("grinding") and m.id == _prey else 0.0
func bits() -> int: return T.HEAVY if has.has("4siege") and still > 0.8 else 0
func shape(d: Dictionary) -> void:                              # a plain shot is about to leave
	if d.get("src", "attack") != "attack" or d.has("seen") or d.has("made") or d.kind == "wave": return
	d.made = true; var w: Dictionary = kit.weapon
	if has.has("queue"): d.pierce = int(d.get("pierce", 0)) + 1
	if has.has("nosy"): d.home = d.get("home", 0.0) + 0.17 * d.speed
	if has.has("swift"): d.speed *= 1.4
	if has.has("fat"): d.r = d.get("r", 0.22) + 0.45
	if has.has("bouncing"): d.bounce = int(d.get("bounce", 0)) + 1
	if has.has("cutlery"): d.back = true; d.both = true; d.again = 3; d.less = 0.6; d.range = 9.0
	if has.has("moonwidow") and d.kind == "pierce":
		var me := _me(); var end: Callable = d.get("end", Callable()); d.end = func(p, m):
			if end.is_valid(): end.call(p, m)
			var f: float = me.play.solid.floor_at(p); if absf(f) < 50.0: me.play.cast("volley", Vector3(p.x, f, p.z), 2.6, 1.6, "", minf(40.0, _dmg() * 0.3), 0)
	if has.has("murmur") and (swings + 1) % 10 == 0:
		var me := _me(); d.kind = "orb"; d.r = 0.5; var x: float = _dmg(); d.dmg = 0.0; d.end = func(p, m):
				if m: me.strike(m, x * 4.5, Vector3.ZERO, _elem() | T.HEAVY, "attack")
				me.area(p, 2.6, x * 3.5, _elem() | T.HEAVY, "attack", "burst")
	if has.has("twin") and (swings + 1) % 3 == 0 and not d.has("hang"):
		var e := d.duplicate(); e.dir = d.dir.rotated(Vector3.UP, 0.09); e.erase("from"); kit.me.arts.shoot(e)

## Worth of one blow. What is quicker than GAP is counted less often, so it gets a little more; a slow one is heavy already
func _blow() -> float: return _dmg() * clampf(GAP / maxf(0.05, kit.weapon.every), 1.0, 1.4)
func mend(x: float) -> void:                                    # life for hits and kills: never faster than HOUSE, so that nobody stands in a crowd and lives on it
	var me := _me(); var y := minf(x / me.most, _budget); if y <= 0.0: return
	_budget -= y; me.heal(y * me.most)

# ------------------------------------------------------------------ a plain hit
func landed(m: Node, n: int) -> void:
	var me := _me(); var play: Node = me.play; var shot: bool = kit.weapon.way == "shot"
	var s: float = kit.s("steal")
	if s > 0.0: mend(minf(n * s, me.most * 0.02))
	if shot: _sent[m.id] = _clock
	if has.has("headache") and m.hp - n < m.most * 0.24:
		if m.k.get("tough", 0.0) >= 0.8: me.strike(m, _dmg(), Vector3.ZERO, 0, "item", true)          # the King is not cured so easily: he only feels each blow twice
		elif m.hp - n > 0.0: me.strike(m, m.most * 0.5, Vector3.ZERO, T.HEAVY, "item", true)
	me.arts.lands()
	if _gap > 0.0: return
	_gap = GAP; hits += 1; _streak = minf(8.0, _streak + 1.0); _streak_t = 1.6
	_again = _again + 1 if m.id == _prey else 0; _prey = m.id
	kit.tell("hit")
	var d := _blow()
	if twice > 0.0: _again_at(m, 0.14, d * 0.9, _elem())
	if wide > 0: wide -= 1; me.area(m.p, 2.8, d * 0.7, _elem(), "item", "burst")
	if has.has("bursting") and hits % 5 == 0: me.area(m.p, 2.4, d * 1.1, _elem(), "item", "burst")
	if has.has("double") and hits % 4 == 0: _again_at(m, 0.12, d)
	if has.has("thundering") and hits % 8 == 0: play.flash("spark", m.middle() + Vector3.UP * 6.0, m.middle(), 1.0, true); me.strike(m, d * 2.4, Vector3.ZERO, T.SPARK, "item")
	if has.has("gossiping") and hits % 3 == 0: var q := _next_to(m, 6.0); if q: play.flash("spark", m.middle(), q.middle(), 0.6, true); me.strike(q, d * 0.9, Vector3.ZERO, _elem(), "item", true)
	if has.has("splintered") and hits % 3 == 0: for a in [-0.6, 0.0, 0.6]: me.arts.shoot({"kind": "knife", "from": m.middle(), "dir": (m.p - me.p).normalized().rotated(Vector3.UP, a), "speed": 24.0, "range": 7.0, "dmg": d * 0.4, "bits": _elem(), "src": "item", "seen": {m.id: true}})
	if has.has("4crow") and hits % 5 == 0: me.arts.shoot({"kind": "knife", "from": me.eye() + Vector3.UP * 0.5, "dir": (m.middle() - me.eye()).normalized() + Vector3.UP * 0.35, "speed": 17.0, "life": 1.8, "dmg": d * 1.1, "home": 9.0, "pierce": 1, "src": "item", "seen": {}})
	if has.has("debts") and hits % 10 == 0: mend(me.most * 0.04)
	if has.has("applause") and hits % 12 == 0: me.area(me.p, 4.5, 20.0 * me.arts.learned(), T.HEAVY | T.STUN, "item", "slam")
	if has.has("argument"): var at: Vector3 = m.p; play.after(0.8, func(): if me.alive(): me.area(m.p if is_instance_valid(m) else at, 2.8, d * 0.45, _elem() | T.HEAVY, "item", "burst"))
	if has.has("sorry") and swings % 10 == 0: for i in 10: me.arts.shoot({"kind": "bead", "from": m.middle(), "dir": Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 10), "speed": 19.0, "range": 9.0, "home": 4.0, "dmg": _dmg() * 0.8, "bits": _elem(), "src": "item", "seen": {m.id: true}})

# ------------------------------------------------------------------ somebody has died of it
func kill(m: Node) -> void:
	if has.has("4king"): crown += 1
	var p: Vector3 = m.p; var mid: Vector3 = m.middle(); var burns: bool = m.on(T.ON.burns); var id: int = m.id; _me().play.after(0.02, _dead.bind(p, mid, burns, id))      # a moment later: what is struck while the host still answers would be lost
func _dead(p: Vector3, mid: Vector3, burns: bool, id: int) -> void:
	var me := _me(); var play: Node = me.play; if not me.alive(): return
	var d := _dmg() * clampf(kit.weapon.every / 0.4, 0.6, 2.0); _kills += 1
	if has.has("messy"): me.area(p, 2.6, d * 1.1, _elem(), "item", "burst")
	if has.has("smouldering"): play.cast("fire", p, 1.7, 3.5, "", minf(40.0, 0.35 * d), 0)
	if has.has("wintry"): me.area(p, 3.6, 3.0, T.FROST, "item", "nova")
	if has.has("bluehour"): me.area(p, 3.8, 6.0, T.FREEZE, "item", "nova")
	if has.has("4ash") and burns: me.area(p, 3.0, 24.0 * me.arts.learned(), T.FIRE, "item", "burst")
	if has.has("4bone") and _kills % 3 == 0 and bones < 3: bones += 1; play.said.emit("A bone for later"); play.flash("take", me.p, me.p, 1.0)
	if has.has("unfinished") and _clock - _sent.get(id, -9.0) < 0.5: var q: Node = play.shots.nearest(mid, 15.0, {id: true}); if q: me.arts.shoot({"kind": "pierce", "from": mid, "dir": (q.middle() - mid).normalized(), "speed": 40.0, "dmg": _dmg() * 1.8, "bits": _elem(), "home": 5.0, "seen": {id: true}})
	if has.has("morning"): var q: Node = play.shots.nearest(mid, 11.0, {id: true}); if q: play.after(0.35, func(): if me.alive() and is_instance_valid(q): play.flash("spark", q.middle() + Vector3.UP * 7.0, q.p, 1.0, true); me.area(q.p, 2.3, d * 0.5, T.FIRE | T.HEAVY, "item", "burst"))

# ------------------------------------------------------------------ being struck
func saves() -> bool:                                           # this blow does nothing at all
	var me := _me(); var by := ""
	if has.has("bucket") and not _used.has("bucket"): _used.bucket = true; by = "Clonk"
	elif bones > 0: bones -= 1; by = "A bone breaks. Not yours"
	if by == "": return false
	me.play.flash("block", me.eye() + me.forward() * 0.6, me.eye(), 1.0, true); me.play.feel.emit("block", 0.8); me.play.said.emit(by); return true
func eased(dmg: float) -> float:
	if has.has("4siege") and still > 0.8: dmg *= 0.5
	if has.has("4gold") and kit.gold > 0 and dmg > 1.0: var pays := mini(kit.gold, ceili(dmg * 0.5 / 2.0)); kit.gold -= pays; dmg -= minf(dmg * 0.5, pays * 2.0); _me().play._coins(_me().p + Vector3.UP, pays)
	return dmg
func hurt(dmg: float, who: Node) -> void:
	var me := _me(); var t: float = kit.s("thorns")
	if who and is_instance_valid(who) and who.hp > 0.0:
		if t > 0.0 or has.has("hedge"): me.strike(who, t * me.arts.learned() + (dmg * 3.0 if has.has("hedge") else 0.0), (who.p - me.p).normalized() * 0.4, 0, "item", true)
	if has.has("oven"): me.area(me.p, 3.4, 8.0 * me.arts.learned(), T.FIRE, "item", "nova")
	if has.has("4drown") and _cold <= 0.0: _cold = 4.0; me.area(me.p, 4.2, 10.0 * me.arts.learned(), T.FREEZE, "item", "nova")
func dies() -> bool:                                            # true: the rags go instead
	if not has.has("4rag") or _used.has("rag"): return false
	_used.rag = true; _me().play.said.emit("Only the rags tore"); return true
