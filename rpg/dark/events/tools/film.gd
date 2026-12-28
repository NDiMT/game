extends "res://tools/old.gd"
## Encounters in the running game (a tool): three moments of each, or those asked for.
##   tools/shot.sh dark/events/tools/film.tscn 844x390 alone=1 cls=knight seed=5 film=/x.png cols=3 show="chains:0,chains:1,giant:0" [shape=nave] [sd=3] (sd: seed of the room) [liar=1]
const Run := preload("res://game/run.gd")
const List := preload("res://game/events/list.gd")
var _got: Array[Image] = []
var _busy := false
var _n := 0
func _enter(e: String, shape: String, sd: int) -> void:
	_n += 1; var past: Array = Run.chain(1, []).duplicate(); var s: Dictionary = past[0].duplicate()
	s.merge({"shape": shape, "seed": sd, "kind": "encounter", "event": e, "step": 1, "at": 3, "exits": 3, "pay": List.PAY[e], "luck": 2, "mood": List.MOOD[e]}, true); s.exits = play.Room.doors_of(shape); past.append(s)
	play.seed_ = 700000 + _n; Run._known[str(play.seed_, [1])] = past; play._next = {}; play._enter([1], true); play.host.enter()
	for i in 6: await get_tree().process_frame
func _stand(l: Vector3, look_at_: Vector3) -> void:                # where one stands and what one looks at, both in the scene's own space
	var s: Node3D = play.events.scene; var p: Vector3 = s.to(l); p = play.solid.resolve(p, 0.36); p.y = play.solid.floor_at(p); var q: Vector3 = s.to(look_at_)
	play.me.place(p, atan2(p.x - q.x, p.z - q.z)); play.me.pitch = -atan2(p.y + 1.56 - q.y, Vector2(p.x - q.x, p.z - q.z).length())
func _wait(t: float) -> void:
	var a := _t; RenderingServer.render_loop_enabled = false                # nothing is drawn while one waits: minutes become seconds (STEP=30)
	while _t - a < t: await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
func _keep(n: String) -> void:
	await RenderingServer.frame_post_draw; var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); _got.append(i); print("%5.1f s  %s" % [Time.get_ticks_msec() / 1000.0, n])
func _run() -> void:
	_busy = true; load("res://dark/ui/set.gd").v.taught = ["look", "walk", "hit", "door", "skill", "dodge", "shield"]
	play.me.most = 9999.0; play.me.life = 9999.0
	for one: String in str(args.get("show", "chains:0,chains:1,chains:2,giant:0,giant:1,giant:2,well:0,well:1,well:2")).split(","):
		var w := one.split(":"); var e := w[0]; var sd := int(args.get("sd", "1"))
		if e == "chains": while (hash([sd, "eyes"]) % 3 == 0) != args.has("liar"): sd += 1
		await _enter(e, args.get("shape", List.SHAPES[e][0]), sd); var s: Node3D = play.events.scene; play.me.kit.gold = 60; play.me.take("wallet"); play.cards = {}
		match e + w[1]:
			"chains0": _stand(Vector3(0.7, 0, 3.6), Vector3(0, 0.95, 0)); await _wait(1.6)
			"chains1": _stand(Vector3(-1.0, 0, 1.75), Vector3(-0.35, 0.95, 0)); await _wait(0.6); s.ask(["cut", 0]); await _wait(1.3)
			"chains2":
				_stand(Vector3(-1.9, 0, 2.9), Vector3(0.3, 0.9, 0)); s.ask(["cut", 0]); await _wait(0.2); s.ask(["cut", 1]); await _wait(1.9); var a: Node3D = play.events.ally
				if a: s.fight([["hollow", s.to(Vector3(1.7, 0, 1.5)), 0.0, "", 3.0]]); await _wait(2.9)
				else: await _wait(0.9)
			"giant0": _stand(Vector3(0.9, 0, 4.4), Vector3(0, 1.0, 0)); await _wait(1.6)
			"giant1": _stand(Vector3(1.1, 0, 2.9), Vector3(0, 1.05, 0)); await _wait(0.3); s.ask(["take", 0]); s.ask(["take", 1]); s.stays = 0.50; await _wait(1.6)
			"giant2": _stand(Vector3(0.6, 0, 4.2), Vector3(0, 1.3, 0)); s.taken = 31; s.stays = 0.9; s.ask(["take", 5]); await _wait(3.1)
			"chains3": _stand(Vector3(0.3, 0, 2.2), Vector3(0, 0.95, 0)); await _wait(2.2)
			"well3": var d: Dictionary = play.room.doors[1]; var p: Vector3 = play.Room.from_door(d, Vector3(0.5, 0, -3.4)); play.offers[0] = {"kind": "encounter", "pay": "", "risk": 0, "lead": ""}; var old: Node3D = play.view.get_meta("sign1"); var n: Node3D = load("res://art/signs.gd").make(play.offers[0], 1); play.view.add_child(n); n.global_transform = old.global_transform; old.visible = false; play.me.place(p, play.Room.yaw_out(d)); play.me.pitch = 0.28; await _wait(1.4)
			"well0": _stand(Vector3(0.9, 0, 3.7), Vector3(0, 0.7, 0)); await _wait(1.6)
			"well1": _stand(Vector3(0.95, 0, 1.55), Vector3(0, 0.45, 0)); await _wait(1.2); s.ask(["give", "gold"]); await _wait(1.0); play.cards = {}; play.due.clear(); await _wait(0.4)
			"well2": _stand(Vector3(0.7, 0, 3.6), Vector3(0, 0.8, 0)); s.ask(["give", "gold"]); await _wait(0.4); s.ask(["give", "blood"]); play.due.clear(); await _wait(3.2)
		if not args.has("cards"): play.cards = {}; play.due.clear()
		await get_tree().process_frame; await get_tree().process_frame; await _keep(one)
	var W := _got[0].get_width(); var H := _got[0].get_height(); var cols := int(args.get("cols", "3")); var o := Image.create(cols * (W + 4), ceili(_got.size() / float(cols)) * (H + 4), false, Image.FORMAT_RGB8)
	for i in _got.size(): o.blit_rect(_got[i], Rect2i(0, 0, W, H), Vector2i(i % cols * (W + 4), i / cols * (H + 4)))
	o.save_png(args.film); get_tree().quit()
func _process(dt: float) -> void:
	super(dt)
	if play and not _busy and _t > 1.0: _run()
