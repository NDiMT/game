extends Node
## Two thumbs try every screen of the dark look, in the real game: tools/shot.sh dark/ui/try.tscn 1266x585 dpr=1.5 [out=<folder>/x_]   Says OK or WRONG for each thing, and how many went wrong.
const Items := preload("res://game/items.gd")
const Set := preload("res://dark/ui/set.gd")
const Kit := preload("res://dark/ui/kit.gd")
var a := {}
var main: Node
var bad := 0
var n := 0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); a[k[0]] = k[1] if k.size() > 1 else "1"
	Set.on = false; Set._read = true; Set.v.name = "Maud"; Set.v.cls = ""; preload("res://game/book.gd").on = false
	main = load("res://tools/old.gd").new(); main.args = {"look": "dark", "tier": a.get("tier", "low"), "relay": "ws://127.0.0.1:1", "shot": "", "at": "1e9", "dpr": a.get("dpr", "1.5"), "seed": "5"}; add_child(main); main.args.erase("name"); await wait(0.3)
	var f: Control = main.menu._d; ok("the title is there", f.page == "title"); await tap(f, "play"); ok("first time: who goes down", f.page == "class"); await wait(3.0); await shot("class")
	await tap(f, "hero2"); ok("the mage is chosen", f._who == 2); await tap(f, "choose"); await wait(1.5); ok("one tap more and he is down there", main.play != null); if main.play == null: done(); return
	var play: Node = main.play; var hud: Control = main.hud._d; var input: Node = main.input; ok("as the mage", play.cls == "mage")
	var yaw: float = play.me.yaw; await drag(Vector2(0.6, 0.4), Vector2(0.75, 0.42), 0.4); ok("the right thumb looks", absf(play.me.yaw - yaw) > 0.1); var p: Vector3 = play.me.p; await drag(Vector2(0.15, 0.75), Vector2(0.15, 0.55), 0.8); ok("the left thumb walks", play.me.p.distance_to(p) > 0.5); ok("and then stands", input.move == Vector2.ZERO)
	var at: Vector2 = input.place("attack") * (main.look.px * Kit.k); touch(0, at, true); await wait(0.15); ok("the big button strikes", input.held("attack")); touch(0, at, false); await wait(0.1); ok("and stops", not input.held("attack"))
	# what lies on the floor, what hangs on the wall
	play.fallen.leave(); play.me.kit.gold = 0; var pl: Array = play.host.places(); play.me.place(pl[0], 0.0); play.fallen.put("a:helm:candle:2:31", play.fallen.spot(play.me.p + play.me.forward() * 1.4)); var lies: Vector3 = play.drops[0].p - play.me.p; play.me.yaw = atan2(-lies.x, -lies.z); await wait(1.2); ok("its card stands there", hud._found == "a:helm:candle:2:31" and play.usable() == "loot"); await shot("drop"); await tap_at(input.place("use") * (main.look.px * Kit.k)); await wait(0.3); ok("one press and he wears it", play.me.kit.worn.helm == "a:helm:candle:2:31" and play.drops.is_empty())
	play.me.kit.gold = 60; play.wall = [{"id": "w:staff:frost:2:77", "p": play.me.p + play.me.forward() * 1.3 + Vector3.UP * 1.5, "price": 40, "sold": false}]; await wait(0.6); ok("the wall has a price", play.usable() == "buy" and hud._card_n == 40); await tap_at(input.place("use") * (main.look.px * Kit.k)); await wait(0.3); ok("one press buys", play.me.kit.weapon.id == "w:staff:frost:2:77" and play.wall[0].sold and play.gold < 60); play.wall = []
	await tap(hud, "pause"); ok("pause", hud.over.mode == "pause"); ok("he stands there himself", hud.over.stand != null); ok("without his hands before one", not play.me.hands.is_visible()); await tap(hud.over, "helm"); ok("his helmet is looked at", hud.over.piece == "helm"); await tap(hud.over, "feet"); ok("and his bare feet", hud.over.piece == "feet"); var t: float = play.since; await wait(0.4); ok("alone everything stands still", play.since == t); await shot("pause"); await tap(hud.over, "set"); ok("options", hud.over.mode == "set" and play.me.hands.is_visible()); await shot("set"); await tap(hud.over, "hand"); ok("left-handed", Set.v.left and input.place("attack").x < main.look.art.x * 0.5); await tap(hud.over, "music0"); ok("music off", Set.v.music == 0); await tap(hud.over, "back"); ok("back to him", hud.over.mode == "pause"); await tap(hud.over, "book"); ok("the book", hud.over.mode == "book"); await tap(hud.over, "tab5"); await shot("book"); await tap(hud.over, "back"); await tap(hud.over, "on"); ok("on it goes", hud.over.mode == "" and input.on); await wait(0.2); ok("and time runs", play.since > t)
	p = play.me.p; await drag(Vector2(0.85, 0.75), Vector2(0.85, 0.55), 0.6); ok("left-handed: the right thumb walks", play.me.p.distance_to(p) > 0.4); input.left = false; Set.v.left = false
	play.cards = {"why": "item", "shop": false, "list": ["tea", "bread", "rib"].map(Items.card)}; await wait(1.2); await shot("cards"); var had: int = play.me.kit.ids.size(); await tap(hud.cards, "card1"); ok("a tap lifts a card", hud.cards.sel == 1); await tap(hud.cards, "take"); ok("Take has it", play.me.kit.has("bread") and play.cards.is_empty()); ok("and only that", play.me.kit.ids.size() == had + 1)
	play.cards = {"why": "item", "shop": false, "list": ["tea", "socks", "rib"].map(Items.card)}; await wait(1.2); await tap(hud.cards, "card0"); await tap(hud.cards, "card0"); ok("two taps take as well", play.me.kit.has("tea")); var g: int = play.gold; play.cards = {"why": "item", "shop": false, "list": ["socks", "rib"].map(Items.card)}; await wait(1.0); await tap(hud.cards, "leave"); ok("refusing pays", play.gold == g + 12)
	play.me.kit.gold = 5; play.cards = {"why": "trade", "shop": true, "list": [Items.card("rib").merged({"price": 20})]}; await wait(0.8); await tap(hud.cards, "card0"); await tap(hud.cards, "take"); ok("too dear stays there", not play.me.kit.has("rib")); play.me.kit.gold = 50; await tap(hud.cards, "take"); ok("with gold it is mine", play.me.kit.has("rib")); play.cards = {}
	main.link.seats.append("ghost"); await wait(0.2); at = input.place("use") * (main.look.px * Kit.k); touch(0, at, true); await wait(0.5); ok("holding opens the wheel", not input.wheel.is_empty()); var d: Vector2 = Vector2.from_angle(input.WAYS.help) * 60.0 * Kit.one(main.look) * (main.look.px * Kit.k); move(0, at + d, d); await wait(0.1); await shot("wheel"); touch(0, at + d, false); await wait(0.1); ok("pulled up it calls for help", play.pings.any(func(x: Dictionary) -> bool: return x.kind == "help")); await tap_at(at); ok("a short tap says here", play.pings.any(func(x: Dictionary) -> bool: return x.kind == "here")); main.link.seats.erase("ghost")
	play.last_blow = "hound"; play.host.set_phase("over"); await wait(3.2); ok("the end", hud.over.mode == "end"); await shot("end"); await tap(hud.over, "again"); await wait(1.0); ok("again", play.phase == "clear" and play.step() == 0 and hud.over.mode == ""); await tap(hud, "pause"); await tap(hud.over, "leave"); await wait(0.6); ok("back at the door", main.play == null and main.menu != null)
	f = main.menu._d; await tap(f, "party"); await tap(f, "join"); ok("the four letters", f.page == "join"); for l in ["K", "R", "W"]: await tap(f, l)
	ok("typed with a thumb", f.code == "KRW"); await shot("join"); await tap(f, "wipe"); ok("wiped", f.code == "KR"); await tap(f, "back"); await tap(f, "back"); ok("and back", f.page == "title"); await tap(f, "play"); await wait(1.0); ok("the second time one tap is enough", main.play != null); done()
