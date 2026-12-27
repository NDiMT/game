extends "res://tools/watch.gd"
## What the hands do, picture by picture at 1/30 s, from the frame of the press on:   STEP=30 TIME=170 tools/shot.sh tools/bow.tscn 844x390 out=/x cls=ranger arms=bow+longbow do=hold [n=8] [skip=1 only every such frame] [foe=slime:6]     /x_<family>.jpg, 4 wide
##   do=rest nothing | tap one press | hold | rain: held for a second before the pictures begin | walk | dodge | skill1 | skill2      prints for each frame whether an arrow is new in the air
var _foe: Node; var _at := Vector3.ZERO
func step_(draw := false) -> void:
	if is_instance_valid(_foe): _foe.rest = 99.0; _foe.hp = 9000.0; _foe.most = 9000.0; _foe.p = _at; _foe.v = Vector3.ZERO; if _foe.state == "wind": _foe.enter("idle")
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
		if d == "rain": input.press("attack"); await go_(1.0)
		if d == "walk": input.move = Vector2(0.5, 0.0); await go_(0.5)
		if d in ["tap", "hold"]: input.press("attack")
		elif d in ["dodge", "skill1", "skill2"]: input.press(d); input.release(d)
		_pics.clear(); var said := []; var seen := {}
		for s in play.shots.list: seen[s] = true
		for i in int(args.get("n", "8")):
			for k in int(args.get("skip", "1")): await step_(k == int(args.get("skip", "1")) - 1)
			if d == "tap": input.release("attack")
			await RenderingServer.frame_post_draw; var g: Image = look.picture(); g.convert(Image.FORMAT_RGB8); _pics.append(g); var new := 0
			for s in play.shots.list: new += int(not seen.has(s.node.get_instance_id())); seen[s.node.get_instance_id()] = true
			said.append(new)
		print("%s %s: new shots by frame %s" % [fam, d, said]); var w := _pics[0].get_width(); var h := _pics[0].get_height(); var c := mini(4, _pics.size()); var o := Image.create(c * (w + 4), ceili(_pics.size() / float(c)) * (h + 4), false, Image.FORMAT_RGB8)
		for i in _pics.size(): o.blit_rect(_pics[i], Rect2i(0, 0, w, h), Vector2i(i % c * (w + 4), i / c * (h + 4)))
		o.save_jpg("%s_%s.jpg" % [args.out, fam], 0.92)
	get_tree().quit()
