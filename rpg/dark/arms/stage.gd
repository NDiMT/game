extends Node
## A table for looking at hands and figures: godot dark/arms/stage.tscn -- out=/x.png set="hands:rest:0:0,hollow:idle:1:30,..." cols=2 zoom=1 size=640x295
## one cell = what : state : seconds (hands) or k (figures) : turn in degrees : distance
const Light := preload("res://dark/light.gd")
var args := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.left(i)] = a.substr(i + 1)
	await _run(); get_tree().quit()
func _run() -> void:
	var sets := str(args.get("set", "hands:rest:0.5")).split(","); var cols := int(args.get("cols", "2")); var zoom := int(args.get("zoom", "1")); var pics: Array[Image] = []
	for s in sets: pics.append(await _cell(s.split(":")))
	var rows := ceili(float(pics.size()) / cols); var w := pics[0].get_width(); var h := pics[0].get_height()
	var out := Image.create_empty(cols * w, rows * h, false, Image.FORMAT_RGB8)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGB8); out.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	if args.has("crop"): var c := str(args.crop).split_floats(","); out = out.get_region(Rect2i(int(c[0]), int(c[1]), int(c[2]), int(c[3])))
	if zoom > 1: out.resize(out.get_width() * zoom, out.get_height() * zoom, Image.INTERPOLATE_NEAREST)
	out.save_png(str(args.get("out", "/tmp/x.png")))
func _cell(c: PackedStringArray) -> Image:
	var z := str(args.get("size", "640x295")).split("x"); var what := c[0]; var state := c[1] if c.size() > 1 else "rest"; var at := float(c[2]) if c.size() > 2 else 0.0; var turn := deg_to_rad(float(c[3])) if c.size() > 3 else 0.0; var dist := float(c[4]) if c.size() > 4 else 3.0
	var v := SubViewport.new(); v.own_world_3d = true; v.size = Vector2i(int(z[0]), int(z[1])); v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.positional_shadow_atlas_size = 0; add_child(v)
	var black := state.ends_with("!"); var light := Light.new(); v.add_child(light); var cam := Camera3D.new(); cam.near = 0.03; cam.far = 50.0; cam.fov = float(args.get("fov", "60")); cam.keep_aspect = Camera3D.KEEP_HEIGHT; v.add_child(cam)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color("6d7f92") if black else Color(str(args.get("bg", "10131a"))); cam.environment = env
	cam.position = Vector3(0, 1.6, 0); var n: Node3D; var dt := 1.0 / 60.0
	if what == "hands":
		light.moon_dir = Vector3(0.5, -0.6, 0.55).normalized(); light.lamp(Vector3(-1.5, 2.45, 0.15), Color(1.0, 0.52, 0.2), float(args.get("lamp", "5")), 9.0); light.lamp(Vector3(2.2, 2.1, -1.7), Color(1.0, 0.42, 0.14), 9.0, 8.0)
		n = load("res://dark/arms/hands.gd").new(); cam.add_child(n); n.setup("knight"); for i in 40: n.move(0.0, 0.0, Vector2.ZERO, 0.0, dt)
		if state != "rest": n.act("shieldup" if state == "blockhit" else state)
		if state == "blockhit": for i in 30: n.move(0.0, 0.0, Vector2.ZERO, 0.0, dt)
		if state == "blockhit": n.act("block")
		for i in roundi(at / dt): n.move(float(args.get("speed", "0")), i * dt * 9.0, Vector2.ZERO, 0.0, dt)
	else:
		var big: float = clampf(dist / 3.0, 0.25, 1.0); var mid := Vector3(0, 1.6 if what.begins_with("mesh-") else 1.2, -dist)
		light.lamp(mid + Vector3(-1.9, 1.2, 1.5) * big, Color(1.0, 0.56, 0.24), float(args.get("lamp", "9")) * big * big, 9.0); light.lamp(mid + Vector3(1.6, 1.5, -1.3) * big, Color(0.45, 0.62, 1.0), 7.0 * big * big, 9.0)
		if args.has("flat"): light.lamp(mid + Vector3(0.5, 0.6, 2.0) * big, Color(0.9, 0.9, 0.9), 5.0 * big * big, 9.0)
		if what.begins_with("mesh-"):
			n = Node3D.new(); var m := MeshInstance3D.new(); m.mesh = load("res://dark/arms/mesh.gd").mesh(what.trim_prefix("mesh-")); var mt := ShaderMaterial.new(); mt.shader = load("res://dark/arms/body.gdshader"); mt.set_shader_parameter("dark_density", float(args.get("dens", "96"))); mt.set_shader_parameter("show", int(args.get("show", "0"))); if what.ends_with("sword"): mt.set_shader_parameter("engrave", 1)
			m.material_override = mt; n.add_child(m); v.add_child(n); n.position = Vector3(0, 1.6, -dist); n.rotation = Vector3(deg_to_rad(float(args.get("tilt", "0"))), turn, deg_to_rad(float(args.get("roll", "0"))))
		else:
			n = load("res://dark/hollow/%s.gd" % what).new(); v.add_child(n); n.step_ = dt; n.setup(int(args.get("id", "1")), 1.0); n.position = Vector3(0, 0, -dist); n.rotation.y = turn; cam.position.y = float(args.get("eye", "1.35")); cam.position.x = float(args.get("pan", "0"))
			if black: state = state.trim_suffix("!"); n.mat.set_shader_parameter("show", 5)
			for i in 60: n.set_state("idle", i * dt); await get_tree().process_frame if i % 30 == 0 else null
			var last := at; var steps := maxi(1, roundi(0.9 / dt))
			if state in ["idle", "walk"]: for i in roundi(at / dt) + 1: n.set_state(state, i * dt)
			elif state == "strike": for i in steps: n.set_state("wind", float(i) / steps)
			if state == "strike": for i in 18: n.set_state("strike", minf(last, i / 17.0))
			elif state == "die": n.die(); n.set_process(false); for i in roundi(at / dt): n._process(0.0)
			elif state not in ["idle", "walk"]: for i in steps + 1: n.set_state(state, last * i / steps)
			n.set_process(false)
	light.tick(0.0, cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
	var img := v.get_texture().get_image()
	if not args.has("raw") and int(args.get("show", "0")) == 0:
		var v2 := SubViewport.new(); v2.size = v.size; v2.disable_3d = true; v2.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v2); var r := ColorRect.new(); r.size = v.size; var m := ShaderMaterial.new(); m.shader = load("res://dark/screen.gdshader"); r.material = m; v2.add_child(r)
		m.set_shader_parameter("src", ImageTexture.create_from_image(img)); m.set_shader_parameter("ramp", 1.0); m.set_shader_parameter("lut", ImageTexture.create_from_image(Light.picture("res://dark/tex/ramp_nave.png.bin"))); m.set_shader_parameter("bloom", 0.0); m.set_shader_parameter("gain", float(args.get("gain", "1")))
		await get_tree().process_frame; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; img = v2.get_texture().get_image(); v2.queue_free()
	v.queue_free(); return img
