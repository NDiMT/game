extends "res://game/heroes/base.gd"
## Kills from afar. Tap shoots; held, the string is drawn and the arrow goes through whoever stands in line. SNARE holds, VOLLEY rains.
var drawn := 0.0                                               # 0..1, shown by the hands
var free := 0                                                  # arrows that need no drawing
var out := false                                               # the one arrow is away
var _marks := {}
func enter() -> void: _marks.clear(); out = false; drawn = 0.0
func speed() -> float: return 0.75 if drawn > 0.3 and kit.weapon.has("draw") else 1.0

func attack(dt: float) -> void:
	var w: Dictionary = kit.weapon; var one: bool = kit.has("onearrow"); var string: bool = kit.has("cheapstring")
	if not calm() or not me.held.is_empty(): drawn = 0.0; return
	if one:
		if input.attack and not out and swing <= 0.0: out = true; swing = 0.25; _loose(3.4 * maxf(1.0, w.every / 0.45), 9, true)
		return
	if not w.has("draw"):
		if input.attack and swing <= 0.0: swing = w.every / kit.haste() * (1.5 if string else 1.0); _loose(1.9 if string else 1.0, int(w.get("pierce", 0)) + (3 if string else 0))
		return
	if string:
		if input.attack and swing <= 0.0: swing = w.every * 1.75 / kit.haste(); _loose(w.full * 0.8, w.pierce)
		return
	if input.attack:
		if drawn == 0.0 and swing <= 0.0:
			swing = w.every / kit.haste()
			if free > 0: free -= 1; _loose(w.full, w.pierce)
			else: _loose(1.0, 0)
			drawn = 0.001
		elif drawn > 0.0:
			if swing <= 0.0:
				if drawn < 0.01: me.hands.act("draw")
				drawn = minf(1.0, drawn + dt / w.draw * kit.haste())
				if drawn >= 1.0: _over_t += dt
				if _over_t > 0.5: _release()                                # a thumb that only holds shoots as well
	elif drawn > 0.0:
		if drawn >= 0.98: _release()
		else: drawn = 0.0
	else: _over_t = 0.0
var _over_t := 0.0
func _release() -> void: _over_t = 0.0; drawn = 0.0; swing = 0.2; _loose(kit.weapon.full, kit.weapon.pierce)

func _loose(k: float, pierce: int, back := false) -> void:
	var w: Dictionary = kit.weapon; var big := k > 1.6; act("pierce" if big else "knife" if w.fam == "knives" else "arrow"); if big: me.shake(0.15)
	count += 1
	var d := {"kind": "pierce" if big else "knife" if w.fam == "knives" else "arrow", "speed": w.speed * (1.25 if big else 1.0), "dmg": dmg() * k, "bits": bits() | (T.HEAVY if big else 0), "pierce": pierce, "bounce": 2 if kit.has("thread") else 0, "hit": _hits.bind(k), "back": back, "both": back}
	if w.has("range"): d.range = w.range
	if back: d.range = 16.0; d.end = func(_p, _m): out = false; me.hands.act("catch")
	shoot(d)
func _hits(m: Node, p: Vector3, dir: Vector3, k: float) -> void:
	if kit.has("split"):
		for a in [-38.0, 0.0, 38.0]: shoot({"kind": "knife", "from": p, "dir": turned(dir, a), "speed": 24.0, "range": 7.0, "dmg": dmg() * 0.32 * k, "bits": bits(), "seen": {m.id: true}, "home": 7.0 if kit.has("thread") else 0.0})
	if kit.has("mark"):
		_marks[m.id] = _marks.get(m.id, 0) + 1
		if _marks[m.id] % 3 == 0: me.area(m.p, 2.8 * kit.area(), 42.0, bits(), "attack", "burst")

func skill1() -> void:                                          # a snare
	act("trap"); spend("skill1", 7.5); var to := ground(12.0); var f := (4 if kit.has("spring") else 0) | (8 if kit.has("web") else 0)
	var l := [to]
	if kit.has("triplets"): for a in [90.0, -90.0]: var q := to + turned(me.forward(), a) * 2.6; q.y = play.solid.floor_at(q); if absf(q.y - to.y) < 1.5: l.append(q)
	for q in l: play.cast("trap", q, 1.35 * kit.area(), 25.0, "", 0.0, f)
func skill2() -> void:
	act("volley"); spend("skill2", 9.0)
	if kit.has("allatonce"):
		var d := toward(34.0, 5.0)
		for i in 11: shoot({"kind": "arrow", "speed": 34.0, "dir": turned(d, (i - 5) * 4.0), "dmg": 17.0, "bits": bits() | (T.FROST if kit.has("hail") else 0), "src": "skill2", "pierce": 2})
		return
	var t: Node = play.aimed(me.eye(), me.aim(), 22.0, 14.0); var p := ground(20.0)
	play.cast("volley", p, 2.7 * kit.area(), 1.9, "m%d" % t.id if t and kit.has("weather") else "", 6.6, 16 if kit.has("hail") else 0)
func dodged(_dir: Vector3) -> void:
	if kit.has("ghost"): me.unseen = 2.0
	if kit.has("nails"): play.cast("trap", me.p, 1.6, 9.0, "", 0.0, 0)
	if kit.has("parting"):
		var t: Node = play.shots.nearest(me.eye(), 14.0)
		if t: for a in [-6.0, 0.0, 6.0]: shoot({"kind": "arrow", "speed": 34.0, "dir": turned((t.middle() - muzzle()).normalized(), a), "dmg": 11.0, "bits": bits(), "src": "dodge", "hit": _hits.bind(0.8)})
