extends "res://tools/watch.gd"
## Is a monster found at once? Every kind stands 2, 6 and 12 m before the eye in a dark and in a lit place of a real room; each picture is drawn with it and without it (and with its bare shape in black and in white), and tools/found.py measures the edge between the two.
##   STEP=30 TIME=170 tools/shot.sh tools/found.tscn 844x390 dpr=1 pixels=1 tier=middle out=/x- shape=nave [only=hound,imp] [far=2,6,12] [state=idle] [k=0.8]     then python3 tools/found.py /x-
func _run() -> void:
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": "5"}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; await go_(0.5); enter_(args.get("shape", "nave")); play.host.waves = []; play.host._wave_t = -999.0; await go_(1.5)
	_alone = true; await go_(9.0); print("calm, left: ", play.monsters.size()); play.me.most = 9999.0; play.me.life = 9999.0
	var spots := _spots(); var kinds: PackedStringArray = args.get("only", "slime,slimelet,bats,imp,hound,watcher,boulder,clerk,hollow,it").split(","); var fars: PackedStringArray = args.get("far", "2,6,12").split(",")
	look.hud.visible = false
	for w in 2:
		for f in fars:
			var s: Array = spots[w]; play.me.place(s[0], s[1]); play.me.pitch = -0.10 if f == "2" else -0.04; var fw: Vector3 = play.me.forward(); var at: Vector3 = play.me.p + fw * float(f); at.y = play.solid.floor_at(at + Vector3.UP * 0.5)
			await go_(1.2); await _shot("%s_%s_none" % [["dark", "lit"][w], f])
			for kind in kinds:
				var d := maxf(float(f), 3.6) if kind in ["it", "clerk", "boulder"] else float(f); var q: Vector3 = play.me.p + fw * d; q.y = play.solid.floor_at(q + Vector3.UP * 0.5)
				var m: Node3D = preload("res://dark/figures.gd").monster(kind, 3); look.world.add_child(m); m.position = q + Vector3.UP * float(play.Table.MONSTERS[kind].get("fly", 0.0)); m.rotation.y = play.me.yaw + 0.5
				var st: String = args.get("state", "idle"); for i in 12: m.set_state(st, float(args.get("k", "0.4"))); await step_()
				play.me.place(s[0], s[1]); m.set_state(st, float(args.get("k", "0.4"))); var n := "%s_%s_%s" % [["dark", "lit"][w], f, kind]; await _shot(n); _flat(m, 1); await _shot(n + "#black"); _flat(m, 2); await _shot(n + "#white"); _flat(m, 0); m.queue_free(); await step_()
	get_tree().quit()
func step_(draw := false) -> void:                               # nobody else lives here: whoever comes is gone before the picture
	if _alone and play:
		for m in play.monsters.values():
			if m.hp > 0.0: m.struck(1.0e6, Vector3.ZERO, "", 0)
			m.visible = false
			if m.visual and is_instance_valid(m.visual): m.visual.visible = false
		play.me.life = play.me.most; play.cards = {}
	await super(draw)
var _alone := false
func _shot(n: String) -> void:
	for i in 3: await step_(true)
	await RenderingServer.frame_post_draw; var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); i.save_png("%s%s.png" % [args.out, n])
func _flat(m: Node, how: int) -> void:                            # its shape alone: 1 all black, 2 all white; where the two pictures differ, there it is
	for x: CanvasItem in look.find_children("*", "CanvasItem", true, false): if x.material is ShaderMaterial and x.material.shader.code.contains("uniform float bloom"): x.material.set_shader_parameter("bloom", 0.0 if how else 1.0)      # no glow round the white one
	for g: GeometryInstance3D in m.find_children("*", "GeometryInstance3D", true, false): if g.material_override is ShaderMaterial: g.material_override.set_shader_parameter("shape", float(how)); g.material_override.set_shader_parameter("show", how + 4)
func _spots() -> Array:                                         # where one sees 13 m: once where least light falls on the way, once where most does
	if args.has("spots"):                                        # spots=x:z:yaw+x:z:yaw   the same two places as another time (they are printed)
		return Array(args.spots.split("+")).map(func(t: String) -> Array: var q := t.split_floats(":"); return [Vector3(q[0], 0, q[1]), q[2]])
	var best := [[Vector3.ZERO, 0.0], [Vector3.ZERO, 0.0]]; var lo := 1e9; var hi := -1.0; var l: Dictionary = play.view.light.lamps
	for x in range(2, 40, 3): for z in range(2, 40, 3):
		var p := Vector3(x, 0, z); p.y = play.solid.floor_at(p + Vector3.UP * 3.0)
		if absf(p.y) > 0.2 or not play.solid.fits(p, 0.5): continue
		for a in 8:
			var y := a * TAU / 8.0; var f := Vector3(-sin(y), 0, -cos(y)); var ok: bool = play.solid.sees(p + Vector3.UP * 1.5, p + f * 13.5 + Vector3.UP * 0.6); var e := 0.0
			if not ok: continue
			for t in [2.0, 3.6, 6.0, 12.0]:
				var q: Vector3 = p + f * t; if absf(play.solid.floor_at(q + Vector3.UP * 2.0) - p.y) > 0.15 or not play.solid.fits(q, 0.6): ok = false; break
				for k in l: var c: Dictionary = l[k]; var r: float = c.p.distance_to(q + Vector3.UP); if r < c.r: e += c.s * c.c.r / (1.0 + r * r)
			if not ok: continue
			if e < lo: lo = e; best[0] = [p, y]
			if e > hi: hi = e; best[1] = [p, y]
	print("spots  dark ", best[0], " ", lo, "   lit ", best[1], " ", hi); return best
