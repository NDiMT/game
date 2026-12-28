extends Node
## A photographer's room for the screens: the real game (main.tscn with look=dark), brought into a state and photographed.  tools/shot.sh dark/ui/stage.tscn 1688x780 dpr=2 out=/x.png each="fight,cards,shop:1,title,class" [touch=0] [zoom=1] [seed=5] [notch=47,0,47,21]
##   play:  walk fight boss friends ping wheel cards cards:1 shop shop:1 pray won over pause book learn       door:  title class party join settings lost
const Items := preload("res://game/items.gd")
const Set := preload("res://dark/ui/set.gd")
class Friend extends "res://game/other.gd":
	func show_state(_a: Array, d: float) -> void: visible = true; position = p; rotation.y = yaw; body.visible = mode == 0; skull.visible = mode == 1; body.pose(0.0, 0.0, 0.0, d)
var a := {}
var main: Node
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); a[k[0]] = k[1] if k.size() > 1 else "1"
	if a.has("notch"): var q: PackedFloat64Array = str(a.notch).split_floats(","); preload("res://dark/ui/kit.gd").as_if = Vector4(q[0], q[1], q[2], q[3])
	Set.on = false; Set.v.name = "Maud"; Set.v.cls = str(a.get("cls", "knight")); Set.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry"]; Set._read = true
	var list := str(a.get("each", "fight")).split(","); var pics: Array[Image] = []
	for w in list: pics.append(await _one(w.get_slice(":", 0), int(w.get_slice(":", 1)) if w.contains(":") else -1))
	var h := 0; for p in pics: h += p.get_height() + 6
	var sheet := Image.create_empty(pics[0].get_width(), h - 6, false, Image.FORMAT_RGB8); var y := 0
	for p in pics: p.convert(Image.FORMAT_RGB8); sheet.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(0, y)); y += p.get_height() + 6
	var z := int(a.get("zoom", "1")); if z > 1: sheet.resize(sheet.get_width() * z, sheet.get_height() * z, Image.INTERPOLATE_NEAREST)
	sheet.save_png(str(a.get("out", "/tmp/x.png"))); get_tree().quit()
func _main(alone: bool) -> void:
	if main and (main.play != null) == alone: return
	if main: main.queue_free(); await get_tree().process_frame
	main = load("res://tools/old.gd").new(); main.args = {"look": "dark", "tier": a.get("tier", "high"), "shot": "", "at": "1e9", "dpr": a.get("dpr", "1")}
	if alone: main.args.merge({"alone": "1", "seed": a.get("seed", "5"), "cls": a.get("cls", "knight"), "name": "Maud"})
	add_child(main); await _wait(4)
func _check(w: String, page: Control) -> void:                    # what can be touched is in the picture and not on something else
	var l: Array = page._spots; var all := Rect2(Vector2.ZERO, preload("res://dark/ui/kit.gd").art(main.look))
	for i in l.size():
		if not all.encloses(l[i][1]): print("WRONG ", w, ": ", l[i][0], " leaves the picture ", l[i][1])
		for j in i: if l[i][1].grow(-1).intersects(l[j][1].grow(-1)): print("WRONG ", w, ": ", l[i][0], " lies on ", l[j][0])
	print("SPOTS ", w, " ", l.size())
