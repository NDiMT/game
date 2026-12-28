extends "res://tools/old.gd"
## Loot in the running game, by its own rules and clock:   STEP=30 TIME=170 tools/shot.sh tools/loot.tscn 1688x780 dpr=2 out=/x_ [only=beams,up,down,same,legend,taken,wall,hero,weapon,chest,armour] [cls=knight] [seed=5] [path=1] [touch=1] [fight=1]      one picture each: /x_<name>.png
const Set_ := preload("res://dark/ui/set.gd")
const Gear := preload("res://game/gear.gd")
class Clock extends "res://net/link.gd":
	var ms := 1000.0
	func now() -> int: return int(ms)
var _hand := false
const DT := 1.0 / 30.0
func _ready() -> void: super(); args.merge({"shot": "", "at": "1e9", "dpr": "1", "tier": "high"}); link = Clock.new(); link.changed.connect(_changed); _hand = true; _run.call_deferred()
func _process(dt: float) -> void: if not _hand: super(dt)
func _step() -> void: link.ms += DT * 1000.0; super._process(DT); for d in get_tree().get_nodes_in_group("drops"): d.step(DT)
func go_(s: float) -> void: for i in roundi(s / DT): _step()
func look_(n: int) -> void: for i in n: _step(); await get_tree().process_frame
func snap(n: String) -> void:
	await look_(3); await RenderingServer.frame_post_draw; look.picture().save_png(str(args.get("out", "/tmp/x_")) + n + ".png"); print("PIC ", n, "  use ", play.usable(), "  near ", play.near_drop().get("id", "-"), "  drops ", play.drops.size())
func ahead(z: float, x := 0.0) -> Vector3: var p: Vector3 = play.me.p + play.me.forward() * z + Vector3(cos(play.me.yaw), 0, -sin(play.me.yaw)) * x; p.y = play.solid.floor_at(p); return p
func _clean() -> void: play.fallen.leave(); play.cards = {}; play.due.clear(); hud._d._say = []; hud._d._title = 0.0; hud._d._numbers.clear()
func _run() -> void:
	if args.has("ramp"): for q: String in ["nave", "cistern", "archive"]: var im := Image.new(); im.load_png_from_buffer(FileAccess.get_file_as_bytes("%s/hard_%s.png.bin" % [args.ramp, q])); look._ramps["hard_" + q] = ImageTexture.create_from_image(im)      # other tables of colours, to look at
	Set_.on = false; Set_._read = true; Set_.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry"]; Play.Book.on = false
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": args.get("seed", "5")}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = args.get("touch", "1") == "1"; var want := str(args.get("only", "beams,up,down,same,legend,taken,wall,hero,weapon,chest,armour")).split(","); var me: Node = play.me; go_(0.4)
	var p := []; for x in str(args.get("path", "1")).split(","): p.append(int(x))
	play._enter(p, false); play.host.enter(); play.host.waves = []; play.host._wave_t = -999.0; go_(0.3)
	for m in play.monsters.values(): m.free()
	play.monsters.clear(); play.host.set_phase("clear"); go_(0.2)
	var l: Array = play.host.places().filter(func(q): return range(1, 6).all(func(k): var z: Vector3 = q + Vector3(0, 0, -k); return play.solid.fits(z, 1.2) and absf(play.solid.floor_at(z) - q.y) < 0.1)); me.place(l[int(args.get("place", "0")) % l.size()], 0.0); me.pitch = -0.16; me.life = me.most * 0.7; _clean()
	var f: Array = {"knight": ["sword", "mace", "greatsword", "spear"], "ranger": ["bow", "crossbow", "chakram", "longbow"], "mage": ["wand", "staff", "orb", "tome"], "cleric": ["censer", "bell", "icon", "mace2"]}[play.cls]; var own: String = Gear.sets_for(play.cls)[0]
	me.kit.take("w:%s:fire:1:1204" % f[0]); me.kit.wear("a:helm:%s:2:77" % own); me.kit.wear("a:hands:%s:1:411" % own); me.kit.wear("a:chest:king:3:88"); me.fit(); play.fallen.last = []
	if "beams" in want:
		_clean(); var i := 0
		for id: String in ["a:helm:rag:0:12", "w:%s:rot:1:3005" % f[1], "a:chest:%s:2:900" % own, "w:%s:frost:3:3301" % f[3], "w:%s:fire:4:3400" % f[2]]: play.fallen.put(id, ahead([4.2, 5.2, 4.6, 5.6, 4.9][i], [-2.7, -1.5, 0.0, 1.4, 2.9][i]), ahead(4.0) + Vector3.UP); i += 1
		go_(2.4); await snap("beams")
	for q: Array in [["up", "w:%s:frost:3:3301" % f[3]], ["down", "w:%s:-:0:7" % f[1]], ["same", "a:helm:%s:2:612" % own], ["legend", "w:%s:fire:4:3400" % f[2]]]:
		if not q[0] in want and not (q[0] == "legend" and "taken" in want): continue
		_clean(); play.fallen.put(q[1], ahead(1.9, 0.25), ahead(2.0) + Vector3.UP); go_(2.4)
		if args.has("fight"): play.host.set_phase("fight"); var m: Node = play.host._new("hollow", ahead(5.0, -1.0), PI, "", 1.0); m.enter("idle"); go_(0.4)
		if q[0] in want: await snap(q[0])
	if "taken" in want: input.press("use"); input.release("use"); go_(0.6); await snap("taken")
	if "wall" in want:
		_clean(); me.kit.gold = 70; var r := RandomNumberGenerator.new(); r.seed = 4; play.wall = []; for i in 3: var id: String = "w:%s:%s:%d:%d" % [f[i + 1], ["frost", "-", "fire"][i], [1, 0, 2][i], 3100 + i]; play.wall.append({"id": id, "p": ahead(1.7, [-1.4, 0.0, 1.4][i]) + Vector3.UP * 1.5, "price": Gear.price(id, 0), "sold": false}); var n: Node3D = load("res://dark/things/drop.gd").piece(id); play.view.add_child(n); n.position = play.wall[-1].p
		me.pitch = -0.05; go_(1.0); await snap("wall"); play.wall = []
	for q: Array in [["hero", ""], ["weapon", "weapon"], ["chest", "chest"], ["armour", "hands"]]:
		if not q[0] in want: continue
		if q[0] == "hero": me.kit.ids.assign(["tea", "mirror", "nailcrown", "candlehat", "luckyrib"])
		_clean(); hud._d.over.show_page("pause"); hud._d.over.piece = q[1]; await look_(10); await snap(q[0]); hud._d.over.show_page("")
	get_tree().quit()
