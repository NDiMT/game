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
	var m := foe("slime", -1.9); ok("a room begins with two notches lit", a.notches == 2, "%d" % a.notches)
	up_(0.6); var l: float = play.me.life; var hits := func(who: Node) -> void: who.p = play.me.p + Vector3(0, 0, -1.9); who.v = Vector3.ZERO; who.enter("idle"); who.rest = 99.0; strike_(who, who.k.moves.keys()[0]); run_(wind + 0.4)
	hits.call(m); ok("a blow from the front is stopped and puts one out", play.me.life == l and a.notches == 1, "%d notches, life %.0f of %.0f" % [a.notches, play.me.life, l])
	run_(6.0); ok("holding it lights nothing, and it stays up", a.up and a.notches == 1, "%d" % a.notches)
	var hp: float = m.hp; input.release("skill1"); run_(0.4); ok("letting go only lowers it, the notches stay", not a.up and a.notches == 1 and m.hp == hp)
	up_(0.5); hits.call(m); var whole: bool = play.me.life == l and a.notches == 0; hits.call(m); var half: float = l - play.me.life
	ok("the last notch goes, the next blow breaks the guard", whole and a.broken == 1 and not a.up and a.cool.skill1 > 1.0 and half > 0.0, "%.1f lost" % half)
	l = play.me.life; play.me._mercy = 0.0; hits.call(m); ok("half of it got through, all of the one after", absf((l - play.me.life) - half * 2.0) < 0.6, "%.1f and %.1f" % [half, l - play.me.life])
	run_(1.6); ok("two seconds later it is up again, still held, with none lit", a.up and a.notches == 0 and a._up > 0.0, a.word()[0]); input.release("skill1")
	m = foe("slime", 1.9); m.yaw = 0.0; up_(0.6); l = play.me.life; strike_(m, m.k.moves.keys()[0]); run_(wind + 0.4); ok("from behind it gets through", play.me.life < l and a.notches == 2 and a.broken == 0)
	m = foe("slime", -1.9); a.notches = 0; strike_(m, m.k.moves.keys()[0]); run_(wind - 0.12); up_(0.3)
	ok("raised in time: parry, two notches, it reels, LET GO", a.parried == 1 and a.notches == 2 and m.state in ["stun", "open"] and m.on(256) and a.word()[0] == "LET GO", "%d parried, %d notches, %s, %s" % [a.parried, a.notches, m.state, a.word()[0]])
	hp = m.hp; input.release("skill1"); run_(0.4); ok("let go then: a bash, and the notches are spent", m.hp < hp and a.notches == 0, "%.0f" % (hp - m.hp))
	m = foe("slime", -1.9); a.notches = 0; strike_(m, m.k.moves.keys()[0]); run_(wind - 0.12); up_(1.3); hp = m.hp; input.release("skill1"); run_(0.4); ok("too late after a parry: it only comes down", a.parried == 1 and m.hp == hp and a.notches == 2)
	m = foe("slime", -1.9); strike_(m, m.k.moves.keys()[0]); input.press("skill1"); run_(0.15); input.release("skill1"); run_(wind - 0.15 - 0.25); up_(0.15); ok("(tap once long before: that may parry)", a.up)
	m = foe("slime", -1.9); strike_(m, m.k.moves.keys()[0]); run_(wind - 0.40); input.press("skill1"); run_(0.12); input.release("skill1"); run_(0.12); up_(0.4); ok("tapped just before: raised again, but no parry", a.parried == 0 and a.notches == 1, "%d parried, %d notches" % [a.parried, a.notches])
	for q: Array in [[0.8, 0, "too soon after a raise for nothing: no parry"], [1.3, 1, "a good second later it parries again"]]:
		m = foe("slime", -1.9); up_(0.2); input.release("skill1"); run_(0.1); var gap: float = q[0]; run_(maxf(0.0, gap - wind)); strike_(m, m.k.moves.keys()[0]); run_(wind - 0.12); up_(0.3); ok(q[2], a.parried == q[1], "%d parried" % a.parried)
	m = foe("slime", -1.9); a.notches = 0; input.attack = true; input.press("attack"); var at := []; run_(3.2, func(): m.p = play.me.p + Vector3(0, 0, -1.9); m.v = Vector3.ZERO; if at.is_empty() or at[-1] != a.notches: at.append(a.notches)); input.release("attack"); input.attack = false; run_(0.4)
	ok("every third blow that hits lights one", a.notches == a._hits / 3 and a.notches >= 1, "%d hits, %d notches" % [a._hits, a.notches])
	m = foe("slimelet", -1.6); m.hp = 1.0; a.notches = 0; play.me.strike(m, 9.0, Vector3.FORWARD); run_(0.1); ok("so does a kill", a.notches == 1, "%d" % a.notches)
	m = foe("slimelet", -1.6); a.notches = 5; m.hp = 1.0; for i in 4: put("slimelet", play.me.p + Vector3(i - 1.5, 0, -2.2)).hp = 1.0
	up_(0.3); var full: String = a.word()[0]; input.release("skill1"); run_(0.6); ok("five lit: LET GO is a bash; whom it kills lights none", full == "LET GO" and a.notches == 0 and play.monsters.values().all(func(q): return q.hp <= 0.0 or q.doomed), "%s, %d" % [full, a.notches])
	for w in ["roll", "drop"]:
		m = foe("boulder", -2.6); up_(0.6); l = play.me.life; strike_(m, w); var wide := [false]; run_(wind + 0.9, func(): wide[0] = wide[0] or a._aside > 0.0)
		ok("heavy (%s): breaks the guard at once, a part gets through" % w, wide[0] and play.me.life < l and a.notches == 0 and a.broken == 1, "%.0f lost" % (l - play.me.life))
	m = foe("boulder", -2.0); strike_(m, "drop"); run_(wind - 0.12); l = play.me.life; up_(0.5); ok("a heavy one can be parried", a.parried == 1 and play.me.life == l and m.state == "stun", m.state)
	m = foe("slime", -4.0); up_(0.6); l = play.me.life; play.shots.fire({"kind": "bone", "from": play.me.p + Vector3(0, 1.2, -5), "dir": Vector3(0, 0, 1), "speed": 9.0, "life": 2.0, "dmg": 9.0, "foe": true, "who": m.id}); run_(1.0); ok("shots stop at it, for a notch", play.me.life == l and a.notches == 1, "%d" % a.notches)
	var far := []
	for n in range(1, 6):
		m = foe("slime", -1.8); var o := put("slime", play.me.p + Vector3(0, 0, 4.0)); o.rest = 99.0; o.most = 900.0; o.hp = 900.0; up_(0.4); a.notches = n; a.won = 0.5; input.release("skill1"); run_(0.6); far.append([snappedf(900.0 - m.hp, 1), snappedf(900.0 - o.hp, 1)])
	ok("more notches, harder; five: all around", far[0][0] < far[2][0] and far[2][0] < far[4][0] and far[3][1] == 0.0 and far[4][1] > 0.0, str(far))
	play.me.take("ricochet"); m = foe("slime", -5.0); var two := put("slime", play.me.p + Vector3(1.5, 0, -6.0)); two.rest = 99.0; up_(0.4); a.notches = 3; a.won = 0.5; input.release("skill1"); run_(0.15); var flew: bool = a._away; run_(2.0); ok("the card throws it, and it comes back", flew and not a._away and m.hp < 900.0 and two.hp < two.most)
	up_(0.4); input.release("skill1"); run_(0.2); ok("the card throws nothing that is not a bash", not a._away)
	play.me.take("saw"); play.me.take("ironjaw"); m = foe("slime", -1.9); up_(0.6); hp = m.hp; play.me.most = 9999.0; play.me.life = 100.0; hits.call(m); hits.call(m); ok("saw cuts and ironjaw heals, once for a notch", m.hp < hp and play.me.life == 112.0, "%.0f, life %.0f" % [hp - m.hp, play.me.life]); hp = m.hp; hits.call(m); ok("and not when the guard breaks", m.hp == hp and play.me.life < 112.0)
	play.me.become("knight"); a = play.me.arts; play.me.take("brace"); play.me.take("ironjaw"); foe("slime", -8.0); a.notches = 0; for i in 5: play.me._dodges = 1.0; play.me._dodge = 0.0; a.dodged(Vector3.LEFT)
	ok("dodging out of nothing lights nothing", a.notches == 0); for i in 9: a._left = 0.2; a.dodged(Vector3.LEFT)
	ok("out of blows: three at most, never a bash", a.notches == 3)
	play.me.become("knight"); a = play.me.arts; play.begin(5); run_(0.2); ok("a straw man stands in the start room", play.straw != null)
	if play.straw:
		var s: Node = play.straw; l = play.me.life; play.me.place(s.p + Vector3(sin(s.rotation.y), 0, cos(s.rotation.y)) * 2.0, 0.0); var d: Vector3 = s.p - play.me.p; play.me.yaw = atan2(-d.x, -d.z); a = play.me.arts; up_(9.0)
		ok("he swings slowly, blows cost notches and break the guard, nobody is hurt", s.blocked == 2 and a.broken >= 1 and play.me.life == l and a.soft == 1.0, "%d blows, %d broken" % [s.blocked, a.broken]); input.release("skill1"); run_(2.2)
		play.me.place(s.p + Vector3(sin(s.rotation.y), 0, cos(s.rotation.y)) * 2.0, play.me.yaw); a.notches = 0; s.struck = 0; input.attack = true; input.press("attack"); run_(2.5); input.release("attack"); input.attack = false; ok("hitting him lights them", s.struck > 2 and a.notches >= 1, "%d hits, %d notches" % [s.struck, a.notches]); run_(1.5)
		for k in 400: run_(1.0 / 30.0); if s.coming() < 0.15: break
		up_(0.25); var got: int = a.parried; input.release("skill1"); run_(0.4); ok("he can be parried and bashed", got > 0 and s._lean.length() > 0.2, "%d, %.2f" % [got, s._lean.length()])
func _bodies() -> void: all_()
func _edges() -> void: pass
func _crowd() -> void: pass
func _behind() -> void: pass
func _hollow() -> void: pass
func _ends() -> void: pass
func _floors() -> void: pass
