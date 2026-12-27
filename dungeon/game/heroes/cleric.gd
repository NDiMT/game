extends "res://game/heroes/base.gd"
## Keeps the party standing. A censer that swings and throws embers, a CIRCLE that heals friends and burns the dead, a LIGHT that stuns.
func dmg() -> float: return kit.weapon.dmg * pow(kit.weapon.up, 1.3)      # begins weak, grows most: else he stands in the deep for ever and nothing falls
func _down() -> float: return T.DEEP_HEAL[clampi(play.spec.floor, 0, 2)]
func learned() -> float: return pow(kit.weapon.up, 1.3)
var _clock := 9.0
var _halo_at := 0.0
func attack(dt: float) -> void:
	_clock += dt
	var w: Dictionary = kit.weapon
	if w.has("reach") and (swing > 0.0 or input.attack): me.reach_for(w.reach)
	if not strikes(): return
	swing = w.every / kit.haste(); count += 1
	if w.has("sight"): _holds_up(w)
	elif w.has("speed"):
		act("bead"); var n := 2 if kit.has("embers") and count % 2 == 0 else 1; var d := toward(w.speed, 9.0)
		for i in n: shoot({"kind": "bead", "speed": w.speed, "dir": turned(d, i * 12.0), "dmg": dmg(), "bits": bits(), "home": w.home + (4.0 if kit.has("guided") else 0.0)})
	else: act("censer"); play.after(w.at, _swing.bind(w))
	if kit.has("incense") and count % (4 if not w.has("sight") else 16) == 0: play.cast("smoke", me.p + me.forward() * 1.2, 1.9 * kit.area(), 3.0, "", 3.9, 0)
func _swing(w0: Dictionary) -> void:
	if not me.alive(): return
	var w := w0.duplicate(); w.dmg = dmg(); w.bits = bits()
	var got: Array = play.blow(me.eye(), me.forward(), w)
	if w.has("ring") and not got.is_empty(): me.area(got[0].p, w.ring * kit.area(), 10.0 * learned(), T.FROST | bits(), "attack", "nova")
	if w.has("sparks") and not got.is_empty(): _sparks(got, w)
	if w.legend == "house" and count % 3 == 0: var at: Vector3 = got[0].p if got else ground(2.5); play.cast("smoke", at, 2.4 * kit.area(), 3.0, "", 3.0, 0); play.cast("fire", at, 2.4 * kit.area(), 3.0, "", minf(40.0, dmg() * 0.4), 0)
	if w.legend == "curfew" and count % 3 == 0: me.area(me.p, 7.5, dmg() * 0.4, T.STUN | T.LONG, "item", "nova")
	var n: int = w.embers * (2 if kit.has("embers") else 1); var d := toward(17.0, 10.0, 10.0)
	for i in n: shoot({"kind": "ember", "speed": 17.0, "range": 9.5, "dir": turned(d, (i - (n - 1) * 0.5) * 11.0), "dmg": w.ember * learned(), "bits": bits(), "home": 6.0 if kit.has("guided") else 0.0})

## The star: sparks fly on from whom it met, to somebody else if there is one
func _sparks(got: Array, w: Dictionary) -> void:
	var met := {}; for m in got: met[m.id] = true
	var from: Vector3 = got[0].middle(); var n: int = w.sparks * (2 if kit.has("embers") else 1); var on: Vector3 = (got[0].p - me.p).normalized()
	for i in n: shoot({"kind": "ember", "from": from, "speed": 15.0, "range": 8.0, "dir": turned(on, (i - (n - 1) * 0.5) * 30.0), "dmg": w.ember * learned(), "bits": bits() & ~T.HEAVY, "home": 9.0 if kit.has("guided") else 6.0, "seen": met.duplicate(), "src": "item"})
## The icon: whoever is seen by it burns
var _stares := {}
var _raised := 0.0
func _holds_up(w: Dictionary) -> void:
	if _clock - _raised > 0.5: act("bead"); play.flash("nova", me.p, me.p, 1.2)
	elif count % 4 == 0: me.do("light" if count % 12 == 0 else "bead")
	_raised = _clock; var f: Vector3 = me.aim(); var eye: Vector3 = me.eye(); var l := []
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.doomed or m.state == "rise": continue
		var d: Vector3 = m.middle() - eye; var far := d.length()
		if far - m.k.r < w.beam * kit.area() and rad_to_deg(d.angle_to(f)) < w.sight + (12.0 if kit.has("guided") else 0.0) + rad_to_deg(atan2(m.k.r, far)) and play.solid.sees(eye, m.middle()): l.append([far, m])
	l.sort_custom(func(a, b): return a[0] < b[0])
	for x in l.slice(0, int(w.eyes) * (2 if kit.has("embers") else 1)):
		var m: Node = x[1]; me.strike(m, dmg(), Vector3.ZERO, bits() if count % 2 == 0 else bits() & ~T.FIRE, "attack"); if not play.bare: play.fx.throw("ember", m.middle(), 3, Vector3.UP * 1.6, 1.4, 0.022, 0.6)
		if w.legend == "saint": _stares[m.id] = _stares.get(m.id, 0) + 1; if _stares[m.id] % 7 == 0: me.strike(m, dmg() * 3.0, Vector3.ZERO, T.STUN | T.LONG, "item"); play.flash("crit", m.middle(), m.middle(), 1.0, true)

func skill1() -> void:
	act("circle"); spend("skill1", 13.0); var on := ""; var p: Vector3 = me.p
	if kit.has("housecall"):
		var o: Node = play.friend_in_sight(me.eye(), me.aim(), 16.0)
		if o: on = o.id; p = o.p
		else: p = ground(14.0)
	var f := (1 if kit.has("thickair") else 0) | (2 if kit.has("rising") else 0) | (4 if kit.has("amen") else 0)
	play.cast("circle", p, 3.2 * kit.area(), 6.0, on, 2.2 * (1.0 + kit.s("heal")), f)
func skill2() -> void:
	act("light"); spend("skill2", 11.5); flash_light(me.eye(), me.p)
	if kit.has("nightlight"): play.cast("light", me.p + me.forward() * 1.5, 0.5, 3.1, "", 0.0, 0)
func flash_light(from: Vector3, floor_: Vector3, again := false) -> void:        # everybody who can see the place
	var r: float = 9.0 * kit.area(); play.flash("nova", floor_, floor_, r, true); play.look.flash = maxf(play.look.flash, 0.3)
	for m in play.monsters.values():
		if m.hp > 0.0 and not m.doomed and m.middle().distance_to(from) < r + m.k.r and play.solid.sees(from, m.middle()): me.strike(m, 14.0 * learned(), Vector3.ZERO, T.STUN | T.LONG | (T.ROT if kit.has("verdict") else 0), "skill2")
	if kit.has("warmth"): play.link.tell("mend", [floor_, r, (3.0 if again else 9.0) * _down() * (1.0 + kit.s("heal"))])

func dodged(_dir: Vector3) -> void:
	if kit.has("lefton"): play.cast("fire", me.p, 1.7 * kit.area(), 4.0, "", 5.0, 0)
	if kit.has("halo") and _halo_at + 4.0 < _clock: me.halo = 2.5; _halo_at = _clock      # not at every step: once in four seconds
	if kit.has("mercy"): me.heal(2.5 * _down())
func dodging(_dt: float) -> void:
	if not kit.has("mercy"): return
	for o in play.others.values():
		if o.alive() and not me.passed.has(o.id) and o.p.distance_to(me.p) < 1.6: me.passed[o.id] = true; play.link.tell("mend", [o.p, 0.8, 10.0 * (1.0 + kit.s("heal"))])
