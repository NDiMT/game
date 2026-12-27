extends "res://game/heroes/base.gd"
## Crowds. Quick bolts, FROST RING around oneself, FIREBALL.
var _walked := 0.0
var _last := Vector3.ZERO
var _beam := 0.0

func attack(dt: float) -> void:
	if kit.has("socks"): _walked = minf(12.0, _walked + minf(me.p.distance_to(_last), 0.5)); _last = me.p
	var w: Dictionary = kit.weapon; _beam = maxf(0.0, _beam - dt)
	if is_instance_valid(_cone): _cone.follow(me.hands.tip(), (me.eye() + me.aim() * _fan[0] - me.hands.tip()).normalized())      # it goes where he looks
	if not strikes(): return
	swing = w.every / kit.haste(); count += 1; var b := bits()
	if kit.has("jolt") and count % (3 if not w.has("beam") else 7) == 0: b |= T.SPARK
	if _walked >= 10.0: _walked = 0.0; b |= T.SPARK
	if w.has("hang"): _hang(w, b); return
	if w.has("cone"): _shine(w, b); return
	if w.has("beam"): _read(w, b); return
	act("bolt"); var d := toward(w.speed, 8.0)
	for i in int(w.get("count", 1)):
		var a: float = 0.0 if not w.has("count") else [-14.0, 14.0, -30.0, 30.0][i % 4]
		_bolt(turned(d, a), w, b, 1.0 if i < 2 else 0.6)
	if kit.has("fork"): for a in [-11.0, 11.0]: _bolt(turned(d, a), w, bits(), 0.4)
func _bolt(d: Vector3, w: Dictionary, b: int, k: float) -> void:
	var s := {"kind": "orb" if w.has("splash") else "bolt", "speed": w.speed, "dir": d, "dmg": dmg() * k, "bits": b, "r": 0.24 if not w.has("splash") else 0.4, "home": w.get("home", 0.0) + (4.0 if kit.has("seeker") else 0.0)}
	if w.has("splash"): s.dmg = 0.0; s.end = func(p, _m): me.area(p, w.splash * kit.area(), dmg() * k, b, "attack", "burst"); if w.legend == "grandmother": _pull(p, w, k)
	shoot(s)
func _pull(p: Vector3, w: Dictionary, k: float) -> void:        # Grandmother: they come closer, and it bursts again
	play.flash("nova", p, p, 3.0, true)
	for m in play.monsters.values(): if m.hp > 0.0 and not m.doomed and m.p.distance_to(p) < 5.5: me.strike(m, 2.0, (m.p - p).normalized() * 1.6, T.PULL, "item")
	play.after(0.4, func(): if me.alive(): me.area(p, w.splash * 1.3 * kit.area(), dmg() * k * 0.55, bits(), "item", "burst"))
## The orb: thrown to where one looks, it hangs there and shoots at whoever is nearest. Three at a time; the oldest goes when a fourth comes
var _orbs := []
func _hang(w: Dictionary, b: int) -> void:
	act("bolt"); _orbs = _orbs.filter(func(o): return not o.gone)
	if _orbs.size() >= int(w.most): _orbs.pop_front().hang = 0.0
	var sun: bool = w.legend == "sun"; var o := {"kind": "orb", "speed": w.speed, "range": 7.5, "dir": toward(w.speed, 9.0), "dmg": dmg() * 1.2, "bits": b, "r": 0.4, "hang": w.hang / (0.5 + 0.5 * kit.haste()), "beat": w.beat / kit.haste(), "shoots": _orb.bind(w, b)}
	if sun: o.end = func(p, _m): me.area(p, 3.4, dmg() * 2.5, bits() | T.FIRE, "item", "burst")
	_orbs.append(shoot(o))
func _orb(p: Vector3, w: Dictionary, b: int) -> void:
	if not me.alive(): return
	if w.legend == "sun": for m in play.monsters.values(): if m.hp > 0.0 and not m.doomed and m.middle().distance_to(p) < 3.0 + m.k.r: me.strike(m, dmg() * 0.3, Vector3.ZERO, T.FIRE, "item"); play.flash("spark", p, m.middle(), 0.4)
	var seen := {}
	for i in (2 if kit.has("fork") else 1):
		var q: Node = play.shots.nearest(p, w.beam * kit.area() + (3.0 if kit.has("seeker") else 0.0), seen)
		if q == null: return
		seen[q.id] = true; play.shots.fire({"kind": "bolt", "from": p, "dir": (q.middle() + q.vel * 0.1 - p).normalized(), "speed": 26.0, "range": 12.0, "dmg": dmg() * (1.0 if i == 0 else 0.5), "bits": b, "home": 4.0, "pierce": 0, "seen": {}})
