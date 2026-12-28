extends Node
## crop=<w>: only the middle of each picture (a window narrower than 1.2 : 1 is seen wider by dark/look.gd).
## A photographer's room for the King and what belongs to him (dark/beasts/stage.gd with more room). dark/king/stage.sh out=/x.png set="king:idle:0:0,king:wind.bite:.9:0:d6" cols=3 zoom=2 dist=7.5 high=1.6 at=2 fov=44
##   each: who : state[.how] : k (seconds for idle, walk, sleep, die, open) : turn : more, joined with + (shape = black against light, d<metres>, h<camera height>, y<height looked at>, x<aside>, z<forward>, throne, eye = as a hero with the sword sees him at d, rage<0..1>, struck, bare = no light of his own)
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
var args := {}
var look: CanvasLayer
var light: Node
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.substr(0, i)] = a.substr(i + 1)
	var set_ := str(args.get("set", "king:idle:0:0")).split(","); var zoom := int(args.get("zoom", "2")); var cols := mini(int(args.get("cols", "3")), set_.size()); var rows := ceili(float(set_.size()) / cols)
	look = Look.new(); add_child(look); look.gain = float(args.get("gain", "1.25"))
	for k in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
	var floor_ := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(40, 40); floor_.mesh = pl; var fm := ShaderMaterial.new(); fm.shader = load("res://dark/beasts/ground.gdshader"); floor_.material_override = fm; look.world.add_child(floor_)
	light = Light.new(); look.world.add_child(light); light.moon_at = Vector3(0, 2, 0); light.moon_wide = 9.0; light.moon_dir = Vector3(-0.42, -0.62, 0.66).normalized(); light.every = 1; light.solid([Transform3D(Basis.from_scale(Vector3(40, 0.1, 40)), Vector3(0, -0.06, 0))])
	light.moon *= float(args.get("moon", "1.1")); light.lamp(Vector3(-4.2, 3.6, 4.0), Color(1.0, 0.50, 0.19), float(args.get("key", "30")), 16.0, true, 0.0); light.lamp(Vector3(4.6, 4.4, -2.8), Color(0.34, 0.55, 1.0), float(args.get("rim", "20")), 14.0, false, 0.0)
	var full: int = look.art.x; var w := mini(full, int(args.get("crop", str(full)))); var h: int = look.art.y; var sheet := Image.create_empty(cols * w, rows * h, false, Image.FORMAT_RGBA8); var steady := {}
	for i in set_.size():
		var p := set_[i].split(":"); var more := p[4].split("+") if p.size() > 4 else PackedStringArray(); var dist := float(args.get("dist", "8")); var high := float(args.get("high", "1.7")); var at := float(args.get("at", "2.1")); var fwd := 0.0; var side := 0.0; var fov := float(args.get("fov", "40")); var with := false; var rage := 0.0; var hands: Node3D
		for m in more:
			if m == "throne": with = true
			elif m == "eye": high = 1.56; at = -1.0; fov = 56.0; hands = load("res://dark/arms/hands.gd").new()
			elif m.begins_with("rage"): rage = float(m.substr(4))
			elif m.begins_with("fov"): fov = float(m.substr(3))
			elif m in ["shape", "struck", "bare"]: pass
			elif m.begins_with("d"): dist = float(m.substr(1))
			elif m.begins_with("h"): high = float(m.substr(1))
			elif m.begins_with("y"): at = float(m.substr(1))
			elif m.begins_with("z"): fwd = float(m.substr(1))
			elif m.begins_with("x"): side = float(m.substr(1))
		var b: Node3D = load("res://dark/king/%s.gd" % p[0]).new(); b.set_process(false); look.world.add_child(b); b.setup(3); b.rotation.y = deg_to_rad(float(p[3])); b.position = b.basis * Vector3(0, 0, fwd)
		var th: Node3D = null
		if with: th = load("res://dark/king/throne.gd").new(); look.world.add_child(th); th.setup(1); th.transform = b.transform
		var shape := "shape" in more; for n in [b, b.get("crown"), th]: if n != null and n.get("mat") != null: n.mat.set_shader_parameter("shape", 1.0 if shape else 0.0)
		floor_.visible = not shape; look.out.set_shader_parameter("bloom", 0.0 if shape else 1.0); look.fov = fov; look.cam.fov = fov
		look.cam.environment.background_color = Color(0.62, 0.66, 0.70) if shape else Color(0.0, 0.0, 0.0); for c in look.cam.get_children(): c.visible = false
		look.cam.position = Vector3(side, high, dist); look.cam.look_at(Vector3(side, at if at > -1.0 else 1.72, 0))
		if hands: look.cam.add_child(hands); hands.setup("knight"); for n in 40: hands.move(0.0, 0.0, Vector2.ZERO, 0.0, 0.033)
		if "rage" in b: b.rage = rage
		var st := p[1].split("."); var k := float(p[2]); var dt := 1.0 / 60.0; if st.size() > 1: b.how = st[1]
		var first: String = "idle" if st[0] in ["wind", "strike", "after", "die", "open", "walk", "stun"] else "sleep" if st[0] == "rise" else st[0]; var tm: Array = b.TIMES.get(b.how, [1.0, 0.3, 0.5]) if "TIMES" in b else [1.4, 0.2, 0.5]
		if first == "idle" and "_sits" in b: b._sits = 0.0
		for n in 90: b.set_state(first, n * dt); b.step(dt)
		if st[0] in ["strike", "after"]: _run(b, "wind", 1.0, tm[0])
		if st[0] == "after": _run(b, "strike", 1.0, tm[1])
		if st[0] in ["wind", "strike", "after"]: _run(b, st[0], k, tm[["wind", "strike", "after"].find(st[0])] * k)
		elif st[0] == "rise": _run(b, "rise", k, 5.0 * k)
		elif st[0] == "die":
			b.die(); for n in int(k * 60.0): b.step(dt); for c in look.world.get_children(): if c.has_method("drop") or c.has_method("roll"): c.step(dt)
		elif st[0] == "open": for n in int(k * 60.0): b.set_state("stun", n * dt); b.opened(0.3); b.step(dt)
		else: for n in int(k * 60.0): b.set_state(st[0], n * dt); b.step(dt)
		if "struck" in more: b.hurt(); b.step(0.02)
		light.bodies = b.capsules(); var own := []
		if b.has_method("glows") and not "bare" in more: for g: Array in b.glows(): own.append(light.lamp(g[0], g[1], g[2], g[3], false, 0.0))
		if th: for g: Array in th.glows(): own.append(light.lamp(g[0], g[1], g[2], g[3], false, 0.0))
		for q in 4: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
		for g in own: light.remove(g)
		if args.has("count"): print(set_[i], " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		var img: Image = look.picture(); img.convert(Image.FORMAT_RGBA8); sheet.blit_rect(img, Rect2i((full - w) / 2, 0, w, h), Vector2i(i % cols * w, i / cols * h))
		if th: th.free()
		if hands: hands.free()
		if is_instance_valid(b): b.free()
		for c in look.world.get_children(): if c.has_method("drop") or c.has_method("roll"): c.free()
	sheet.resize(sheet.get_width() * zoom, sheet.get_height() * zoom, Image.INTERPOLATE_NEAREST); sheet.save_png(str(args.get("out", "/tmp/king.png"))); get_tree().quit()
func _run(b: Node3D, s: String, to: float, secs: float) -> void:
	var n := maxi(1, roundi(secs * 60.0)); for i in n: b.set_state(s, to * float(i + 1) / n); b.step(1.0 / 60.0)
