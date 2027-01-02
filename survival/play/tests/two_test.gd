extends SceneTree
## Two who fight, fall and help each other over a real line:   play/tests/two.sh      (the host is Odile, the guest Barnaby; each looks at his own side; the plan hangs on the clock of the world)
var main: Node
var game: Node
var me: RefCounted
var host := false
var bad := 0
var n := 0
var at := Vector3.ZERO
var busy_ := false
var told := {}
func _initialize() -> void: main = load("res://main.tscn").instantiate(); root.add_child(main); _go()
func drive(_i: Node, _dt: float) -> void: me.dark = -50.0
func ok(what: String, yes: bool, more: Variant = "") -> void: n += 1; bad += 0 if yes else 1; print("ok   " if yes else "BAD  ", "host  " if host else "guest ", what, "" if yes else "   " + str(more))
func clock() -> float: return game.world.clock
func until(t: float) -> void: while clock() < t: await process_frame
func other() -> Dictionary:
	for k: String in game.players: if k != game.link.me: return game.players[k]
	return {}
func tap(k: String) -> void: game.input.press(k); game.input.release(k)
func _go() -> void:
	for i in 20000:
		await process_frame
		if main.game and main.game.state == "play" and main.game.players.size() == 2: break
	game = main.game; me = game.me; host = main.args.has("host"); game.input.bot = self; game.happened.connect(func(w: String, a: Variant) -> void: told[w] = a); game.input.clear(); game.input.on = true
	at = game.country.start(); var z: float = ceilf(clock() / 5.0) * 5.0 + 5.0
	for t: Object in game.world.near(at, 9.0): if host: game.world.remove(t)
	game.creatures.all.clear(); await until(z)                     # both take the same round number as their beginning
	me.p = at + Vector3(0, 0, 0.0 if host else 1.2); me.yaw = 0.0 if host else PI; await until(z + 1.0)
	ok("we see each other", other().get("p", Vector3.INF).distance_to(me.p) < 2.5, other())
	if not host: me.die("skulk")
	await until(z + 2.5)
	if host: ok("he lies there", other().dead); ok("the button says lift", me.target.get("verb", "") == "lift", me.target); game.input.press("act")
	else: ok("I am down and wait", me.dead and me.down.t > 50.0, me.down)
	await until(z + 9.5); game.input.release("act")
	if host: ok("he is up again", not other().dead)
	else: ok("lifted with 15", not me.dead and me.meters.health <= 16.0, me.meters)
	if host: me.pockets.slots[0] = ["poultice", 2, 0.0, 0.0]; await until(z + 10.2); ok("the button says patch up", me.target.get("verb", "") == "heal", me.target); tap("act")
	await until(z + 13.0); if not host: ok("patched up by a friend", me.meters.health >= 35.0, me.meters)
	if not host: me.mercy = 0.0; me.meters.health = 50.0; me.fight.stun = 0.0; me.p = at + Vector3(0, 0, 1.1)
	await until(z + 13.5)
	if host: me.p = at; me.yaw = 0.0; me.pockets.worn.hand = me.pockets.fresh("axe", 1, 0.0); tap("strike")
	await until(z + 14.5); if not host: ok("a friend's axe does no harm", me.meters.health >= 50.0 and me.p.distance_to(at) > 1.12, [me.meters.health, me.p.distance_to(at)])
	var b: Object = null
	if host: me.p = at - Vector3(0, 0, 6); b = game.creatures.spawn("thatcher", game.on_land(at.x, at.z + 2.5)); b.life = 300.0
	else: me.p = at; me.yaw = 0.0; me.pockets.worn.hand = me.pockets.fresh("spear", 1, 0.0)
	await until(z + 16.0)
	if not host: var l: Array = game.creatures.near(me.p, 9.0); ok("the guest sees the beast", l.size() == 1, l.size()); if l: me.p = l[0].p - Vector3(0, 0, 1.8 + me.fight._size(l[0])); me.strike(l[0])
	if not host: await until(z + 17.2); me.p = at; me.fight.breath = 10.0
	await until(z + 17.5); if host: ok("the guest's blow counts at the host", b.life < 300.0, b.life)
	if host: game.creatures.all.clear(); me.p = at - Vector3(0, 0, 3); me.skills.all_hands = true; me.fight.skill("all_hands")
	await until(z + 18.5); if not host: ok("a shout gives a friend his breath", me.fight.breath > 50.0, me.fight.breath)
	if host: me.pockets.slots[3] = ["rude_plank", 1, 8.0, 0.0]; me.p = at; me.yaw = 0.0; me.use(3)
	else: me.p = at + Vector3(4, 0, 1.3)
	await until(z + 20.5); var h: float = me.meters.health
	if not host: me.goal = at + Vector3(-3, 0, 1.3)
	await until(z + 22.5); if not host: ok("a friend's plank: four and a seat", h - me.meters.health > 2.0 and h - me.meters.health < 6.0 and me.fight.tally.staggers > 0, [h, me.meters.health, me.fight.tally])
	if not host: me.goal = null; me.mercy = 0.0; me.die("skulk")
	else: me.p = at + Vector3(8, 0, 0)
	await until(z + 24.0); if not host: game.input.press("act")
	await until(z + 26.5); game.input.release("act"); 
	if host: await until(z + 31.0)
	else: await _wake(z + 45.0)
	if not host: ok("let go: the story goes on", not me.dead and told.has("outcome"), [me.dead, told.get("outcome")]); print("     outcome ", told.get("outcome"))
	else: ok("the clock did not jump for the one who stands", clock() < z + 60.0)
	await create_timer(2.0).timeout; print("TWO ", "host" if host else "guest", " ", n - bad, " ok, bad ", bad); await create_timer(1.0 if not host else 14.0).timeout; quit(bad)
func _wake(t: float) -> void:
	while clock() < t and not told.has("outcome"): await process_frame
