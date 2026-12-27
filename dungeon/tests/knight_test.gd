extends "res://tests/fights_test.gd"
## The knight's shield: tools/gd.sh 58 -s tests/knight_test.gd      what is stopped, what a notch is worth, the parry, heavy blows, the cards, the straw man. Prints OK or FAIL for each.
func middle() -> Vector3:                                        # a flat strip before him and behind him
	var r: Rect2 = play.room.inner
	for x in range(int(r.position.x) + 3, int(r.end.x) - 3):
		for z in range(int(r.position.y) + 7, int(r.end.y) - 5):
			if range(-6, 6).all(func(dz): return [-0.4, 1.0].all(func(dx): var q := Vector3(x + dx, 0, z + dz); return absf(play.solid.floor_at(q)) < 0.1 and play.solid.fits(q, 0.6))): return Vector3(x, 0, z)
	return Vector3.INF
func small() -> void:                                             # any room with a fight in it, emptied
	for sd in range(1, 400):
		var o: Array = Run.offers(sd, [])
		for i in o.size():
			if o[i].kind != "fight": continue
			play.cls = "knight"; play.begin(sd); play._enter([i + 1], true); play.host.enter(); play.me.life = 9999.0; play.me.most = 9999.0
			for m in play.monsters.values(): m.free()
			play.monsters.clear(); play.den = {}; play.host.waves = []; play.host.set_phase("fight"); play.host._wave_t = -999.0
			if middle() != Vector3.INF: print("in ", o[i].shape, " ", sd); return
func up_(s: float) -> void: input.press("skill1"); run_(s)
func foe(kind: String, z: float) -> Node:
	for m in play.monsters.values(): m.free()
	play.monsters.clear(); var c := middle(); hero(c); play.me.arts.enter(); play.me.arts.cool.skill1 = 0.0; input.release("skill1"); run_(0.1); play.me._mercy = 0.0; play.me.life = 9999.0; var m := put(kind, c + Vector3(0, 0, z)); m.rest = 99.0; m.yaw = PI; m.most = 900.0; m.hp = 900.0; return m
var wind := 0.0
func strike_(m: Node, w: String) -> void: wind = m.k.moves[w].wind; m.begin(w, play.me.p + (Vector3(0, 0, 3.0) if w == "roll" else Vector3.ZERO), [0])
func all_() -> void:
	small(); var a: RefCounted = play.me.arts
	var m := foe("slime", -1.9); up_(0.6); var l: float = play.me.life; strike_(m, m.k.moves.keys()[0]); run_(wind + 0.4)
	ok("a blow from the front is stopped and lights a notch", play.me.life == l and a.notches == 1, "%d notches, life %.0f of %.0f" % [a.notches, play.me.life, l])
	run_(5.0); ok("the shield stays up as long as it is held", a.up and a.notches >= 1)
	var p: Vector3 = m.p; input.release("skill1"); run_(0.5); ok("let go: a bash, and the notches are spent", not a.up and a.notches == 0 and m.p.distance_to(p) > 0.3, "%.2f m" % m.p.distance_to(p))
	m = foe("slime", 1.9); m.yaw = 0.0; up_(0.6); l = play.me.life; strike_(m, m.k.moves.keys()[0]); run_(wind + 0.4); ok("from behind it gets through", play.me.life < l and a.notches == 0)
	m = foe("slime", -1.9); strike_(m, m.k.moves.keys()[0]); run_(wind - 0.12); up_(0.4)
	ok("raised in time: parry, two notches, it reels", a.parried == 1 and a.notches == 2 and m.state in ["stun", "open"] and m.on(256), "%d parried, %d notches, %s" % [a.parried, a.notches, m.state])
	for w in ["roll", "drop"]:
		m = foe("boulder", -2.6); up_(0.6); l = play.me.life; strike_(m, w); var wide := [false]; run_(wind + 0.9, func(): wide[0] = wide[0] or a._aside > 0.0)
		ok("heavy (%s): the shield goes aside and a part gets through" % w, wide[0] and play.me.life < l and a.notches == 1, "%.0f lost" % (l - play.me.life))
	m = foe("boulder", -2.0); strike_(m, "drop"); run_(wind - 0.12); l = play.me.life; up_(0.5); ok("a heavy one can be parried", a.parried == 1 and play.me.life == l and m.state == "stun", m.state)
	m = foe("slime", -4.0); up_(0.6); l = play.me.life; play.shots.fire({"kind": "bone", "from": play.me.p + Vector3(0, 1.2, -5), "dir": Vector3(0, 0, 1), "speed": 9.0, "life": 2.0, "dmg": 9.0, "foe": true, "who": m.id}); run_(1.0); ok("shots stop at it", play.me.life == l and a.notches == 1, "%d" % a.notches)
	var far := []
	for n in 6:
		m = foe("slime", -1.8); var o := put("slime", play.me.p + Vector3(0, 0, 4.5)); o.rest = 99.0; o.most = 900.0; o.hp = 900.0; up_(0.4); a.notches = n; input.release("skill1"); run_(0.6); far.append([snappedf(900.0 - m.hp, 1), snappedf(900.0 - o.hp, 1)])
	ok("more notches, harder; five: all around", far[0][0] < far[2][0] and far[2][0] < far[5][0] and far[4][1] == 0.0 and far[5][1] > 0.0, str(far))
	play.me.take("ricochet"); m = foe("slime", -5.0); var two := put("slime", play.me.p + Vector3(1.5, 0, -6.0)); two.rest = 99.0; up_(0.4); a.notches = 3; input.release("skill1"); run_(0.15); var flew: bool = a._away; run_(2.0); ok("the card throws it, and it comes back", flew and not a._away and m.hp < 900.0 and two.hp < two.most)
	play.me.become("knight"); a = play.me.arts; play.begin(5); run_(0.2); ok("a straw man stands in the start room", play.straw != null)
	if play.straw:
		var s: Node = play.straw; l = play.me.life; play.me.place(s.p + Vector3(sin(s.rotation.y), 0, cos(s.rotation.y)) * 2.0, 0.0); var d: Vector3 = s.p - play.me.p; play.me.yaw = atan2(-d.x, -d.z); a = play.me.arts; up_(9.0)
		ok("he swings slowly, blows light notches, nobody is hurt", s.blocked >= 2 and a.notches >= 2 and play.me.life == l, "%d blows, %d notches" % [s.blocked, a.notches]); input.release("skill1"); run_(0.4); ok("and he can be bashed", s._lean.length() > 0.2, "%.2f" % s._lean.length())
func _bodies() -> void: all_()
func _edges() -> void: pass
func _crowd() -> void: pass
func _behind() -> void: pass
func _hollow() -> void: pass
func _ends() -> void: pass
func _floors() -> void: pass