var _cone: Variant = null
var _fan := []
func _fans() -> GDScript: return load("res://dark/magic/spells.gd")
func _hue() -> Color: var c: Vector3 = me.hands.weapon.shine() if me.hands.weapon else Vector3(0.35, 0.65, 1.0); return Color(c.x, c.y, c.z)
## The lantern: everybody in a cone of cold light, eight times a second; every fourth beat slows
func _shine(w: Dictionary, b: int) -> void:
	var a: float = w.cone + (14.0 if kit.has("fork") else 0.0); var r: float = w.beam * kit.area() + (2.0 if kit.has("seeker") else 0.0); var f: Vector3 = me.aim(); var eye: Vector3 = me.eye()
	if _beam <= 0.0:
		act("bolt"); _beam = 0.42
		if not play.bare: play.view.light.add(eye + f * minf(r * 0.55, 3.4), 3.0, 0.75, _hue(), r)      # the cone lights the place it falls on
	if count % 4 == 0: b |= T.FROST
	if not play.bare: _cone = _fans().beam(_cone, play.view, me.hands.tip(), (eye + f * r - me.hands.tip()).normalized(), r, a, _hue(), w.every / kit.haste() + 0.1); _fan = [r, a]
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.doomed or m.state == "rise": continue
		var d: Vector3 = m.middle() - eye; var l := d.length()
		if l - m.k.r > r or rad_to_deg(d.angle_to(f)) > a + rad_to_deg(atan2(maxf(m.k.r, m.k.h * 0.35), l)) or not play.solid.sees(eye, m.middle()): continue
		me.strike(m, dmg(), Vector3.ZERO, b, "attack")
func _read(w: Dictionary, b: int) -> void:
	if _beam <= 0.0: act("bolt")
	_beam = 0.3
	var l := []; var t: Node = play.aimed(me.eye(), me.aim(), w.beam * kit.area(), 22.0)
	if t: l.append(t)
	if t and kit.has("fork"):
		var q: Node = play.shots.nearest(t.middle(), 5.0, {t.id: true})
		if q: l.append(q)
	if t and kit.has("seeker"): var q: Node = play.shots.nearest(t.middle(), 6.0, {t.id: true}); if q and not l.has(q): l.append(q)
	if t and w.legend == "chapter": for m in play.monsters.values(): if l.size() < 4 and not l.has(m) and m.hp > 0.0 and not m.doomed and m.p.distance_to(t.p) < 7.0 and play.solid.sees(t.middle(), m.middle()): l.append(m)
	for m in l: me.strike(m, dmg() * (1.0 if m == t else 0.8 if w.legend == "chapter" else 0.5), Vector3.ZERO, b, "attack"); play.flash("spark", muzzle() if m == t else t.middle(), m.middle(), 0.5, count % 2 == 0)

func _twice(f: Callable) -> void:
	f.call()
	if kit.has("twoleft"): play.after(0.45, func(): if me.alive(): f.call())
func skill1() -> void:
	act("ring"); spend("skill1", 8.5); var to := ground(13.0); me.guard = maxf(me.guard, minf(me.guard + 6.0 + 10.0 * play.spec.floor, 40.0))      # some of the ice stays on him, more the deeper he is
	_twice(func(): _ring(to if kit.has("toss") else me.p))
func _ring(p: Vector3) -> void:
	var b := T.FREEZE | (T.FIRE if kit.has("allburns") else 0); var r: float = 4.6 * kit.area()
	me.area(p, r, 22.0 * learned(), b, "skill1", "nova")
	if kit.has("winter"): play.cast("frost", me.p, r * 0.72, 4.0, play.link.me, 6.0, 0)
func skill2() -> void:
	act("fireball"); spend("skill2", 6.0); var l: Array = [-13.0, 0.0, 13.0] if kit.has("litter") else [0.0]; var k := 0.5 if kit.has("litter") else 1.0
	_twice(func(): var d := toward(19.0, 8.0); for a in l: shoot({"kind": "fireball", "speed": 19.0, "dir": turned(d, a), "dmg": 0.0, "r": 0.4, "src": "skill2", "end": func(p, _m): _burst(p, k)}))
func _burst(p: Vector3, k: float) -> void:
	var r: float = 2.8 * kit.area() * (0.8 if k < 1.0 else 1.0); var boom := func(): me.area(p, r, 56.0 * k * learned(), T.FIRE | T.HEAVY, "skill2", "burst"); me.shake(0.25)
	if kit.has("breath"):
		for m in play.monsters.values(): if m.hp > 0.0 and m.p.distance_to(p) < r + 3.0: me.strike(m, 2.0, (m.p - p).normalized() * 1.5, T.PULL, "skill2")
		play.flash("nova", p, p, r, true); play.after(0.3, boom)
	else: boom.call()
	if kit.has("carpet"): var f: float = play.solid.floor_at(p); if absf(f) < 50.0: play.cast("fire", Vector3(p.x, f, p.z), r * 0.85, 4.0, "", 6.0 * k, 0)

func dodged(dir: Vector3) -> void:
	if kit.has("decoy"): play.cast("decoy", me.p, 0.4, 2.2, "", 0.0, 0)
	if kit.has("coldfeet"): play.cast("frost", me.p, 2.0 * kit.area(), 3.5, "", 7.0, 0)
	if kit.has("blink"):
		for i in 12:
			var q: Vector3 = me.p + dir * 6.0 * kit.area() * (1.0 - i / 12.0); var f: float = play.solid.floor_at(q)
			if f > -4.0 and f < 50.0 and absf(f - me.p.y) < 2.0 and play.solid.fits(Vector3(q.x, f, q.z), 0.36) and play.nav.reach(me.p, q) and play.Room.passage_at(play.room, q.x, q.z) == play.Room.passage_at(play.room, me.p.x, me.p.z): me.p = me.beside(Vector3(q.x, f, q.z)); play.look.flash = 0.2; break
