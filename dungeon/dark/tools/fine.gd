extends "res://dark/tools/seen.gd"
## The same eight pictures of the running game as they stand on the glass, one file each, to compare two states of the look (a tool):
##   TIME=150 tools/shot.sh dark/tools/fine.tscn 2532x1170 dpr=3 alone=1 cls=knight seed=5 life=9999 tier=high to=/tmp/x scenes="near,far,hands:knight,hands:ranger,hands:mage,hands:cleric,three,fight,dark"
##   near = a wall 1 m before the eyes, far = down the room, hands:<class>, three = three monsters close by, fight = more of them with fire and marks, dark = the darkest corner, floor = what lies before the feet, face:<kind>:<metres>, turn:<degrees a picture>:<how many> = a slow turn, title = in the menu (without alone=1)
##   hud=1 with the interface    path=1,1 another room    time=1 the milliseconds of the machine for each picture
func _save(name_: String) -> void:
	for i in 3: await RenderingServer.frame_post_draw
	var im: Image = get_window().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.save_png("%s-%s.png" % [args.to, name_.replace(":", "_")])
	var v: RID = look._v3.get_viewport_rid(); var a := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE
	print("FINE %-16s draws %d  triangles %d" % [name_, RenderingServer.viewport_get_render_info(v, a, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(v, a, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)])
func _wall(dark: bool) -> Array:                                 # [place, what it looks at]: a wall in the light or the darkest one
	var best := []; var most := -INF
	for w: Dictionary in play.room.walls:
		var n := Vector3(-Room.DIRS[w.dir].x, 0, -Room.DIRS[w.dir].y); var p := Vector3(w.x, 0, w.z) + n * 1.15; p.y = play.solid.floor_at(p)
		if not play.solid.fits(p, 0.4): continue
		var s := 0.0; for l: Dictionary in play.view.light.lamps.values(): var d: float = l.p.distance_to(p + Vector3.UP * 1.5); if d < l.r and d > 1.2: s += l.s / (1.0 + d * d)
		if dark: s = -s
		if s > most: most = s; best = [p, p - n * 1.15 + Vector3.UP * 1.35 + n.cross(Vector3.UP) * 0.5]
	return best
func _run() -> void:
	_busy = true
	if args.has("path"): var p := []; for x in str(args.path).split(","): p.append(int(x)); await _enter(p)
	else: await _enter(_find(func(r: Dictionary) -> bool: return r.spec.get("kind", "fight") == "fight"))
	await _wait(1.0); var d0 := Room.door(play.room, 0); var from := Room.from_door(d0, Vector3(0, 0, -1.8)); var ahead := _open(from)
	for one: String in str(args.get("scenes", "near,far")).split(",", false):
		var w: PackedStringArray = one.split(":"); while w.size() < 4: w.append("")
		var made: Array[Node3D] = []; var dir := (ahead - from).normalized(); var side := dir.cross(Vector3.UP); var bare := w[0] in ["near", "far", "floor", "dark", "face", "turn", "three"]
		if w[0] == "hands" and play.cls != w[1]: play.me.become(w[1])
		if play.me.hands: play.me.hands.visible = w[0] in ["hands", "fight", "three"]
		_look(from, ahead + Vector3.UP * 1.0)
		match w[0]:
			"near": var q := _wall(false); _look(q[0], q[1])
			"dark": var q := _wall(true); _look(q[0] + (q[0] - q[1]) * Vector3(2.2, 0, 2.2), q[1])
			"floor": _look(from + dir * 1.2, from + dir * 3.0)
			"face": made.append(_put(w[1], from + dir * float(w[2] if w[2] != "" else "2"), from))
			"three": for i in 3: made.append(_put(["hollow", "hound", "imp"][i], from + dir * [2.4, 2.9, 2.7][i] + side * [0.0, 1.35, -1.25][i], from))
			"fight":
				for i in 5: made.append(_put(["hollow", "slime", "hound", "watcher", "hollow"][i], from + dir * [2.6, 3.6, 3.2, 6.0, 5.2][i] + side * [-0.3, 1.7, -2.0, 0.6, -1.6][i], from))
		await _wait(0.8)
		if w[0] == "fight":
			var z: Node3D = Spells.zone("warn", 1.6); play.view.add_child(z); z.position = made[1].position + Vector3.UP * 0.02; z.age(0.7); made.append(z); var f: Node3D = Spells.zone("fire", 1.2); play.view.add_child(f); f.position = made[2].position; f.age(0.3); made.append(f)
			play.me.hands.act("swing"); Spells.flash(play, "hit", made[0].position + Vector3.UP * 1.1, from + Vector3.UP, 1.0); await get_tree().process_frame
			var b: Node3D = Spells.shot("fireball"); play.view.add_child(b); b.position = from + dir * 3.2 + side * 0.7 + Vector3.UP * 1.5; b.look_at(b.position + dir); made.append(b); await get_tree().process_frame
		if w[0] == "turn":
			var y0: float = play.me.yaw
			for i in int(w[2]): play.me.yaw = y0 + deg_to_rad(float(w[1]) * i); await _save("turn%d" % i)
		else: await _save(one)
		for n in made: if is_instance_valid(n): n.queue_free()
		await get_tree().process_frame
	get_tree().quit()
func _put(kind: String, p: Vector3, eye: Vector3) -> Node3D:
	var n: Node3D = load("res://dark/figures.gd").monster(kind, 3); play.view.add_child(n); p.y = play.solid.floor_at(p); n.position = p; n.look_at(eye + Vector3(0.01, p.y - eye.y, 0)); n.rotate_y(PI if kind == "" else 0.0); n.set_state("idle", 0.6); return n
func _process(dt: float) -> void:
	super(dt)
	if args.get("scenes", "") == "title" and not _busy and _t > float(args.get("at", "12")): _busy = true; await _save("title"); get_tree().quit()
