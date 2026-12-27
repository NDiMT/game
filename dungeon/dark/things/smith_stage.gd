extends "res://tools/watch.gd"
## The forge in the running game:  STEP=30 TIME=170 tools/shot.sh dark/things/smith_stage.tscn 844x390 dpr=1 pixels=1 tier=high cls=knight out=/x floor=0 visit=0 see="x:z:turn:pitch;..." after=2 [gold=200] [life=0.5: share of life] [use=1: presses use before the last picture] [seed=] [no=4: the doors here lead to the next one]
##   x and z from the middle of the far wall; every place is one picture (after s of game before each)
func enter_(_shape: String) -> void:
	var p := []; for i in int(args.get("no", "1")): p.append(1)
	play.seed_ = 800000 + hash(["forge", args.get("seed", "5")]) % 99999; var past: Array = Run.chain(play.seed_, p.slice(0, -1)).duplicate(); var s: Dictionary = past[0].duplicate(); var fl := int(args.get("floor", "0")); var second := int(args.get("visit", "0"))
	s.merge({"shape": "forge", "seed": int(args.get("seed", "5")), "kind": "forge", "event": "forge", "visit": fl * 2 + second, "step": p.size(), "floor": fl, "at": int(args.get("no", "8" if second else "5")), "exits": 1 if second else 3, "pay": "", "lead": "", "luck": 1, "large": false, "waves": []}, true); past.append(s)
	Run._known[str(play.seed_, p)] = past; play._next = {}; play._enter(p, true); play.host.enter()
	play.cards = {}; play.due.clear(); play.me.kit.gold = int(args.get("gold", "120")); print("WALL ", play.wall.map(func(w): return [w.id, w.price]))
func _run() -> void:
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": "5"}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; await go_(0.5); enter_("forge"); if args.has("life"): play.me.life = play.me.most * float(args.life)
	var l: PackedStringArray = str(args.get("see", "0:13:0:0")).split(";"); var o: Vector3 = play.events.scene.at
	for i in l.size():
		var q := l[i].split(":"); var p := o + Vector3(float(q[0]), 0, float(q[1])); p.y = play.solid.floor_at(p + Vector3.UP); play.me.place(p, deg_to_rad(float(q[2]))); play.me.pitch = deg_to_rad(float(q[3]) if q.size() > 3 else 0.0)
		await go_(float(q[4]) if q.size() > 4 else float(args.get("after", "2")))
		if q.size() > 5: print("USABLE ", play.usable(), " ", play.use_words(), " life ", play.me.life, " gold ", play.me.kit.gold); play.use(); await go_(float(q[5])); print("  then life ", play.me.life, " gold ", play.me.kit.gold, " ", play.me.kit.weapon.id)
		await snap()
	await finish()
