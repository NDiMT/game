extends "res://game/heroes/base.gd"
## Kills from afar. The arrow leaves in the frame of the press, always; held, they go on at an even pace. Whoever does not shoot for a breath (the bow's "rest", s) has a GREAT ARROW on the string: it goes through everybody. SNARE holds, VOLLEY rains.
var rest := 9.0                                                # s since the last arrow
var gift := 0                                                  # great arrows a kill has given
var out := false                                               # the one arrow is away
var breaths := 0                                               # great arrows after a rain, for lessons and tests
var _marks := {}
func enter() -> void: _marks.clear(); out = false; rest = 9.0
func _breath() -> float: return kit.weapon.get("rest", INF) / kit.haste()
func great() -> bool: return gift > 0 or kit.has("onearrow") or kit.has("cheapstring") or rest >= _breath()
func gauge() -> float: return 0.0 if not kit.weapon.has("rest") or out else 1.0 if great() else clampf(rest / _breath(), 0.0, 0.99)      # 1 = the great arrow lies there: the hands and a friend's bow show it

func attack(dt: float) -> void:
	var w: Dictionary = kit.weapon; var was := great(); if me.held.is_empty(): rest += dt
	if great() and not was: play.feel.emit("full", 1.0)
	if (w.has("burst") or w.has("out")) and not kit.has("onearrow"): _others(w, kit.has("cheapstring"), dt); return
	if out or not strikes(): return
	var bow: bool = w.has("rest"); var big := great(); breaths += int(bow and rest >= _breath() and count > 1); rest = 0.0
	if kit.has("onearrow"): out = true; swing = 0.25; _loose(3.6 * maxf(1.0, w.every / 0.55), 9, true); return
	swing = w.every / kit.haste()
	if kit.has("cheapstring"): swing = w.rest * 0.75 / kit.haste() if bow else swing * 1.5; _loose(w.full * 0.8 if bow else 1.9, int(w.get("pierce", 0)) + (0 if bow else 3)); return
	if not big: _loose(1.0, 0 if bow else int(w.get("pierce", 0))); return
	gift = maxi(0, gift - 1); _loose(w.full if bow else 1.9, int(w.get("pierce", 0)) + (0 if bow else 3))

func muzzle() -> Vector3: return super() if not kit.weapon.has("rest") else me.eye() - Vector3(cos(me.yaw), 0, -sin(me.yaw)) * 0.12 - Vector3.UP * 0.20      # the bow stands on the left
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
		if _marks[m.id] % 3 == 0: me.area(m.p, 2.8 * kit.area(), 34.0, bits(), "attack", "burst")

# ------------------------------------------------------------------ the repeater and the chakram
var _left := 0                                                  # bolts of this breath still to come
var _next := 0.0
var _run := 0
func _others(w: Dictionary, string: bool, dt: float) -> void:
	_next -= dt; if not w.has("burst"): _left = 0
	if _left > 0 and _next <= 0.0: _bolt(w, string)
	if not strikes(): return
	count += 1; swing = w.every / kit.haste() * (1.4 if string else 1.0)
	if w.has("burst"): act("arrow"); _left = int(w.burst); _run = 0; _bolt(w, string); return
	act("knife"); var d := toward(w.speed, 8.0)                    # out and back, through everybody, twice
	for a in ([-13.0, 13.0] if w.legend == "moons" else [0.0]):
		shoot({"kind": "chakram", "speed": w.speed, "range": w.range, "dir": turned(d, a), "dmg": dmg() * (1.6 if string else 1.0), "bits": bits(), "pierce": 99, "r": 0.45, "back": true, "both": true, "hit": _hits.bind(0.7), "home": 3.0 if kit.has("thread") else 0.0})
func _bolt(w: Dictionary, string: bool) -> void:                # one of a burst; the Wasp goes on for as long as it hits
	var first := _run == 0; _left -= 1; _next = w.gap; _run += 1; var d := toward(w.speed, 7.0); if not first: d = turned(d, randf_range(-1.8, 1.8))
	shoot({"kind": "arrow", "speed": w.speed, "dir": d, "dmg": dmg() * (1.8 if string else 1.0), "bits": bits(), "pierce": 3 if string else 0, "bounce": 2 if kit.has("thread") else 0,
		"hit": _stung.bind(first, w.legend == "wasp")})
	if not first and not play.bare: me.hands.act("arrow")

func _stung(m: Node, p: Vector3, dir: Vector3, first: bool, wasp: bool) -> void:
	if wasp and _left < 2 and _run < 30: _left += 1; swing = maxf(swing, 0.2)
	if first: _hits(m, p, dir, 0.6)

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
