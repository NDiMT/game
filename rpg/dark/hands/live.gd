extends "res://tools/old.gd"
## Weapons in the running game, by its own rules and clock, at rest and in a blow:   STEP=30 TIME=110 tools/shot.sh dark/hands/live.tscn 844x390 out=/x.png cls=knight ids=w:axe:-:2:4,w:greatsword:fire:3:4 [when=0.17,0.27 seconds after the button] [hold=1 the button stays down] [path=1] [seed=5]      a row for each: rest, blow   (lie=1: as loot on the floor)
class Clock extends "res://net/link.gd":
	var ms := 1000.0
	func now() -> int: return int(ms)
const DT := 1.0 / 30.0
var _hand := false
func _ready() -> void: super(); args.merge({"shot": "", "at": "1e9", "when": "0.2", "dpr": "1"}); link = Clock.new(); link.changed.connect(_changed); _hand = true; _run.call_deferred()
func _process(dt: float) -> void: if not _hand: super(dt)
func _step(dt := DT) -> void: link.ms += dt * 1000.0; super._process(dt)
func go_(s: float) -> void: for i in roundi(s / DT): _step()
func snap() -> Image: await RenderingServer.frame_post_draw; var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); return i
func _foe(z: float, x := 0.0) -> void: var p: Vector3 = play.me.p + play.me.forward() * z + Vector3(cos(play.me.yaw), 0, -sin(play.me.yaw)) * x; p.y = play.solid.floor_at(p); var m: Node = play.host._new(str(args.get("foe", "slime")), p, play.me.yaw + PI, "", 1.0); m.hp = 900.0; m.most = 900.0; m.enter("idle"); m.rest = 99.0
func _run() -> void:
	const Set := preload("res://dark/ui/set.gd"); Set.on = false; Set._read = true; Set.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry"]
	if Play and "Book" in Play: Play.Book.on = false
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": args.get("seed", "5")}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; look.hud.visible = args.get("hud", "1") == "1"; var me: Node = play.me; go_(0.4); var p := []; for x in str(args.get("path", "1")).split(","): p.append(int(x))
	play._enter(p, false); play.host.enter(); play.host.waves = []; play.host._wave_t = -999.0; go_(0.3); play.host.set_phase("fight"); var l: Array = play.host.places().filter(func(q): return play.solid.fits(q, 1.4) and play.solid.fits(q + Vector3(0, 0, -3), 1.2) and absf(play.solid.floor_at(q + Vector3(0, 0, -3)) - q.y) < 0.1); me.place(l[int(args.get("spot", "0")) % maxi(1, l.size())], 0.0); me.pitch = -0.05
	var pics: Array[Image] = []; var ids := str(args.get("ids", "w:axe:-:2:4")).split(","); var at := str(args.when).split(",")
	if args.has("lie"):                                              # lie=1: these lie on the floor instead, as loot
		for i in ids.size(): play.fallen.put(ids[i], play.fallen.spot(me.p + me.forward() * (2.2 + 1.1 * (i / 4)) + Vector3(cos(me.yaw), 0, -sin(me.yaw)) * (i % 4 - 1.5) * 1.05))
		me.pitch = -0.32; go_(2.5); for k in 3: _step(); await get_tree().process_frame
		(await snap()).save_png(str(args.get("out", "/tmp/x.png"))); get_tree().quit(); return
	for i in ids.size():
		for m in play.monsters.values(): m.free()
		play.monsters.clear(); play.cards = {}; play.due.clear(); me.most = 9999.0; me.life = 9999.0; me.take(ids[i]); _foe(2.3 if args.cls in ["knight", "cleric"] else 4.5, -0.2); _foe(5.0, 1.8); go_(1.2); hud._d._numbers.clear()
		for k in 3: _step(); await get_tree().process_frame
		pics.append(await snap()); input.press("attack"); _step(0.001); if not args.has("hold"): input.release("attack")
		var t := float(at[i % at.size()]); var n := maxi(3, roundi(t / DT))
		for k in n: _step(t / n); if k >= n - 3: await get_tree().process_frame
		pics.append(await snap()); input.release("attack"); go_(1.5); print("LIVE ", ids[i], " ", me.hands.weapon.fam, " ", me.kit.weapon.get("name", "") if "kit" in me else "")
	var w := pics[0].get_width() + 4; var h := pics[0].get_height() + 4; var o := Image.create(w * 2, h * ids.size(), false, Image.FORMAT_RGB8); for k in pics.size(): o.blit_rect(pics[k], Rect2i(0, 0, w, h), Vector2i(k % 2 * w, k / 2 * h))
	o.save_png(str(args.get("out", "/tmp/x.png"))); get_tree().quit()
