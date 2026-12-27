extends Node3D
## The drowned nave with the King in it: dark/nave/nave.gd, copied because that one does not know this folder. A picture (who= puts figures in: kind:state:k:x,z,turn joined with /, for example who=executioner:wind:0.7:0.4,-4,10):  out=<png> at=x,y,z,yaw,pitch time=<s> [ramp=0] [zoom=2] [raw=<png>] [film=<s> to=x,y,z,yaw,pitch frames_to=<folder>: 30 pictures a second at art size, on the way from at to to] [atlas=<png>] [frames=6]
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Build := preload("res://dark/nave/build.gd")
var a := {}
var look: Look
var light: Light
var place: Build

func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	var t0 := Time.get_ticks_msec()
	look = Look.new(); add_child(look); light = Light.new(); add_child(light); place = Build.new(); look.world.add_child(place); place.build(light)
	print("built in ms ", Time.get_ticks_msec() - t0, "  triangles ", place.tris, "  shadow boxes ", place.cast.size(), " + ", place.cast_moon.size())
	if a.has("ramp"): look.out.set_shader_parameter("ramp", float(a.ramp))
	view(a.get("at", "0.9,1.62,4.6,2,7"))
	for w: String in str(a.get("who", "")).split("/", false): _figure(w.split(":"))
	light.time = float(a.get("time", "2"))
	if a.has("amb"): light.ambient = light.ambient * float(a.amb)
	if a.has("moon"): light.moon = light.moon * float(a.moon)
	if a.has("noair"): look.air.render_priority = 0; look.cam.get_child(0).visible = false
	if a.has("gain"): look.gain = float(a.gain)
	if a.has("film"): _film()
	elif a.has("out"): _shoot()

func view(s: String) -> void:
	var q := s.split(","); look.cam.position = Vector3(float(q[0]), float(q[1]), float(q[2])); look.cam.rotation = Vector3(deg_to_rad(float(q[4]) if q.size() > 4 else 0.0), deg_to_rad(float(q[3]) if q.size() > 3 else 0.0), 0)

var _figs: Array = []
func _process(dt: float) -> void:
	if not a.has("film"): light.tick(dt if not a.has("out") else 0.0, look.cam.position)

## who=king:wind.bite:.9:0,-6,0[:more]   more, joined with +: throne, rage<0..1>, y<floor>
func _figure(w: PackedStringArray) -> void:
	var q := w[3].split(","); var b: Node3D = null; var more := w[4].split("+") if w.size() > 4 else PackedStringArray()
	for d: String in ["king", "beasts", "hollow"]: if b == null and FileAccess.file_exists("res://dark/%s/%s.gd" % [d, w[0]]): b = load("res://dark/%s/%s.gd" % [d, w[0]]).new()
	b.set_process(false); look.world.add_child(b); b.setup(3, 1.0)
	var x := float(q[0]); var z := float(q[1]); b.position = Vector3(x, 0.0 if z > Build.STEP else 0.51, z); b.rotation.y = deg_to_rad(float(q[2])); var k := float(w[2]); var st := w[1].split(".")
	for m in more:
		if m == "throne": var th: Node3D = load("res://dark/king/throne.gd").new(); look.world.add_child(th); th.setup(1); th.transform = b.transform; _lights(th)
		elif m.begins_with("rage"): b.rage = float(m.substr(4))
		elif m.begins_with("y"): b.position.y = float(m.substr(1))
	if st.size() > 1: b.how = st[1]
	if "_sits" in b and st[0] != "sleep": b._sits = 0.0
	var secs: float = (b.TIMES.get(b.how, [1.0, 0.3, 0.5]) if "TIMES" in b else [1.2, 0.3, 0.5])[["wind", "strike", "after"].find(st[0])] if st[0] in ["wind", "strike", "after"] else 5.0 if st[0] == "rise" else 0.0
	for n in 90: b.set_state("sleep" if st[0] == "rise" else "idle" if secs > 0.0 or st[0] == "die" else st[0], n / 60.0); b.step(1.0 / 60.0)
	if st[0] in ["strike", "after"]: for n in 66: b.set_state("wind", (n + 1) / 66.0); b.step(1.0 / 60.0)
	if secs > 0.0: var N := maxi(2, roundi(secs * k * 60.0)); for n in N: b.set_state(st[0], k * (n + 1) / N); b.step(1.0 / 60.0)
	else: for n in int(k * 60.0): b.set_state(st[0], n / 60.0); b.step(1.0 / 60.0)
	_figs.append([b, st[0]]); _lights(b)
	if b.has_method("capsules"): light.bodies = light.bodies + b.capsules()
func _lights(b: Node3D) -> void:
	if b.has_method("glows"): for g: Array in b.glows(): light.lamp(g[0], g[1], g[2], g[3], false, 1.0)

func _shoot() -> void:
	for i in int(a.get("frames", "6")): await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var z := int(a.get("zoom", "2")); var img := look.picture(); img.resize(img.get_width() * z, img.get_height() * z, Image.INTERPOLATE_NEAREST); img.save_png(a.out)
	if a.has("raw"): look._v3.get_texture().get_image().save_png(a.raw)
	if a.has("atlas"): light._view.get_texture().get_image().save_png(a.atlas)
	print("draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()

func _film() -> void:
	var p: PackedStringArray = str(a.get("at")).split(","); var q: PackedStringArray = str(a.get("to", a.at)).split(","); var n := roundi(float(a.film) * 30.0)
	for i in n:
		var k := smoothstep(0.0, 1.0, float(i) / n) if not a.has("even") else float(i) / n; var m := []
		for j in 5: m.append(str(lerpf(float(p[j]), float(q[j]), k)))
		view(",".join(m)); light.bodies = []
		for b: Array in _figs: b[0].set_state(b[1], i / 30.0); b[0].step(1.0 / 30.0); light.bodies = light.bodies + b[0].capsules()
		light.tick(1.0 / 30.0, look.cam.position); await get_tree().process_frame; await RenderingServer.frame_post_draw
		look.picture().save_png("%s/%04d.png" % [a.frames_to, i])
	get_tree().quit()
