extends Node3D
## Takes the likenesses for the glass over the doors:  tools/shot.sh dark/things/portraits.tscn 600x600 to=<folder> [only=slime,it]   then  python3 dark/things/signs.py <folder>
## Each kind of dark/figures.gd stands before blue (the key), lit from the side; run both again when a monster changes.
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Figures := preload("res://dark/figures.gd")
#          state, k, turn, eye height, distance, looks at height, width shown
const POSE := {"slime": ["wind", 0.7, 20, 1.3, 3.0, 0.75], "slimelet": ["walk", 0.4, 30, 0.9, 1.6, 0.3], "bats": ["idle", 0.4, 10, 1.4, 2.4, 1.3], "imp": ["walk", 0.3, 28, 1.35, 2.3, 0.95], "hound": ["wind", 0.8, 32, 1.0, 2.5, 0.75], "watcher": ["wind", 0.8, 0, 1.9, 2.7, 1.75], "boulder": ["idle", 0.5, 25, 1.8, 4.4, 1.3], "clerk": ["idle", 0.8, 18, 1.9, 3.9, 1.95], "hollow": ["idle", 0.8, 24, 1.5, 2.1, 1.2], "it": ["wind", 0.7, 0, 2.6, 7.0, 2.6], "grave": ["idle", 0.5, 10, 1.4, 3.6, 0.95]}
const THING := {"shrine": [12, 1.5, 4.4, 1.1], "merchant": [0, 1.9, 3.2, 1.75], "treasure": [18, 1.5, 2.4, 0.45]}
var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	var look := Look.new(); add_child(look); look.out.set_shader_parameter("ramp", 0.0); look.out.set_shader_parameter("bloom", 0.0); look.set_process(false); look.cam.get_child(0).visible = false; look.cam.fov = 46.0
	var light := Light.new(); add_child(light); light.moon = Color.BLACK; light.ambient = Color(0.05, 0.05, 0.05); light.moon_at = Vector3.ZERO
	light.lamp(Vector3(-2.6, 3.4, 3.2), Color(1, 0.96, 0.9), 34.0, 16.0, false, 0.0, false); light.lamp(Vector3(3.2, 2.0, -1.2), Color(1, 0.96, 0.9), 26.0, 14.0, false, 0.0, false)
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(60, 60); q.mesh = m; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(0, 0, 1); q.material_override = mt; q.position.z = -8; look.world.add_child(q)
	for kind: String in POSE:
		if a.has("only") and kind not in str(a.only).split(","): continue
		var f := Figures.find(Figures.MONSTERS[kind]); if f == null: print("not there yet: ", kind); continue
		var n: Node3D = f.new(); look.world.add_child(n); n.setup(3, 1.0); n.set_process(false); var p: Array = POSE[kind]; n.rotation.y = deg_to_rad(p[2])
		if kind == "bats": n.position.y = 0.9
		for i in 40: n.set_state("idle", i / 30.0); _step(n)
		for i in 40: n.set_state(p[0], p[1] * (i + 1) / 40.0); _step(n)
		look.cam.position = Vector3(0, p[3], p[4]); look.cam.look_at(Vector3(0, p[5], 0)); light.tick(0.0, look.cam.position)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		look.picture().save_png("%s/%s.png" % [a.to, kind]); print("took ", kind); n.queue_free()
	for kind: String in THING:
		if a.has("only") and kind not in str(a.only).split(","): continue
		var p: Array = THING[kind]; var n: Node3D
		if kind == "merchant": n = load("res://dark/things/merchant.gd").new()
		else: n = load("res://dark/things/props.gd").make({"kind": "chest" if kind == "treasure" else kind, "r": 0.5, "h": 1.0, "w": 1.0, "d": 1.0, "id": 1})
		look.world.add_child(n); n.rotation.y = deg_to_rad(p[0]); if kind == "treasure": n.act("open", 1.0)
		for i in 60: _step(n)
		look.cam.position = Vector3(0, p[1], p[2]); look.cam.look_at(Vector3(0, p[3], 0)); light.tick(0.0, look.cam.position)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		look.picture().save_png("%s/%s.png" % [a.to, kind]); print("took ", kind); n.queue_free()
	get_tree().quit()
func _step(n: Node3D) -> void: if n.has_method("step"): n.step(1 / 30.0)
