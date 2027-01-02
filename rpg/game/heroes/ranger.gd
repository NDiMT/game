extends "res://game/heroes/base.gd"
## Kills from afar. A bow is PULLED: the string moves in the frame of the press, comes back while one holds, is full after the weapon's "pull" s and stays there; the arrow leaves in the frame in which one lets go, the harder the further it was pulled, a full one through everybody. A tap is a quick arrow. Crossbow, knives, repeater and chakram shoot when pressed and go on while held. SNARE holds, VOLLEY rains.
var drawn := 0.0                                               # 0..1 how far the string is pulled: the one truth for hands, button, friends, sound and bot
var gift := 0                                                  # full arrows a kill has given
var out := false                                               # the one arrow is away
var fulls := 0                                                 # full pulls let go so far, for lessons and tests
const AT_ONCE := 0.08                                          # s to a full pull for whom it is full at once; a tap waits for it
const FINDS := 0.12                                            # so far the string gives while the hand still fetches the next arrow
var _fetch := 0.0                                              # s until the hand has the next arrow
var _busy := 0.0                                               # s in which the hands throw a snare or a volley
var _on := false                                               # the thumb is down, or it has let go and the arrow is still owed
var _owed := 0.0                                               # s in which an arrow let go too early may still leave
var _cuts := 0
var _was := false
var _marks := {}
func enter() -> void: _marks.clear(); out = false
func stop() -> void: drawn = 0.0; _on = false; _owed = 0.0      # dead, swallowed: the string is slack and no arrow comes of it
func bow() -> bool: return kit.weapon.has("pull")
func eager() -> bool: return gift > 0 or kit.has("cheapstring")      # the string is full at once
func gauge() -> float: return drawn
func speed() -> float: return 0.88 if drawn >= 1.0 else 1.0

func attack(dt: float) -> void:
	_busy = maxf(0.0, _busy - dt); if bow(): _pull(dt); return
	drawn = 0.0; var w: Dictionary = kit.weapon; var great: bool = eager() or kit.has("onearrow")
	if great and not _was: play.feel.emit("full", 1.0)
	_was = great
	if (w.has("burst") or w.has("out")) and not kit.has("onearrow"): _others(w, kit.has("cheapstring"), dt); return
	if out or not strikes(): return
	if kit.has("onearrow"): out = true; swing = 0.25; _loose(3.6 * maxf(1.0, w.every / 0.55), 9, true, true); return
	swing = w.every / kit.haste() * (1.5 if kit.has("cheapstring") else 1.0)
	if not great: _loose(1.0, int(w.get("pierce", 0)), false); return
	gift = maxi(0, gift - 1); _loose(1.9, int(w.get("pierce", 0)) + 3, true)

func _pull(dt: float) -> void:
	var w: Dictionary = kit.weapon; var h: float = kit.haste(); var hold: bool = input.attack; var free: bool = calm() and me.held.is_empty() and _busy <= 0.0 and not out
	_fetch = maxf(0.0, _fetch - dt); var tap := early > 0.0                                    # pressed less than 0.3 s ago
	if input.cuts != _cuts and not hold: _on = false; early = 0.0; tap = false                   # the finger was taken away, it did not let go
	elif hold or early == 0.3: _on = true; _owed = 0.3
	_cuts = input.cuts
	var goes := _on and not hold
	if not _on or not free: drawn = maxf(0.0, drawn - dt * 6.0)
	elif drawn < 1.0 and (hold or eager()):                       # a tap leaves with what it has; only the string that is full at once waits for that
		if _fetch > 0.0: drawn = maxf(drawn, minf(FINDS, drawn + dt * 0.6))
		else: drawn += dt / (AT_ONCE if eager() else w.pull / h); if drawn > 0.999: drawn = 1.0; play.feel.emit("full", 1.0)
	if not goes: return
	if not free and not tap: _on = false; return                  # let go in a dodge: the string goes back, nothing is lost
	if not free or swing > 0.002 or eager() and drawn < 1.0:
		_owed -= dt; if _owed <= 0.0 and swing <= 0.002 or _owed < -0.3: _on = false
		return
	var full := drawn >= 1.0; var k: float = pow(drawn, 1.5); _on = false; early = 0.0
	if full and not strong(): full = false; k = 0.55                # no strength behind it: it flies, that is all
	swing = w.every / h; _fetch = lerpf(w.every, w.pull + 0.2 if kit.has("cheapstring") else w.fetch, k) / h; drawn = 0.0
	if kit.has("cheapstring"): swing = _fetch
	if full: fulls += 1; gift = maxi(0, gift - 1)
	if kit.has("onearrow"): out = true; swing = 0.25; _fetch = 0.0; _loose(lerpf(1.8, 3.9, k) * maxf(1.0, w.every / 0.55), 9, full, true); return
	_loose(lerpf(1.0, w.full, k), int(w.pierce) if full else 0, full)

