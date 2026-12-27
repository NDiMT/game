extends Node
## (armour: +a;<helm>;<chest>;<hands>;<feet> each <set>.<rare>[.<seed>] or -; +s;<set>;<rare> the whole set; for hands- too; cell piece-<slot>:<set>:<rare>:<turn> a thing alone)
## A table for looking at friends, hands and weapons in the dark look: dark/heroes/shot.sh out=/x.png set="hero-knight:swing:0.13:30,hands-mage:bolt:0.1::w;wand;fire;2,arm-mace::0:90:frost;2,skull-mage::0:20" cols=4 zoom=2 size=320x360
##   one cell = what : deed or run or draw or block : seconds : turn in degrees : more, joined with + (black = a shape against light, d<metres>, y<height looked at>, h<height of the eye>, x<aside>, w;fam;elem;grade a weapon, carry, floor)
##   place=nave: the four in the drowned nave, one picture: who=knight:walk:0.4:x:z:yaw[:w;fam;elem;grade],.. at=x,y,z,yaw,pitch hands=mage[:deed:seconds]
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const DT := 1.0 / 60.0
var args := {}
var look: CanvasLayer
var light: Node
var floor_: MeshInstance3D
var _lamps := []
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.left(i)] = a.substr(i + 1)
	seed(5); look = Look.new(); add_child(look); look.gain = float(args.get("gain", "1.15")); for k in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
	if args.has("place"): _nave(); return
	floor_ = MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(24, 24); floor_.mesh = pl; var fm := ShaderMaterial.new(); fm.shader = load("res://dark/beasts/ground.gdshader"); floor_.material_override = fm; look.world.add_child(floor_)
	look.set_process(false); look.out.set_shader_parameter("gain", look.gain); light = Light.new(); look.world.add_child(light); light.moon_at = Vector3(0, 1.0, 0); light.moon_wide = 5.0; light.moon_dir = Vector3(0.42, -0.62, 0.66).normalized(); light.every = 1; light.moon *= float(args.get("moon", "0.8"))
	var sets := str(args.get("set", "hero-knight:rest:1:25")).split(","); var cols := mini(int(args.get("cols", "4")), sets.size()); var zoom := int(args.get("zoom", "1")); var pics: Array[Image] = []
	for s in sets: pics.append(await _cell(s.split(":")))
	var w := pics[0].get_width(); var h := pics[0].get_height(); var out := Image.create_empty(cols * w, ceili(float(pics.size()) / cols) * h, false, Image.FORMAT_RGB8)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGB8); out.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	if args.has("crop"): var c := str(args.crop).split_floats(","); out = out.get_region(Rect2i(int(c[0]), int(c[1]), int(c[2]), int(c[3])))
	if zoom > 1: out.resize(out.get_width() * zoom, out.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	out.save_png(str(args.get("out", "/tmp/x.png"))); get_tree().quit()
func lamp(p: Vector3, c: Color, s: float, r: float, sh := false) -> void: _lamps.append(light.lamp(p, c, s, r, sh, 0.0, false))
func _cell(c: PackedStringArray) -> Image:
	while c.size() < 5: c.append("")
	var what := c[0]; var deed := c[1]; var at := float(c[2]); var turn := deg_to_rad(float(c[3])); var more := c[4].split("+", false); var kind := what.get_slice("-", 1); var hands := what.begins_with("hands"); var black := "black" in more
	var worn := {}
	for m in more:
		var q := m.split(";")
		if q[0] == "s": for sl in ["helm", "chest", "hands", "feet"]: worn[sl] = "a:%s:%s:%s:%s" % [sl, q[1], q[2], q[3] if q.size() > 3 else "0"]
		elif q[0] == "a": for i in 4: if q[i + 1] != "-": var u := q[i + 1].split("."); var sl: String = ["helm", "chest", "hands", "feet"][i]; worn[sl] = "a:%s:%s:%s:%s" % [sl, u[0], u[1], u[2] if u.size() > 2 else "0"]
	var dist := 3.6; var y := 0.92; var high := 1.25; var x := 0.0; var weapon := ""; var notch := 0.0
	for m in more:
		if m.begins_with("w;"): weapon = m.replace(";", ":")
		elif m.begins_with("d"): dist = float(m.substr(1))
		elif m.begins_with("y"): y = float(m.substr(1))
		elif m.begins_with("h"): high = float(m.substr(1))
		elif m.begins_with("x"): x = float(m.substr(1))
		elif m.begins_with("g"): notch = float(m.substr(1)) / 5.0        # so many notches on the shield
	for l in _lamps: light.remove(l)
	_lamps.clear(); look.fov = 60.0 if hands else float(args.get("fov", "38")); look.cam.environment.background_color = Color(0.62, 0.66, 0.70) if black else Color(0, 0, 0); look.out.set_shader_parameter("bloom", 0.0 if black or args.has("flat") else 1.0); floor_.visible = not black and not hands and not what.begins_with("arm")
	for q in look.cam.get_children(): q.visible = false
	var n: Node3D; var bg := Color(str(args.get("bg", "0b0e14")))
	if hands:
		look.cam.position = Vector3(0, 1.6, 0); look.cam.rotation = Vector3.ZERO; light.moon_dir = Vector3(0.5, -0.6, 0.55).normalized(); lamp(Vector3(-1.5, 2.45, 0.15), Color(1.0, 0.52, 0.2), float(args.get("lamp", "5")), 9.0); lamp(Vector3(2.2, 2.1, -1.7), Color(1.0, 0.42, 0.14), 9.0, 8.0); look.cam.environment.background_color = bg
		n = load("res://dark/hands/hands.gd").new(); look.cam.add_child(n); n.setup(kind); if worn: n.wear(worn, true)
		if weapon != "": n.arm(weapon); n.settle()
		for i in 50: n.move(0.0, 0.0, Vector2.ZERO, 0.0, DT)
		if deed.ends_with("+"): deed = deed.left(-1); for i in 50: n.feed = minf(1.0, i * DT / 0.5); n.move(0.0, 0.0, Vector2.ZERO, 0.0, DT)
		if deed != "" and deed != "rest" and deed != "run": n.act(deed)
		for i in roundi(at / DT): n.move(5.0 if deed == "run" else 0.0, i * DT * 9.0, Vector2.ZERO, 0.0, DT)
	else:
		light.moon_dir = Vector3(0.42, -0.62, 0.66).normalized(); lamp(Vector3(-2.3, 2.3, 2.0), Color(1.0, 0.52, 0.20), float(args.get("key", "9")), 11.0, true); lamp(Vector3(2.4, 2.4, -1.9), Color(0.36, 0.56, 1.0), float(args.get("rim", "10")), 9.0); lamp(Vector3(1.6, 1.4, 2.6), Color(0.55, 0.62, 0.8), float(args.get("fill", "1.6")), 9.0)
		if what.begins_with("arm"):
			n = load("res://dark/hands/arm.gd").new(); look.world.add_child(n); var p := weapon if weapon != "" else "w:%s:-:0" % kind; n.setup(p if kind != "shield" else "shield:%s" % (p.get_slice(":", 3) if p.count(":") > 2 else "0"), 0, args.has("near")); n.calm = false; n.rotation = Vector3(deg_to_rad(float(args.get("tilt", "0"))), turn, deg_to_rad(float(args.get("roll", "0")))); n.position.y = 1.0
			if deed == "draw": n.draw = 1.0
			if deed == "shut": n.open = 0.0
			if deed == "empty": n.loaded = false; n.cock = 0.0
			for i in 60 + roundi(at / DT): n.pose(DT)
			look.cam.environment.background_color = bg if not black else Color(0.62, 0.66, 0.70)
		elif what.begins_with("piece"): n = load("res://dark/heroes/armour.gd").piece("a:%s:%s:%s:%s" % [kind, deed, c[2], "0"]); look.world.add_child(n); floor_.visible = false; n.position.y = 1.0; n.rotation.y = turn; look.cam.environment.background_color = bg
		elif what.begins_with("skull"): n = load("res://dark/heroes/skull.gd").new(); look.world.add_child(n); n.setup(0, kind); n.rotation.y = turn; _bites(n, deed)
		else:
			n = load("res://dark/heroes/hero.gd").new(); look.world.add_child(n); n.setup(0, kind); n.set_process(false); n._t = float(args.get("t", "2")); if worn: n.wear(worn, true)
			if weapon != "": n.arm(weapon)
			n.gauge(notch); n.rotation.y = turn; if "carry" in more: n.carry(true); var sk: Node3D = load("res://dark/heroes/skull.gd").new(); n.anchors.arm.add_child(sk); sk.setup(1, "ranger"); sk.position.y = -0.12
			for i in 90: n.pose(0.0, 0.0, 0.0, DT)
			var sp := 5.0 if deed == "run" else 2.0 if deed == "walk" else 0.0
			if deed == "block": n.act("shieldup")
			elif deed == "draw": for i in roundi(at / DT): n.gauge(minf(1.0, i * DT / 0.45)); n.pose(0.0, 0.0, 0.0, DT)
			if deed != "" and not deed in ["rest", "run", "walk", "block", "draw", "die"]: n.act(deed)
			if deed != "draw": for i in roundi(at / DT): n.pose(sp, float(args.get("side", "0")), float(args.get("look", "0")), DT)
			if deed == "die": var rm: Node3D = n.leave(); n._fresh = 0; n.visible = false; rm.set_process(false); for i in roundi(at / DT): rm.step(DT)
			if black: n.mat.set_shader_parameter("show", 5); for a: Node3D in [n.weapon, n.shield]: if a: a.mat.set_shader_parameter("show", 5); a._glow.visible = false
			if args.has("show"): n.mat.set_shader_parameter("show", int(args.show))
			light.bodies = n.capsules() if n.visible else []
			if args.has("dbg"): print(n.rig._out.slice(0,12), n.rig.mesh.get_aabb(), n._mesh.visible, n.visible, n.weapon.rig._out.slice(0,3), n._cur)
		look.cam.position = Vector3(x, high, dist); look.cam.look_at(Vector3(x, y, 0))
	look.cam.fov = look.fov
	for q in 4: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
	if args.has("info"): print(what, " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	var img: Image = look.picture(); for g in look.world.get_children(): if g != floor_ and g != light and g != look.cam and g is Node3D and (g == n or g.has_method("take")): g.free()
	if hands and is_instance_valid(n): n.free()
	return img
func _bites(n: Node3D, deed: String) -> void: if deed == "bite": n.bite(); n._process(0.14)

func _nave() -> void:
	look.set_process(false); look.fov = 60.0; look.cam.fov = float(args.get("fov", "60")); light = Light.new(); add_child(light); var pl: Node3D = load("res://dark/nave/build.gd").new(); look.world.add_child(pl); pl.build(light); light.every = 1
	look.out.set_shader_parameter("gain", look.gain); var bodies := []; for k: String in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, look.air.get_shader_parameter(k))
	var at := str(args.get("at", "0.1,1.56,2.6,0,-3")).split_floats(","); look.cam.position = Vector3(at[0], at[1], at[2]); look.cam.rotation_degrees = Vector3(at[4], at[3], 0)
	for w in str(args.get("who", "knight:rest:0:-1.6:-1.4:0")).split(",", false):
		var c := w.split(":"); var n: Node3D = load("res://dark/heroes/hero.gd").new(); look.world.add_child(n); n.setup(0, c[0]); n.set_process(false); n._t = float(c[3]) * 3.0
		if c.size() > 6: n.arm(c[6].replace(";", ":"))
		n.position = Vector3(float(c[3]), 0, float(c[4])); n.rotation_degrees.y = float(c[5]); var sp := 5.0 if c[1] == "run" else 2.0 if c[1] == "walk" else 0.0
		for i in 90: n.pose(0.0, 0.0, 0.0, DT)
		if c[1] == "block": n.act("shieldup")
		elif c[1] in ["pierce", "draw"]: n.gauge(1.0)
		elif not c[1] in ["rest", "walk", "run"]: n.act(c[1])
		for i in roundi(float(c[2]) / DT): n.pose(sp, 0.0, 0.0, DT)
		bodies.append_array(n.capsules())
	light.bodies = bodies
	if args.has("hands"):
		var c := str(args.hands).split(":"); var n: Node3D = load("res://dark/hands/hands.gd").new(); look.cam.add_child(n); n.setup(c[0]); n.settle()
		if c.size() > 1: n.act(c[1])
		if c.size() > 2: for i in roundi(float(c[2]) / DT): n.move(0.0, 0.0, Vector2.ZERO, 0.0, DT)
	for q in 5: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
	var img: Image = look.picture(); var zoom := int(args.get("zoom", "1")); img.convert(Image.FORMAT_RGB8)
	if zoom > 1: img.resize(img.get_width() * zoom, img.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	img.save_png(str(args.get("out", "/tmp/x.png"))); print("draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()
