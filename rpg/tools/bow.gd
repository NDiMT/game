extends "res://tools/watch.gd"
## What the hands do, picture by picture at 1/30 s, from the frame of the press on:   STEP=30 TIME=170 tools/shot.sh tools/bow.tscn 844x390 out=/x cls=ranger arms=bow+longbow do=hold [n=8] [skip=1 only every such frame] [foe=slime:6]     /x_<family>.jpg, 4 wide
##   do=rest nothing | tap one press | hold | pull: held for= s (0.6), let go, the next arrow | taps: a press every= s (0.3), 0.1 s long | walk | dodge | skill1 | skill2      pics=0,2,5: the frames to take (0 = before the press) instead of n and skip      prints for each picture how far the string is and whether an arrow is new in the air
##   turn=60: he turns so many degrees a second meanwhile      mortal=1: the monster may die      then=30:again he pulls again and holds
##   then=9:dodge+20:arms:w;longbow;-;1      at that frame this happens      row=3 pictures in a row       glove=<set>.<rare>
var _foe: Node; var _at := Vector3.ZERO
func step_(draw := false) -> void:
	if is_instance_valid(_foe) and _foe.hp > 0.0 and (not args.has("mortal") or _foe.hp >= _foe.most): _foe.rest = 99.0; if not args.has("mortal"): _foe.hp = 9000.0; _foe.most = 9000.0
	if is_instance_valid(_foe) and _foe.hp > 0.0 and _foe.hp >= _foe.most: _foe.p = _at; _foe.v = Vector3.ZERO; if _foe.state == "wind": _foe.enter("idle")
	await super(draw)
func _run() -> void:
	seed(3); args.merge({"alone": "1", "cls": "ranger", "seed": "5", "arms": "bow", "do": "hold"}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; await go_(0.5); play._enter([1], false); play.host.enter(); play.host.waves = []; play.host._wave_t = -999.0; await go_(0.4)
	for m in play.monsters.values(): m.free()
	play.monsters.clear(); play.cards = {}; play.due.clear(); play.host.set_phase("fight"); var me: Node = play.me; me.most = 9999.0; me.life = 9999.0
	var l: Array = play.host.places().filter(func(q): return play.solid.fits(q, 1.2) and range(1, 8).all(func(z): return play.solid.fits(q + Vector3(0, 0, -z), 0.6) and absf(play.solid.floor_at(q + Vector3(0, 0, -z)) - q.y) < 0.2)); me.place(l[int(args.get("place", "0")) % l.size()], 0.0); me.pitch = -0.04
	var f: PackedStringArray = str(args.get("foe", "slime:6")).split(":"); var at: Vector3 = me.p + Vector3(0, 0, -float(f[1])); at.y = play.solid.floor_at(at); var foe: Node = play.host._new(f[0], at, PI, "", 1.0); foe.enter("idle"); _foe = foe; _at = at
	for fam: String in str(args.arms).split("+"):
		input.clear(); me.take("w:%s:%s:%s" % [fam, args.get("elem", "-"), args.get("rare", "1")]); await go_(2.6); hud._d._numbers.clear(); var d: String = args["do"]
		if args.has("glove"): me.take("a:hands:%s:%s:0" % Array(str(args.glove).split("."))); await go_(0.5)
		if d == "walk": input.move = Vector2(0.5, 0.0); await go_(0.5)
		if d in ["tap", "hold"]: input.press("attack")
		elif d in ["dodge", "skill1", "skill2"]: input.press(d); input.release(d)
		_pics.clear(); var said := []; var seen := {}; var due := []; var skip := int(args.get("skip", "1")); var last := int(args.get("n", "8")) * skip; var up_ := roundi(float(args.get("for", "0.6")) / DT); var every := roundi(float(args.get("every", "0.3")) / DT)
		for x in str(args.get("pics", "")).split(",", false): due.append(int(x)); last = int(x)
		for s in play.shots.list: seen[s.node.get_instance_id()] = true
		var then := {}; for x in str(args.get("then", "")).split("+", false): then[int(x.get_slice(":", 0))] = x.substr(x.find(":") + 1)
		for i in range(0, last + 1):
			if i > 0:
				if d == "pull": if i == 1: input.press("attack")
				if d == "pull" and i == up_ + 1: input.release("attack")
				if d == "taps": if (i - 1) % every == 0: input.press("attack")
				if d == "taps" and (i - 1) % every == 3: input.release("attack")
				if then.has(i): var w: String = then[i]; if w.begins_with("arms:"): me.take(w.substr(5).replace(";", ":"))
				if then.get(i, "") == "again": input.press("attack")
				elif then.has(i) and not str(then[i]).begins_with("arms:"): input.press(then[i]); input.release(then[i])
			if args.has("turn"): me.yaw += deg_to_rad(float(args.turn)) * DT
			var take: bool = i in due if due else i > 0 and (i - 1) % skip == 0
			if i > 0 or take: await step_(take)
			if d == "tap": input.release("attack")
			if take: await RenderingServer.frame_post_draw; var g: Image = look.picture(); g.convert(Image.FORMAT_RGB8); _pics.append(g)
			var new := 0
			for s in play.shots.list: new += int(not seen.has(s.node.get_instance_id())); seen[s.node.get_instance_id()] = true
			said.append("%d%s%.2f%s" % [i, "*" if take else ":", me.arts.get("drawn") if me.arts.get("drawn") != null else -1.0, "!" if new else ""])
		print("%s %s: frame, * in the picture, how far drawn, ! an arrow leaves %s" % [fam, d, said]); var w := _pics[0].get_width(); var h := _pics[0].get_height(); var c := mini(int(args.get("row", "4")), _pics.size()); var o := Image.create(c * (w + 4), ceili(_pics.size() / float(c)) * (h + 4), false, Image.FORMAT_RGB8)
		if args.has("one"): for i in _pics.size(): _pics[i].save_png("%s_%s_%d.png" % [args.out, fam, i])
		for i in _pics.size(): o.blit_rect(_pics[i], Rect2i(0, 0, w, h), Vector2i(i % c * (w + 4), i / c * (h + 4)))
		o.save_jpg("%s_%s.jpg" % [args.out, fam], 0.92)
	get_tree().quit()