func muzzle() -> Vector3: return super() if not bow() else me.eye() + Vector3(cos(me.yaw), 0, -sin(me.yaw)) * 0.07 - Vector3.UP * 0.14      # the arrow lies a little right of the middle and under it (dark/hands/hands.gd BOW)
func _loose(k: float, pierce: int, big: bool, back := false) -> void:
	var w: Dictionary = kit.weapon; act("pierce" if big else "knife" if w.fam == "knives" else "arrow"); if big: me.shake(0.15)
	count += 1
	var d := {"kind": "pierce" if big else "knife" if w.fam == "knives" else "arrow", "speed": w.speed * (1.25 if big else 1.0), "dmg": dmg() * k, "bits": bits() | (T.HEAVY if big else 0), "pierce": pierce, "bounce": 2 if kit.has("thread") else 0, "hit": _hits.bind(k), "back": back, "both": back}
	if w.has("range"): d.range = w.range
	if back: d.range = 16.0; d.end = func(_p, _m): out = false; me.hands.act("catch")
	shoot(d)
func _hits(m: Node, p: Vector3, dir: Vector3, k: float) -> void:
	if k >= 1.0 and me.hook("pin") and is_instance_valid(m) and m.hp > 0.0: m.pinned(dir)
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
	_busy = 0.25; act("trap"); spend("skill1", 7.5); var to := ground(12.0); var f := (4 if kit.has("spring") else 0) | (8 if kit.has("web") else 0)
	var l := [to]
	if kit.has("triplets"): for a in [90.0, -90.0]: var q := to + turned(me.forward(), a) * 2.6; q.y = play.solid.floor_at(q); if absf(q.y - to.y) < 1.5: l.append(q)
	for q in l: play.cast("trap", q, 1.35 * kit.area(), 25.0, "", 0.0, f)
func skill2() -> void:
	_busy = 0.25; act("volley"); spend("skill2", 9.0)
	if kit.has("allatonce"):
		var d := toward(34.0, 5.0)
		for i in 11: shoot({"kind": "arrow", "speed": 34.0, "dir": turned(d, (i - 5) * 4.0), "dmg": 17.0 * learned(), "bits": bits() | (T.FROST if kit.has("hail") else 0), "src": "volley", "pierce": 2})
		return
	var t: Node = play.aimed(me.eye(), me.aim(), 22.0, 14.0); var p := ground(20.0)
	play.cast("volley", p, 2.7 * kit.area(), 1.9, "m%d" % t.id if t and kit.has("weather") else "", minf(40.0, 6.6 * learned()), 16 if kit.has("hail") else 0)
func dodged(dir: Vector3) -> void:
	super(dir)
	if kit.has("nails"): play.cast("trap", me.p, 1.6, 9.0, "", 0.0, 0)
	if kit.has("parting"):
		var t: Node = play.shots.nearest(me.eye(), 14.0)
		if t: for a in [-6.0, 0.0, 6.0]: shoot({"kind": "arrow", "speed": 34.0, "dir": turned((t.middle() - muzzle()).normalized(), a), "dmg": 11.0, "bits": bits(), "src": "dodge", "hit": _hits.bind(0.8)})