func _wait(n: int) -> void: for i in n: await get_tree().process_frame
func _one(w: String, n: int) -> Image:
	var door := w in ["title", "class", "party", "join", "settings", "lost"]; await _main(not door)
	if door:
		var f: Control = main.menu._d; f._who = maxi(0, n); var t := Time.get_ticks_msec()
		while f.room == null or not f.room.up or (w == "class" and f.room.heroes.size() < 4): 
			await get_tree().process_frame
			if w == "class": f.page = "class"
			if Time.get_ticks_msec() - t > 40000: break
		f.turn(w if w != "lost" else "title"); if w == "join": f.code = "KRW"
		if w == "lost": f.note = "Nobody is behind that door"
		await _wait(int(a.get("wait", "14")) if w != "class" else 30); _check(w, main.menu._d); return main.look.picture()
	var play: Node = main.play; var hud: Control = main.hud._d; main.input.touch = a.get("touch", "1") == "1"; play.me.kit.gold = 47; play.cards = {}; play.due.clear(); play.others.clear(); play.pings.clear(); play.threats.clear(); main.input.wheel = {}; main.input.stick = []; main.set_process(true); main.link.seats = ["me"]; main.link.code = ""; hud.cards.sel = -1; hud.over.show_page("")
	if play.step() == 0 and w != "door": play.go_on(1); await _wait(3); play.me.p += play.me.forward() * 3.4; await _wait(20)
	hud._say = []; hud._title = 0.0
	if w in ["friends", "ping", "wheel", "cards", "end", "door"] and a.get("party", "1") == "1":
		var i := 0
		for o: Array in [["Odo", "mage", 0, Vector3(-1.6, 0, -4.2), 62], ["Agnes", "cleric", 0, Vector3(1.9, 0, -5.2), 88], ["Wulf", "ranger", 1, Vector3(3.0, 0, 4.0), 0]]:
			var f := Friend.new(); main.look.world.add_child(f); f.setup(play, o[0], i + 1); f.dress(o[1]); f.called = o[0]; f.mode = o[2]; f.where = play.step(); f.life = o[4]; f.p = play.me.p + (o[3] as Vector3).rotated(Vector3.UP, play.me.yaw); f.yaw = play.me.yaw + 2.6 + i; f.show_state([], 0.1); play.others[f.id] = f; i += 1
		main.link.seats = ["me", "Odo", "Agnes", "Wulf"]
	if w in ["fight", "boss"]: play.host.set_phase("fight")
	play.me.arts.cool.skill2 = 3.2; play.me.arts.wait.skill2 = 5.0; play.me.life = play.me.most * (0.72 if w != "boss" else 0.24); play.me.guard = 14.0 if w != "boss" else 0.0
	match w:
		"fight": play.threats = [{"id": 1, "p": Vector3.ZERO, "side": 2.7, "left": 0.3, "all": 1.0, "seen": false}, {"id": 2, "p": Vector3.ZERO, "side": -1.5, "left": 0.7, "all": 1.0, "seen": false}]; hud._from = [[play.me.p + play.me.forward().rotated(Vector3.UP, -1.2), 0.1, 12.0]]; main.input.stick = [Vector2(90, preload("res://dark/ui/kit.gd").art(main.look).y - 70), Vector2(104, preload("res://dark/ui/kit.gd").art(main.look).y - 88)]
		"ping": play.pings = [{"from": "Odo", "kind": "loot", "p": play.me.p + play.me.forward() * 7.0, "t": 1.0}, {"from": "Agnes", "kind": "help", "p": play.me.p - play.me.forward() * 5.0, "t": 0.2}]
		"wheel": main.input.wheel = {"from": main.input.place("use"), "at": main.input.place("use") + Vector2(-20, -40), "t": 1.0, "thumb": true}
		"cards": play.cards = {"why": "skill", "shop": false, "list": ["mirror", "wave", "nailcrown"].map(Items.card)}; hud.cards.sel = n
		"weapon": play.cards = {"why": "weapon", "shop": false, "list": ["w:sword:fire:2", "w:mace:frost:1", "w:flail:rot:3"].map(Items.card)}; hud.cards.sel = n
		"shop": play.cards = {"why": "trade", "shop": true, "list": ["tea", "hood", "w:mace:spark:1", "quake", "!heal"].map(func(i: String) -> Dictionary: var c: Dictionary = Items.card(i) if i[0] != "!" else {"id": i, "name": "Bandage", "text": "Dead people do not need this. Half your life.", "rare": 0, "kind": "deal", "slot": ""}; c.price = {"tea": 18, "hood": 26, "quake": 61, "!heal": 22}.get(i, 40); return c)}; hud.cards.sel = n
		"pray": play.cards = {"why": "pray", "shop": false, "list": preload("res://game/loot.gd").deals(play.me.kit, play._rng("x"))}; hud.cards.sel = n
		"learn": Set.v.taught = []
		"boss": for m: Node in play.monsters.values().slice(0, 1): m.rule = "loud"; m.hp = m.most * 0.62; m.state = "walk"
		"pause": play.me.kit.ids.assign(["tea", "mirror", "nailcrown", "candlehat", "luckyrib"]); hud.over.show_page("pause")
		"book": for i: String in Items.ALL.keys(): if hash(i) % 3: play.Book._read().seen.append(i)
		"end": play.tally = {"kills": 41, "rooms": 6, "falls": 2, "time": 754.0, "teeth": 9, "new": ["cheese", "mace"]}; play.last_blow = "hound"; main.set_process(false); play.phase = "over"; play.since = 3.0
	if w == "book": play.Book.on = false; hud.over.show_page("book")
	if w in ["cards", "shop", "pray", "weapon", "friends", "ping", "wheel", "learn"]:
		play.host.phase = "clear"; play.phase_is("clear")
		for m in play.monsters.values(): m.visible = false
	main.set_process(false); await _wait(2); hud.cards.sel = n
	await _wait(int(a.get("wait", "3")) if w not in ["cards", "shop", "pray", "weapon", "end"] else 40)
	if w == "fight": hud._numbers = [{"p": play.me.p + play.me.forward() * 3.0 + Vector3.UP * 1.6, "n": 34, "how": "crit", "t": 0.02, "x": 14}, {"p": play.me.p + play.me.forward() * 4.0 + Vector3.UP * 1.0, "n": 18, "how": "", "t": 0.06, "x": -30}]; await _wait(1)
	if a.has("tell") or w == "end": print(w, " phase ", play.phase, " since ", play.since, " mode ", hud.over.mode, " art ", preload("res://dark/ui/kit.gd").art(main.look))
	for p: Control in [hud, hud.cards, hud.over]: if p.is_visible_in_tree(): _check(w, p)
	var i: Image = main.look.picture(); if w == "end": main.queue_free(); main = null
	if w == "learn": Set.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry"]
	for f in play.others.values(): f.queue_free()
	if main: play.others.clear()
	return i
