extends "res://creatures/bake/duel.gd"
## The Attendant with a bot, in its own room in the real game: creatures/bake/boss.sh style=careless|careful|gifts|ticket|burn [give=...]
## careless: strikes and never looks. careful: same arm, walks out of the signs. gifts: one thing of another kind for every open arm, strikes while it is loaded. ticket: gives a return ticket. burn: careful, blade kept in ember oil
var _had := {}
func drive(inp: Node, dt: float) -> void:
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me; var style: String = args.get("style", "careless"); var boss: RefCounted = game.creatures.boss
	if not _begun: _begun = true; me.p = game.on_land(boss._room.position.x + 6.0, boss._room.position.y + 6.5); _last = me.meters.health; return
	me.dark = -5.0; _sum.t += dt; var h: float = me.meters.health
	if h < _last - 0.5: _sum.hurt += _last - h; _sum.bites += 1
	_last = h; var b: Object = boss.him(); if _sum.t > 1.5 and not _had.has("rung"): _had.rung = true; boss.rung()
	if me.dead or _sum.t > float(args.get("secs", "150")) or game.world.fact("f:attendant") != null:
		print("DUEL attendant %s with %s: %s, hurt %.0f in %d bites, its life %.0f of %.0f, %s, %.0f s, gifts %d, it lies there %s" % [style, args.get("give", "nothing"), str(game.world.fact("f:attendant")), _sum.hurt, _sum.bites, b.life if b else -1.0, b.most if b else 0.0, "DOWN" if me.dead else "stands", _sum.t, _sum.get("gifts", 0), me.p.round()]); get_tree().quit(); return
	if b == null: return
	if me.pockets.hand() == "": for i in me.pockets.slots.size(): if me.pockets.slots[i] and str(me.pockets.slots[i][0]) in ["axe", "spear", "maul", "pick"]: me.pockets.put_on(i); break
	if style == "burn" and me.oiled_with() == "" and me.pockets.hand() != "": me.oils[me.pockets.hand()] = ["ember_oil", 30]                              # as if he had oiled it: how long that takes is FIGHT's
	var to: Vector3 = b.p - me.p; to.y = 0.0; var far := to.length(); var reach: float = me._reach(); inp.release("strike"); inp.release("step")
	if args.has("log") and Engine.get_process_frames() % int(args.log) == 0: print("DUELLOG %.1f far %.1f act %s tell %d wait %.1f life %.0f breath %.0f me %.0f busy %d" % [_sum.t, far, b.act, b.tell, b.wait, b.life, me.fight.breath, h, b.busy])
	if style in ["gifts", "ticket"] and b.open_arms > 0 and b.t > 0.8:
		if far > 2.4: _to(inp, b.p); return
		if _had.get("gave", -9.0) < _sum.t - 1.0:
			_had.gave = _sum.t; var k := "ticket"
			if style == "gifts": k = ["grass", "stone", "log", "flint", "berries", "rope"][int(_sum.get("gifts", 0)) % 6]
			_sum.gifts = _sum.get("gifts", 0) + 1; game.ask(["gift", b.id, k])
		return
	if style == "careless" or style == "ticket":
		if far > reach * 0.85 + 0.4: _to(inp, b.p)
		if style == "careless" and far < reach + 0.9 and Engine.get_process_frames() % 10 == 0: inp.press("strike")
		return
	if b.act == "wind" and b.tell > 0 or b.act == "bite" and b.t < 0.3:
		var q: Dictionary = data.beast("attendant").tells[b.tell]; _seenw[0] = _seenw.get(0, 0.0) + dt
		if _seenw[0] > 0.3 and far < float(q.reach) + 1.2:
			var v := -to.normalized(); if q.step == "side": v = (v * 0.3 + v.cross(Vector3.UP)).normalized()
			_to(inp, me.p + v * 4.0); if b.act == "wind" and b.t > float(q.windup) - 0.22 and me.fight.breath > 20.0: inp.press("step")
			return
	else: _seenw.clear()
	var open: bool = b.act in ["bite", "hurt", "gift"] or b.wait > 0.6 or b.busy & 15 == 15 or b.act == "wind" and b.tell == 0 and b.t < 1.6
	if open and far > reach * 0.9 + 0.3: _to(inp, b.p)
	elif far < reach + 0.7 and open and me.fight.breath > 25.0 and Engine.get_process_frames() % 12 == 0: inp.press("strike")
	elif far < 3.4 and not open: _to(inp, me.p - to)