func done() -> void: print("TRY %d of %d wrong" % [bad, n]); get_tree().quit()
func ok(what: String, yes: bool) -> void: n += 1; bad += int(not yes); print("%s  %s" % ["OK   " if yes else "WRONG", what])
func wait(s: float) -> void: await get_tree().create_timer(s).timeout; await get_tree().process_frame
func shot(w: String) -> void: if a.has("out"): main.look.picture().save_png(a.out + w + ".png")
func touch(i: int, p: Vector2, down: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = down; Input.parse_input_event(e); Input.flush_buffered_events()
func move(i: int, p: Vector2, by: Vector2) -> void: var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = by; Input.parse_input_event(e); Input.flush_buffered_events()
func tap_at(p: Vector2) -> void: touch(0, p, true); await wait(0.06); touch(0, p, false); await wait(0.12)
func tap(page: Control, id: String) -> void:
	for i in 30:                                                    # a slow machine shows the next page a little later
		for s in page._spots: if s[0] == id: await tap_at(s[1].get_center() * (main.look.px * Kit.k)); return
		await wait(0.1)
	ok("there is something to tap: " + id, false)
func drag(from: Vector2, to: Vector2, s: float) -> void:
	var z := Vector2(get_window().size); touch(1, from * z, true); await wait(0.05)
	for i in 6: move(1, from.lerp(to, (i + 1) / 6.0) * z, (to - from) * z / 6.0); await wait(s / 8.0)
	await wait(s / 4.0); touch(1, to * z, false); await wait(0.1)
