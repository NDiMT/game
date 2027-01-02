extends Node
## The photographer's room of stage.gd for figures that carry a lamp, have several moves and get somewhere. dark/beasts/giants_stage.sh out=/x.png set="saint:idle:1:30,saint:wind:.8:30:how=sweep,penitent:strike:.5:80:how=roll" cols=3 zoom=3 dist=4.6
##   each: who : state : k (or seconds) : turn in degrees : more, joined with + (shape, d<metres>, h<camera height>, y<height looked at>, x<aside>, how=<move>, go=<metres a second while it lasts, or through the blow>, mark=<bits>, rule=<name>, struck, far)
##   nave=1: in the drowned nave instead of the empty room; at=x,z place there, eye=x,y,z,yaw,pitch
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
var args := {}
var look: CanvasLayer
var light: Node
var _lamp := 0
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var i := a.find("="); if i > 0: args[a.substr(0, i)] = a.substr(i + 1)
	var set_ := str(args.get("set", "saint:idle:0:30")).split(","); var zoom := int(args.get("zoom", "3")); var cols := mini(int(args.get("cols", "3")), set_.size()); var rows := ceili(float(set_.size()) / cols); var nave := args.has("nave")
	look = Look.new(); add_child(look); look.fov = float(args.get("fov", "56" if nave else "40")); look.gain = float(args.get("gain", "1.0" if nave else "1.25"))
	var floor_ := MeshInstance3D.new(); light = Light.new(); look.world.add_child(light); light.every = 1; var c := PackedFloat64Array()
	if nave:
		var place: Node3D = load("res://dark/nave/build.gd").new(); look.world.add_child(place); place.build(light); c = str(args.get("eye", "0.1,1.62,2.3,1.5,0")).split_floats(",")
	else:
		for k in ["fog", "mist", "dense"]: look.air.set_shader_parameter(k, 0.0)
		var pl := PlaneMesh.new(); pl.size = Vector2(40, 40); floor_.mesh = pl; var fm := ShaderMaterial.new(); fm.shader = load("res://dark/beasts/ground.gdshader"); floor_.material_override = fm; look.world.add_child(floor_)
		light.moon_at = Vector3(0, 1.5, 0); light.moon_wide = 6.0; light.moon_dir = Vector3(-0.42, -0.62, 0.66).normalized(); light.solid([Transform3D(Basis.from_scale(Vector3(40, 0.1, 40)), Vector3(0, -0.06, 0))])
		light.moon *= float(args.get("moon", "1.1")); light.lamp(Vector3(-2.6, 2.5, 2.1), Color(1.0, 0.50, 0.19), float(args.get("key", "13")), 11.0, true, 0.0); light.lamp(Vector3(2.7, 2.4, -2.0), Color(0.34, 0.55, 1.0), float(args.get("rim", "9")), 9.0, false, 0.0)
	var w: int = look.art.x; var h: int = look.art.y; var sheet := Image.create_empty(cols * w, rows * h, false, Image.FORMAT_RGBA8); var where := str(args.get("at", "0,0")).split_floats(",")
	for i in set_.size():
		var p := set_[i].split(":"); var more := p[4].split("+") if p.size() > 4 else PackedStringArray(); var dist := float(args.get("dist", "4.6")); var high := float(args.get("high", "1.45")); var at := float(args.get("aim", "1.2")); var side := 0.0; var how := ""; var go := 0.0; var bits := 0; var rule := ""
		for m in more:
			if m.begins_with("how="): how = m.substr(4)
			elif m.begins_with("go="): go = float(m.substr(3))
			elif m.begins_with("mark="): bits = int(m.substr(5))
			elif m.begins_with("rule="): rule = m.substr(5)
			elif m in ["shape", "struck", "far"]: pass
			elif m.begins_with("d"): dist = float(m.substr(1))
			elif m.begins_with("h"): high = float(m.substr(1))
			elif m.begins_with("y"): at = float(m.substr(1))
			elif m.begins_with("x"): side = float(m.substr(1))
		var b: Node3D = load("res://dark/beasts/%s.gd" % p[0]).new(); b.set_process(false); look.world.add_child(b); b.setup(3); b.rotation.y = deg_to_rad(float(p[3])); b.how = how; b.mark(bits); b.rule(rule)
		var shape := "shape" in more; b.mat.set_shader_parameter("shape", 1.0 if shape else 0.0); floor_.visible = not shape and not nave; look.out.set_shader_parameter("bloom", 0.0 if shape else 1.0)
		if not nave: look.cam.environment.background_color = Color(0.62, 0.66, 0.70) if shape else Color(0.0, 0.0, 0.0); for q in look.cam.get_children(): q.visible = false
		var ahead := b.basis * Vector3(0, 0, 1); var end := Vector3(where[0], 0, where[1]) if nave else Vector3.ZERO; var k := float(p[2]); var dt := 1.0 / 60.0; var beat: Array = b.beats(how) if b.has_method("beats") else b.beat
		if nave: look.cam.position = Vector3(c[0], c[1], c[2]); look.cam.rotation_degrees = Vector3(c[4], c[3], 0)
		else: look.cam.position = Vector3(side, high, dist); look.cam.look_at(Vector3(side, at, 0))
		var secs := k * float(beat[0 if p[1] == "wind" else 1]) if p[1] in ["wind", "strike"] else k * 1.0 if p[1] in ["after", "rise", "stun", "open", "die"] else k
		b.position = end - ahead * go * secs
		for n in 60: b.set_state("idle" if p[1] != "sleep" else "sleep", 0.0); b.step(dt)
		if p[1] in ["strike", "after"]: _run(b, "wind", 1.0, beat[0], Vector3.ZERO)
		if p[1] == "after": _run(b, "strike", 1.0, beat[1], Vector3.ZERO)
		if p[1] == "die": b.die(); for n in int(k * float(b.last) * 60.0): b.step(dt)
		elif p[1] in ["wind", "strike", "after", "rise", "stun", "open"]: _run(b, p[1], k, secs, ahead * go)
		else: for n in int(k * 60.0): b.set_state(p[1], n * dt); b.position += ahead * go * dt; b.step(dt)
		if "struck" in more: b.hurt(); b.step(0.02)
		if "far" in more: b._near.visible = false; b._far.visible = true
		light.bodies = b.capsules(); look.cam.keep_aspect = Camera3D.KEEP_HEIGHT; look.set_process(false); look.cam.fov = look.fov
		if b.lamp_power > 0.0 and not shape: _lamp = light.lamp(b.lamp_at(), b.lamp_color, b.lamp_power, b.lamp_reach, false, 0.0)
		for q in 4: light.tick(0.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
		if args.has("info"): print(p, " triangles ", b._near.mesh.get_faces().size() / 3, " ", b._far.mesh.get_faces().size() / 3)
		light.remove(_lamp); var img: Image = look.picture(); img.convert(Image.FORMAT_RGBA8); sheet.blit_rect(img, Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h)); b.free()
	sheet.resize(sheet.get_width() * zoom, sheet.get_height() * zoom, Image.INTERPOLATE_NEAREST); sheet.save_png(str(args.get("out", "/tmp/giants.png"))); get_tree().quit()
func _run(b: Node3D, s: String, to: float, secs: float, v: Vector3) -> void:
	var n := maxi(1, roundi(secs * 60.0))
	for i in n:
		b.set_state("stun" if s == "open" else s, to * float(i + 1) / n)
		if s == "open": b.opened(to * float(i + 1) / n)
		b.position += v / 60.0; b.step(1.0 / 60.0)
