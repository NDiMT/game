extends RefCounted
## Somebody who plays by himself through the same input as a thumb: picks, makes an axe, fells trees, builds a fire for the night, feeds it, eats, strikes what bites. For tests (bot=day), for company in tests with two (bot=walk only strolls).
## speed=N runs the clock of the world N times as fast between deeds? No: a bot that cheats tests nothing. tools/day.sh runs without a window as fast as the machine can.
var game: Node
var how := "day"
var want: Object
var _t := 0.0
var _stuck := 0.0
var _last := Vector3.ZERO
var _way := Vector3.ZERO
var _rng := RandomNumberGenerator.new()
var _not := {}                                                  # id -> clock until which it is left alone
var did := {}
func setup(g: Node, args: Dictionary) -> void: game = g; how = args.get("bot", "day"); _rng.seed = int(args.get("botseed", "1")); g.happened.connect(func(w: String, a: Variant) -> void: did[w] = did.get(w, 0) + 1; if w == "made": did[str(a)] = did.get(str(a), 0) + 1)
func _go(inp: Node, to: Vector3) -> void: var d: Vector3 = (to - game.me.p).rotated(Vector3.UP, -game.eye.yaw); inp.move = Vector2(d.x, -d.z).limit_length()
func drive(inp: Node, dt: float) -> void:
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me; var part: String = game.time.part(game.world.clock); _t -= dt; inp.release("strike")
	if _last.distance_to(me.p) > 0.5: _last = me.p; _stuck = 0.0
	_stuck += dt
	if how == "walk" or me.dead: if me.p.distance_to(_way) < 1.5 or _stuck > 2.0: _way = game.country.start() + Vector3(_rng.randf_range(-12, 12), 0, _rng.randf_range(-12, 12)); _stuck = 0.0
	if how == "walk" or me.dead: _go(inp, _way); return
	var foes: Array = game.creatures.foes(me.p, me._reach() + 0.4); inp.release("guard")
	for b: Object in foes: if b.kind == "clinker": inp.release("act"); _go(inp, me.p + (me.p - b.p).normalized() * 6.0); return      # nobody with sense beats on a stone: he goes his way
	if foes and me.meters.health < 30.0:                         # enough: away from them
		var d: Vector3 = me.p - foes[0].p; inp.release("act"); _go(inp, me.p + d.normalized() * 6.0); return
	if foes:                                                     # guards when the blow comes, strikes when it is over
		inp.release("act"); var b: Object = foes[0]; if me.pockets.hand() != "spear": for i in me.pockets.slots.size(): if me.pockets.slots[i] and me.pockets.slots[i][0] == "spear": me.pockets.put_on(i); break
		if b.act == "wind" and me.fight.breath > 25.0: inp.press("guard") if b.t < 0.9 else inp.press("step"); return
		if Engine.get_process_frames() % 12 == 0: inp.press("strike")
		return
	for f: String in game.players:                               # a friend who lies there: to him, and lift
		var q: Dictionary = game.players[f]; if f == game.link.me or not q.dead or q.p.distance_to(me.p) > 30.0: continue
		if me.target.get("verb", "") in ["lift", "wake"]: inp.press("act") if not inp.held("act") else null
		else: inp.release("act"); _go(inp, q.p)
		return
	if me.using: inp.release("act"); return                       # eating takes a moment, and a step would break it off
	if me.meters.hunger < 55.0: for i in me.pockets.slots.size(): if me.pockets.slots[i] and game.data.item(me.pockets.slots[i][0]).get("food", [0])[0] > 4 and me.pockets.slots[i][0] != "mushroom": me.use(i); break
	if me.placing:
		if me.placing.ok: inp.press("act")
		else: _go(inp, me.p + Vector3(sin(_t * 9.0), 0, cos(_t * 9.0)) * 3.0)
		return
	if me.doing:                                                 # a second press breaks off what is being done: only what goes on blow after blow wants the button held
		if not inp.held("act") and int(me.doing.get("v", {}).get("strikes", 0)) > 0: inp._down["act"] = true
		return
	inp.release("act"); var P: RefCounted = me.pockets; var fire: Object = null
	for t: Object in game.world.lights(): if t.p.distance_to(me.p) < 30.0 and game.world.fuel(t) > 0.0: fire = t
	if P.hand() != "axe" and P.count("axe") and (P.hand() != "torch" or part != "night"): for i in P.slots.size(): if P.slots[i] and P.slots[i][0] == "axe": P.put_on(i); break
	if P.hand() != "axe" and not P.count("axe") and me.can("axe") == "": me.make("axe"); return
	if part in ["dusk", "night"] and (part == "night" or game.time.left(game.world.clock) < 25.0):
		if fire == null and me.can("campfire") == "": me.make("campfire"); return
		if fire == null and me.lit <= 0.0 and P.hand() != "torch" and P.count("torch"): _hold("torch"); return
		if fire == null and me.lit <= 0.0 and me.can("torch") == "": me.make("torch"); return
		if fire:
			if me.p.distance_to(fire.p) > 2.4: _go(inp, fire.p); return
			if game.world.fuel(fire) < 70.0:                       # wood on it before it burns low, whatever else the big button offers
				var l: Array = me.verbs(fire).filter(func(e: Dictionary) -> bool: return e.verb == "feed" and not e.has("need")); if l: me.begin(l[0], true); return
			if me.target.get("verb", "") == "roast": inp.press("act")
			return
	if want and (want.gone or _not.get(want.id, 0.0) > game.world.clock): want = null
	if want == null and _t < 0.0:
		_t = 0.5; var best := INF; var need := _needs()
		for t: Object in game.world.near(me.p, 32.0):
			if _not.get(t.id, 0.0) > game.world.clock or t.def["do"].is_empty(): continue
			var k: String = t.kind if t.def.get("lies", false) else t.def.get("base", ""); if not need.has(k): continue
			var e: Array = me.verbs(t); if e.is_empty() or e[0].has("need") or e[0].verb == "dig": continue
			var l: float = t.p.distance_to(me.p) / need[k]; if l < best: best = l; want = t
	if want:
		if me.target.get("t") == want: inp.press("act"); _stuck = 0.0; _not[want.id] = game.world.clock + 6.0; return
		if _stuck > 2.5: _not[want.id] = game.world.clock + 60.0; want = null; _stuck = 0.0; return
		_go(inp, want.p); return
	if me.p.distance_to(_way) < 2.0 or _stuck > 2.0 or _way == Vector3.ZERO: _way = game.on_land(_rng.randf_range(-45, 55), _rng.randf_range(-50, 60)); _stuck = 0.0
	_go(inp, _way)
func _hold(k: String) -> void: var P: RefCounted = game.me.pockets; for i in P.slots.size(): if P.slots[i] and P.slots[i][0] == k: P.put_on(i); return
func _needs() -> Dictionary:                                    # how much it wants each kind now
	var P: RefCounted = game.me.pockets; var o := {}
	if P.count("twigs") < 8: o.sapling = 2.0; o.twigs = 3.0
	if P.count("flint") < 2: o.flint_bit = 2.5; o.flint = 3.0
	if P.count("grass") < 8: o.grass_tuft = 1.0; o.grass = 2.0
	var h: float = 3.0 if game.me.meters.hunger < 50.0 else 1.0       # hungry: food before everything
	if P.count("berries") < 10: o.berry_bush = 1.5 * h; o.berries = 2.0 * h
	if P.count("root") < 6: o.root_top = 1.2 * h; o.root = 2.0 * h
	if P.count("log") < 9 and (P.hand() == "axe"): o.tuliptree = 1.4; o.wrackpine = 1.2
	o.log = 3.0; o.stone_bit = 0.5 if P.count("stone") < 6 else 0.01; return o
