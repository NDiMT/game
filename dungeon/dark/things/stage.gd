extends Node3D
## Pictures of things and of magic in the drowned nave (tools):  tools/shot.sh dark/things/stage.tscn 1264x584 out=<png> set="urn@0,-2,20/keg@1,-2,0" at="x,y,z,yaw,pitch;..." cols=2
##   set   what stands there, joined with /: kind[:word:number ...]@x,z,turn. kinds of dark/things/props.gd, and: door, bars, sign:<lead>:<kind>:<pay>, relic:<slot>:<rare>, zone:<kind>:<r>, shot:<kind>, flash:<kind>:<size>, mark:<blood scorch water frost>:<r>, hollow, hound, executioner
##   t     seconds at which pictures are taken (one row of cameras for each); zones live `life` seconds (3), so k = t / life
##   nave=0 hides the nave   zoom=1   crop=x,y,w,h of the art picture   amb=2 more light everywhere
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Build := preload("res://dark/nave/build.gd")
const Props := preload("res://dark/things/props.gd")
var a := {}
var look: Look
var light: Light
var fx: Node
var play: Node                                                   # what spells ask for: play.view.light, play.fx, play.solid
var view: Node3D
var list: Array = []
var t := 0.0

func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	look = Look.new(); add_child(look); look.set_process(false); light = Light.new(); add_child(light); light.every = 1
	if a.get("nave", "1") == "1": var place := Build.new(); look.world.add_child(place); place.build(light)
	if a.has("amb"): light.ambient = light.ambient * float(a.amb)
	if a.has("moon"): light.moon = light.moon * float(a.moon)
	view = preload("res://dark/things/stage_view.gd").new(); view.light = light; look.world.add_child(view); seed(int(a.get("seed", "4")))
	if ResourceLoader.exists("res://dark/magic/fx.gd"): fx = load("res://dark/magic/fx.gd").new(); view.add_child(fx); view.fx = fx; view.play = view; view.view = view
	light.time = 2.0
	for s: String in str(a.get("set", "")).split("/", false): _put(s)
	_run()

func _put(s: String) -> void:
	var h := s.split("@"); var w := h[0].split(":"); var q: PackedStringArray = (h[1] if h.size() > 1 else "0,0,0").split(","); var x := float(q[0]); var z := float(q[1]); var y := (0.0 if z > Build.STEP else 0.51) + (float(q[3]) if q.size() > 3 else 0.0); var n: Node3D
	match w[0]:
		"door", "bars": n = load("res://dark/things/door.gd").leaf(int(w[1]) if w.size() > 1 else 0) if w[0] == "door" else load("res://dark/things/door.gd").bars()
		"sign": n = load("res://dark/things/signs.gd").make({"lead": w[1], "kind": w[2], "pay": w[3] if w.size() > 3 else "", "risk": int(w[4]) if w.size() > 4 else 0}, 1)
		"relic": n = load("res://dark/things/loot.gd").make({"slot": w[1], "rare": int(w[2])})
		"drop": n = load("res://dark/things/drop.gd").make(":".join(w.slice(1)))
		"zone": n = load("res://dark/magic/spells.gd").zone(w[1], float(w[2]))
		"shot": n = load("res://dark/magic/spells.gd").shot(w[1])
		"flash": n = null
		"mark": n = null; fx.mark(Vector3(x, y, z), float(w[2]), 9.0, w[1])
		"hollow": n = load("res://dark/hollow/hollow.gd").new()
		"hound", "executioner": n = load("res://dark/beasts/%s.gd" % w[0]).new()
		_: n = Props.make({"kind": w[0], "id": list.size() + 1})
	var at := Vector3(x, y, z); var yaw := deg_to_rad(float(q[2]) if q.size() > 2 else 0.0)
	if n:
		view.add_child(n); n.position = at; n.rotation.y = yaw
		if n.has_method("setup") and w[0] in ["hollow", "hound", "executioner"]: n.setup(3, 1.0) if w[0] == "hollow" else n.setup(3); n.set_process(false); for i in 40: n.set_state("walk" if w[0] == "hollow" else "idle", i / 30.0); n.step(1 / 30.0) if n.has_method("step") else n._process(1 / 30.0)
	list.append({"n": n, "w": w, "at": at, "yaw": yaw})
	if w[0] in ["hollow", "hound", "executioner"]: light.bodies = light.bodies + n.capsules()
	if n and w[0] == "shot" and w.size() > 2: n.position = at

