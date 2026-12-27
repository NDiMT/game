extends "res://game/heroes/base.gd"
## Keeps the party standing. A censer that swings and throws embers, a CIRCLE that heals friends and burns the dead, a LIGHT that stuns.
func dmg() -> float: return kit.weapon.dmg * (1.0 + 0.32 * kit.weapon.rare)      # begins weak, grows most: else he stands in the deep for ever and nothing falls
func _down() -> float: return T.DEEP_HEAL[clampi(play.spec.floor, 0, 2)]
func learned() -> float: return 1.0 + 0.32 * kit.weapon.rare
var _clock := 9.0
var _halo_at := 0.0
func attack(dt: float) -> void:
	_clock += dt
	var w: Dictionary = kit.weapon
	if w.has("reach") and (swing > 0.0 or input.attack): me.reach_for(w.reach)
	if not input.attack or swing > 0.0 or not calm() or not me.held.is_empty(): return
	swing = w.every / kit.haste(); count += 1
	if w.has("speed"):
		act("bead"); var n := 2 if kit.has("embers") and count % 2 == 0 else 1; var d := toward(w.speed, 9.0)
		for i in n: shoot({"kind": "bead", "speed": w.speed, "dir": turned(d, i * 12.0), "dmg": dmg(), "bits": bits(), "home": w.home + (4.0 if kit.has("guided") else 0.0)})
	else: act("censer"); play.after(w.at, _swing.bind(w))
	if kit.has("incense") and count % 4 == 0: play.cast("smoke", me.p + me.forward() * 1.2, 1.9 * kit.area(), 3.0, "", 3.9, 0)
func _swing(w0: Dictionary) -> void:
	if not me.alive(): return
	var w := w0.duplicate(); w.dmg = dmg(); w.bits = bits()
	var got: Array = play.blow(me.eye(), me.forward(), w)
	if w.has("ring") and not got.is_empty(): me.area(got[0].p, w.ring * kit.area(), 10.0 * learned(), T.FROST | bits(), "attack", "nova")
	var n: int = w.embers * (2 if kit.has("embers") else 1); var d := toward(17.0, 10.0, 10.0)
	for i in n: shoot({"kind": "ember", "speed": 17.0, "range": 9.5, "dir": turned(d, (i - (n - 1) * 0.5) * 11.0), "dmg": w.ember * learned(), "bits": bits(), "home": 6.0 if kit.has("guided") else 0.0})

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
