extends Node
## The photographer's room of stage.gd with what the horde needs: how-<name>, loot (0..1), mark-<bits>, rule-<name>, f<metres over the floor>, lone (a lamp behind). dark/beasts/horde_stage.sh out=/x.png set="hound:idle:0:40,hound:wind:1:20:shape" size=240x200 cols=3 zoom=3 dist=4 high=1.2 at=0.8
##   each: who : state : k (or seconds) : turn in degrees : more, joined with + (shape = black against light, d<metres>, h<camera height>, y<height looked at>, z<forward>, x<aside>, mute = no breath, struck = just hit)
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
var args := {}
var look: CanvasLayer
var light: Node
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.substr(0, i)] = a.substr(i + 1)
	var set_ := str(args.get("set", "bloat:idle:0:30")).split(","); var zoom := int(args.get("zoom", "3")); var cols := mini(int(args.get("cols", "3")), set_.size()); var rows := ceili(float(set_.size()) / cols)
	look = Look.new(); add_child(look); look.fov = float(args.get("fov", "40")); look.gain = float(args.get("gain", "1.25")); look.out.set_shader_parameter("ramp", float(args.get("ramp", "1")))
	for k in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
	var floor_ := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(24, 24); floor_.mesh = pl; var fm := ShaderMaterial.new(); fm.shader = load("res://dark/beasts/ground.gdshader"); floor_.material_override = fm; look.world.add_child(floor_)
	light = Light.new(); look.world.add_child(light); light.moon_at = Vector3(0, 1.5, 0); light.moon_wide = 6.0; light.moon_dir = Vector3(-0.42, -0.62, 0.66).normalized(); light.every = 1; light.solid([Transform3D(Basis.from_scale(Vector3(24, 0.1, 24)), Vector3(0, -0.06, 0))])
	light.moon *= float(args.get("moon", "1.1")); light.lamp(Vector3(-2.6, 2.5, 2.1), Color(1.0, 0.50, 0.19), float(args.get("key", "13")), 11.0, true, 0.0); light.lamp(Vector3(2.7, 2.4, -2.0), Color(0.34, 0.55, 1.0), float(args.get("rim", "9")), 9.0, false, 0.0)
	var w: int = look.art.x; var h: int = look.art.y; var sheet := Image.create_empty(cols * w, rows * h, false, Image.FORMAT_RGBA8)
	for i in set_.size():
		var p := set_[i].split(":"); var more := p[4].split("+") if p.size() > 4 else PackedStringArray(); var dist := float(args.get("dist", "4")); var high := float(args.get("high", "1.35")); var at := float(args.get("at", "0.8")); var fwd := 0.0; var side := 0.0
		for m in more:
			if m.begins_with("d"): dist = float(m.substr(1))
			elif m.begins_with("h"): high = float(m.substr(1))
			elif m.begins_with("y"): at = float(m.substr(1))
			elif m.begins_with("z"): fwd = float(m.substr(1))
			elif m.begins_with("x"): side = float(m.substr(1))
		var b: Node3D = load("res://dark/beasts/%s.gd" % p[0]).new(); b.set_process(false); look.world.add_child(b); b.setup(int(args.get("id", "3"))); b.rotation.y = deg_to_rad(float(p[3])); b.position = b.basis * Vector3(0, 0, -fwd)
		var shape := "shape" in more; b.mat.set_shader_parameter("shape", 1.0 if shape else 0.0); floor_.visible = not shape; look.out.set_shader_parameter("bloom", 0.0 if shape else 1.0)
		if args.has("density"): b.mat.set_shader_parameter("dark_density", float(args.density))
		look.cam.environment.background_color = Color(0.62, 0.66, 0.70) if shape else Color(0.0, 0.0, 0.0); for c in look.cam.get_children(): c.visible = false
		look.cam.position = Vector3(side, high, dist); look.cam.look_at(Vector3(side, at, 0))
		if ("mute" in more or "shape" in more) and "_breath" in b: b._breath.visible = false
		for m in more:
			if m.begins_with("how-"): b.how = m.substr(4)
			elif m.begins_with("loot"): b.loot(float(m.substr(4)) if m.length() > 4 else 1.0)
			elif m.begins_with("mark-"): b.mark(int(m.substr(5)))
			elif m.begins_with("rule-"): b.rule(m.substr(5))
			elif m.begins_with("f"): b.fly = float(m.substr(1)); b.position.y = b.fly
		var k := float(p[2]); var dt := 1.0 / 60.0
		for n in 50: b.set_state("idle" if p[1] in ["wind", "strike"] else p[1], 0.0); b.step(dt)
		if p[1] == "strike": _run(b, "wind", 0.0, 1.0, b.beat[0])
		if p[1] in ["wind", "strike"]: _run(b, p[1], 0.0, k, b.beat[0 if p[1] == "wind" else 1] * k)
		elif p[1] == "die": b.die(); for n in int(k * 60.0): b.step(dt)
		else: for n in int(k * 60.0): b.set_state(p[1], n * dt); b.step(dt)
		if "struck" in more: b.hurt(); b.step(0.02)
		light.bodies = b.capsules()
		for q in 4: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
		var img: Image = look.picture(); img.convert(Image.FORMAT_RGBA8); sheet.blit_rect(img, Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h)); b.free()
	sheet.resize(sheet.get_width() * zoom, sheet.get_height() * zoom, Image.INTERPOLATE_NEAREST); sheet.save_png(str(args.get("out", "/tmp/beasts.png"))); get_tree().quit()
func _run(b: Node3D, s: String, from: float, to: float, secs: float) -> void:
	var n := maxi(1, roundi(secs * 60.0)); for i in n: b.set_state(s, lerpf(from, to, float(i + 1) / n)); b.step(1.0 / 60.0)
