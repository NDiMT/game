extends "res://main.gd"
## The interface as a thumb meets it, in the real game: tools/gd.sh 58 --fixed-fps 12 tests/screens_test.tscn -- at=town.gate tier=low touch=1 keep=0      every page on three phones (one with a notch): each thing one can touch is large enough, whole on the glass, clear of the notch, on top of no other; then buy, wear, forge, sell, level, save and die with taps only.
const Kit := preload("res://dark/ui/kit.gd")
const Trade := preload("res://rules/trade.gd")
const SIZES := [[Vector2i(1688, 780), 2.0, Vector4(47, 0, 47, 21)], [Vector2i(1334, 750), 2.0, Vector4.ZERO], [Vector2i(1280, 720), 1.0, Vector4.ZERO]]
var bad := 0
var _name := ""
func ok(t: String, yes: bool, more := "") -> void: print("OK   " if yes else "FAIL ", _name, t, "" if yes or more == "" else "   " + more); bad += int(not yes)
func _ready() -> void: super(); input.touch = true; _all.call_deferred()
func hold(_still: bool) -> void: pass                             # the pause does not stop the one who tests
func frames(n := 2) -> void: for i in n: await get_tree().process_frame
func spots() -> Array:
	var o := []
	for c: Control in [hud, hud.cards, hud.over]: if not c.deaf: o.append_array(c._spots)
	return o
func finger(p: Vector2, down: bool) -> void: var e := InputEventScreenTouch.new(); e.index = 0; e.position = p * look.uipx; e.pressed = down; Input.parse_input_event(e)
func has(id: String) -> bool: return spots().any(func(s: Array) -> bool: return s[0] == id)
func touch(id: String) -> bool:
	for s: Array in spots():
		if s[0] == id: var p: Vector2 = s[1].get_center(); finger(p, true); await frames(3); finger(p, false); await frames(3); return true
	ok("there is something to touch: " + id, false, str(spots().map(func(s: Array) -> String: return s[0]))); return false
func look_over(page: String) -> void:
	await frames(3); var a := Rect2(Vector2.ZERO, Kit.art(look)); var one := Kit.one(look); var l: Array = hud.over._spots if hud.over.mode != "" else hud.cards._spots; var wrong := []; var i := Kit.inset
	for s: Array in l:
		var r: Rect2 = s[1]; if not a.grow(1.0).encloses(r): wrong.append(s[0] + " off the glass")
		if s[0] in ["him"]: continue
		if minf(r.size.x, r.size.y) < 27.0 * one: wrong.append("%s only %d x %d" % [s[0], r.size.x / one, r.size.y / one])
		var m := r.get_center(); if m.x < i.x * one or m.x > a.size.x - i.z * one or m.y > a.size.y - i.w * one * 0.5: wrong.append(s[0] + " under the notch")
		for q: Array in l: if q[0] > s[0] and q[0] != "him" and q[1].intersection(r).get_area() > 9.0 * one: wrong.append(s[0] + " under " + q[0])
	ok(page + ": %d things to touch" % l.size(), l.size() > 0 and wrong.is_empty(), str(wrong))