func _run() -> void:
	var times: Array = []; for s: String in str(a.get("t", "0.5")).split(","): times.append(float(s))
	var cams: PackedStringArray = str(a.get("at", "0,1.62,1.5,0,-6")).split(";"); var all: Array[Image] = []; var life := float(a.get("life", "3")); var speed := float(a.get("speed", "9")); var dt := 1.0 / 30.0
	for goal: float in times:
		while t < goal - 0.001:
			var d := minf(dt, goal - t); var was := t; t += d
			for e: Dictionary in list:
				var n: Variant = e.n
				if e.w[0] == "flash" and was <= float(a.get("from", "0")) and t > float(a.get("from", "0")): load("res://dark/magic/spells.gd").flash(view, e.w[1], e.at, e.at + Basis(Vector3.UP, e.yaw) * Vector3(0, 0, -4), float(e.w[2]) if e.w.size() > 2 else 1.0)
				if n == null or not is_instance_valid(n): continue
				if e.w[0] == "zone":
					if e.w[1] == "ring": n.reach(minf(float(e.w[2]), 1.4 + 6.0 * t))
					n.age(clampf(t / life, 0, 1)); if t >= life: n.gone(); e.n = null
				if e.w[0] == "shot" and t < life: n.position = e.at + Basis(Vector3.UP, e.yaw) * Vector3(0, 0, -speed * t)
				if e.w[0] == "shot" and t >= life: n.gone(true); e.n = null
				if a.has("act") and e.w[0] == str(a.act).split(":")[0]: n.act(str(a.act).split(":")[1], float(str(a.act).split(":")[2]))
				if a.has("smash") and was < float(a.smash) and t >= float(a.smash) and n.has_method("smash"): n.smash(); e.n = null
			for q in view.find_children("*", "Node", true, false): if q.has_method("step") and q.is_processing(): q.set_process(false); q.set_meta("st", true)
			for q in view.find_children("*", "Node", true, false): if q.has_meta("st") and not q.is_queued_for_deletion(): q.step(d)
			light.tick(d, look.cam.position)
			if int(t / dt) % 6 == 0: await get_tree().process_frame
		for c: String in cams:
			var p := c.split(","); look.cam.position = Vector3(float(p[0]), float(p[1]), float(p[2])); look.cam.rotation = Vector3(deg_to_rad(float(p[4]) if p.size() > 4 else 0.0), deg_to_rad(float(p[3]) if p.size() > 3 else 0.0), 0)
			look._process(0.0); light.tick(0.0, look.cam.position)
			for i in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := look.picture(); im.convert(Image.FORMAT_RGB8)
			if a.has("crop"): var k: PackedStringArray = str(a.crop).split(","); im = im.get_region(Rect2i(int(k[0]), int(k[1]), int(k[2]), int(k[3])))
			all.append(im); if a.has("info"): print("t %.2f draws %d triangles %d" % [t, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	var z := int(a.get("zoom", "2")); var cols := mini(int(a.get("cols", str(cams.size()))), all.size()); var w := all[0].get_width() + 3; var h := all[0].get_height() + 3
	var sheet := Image.create_empty(w * cols - 3, h * ceili(float(all.size()) / cols) - 3, false, Image.FORMAT_RGB8)
	for i in all.size(): sheet.blit_rect(all[i], Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	sheet.resize(sheet.get_width() * z, sheet.get_height() * z, Image.INTERPOLATE_NEAREST); sheet.save_png(a.out); get_tree().quit()
