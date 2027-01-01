extends "res://main.gd"
## Somebody of a certain character against beasts, in the real game without a picture: creatures/bake/duel.sh style=careless|careful|kite|sit|walk foes=skulk:2 give=spear:1 secs=70
## careless: runs at them and strikes without looking. careful: keeps a little off, walks out of every sign, strikes into the pause. kite: runs away all the time, throws when it can. sit: stays by the fire. Prints one line: DUEL style foes -> hurt, felled, seconds
var _fb: Object
var _begun := false
var _sum := {"hurt": 0.0, "bites": 0, "t": 0.0, "woke": 0}
var _last := 100.0
var _rest := {}
var _seenw := {}
func _ready() -> void: super(); game.happened.connect(func(w: String, _a: Variant) -> void: _sum[w] = _sum.get(w, 0) + 1); game.input.bot = self
func setup(_g: Node, _a: Dictionary) -> void: pass
var did := {}
func drive(inp: Node, dt: float) -> void:
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me; var style: String = args.get("style", "careless")
	if not _begun:
		_begun = true; var i := 0; me.p = game.on_land(float(args.get("x", "0")) + me.p.x, float(args.get("z", "0")) + me.p.z); if args.has("full"): me.meters.health = float(args.full)
		for e: String in str(args.get("foes", "skulk:2")).split(","): for k in int(e.get_slice(":", 1)): var a := i * 1.3; i += 1; var b: Object = game.creatures.spawn(e.get_slice(":", 0), game.on_land(me.p.x + cos(a) * 9.0, me.p.z + sin(a) * 9.0)); b.herd = 9000; b.mem.i = k; b.p = b.p; b.cross = game.link.me if b.kind in ["clinker", "filch"] else ""; b.nest = 0; b.home = me.p
		game.creatures.mind.herds[9000] = {"kind": str(args.get("foes", "skulk")).get_slice(":", 0), "at": me.p, "cross": game.link.me, "angry": 60.0, "woke": 0.0, "turn": [], "n": 1}; _last = me.meters.health; return
	me.dark = -5.0                                              # the thing in the dark has no part in this
	_sum.t += dt; var h: float = me.meters.health
	if h < _last - 0.5 and args.has("who"): print("DUELBITE %.0f at %.1f by %s" % [_last - h, _sum.t, game.creatures.near(me.p, 8.0).filter(func(b: Object) -> bool: return b.act in ["bite", "wind"]).map(func(b: Object) -> String: return b.kind + (" mine" if b.herd == 9000 else " other"))])
	if h < _last - 0.5: _sum.hurt += _last - h; _sum.bites += 1
	_last = h; var l: Array = game.creatures.near(me.p, 30.0).filter(func(b: Object) -> bool: return b.herd == 9000)
	if l.is_empty() or me.dead or _sum.t > float(args.get("secs", "70")):
		print("DUEL %s %s with %s: hurt %.0f in %d bites, %d left of %s, %s, %.0f s  dodged %d guarded %d caught %d" % [style, args.get("foes", "skulk:2"), args.get("give", "nothing"), _sum.hurt, _sum.bites, l.size(), args.get("foes", "skulk:2").get_slice(":", 1), "DOWN" if me.dead else "stands", _sum.t, _sum.get("dodged", 0), _sum.get("guarded", 0), _sum.get("caught", 0)]); get_tree().quit(); return
	for i in me.pockets.slots.size(): if me.pockets.slots[i] and me.pockets.hand() == "" and not me.pockets.slots[i][0] in ["log"]: me.pockets.put_on(i); break
	l.sort_custom(func(x: Object, y: Object) -> bool: return x.p.distance_squared_to(me.p) < y.p.distance_squared_to(me.p)); var n: Object = l[0]; var to: Vector3 = n.p - me.p; to.y = 0.0; var far := to.length(); var reach: float = me._reach(); inp.release("strike"); inp.release("guard"); inp.release("step")
	if args.has("log") and Engine.get_process_frames() % int(args.log) == 0: print("DUELLOG %.1f far %.1f act %s tell %d wait %.1f open %.1f hp %.0f breath %.0f me %.0f" % [_sum.t, far, n.act, n.tell, n.wait, n.open, n.life, me.fight.breath, h])
	match style:
		"careless":
			if far > reach * 0.85: _to(inp, n.p)
			if far < reach + 0.5 and Engine.get_process_frames() % 10 == 0: inp.press("strike")
		"walk": _to(inp, me.p + Vector3(sin(_sum.t * 0.5), 0, cos(_sum.t * 0.5)) * 4.0)
		"kite":
			var a := atan2(to.x, to.z) + PI + 0.5; _to(inp, me.p + Vector3(sin(a), 0, cos(a)) * 4.0)
			if me.fight.breath > 30.0 and far > 3.0 and fmod(_sum.t, 3.0) < 0.1: inp.press("strike")
		"sit": if fmod(_sum.t, 1.2) < 0.1: inp.press("strike")
		"careful":
			var bad: Object = null; for b: Object in l: if b.act == "wind" or b.act == "bite" and b.t < 0.4: var q: Dictionary = data.beast(b.kind).tells[b.tell]; if b.p.distance_to(me.p) < float(q.reach) + 1.4 + (4.0 if q.id == "leap" else 0.0) and (bad == null or b.act == "wind"): bad = b
			if bad: var was: float = _seenw.get(bad.id, 0.0); _seenw[bad.id] = was + dt
			if bad and _seenw[bad.id] > 0.28:                          # nobody sees it at once
				var q: Dictionary = data.beast(bad.kind).tells[bad.tell]; var v: Vector3 = me.p - bad.p; v.y = 0.0; v = v.normalized(); if q.step == "side": v = (v * 0.3 + v.cross(Vector3.UP)).normalized()
				_to(inp, me.p + v * 4.0)
				if bad.act == "wind" and bad.t > float(q.windup) - 0.22 and me.fight.breath > 20.0: inp.press("step")
				return
			if bad == null: _seenw.clear()
			var open: bool = n.act == "hurt" or n.open > 0.0 or n.mem.get("rest", 0.0) > 0.0 or n.act == "bite" or n.wait > 0.7
			if open and far > reach * 0.9: _to(inp, n.p)
			elif far < reach + 0.2 and (open or me.fight.breath > 50.0) and Engine.get_process_frames() % 12 == 0: inp.press("strike")
			elif far < 2.2 and not open: _to(inp, me.p - to)
func _to(inp: Node, to: Vector3) -> void: var d: Vector3 = (to - game.me.p).rotated(Vector3.UP, -game.eye.yaw); inp.move = Vector2(d.x, -d.z).limit_length()