func _all() -> void:
	while play == null or hud == null or play.here == "" or play.room.is_empty(): await get_tree().process_frame
	await frames(8); Save.on = false; var r: RefCounted = play.rules; r.gold = 400; for o: Array in [["iron", 6], ["blue_flask", 2], ["soup", 1]]: r.give(o[0], o[1]) if r.has_method("give") else play.tale.run(["give:%s*%d" % o])
	play.tale.run(["quest:main=3", "give:my_boots", "give:house_key"]); play.me.life = play.me.most
	for z: Array in SIZES:
		get_window().size = z[0]; Kit.dpr = z[1]; Kit.as_if = z[2]; look._fit(); await frames(3); _name = "%dx%d  " % [z[0].x / z[1], z[0].y / z[1]]
		for m: String in ["pause", "bag", "journal", "set"]: hud.over.show_page(m); await look_over(m)
		hud.over.show_page("bag"); await frames(3); await touch("c:b1"); await look_over("bag, a thing"); hud.over.show_page("")
		for w: String in ["josse", "hesper"]: hud.over.trade(w); await look_over("shop " + w); await touch(spots()[3][0]); await look_over("shop, a thing"); hud.over.show_page("")
		hud.over.trade("hesper"); await frames(3); await touch("tab:sell"); await look_over("sell"); await touch("tab:forge"); await look_over("forge"); hud.over.show_page("")
		r.ups = 1; hud.over.show_page("bag"); await look_over("a level"); r.ups = 0; hud.over.show_page("")
		play.tale.run(["scrap:own_letter"]); await frames(3); ok("the letter is open", hud.cards.page.size() > 0); finger(Kit.art(look) * 0.5, true); await frames(8); finger(Kit.art(look) * 0.5, false); await frames(2); finger(Kit.art(look) * 0.5, true); await frames(3); finger(Kit.art(look) * 0.5, false); await frames(3); ok("and goes with a tap", hud.cards.page.is_empty()); if hud.cards.page: hud.cards._shut_page()
		await frames(8); play.speak("josse") if play.people.has("josse") else play.speak_id("josse_hello"); await frames(4); var k := 0
		while play.talk and play.talk.choices.is_empty() and k < 14: finger(Vector2(60, 60), true); await frames(3); finger(Vector2(60, 60), false); await frames(3); k += 1
		if play.talk and play.talk.choices: await look_over("answers")
		if play.talk: play.talk.leave() if play.talk.has_method("leave") else null
		await frames(6)
	_name = ""; await _taps(r); print("SCREENS bad ", bad); get_tree().quit(bad)
func _taps(r: RefCounted) -> void:
	hud.over.show_page(""); await frames(4); hud.over.show_page("bag"); await frames(4); var boots := -1; for e: Dictionary in r.bag: if e.get("s", "") == "my_boots": boots = e.u
	await touch("c:b%d" % boots); await touch("c:b%d" % boots); ok("two taps on the boots: they are worn", int(r.worn.feet) == boots); play.me.life = play.me.most * 0.4; await touch("tab:bag"); var red: int = -1; for e: Dictionary in r.bag: if e.id == "red_flask": red = e.u
	var n: int = r.count("red_flask"); await touch("c:b%d" % red); await touch("do"); ok("the flask is drunk with the button", r.count("red_flask") == n - 1, "%d, %d" % [n, r.count("red_flask")]); await touch("back"); await touch("back"); ok("back goes back", hud.over.mode == "", hud.over.mode); await frames(8)
	play.tale.run(["shop:josse"]); await frames(4); ok("the story opens the shop", hud.over.mode == "shop"); var g: int = r.gold; var m: int = r.count("red_flask"); await touch("c:s0"); await touch("do"); ok("bought", r.gold < g and r.count("red_flask") == m + 1, "%d %d" % [r.gold, r.count("red_flask")])
	await touch("tab:sell"); g = r.gold; var c: Array = hud.over._spots.filter(func(s: Array) -> bool: return s[0].begins_with("c:")); var before: int = r.bag.size(); await touch(c[0][0]); await touch("do"); ok("sold", r.gold > g, "%d things, now %d" % [before, r.bag.size()]); hud.over.show_page(""); await frames(4)
	play.tale.run(["shop:hesper"]); await frames(4); await touch("tab:forge"); var u: int = int(r.sets[r.hand].w); await touch("c:b%d" % u); await touch("do"); ok("tempered", int(r.entry(u).get("t", 0)) == 1); hud.over.show_page(""); await frames(4)
	r.ups = 1; var most: float = r.bars.most.magic; hud.over.show_page("bag"); await frames(4); await touch("up:magic"); ok("a level chosen", r.ups == 0 and r.bars.most.magic > most); await touch("back"); ok("the world goes on", play.reading == "" and hud.over.mode == "" and input.on)
	hud.over.show_page("pause"); await frames(4); await touch("set"); await touch("hand"); ok("the other thumb", hud.over.Set.v.left); await touch("hand"); await touch("back"); ok("from the options back to the pause", hud.over.mode == "pause"); await touch("on"); ok("go on", hud.over.mode == "")
	for i in 4: play.me.life = 1.0; play.me._mercy = 0.0; play.me.hurt(500.0, play.me.p + Vector3.RIGHT); await frames(14)
	await frames(24); ok("dead: the page", hud.over.mode == "end", "%s %s" % [play.phase, hud.over.mode]); await frames(14)
	if has("again"): await touch("again"); await frames(30); ok("he gets up", play.me.alive() and hud.over.mode == "", "%s %s" % [play.phase, hud.over.mode])
