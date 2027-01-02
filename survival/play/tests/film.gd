extends SceneTree
## A strip of pictures of a fight, seen by the camera of the game:
##   timeout 58 xvfb-run -a -s "-screen 0 900x500x24" godot --path . --fixed-fps 30 --rendering-driver opengl3 --audio-driver Dummy --resolution 844x390 -s play/tests/film.gd -- dry=1 new=1 seed=5 arm=spear style=look dir=/tmp/x frames=24 every=3 [foe=skulk hour=22 nohud=1 wait=10]
var main: Node
var game: Node
const Duel := preload("res://play/tests/duel_test.gd")
func _initialize() -> void: main = load("res://main.tscn").instantiate(); root.add_child(main); _go()
func _go() -> void:
	for i in 3000:
		await process_frame
		if main.game and main.game.state == "play": break
	game = main.game; var a: Dictionary = main.args; var d: Object = Duel.new(); d.main = main; d.game = game; var at: Vector3 = d.place() if not a.has("here") else game.me.p; var me: RefCounted = game.me; me.p = at; game.eye.jump(at)
	game.world.clock = game.time.at_hour(game.time.at(int(a.get("day", "1")), "dawn"), float(a.get("hour", "22"))); me.pockets.empty(); me.dark = -99.0
	var arm: String = a.get("arm", "spear"); if arm != "fists": me.pockets.worn.hand = me.pockets.fresh(arm, 1, 0.0)
	if arm == "sling": me.pockets.slots[0] = ["stone", 20, 0.0, 0.0]
	for w: String in str(a.get("wear", "")).split(",", false): var s: Array = me.pockets.fresh(w, 1, 0.0); me.pockets.worn[game.data.item(w).slot] = s
	if a.has("oil"): me.oils[arm] = [a.oil, 15]
	for s: String in str(a.get("skills", "")).split(",", false): me.skills[s] = true; if game.data.skills.skills[s].kind != "passive": me.active.append(s)
	for s: String in str(a.get("with", "")).split(",", false): var q := s.split("@"); game.world.put(q[0], game.on_land(at.x + float(q[1].get_slice("/", 0)), at.z + float(q[1].get_slice("/", 1))), 0.0, {})
	me.pockets.fit(); for i in int(a.get("wait", "20")): await process_frame
	game.creatures.all.clear(); for i in int(a.get("count", "1")) if a.get("style", "") != "work" else 0: var b: Object = game.creatures.spawn(a.get("foe", "skulk"), game.on_land(at.x + 3.6 * cos(i * 1.4 + 0.3), at.z + 3.6 * sin(i * 1.4 + 0.3))); b.yaw = -PI * 0.5

	var bot: Object = d.Bots.new(game, a.get("style", "look")); bot.guards = a.has("guards"); bot.on = true; game.input.bot = bot
	var n := 0; var every := int(a.get("every", "3")); var dir: String = a.get("dir", "/tmp"); DirAccess.make_dir_recursive_absolute(dir); var skip := int(a.get("skip", "0"))
	for i in 100000:
		await RenderingServer.frame_post_draw; me.dark = -99.0
		if a.has("skillat") and i == int(a.skillat): me.fight.skill(me.active[0])
		if i >= skip and i % every == 0: game.picture.picture().save_png("%s/%03d.png" % [dir, n]); n += 1
		if n >= int(a.get("frames", "24")): break
		await process_frame
	print("FILM ", n, " ", me.fight.tally, " health ", me.meters.health); quit()
