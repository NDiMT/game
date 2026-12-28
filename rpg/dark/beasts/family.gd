extends Node
## Everybody side by side in the light of the drowned nave, through a hero's eyes.  dark/beasts/family.sh out=/x.png set="hound:idle:1,hound:wind:.9:charge,hero-knight:rest:1" dists=2.5,6,12 [cut=240] [turn=0] [hands=knight] [zoom=1] [at=0,-4.6]
##   each: who : state : k (or seconds) : how : turn : more (joined with +: bag, mark<bits>, rule-<name>, struck, elite); one row for each, one picture for each distance; cut = how many of the middle pixels are kept
##   crowd=1: one picture of all of them together, each with +x<metres> +z<metres>; eye=x,y,z,yaw,pitch
##   check=1: no picture. Every kind through every state, move, mark, rule and its death: does it free itself, are its bones sane, how many triangles near and far, how many ms
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Figures := preload("res://dark/figures.gd")
const Table := preload("res://game/table.gd")
const DT := 1.0 / 60.0
const LIVE := ["sleep", "idle", "walk", "rise", "stun", "open", "pace", "flee", "guard", "hang", "after"]
var args := {}
var look: CanvasLayer
var light: Node
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.left(i)] = a.substr(i + 1)
	seed(5)
	if args.has("check"): _check(); return
	look = Look.new(); add_child(look); look.fov = float(args.get("fov", "60")); look.gain = float(args.get("gain", "1.0")); light = Light.new(); add_child(light); light.every = 1
	var place: Node3D = load("res://dark/nave/build.gd").new(); look.world.add_child(place); place.build(light)
	var sets := str(args.get("set", "hound:idle:1")).split(","); var pics: Array[Image] = []; var cols := 1
	if args.has("hands"): var h: Node3D = load("res://dark/hands/hands.gd").new(); look.cam.add_child(h); h.setup(str(args.hands)); h.settle(); for i in 40: h.move(0.0, 0.0, Vector2.ZERO, 0.0, DT)
	if args.has("crowd"):
		for s in sets: _make(s)
		var e := str(args.get("eye", "0.1,1.62,2.6,0,0")).split_floats(","); look.cam.position = Vector3(e[0], e[1], e[2]); look.cam.rotation_degrees = Vector3(e[4], e[3], 0); pics.append(await _shoot())
	else:
		var ds := str(args.get("dists", "2.5,6,12")).split_floats(","); cols = int(args.get("cols", str(ds.size()))); var w := str(args.get("at", "0,-4.6")).split_floats(","); var cut := int(args.get("cut", "240"))
		for s in sets:
			var n := _make(s); n.position = Vector3(w[0], n.position.y, w[1]); _settle(n, s); light.bodies = n.capsules()
			for d in ds:
				look.cam.position = Vector3(w[0] + 0.08, 1.6, w[1] + d); look.cam.rotation = Vector3(float(args.get("pitch", "0")) * PI / 180.0, 0, 0)
				_settle_far(n); var img := await _shoot(); var c := mini(cut, img.get_width()); pics.append(img.get_region(Rect2i((img.get_width() - c) / 2, 0, c, img.get_height())))
			n.free()
	var W := pics[0].get_width(); var H := pics[0].get_height(); var out := Image.create_empty(cols * W, ceili(float(pics.size()) / cols) * H, false, Image.FORMAT_RGB8)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGB8); out.blit_rect(pics[i], Rect2i(0, 0, W, H), Vector2i(i % cols * W, i / cols * H))
	var zoom := int(args.get("zoom", "1")); if zoom > 1: out.resize(out.get_width() * zoom, out.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	out.save_png(str(args.get("out", "/tmp/x.png"))); get_tree().quit()
func _shoot() -> Image:
	light.time = 2.0
	for q in int(args.get("frames", "3")): light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
	if args.has("info"): print("draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	return look.picture()
func _parts(s: String) -> PackedStringArray:
	var p := s.split(":"); while p.size() < 6: p.append("")
	return p
func _make(s: String) -> Node3D:
	var p := _parts(s); var n: Node3D
	if p[0].begins_with("hero-"): n = load("res://dark/heroes/hero.gd").new(); look.world.add_child(n); n.setup(0, p[0].substr(5))
	else: n = Figures.monster(p[0], int(args.get("id", "3"))); look.world.add_child(n)
	n.set_process(false); if "step_" in n: n.step_ = DT
	n.position.y = float(Table.MONSTERS.get(p[0], {}).get("fly", 0.0)); n.rotation.y = deg_to_rad(float(p[4]) if p[4] != "" else float(args.get("turn", "0")))
	for m in p[5].split("+", false):
		if m.begins_with("mark"): n.mark(int(m.substr(4)))
		elif m.begins_with("rule-"): n.rule(m.substr(5))
		elif m.begins_with("x"): n.position.x = float(m.substr(1))
		elif m.begins_with("y"): n.position.y = float(m.substr(1))
		elif m.begins_with("bag"): n.loot(1.0)
		elif m.begins_with("guard"): n.guard = 1.0
		elif m.begins_with("z"):
			n.position.z = float(m.substr(1))
			if n.position.z < -10.2: n.position.y += 0.51
	if args.has("crowd"): _settle(n, s); light.bodies = light.bodies + n.capsules()
	return n
func _one(n: Node3D, dt: float) -> void:
	if "step_" in n: n.step_ = maxf(dt, 0.0002)                         # the hollow moves when he is told his state
	n.call("step" if n.has_method("step") else "_process", dt)
func _settle_far(n: Node3D) -> void:
	if n.has_method("pose"): n.pose(0.0, 0.0, 0.0, 0.0)
	else: _one(n, 0.0001)
func _settle(n: Node3D, s: String) -> void:
	var p := _parts(s); var k := float(p[2]) if p[2] != "" else 1.0
	if n.has_method("pose"):
		for i in 90: n.pose(0.0, 0.0, 0.0, DT)
		if p[1] == "block": n.act("shieldup")
		elif not p[1] in ["", "rest", "walk", "run"]: n.act(p[1])
		for i in roundi(k / DT): n.pose(5.0 if p[1] == "run" else 2.0 if p[1] == "walk" else 0.0, 0.0, 0.0, DT)
		return
	n.how = p[3]
	for i in 80: n.set_state("idle" if p[1] in ["wind", "strike", "die", "after"] else p[1], i * DT); _one(n, DT)
	if p[1] == "die": n.die(); for i in roundi(k / DT): _one(n, DT)
	elif p[1] in ["wind", "strike", "after"]:
		if p[1] != "wind": for i in 50: n.set_state("wind", (i + 1) / 50.0); _one(n, DT)
		if p[1] == "after": for i in 14: n.set_state("strike", (i + 1) / 14.0); _one(n, DT)
		var f := {"wind": 50, "strike": 14, "after": 36}[p[1]] as int
		for i in maxi(1, roundi(f * k)): n.set_state(p[1], k * (i + 1) / maxf(1.0, roundi(f * k))); _one(n, DT)
	else: for i in roundi(k / DT): n.set_state(p[1], 1.3 + i * DT); _one(n, DT)
	if "struck" in p[5]: n.hurt(Vector3(0, 0, -1)); _one(n, DT)
# ------------------------------------------------------------------ do they all hold together?
func _tris(n: Node) -> Array:
	var near := 0; var far := 0
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh:
			var t := 0; for i in m.mesh.get_surface_count(): t += m.mesh.surface_get_array_index_len(i) / 3 if m.mesh.surface_get_array_index_len(i) > 0 else m.mesh.surface_get_array_len(i) / 3
			var up: Node = m.get_parent(); var f := false; var mi := false
			if "_far" in up and up._far is Array: f = m in up._far
			elif "_far" in up: f = m == up._far
			if "_mid" in up: mi = m == up._mid
			if f: far += t
			elif not mi: near += t
	return [near, far]
func _sane(n: Node3D) -> bool:
	for c: Array in n.capsules(): if not (c[0].is_finite() and c[1].is_finite()) or c[0].length() > 60.0: return false
	for a: String in n.anchors: if is_instance_valid(n.anchors[a]) and not n.anchors[a].global_position.is_finite(): return false
	return true
func _check() -> void:
	var cam := Camera3D.new(); add_child(cam); cam.position = Vector3(0, 1.6, 4); var bad := 0
	for kind: String in Table.MONSTERS:
		var says := PackedStringArray(); var us := 0; var steps := 0; var t := []
		for id in 2:
			var n: Node3D = Figures.monster(kind, id * 7 + 1)
			if n == null: says.append("NO FIGURE"); bad += 1; break
			add_child(n); n.set_process(false); if "step_" in n: n.step_ = DT
			n.position = Vector3(0.5, float(Table.MONSTERS[kind].get("fly", 0.0)), 0); if id == 0: t = _tris(n)
			for c in ["setup", "set_state", "hurt", "die", "mark", "rule", "capsules"]: if not n.has_method(c): says.append("no " + c); bad += 1
			for c in ["anchors", "tall", "how"]: if not c in n: says.append("no " + c); bad += 1
			for c in ["head", "mouth", "hand"]: if not n.anchors.has(c): says.append("no anchor " + c); bad += 1
			if id == 1: n.rule("armoured"); n.scale = Vector3.ONE * 1.15
			var t0 := Time.get_ticks_usec()
			for s: String in LIVE:
				for i in 45: n.set_state(s, i * DT if s != "rise" and s != "after" else i / 45.0); n.position.z += 0.03 if s in ["walk", "flee", "pace"] else 0.0; _one(n, DT); steps += 1
				if not _sane(n): says.append("not sane in " + s); bad += 1
			for w: String in [""] + Table.MONSTERS[kind].moves.keys() + ["call"]:
				n.how = w
				for s: String in ["wind", "strike", "after"]:
					for i in 30: n.set_state(s, i / 29.0); n.position.z += 0.1 if s == "strike" and w in ["roll", "charge", "leap"] else 0.0; _one(n, DT); steps += 1
					if not _sane(n): says.append("not sane in %s %s" % [w, s]); bad += 1
			us += Time.get_ticks_usec() - t0
			for b in [1, 2, 4, 8, 16, 32, 64, 127, 0]: n.mark(b); n.set_state("idle", 1.0); _one(n, DT)
			for r: String in Table.RULES: n.rule(r); _one(n, DT)
			for m: String in ["loot", "opened"]: if n.has_method(m): n.call(m, 0.7); _one(n, DT)
			n.hurt(Vector3(1, 0, 0)); _one(n, DT); n.hurt(Vector3.ZERO); _one(n, DT); n.set_state("nonsense", 0.5); _one(n, DT)
			n.die(); var q := 0
			while is_instance_valid(n) and not n.is_queued_for_deletion() and q < 1200: _one(n, DT); q += 1
			if q >= 1200: says.append("DOES NOT FREE ITSELF"); bad += 1
			await get_tree().process_frame; if is_instance_valid(n): says.append("still there"); bad += 1
			if id == 0: says.append("dies in %.1f s" % (q * DT))
		print("%-9s near %6d far %6d  %4d us a step  %s" % [kind, t[0] if t else 0, t[1] if t else 0, us / maxi(1, steps), ", ".join(says)])
	print("FAMILY bad ", bad); get_tree().quit()
