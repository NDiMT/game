extends Node
## tools/shot.sh mystery/tools/stage.tscn 1266x585 show=house,housed far=14 yaw=0 pitch=40 hour=11 gap=7 out=/x.png     my meshes side by side on plain ground in the game's own light (fire=1 a fire before them)
const M := preload("res://core/mesh.gd")
var a := {}
var pic: Node
var n := 0
func _ready() -> void:
	for x: String in OS.get_cmdline_user_args(): var k := x.trim_prefix("--"); a[k.get_slice("=", 0)] = k.substr(k.find("=") + 1) if k.contains("=") else "1"
	pic = load("res://picture/picture.gd").new(); add_child(pic); pic.setup({"tier": "high", "shot": 1}); var l: PackedStringArray = str(a.get("show", "house")).split(","); var gap := float(a.get("gap", "4"))
	var im := Image.create_empty(8, 8, false, Image.FORMAT_RF); im.fill(Color(0, 0, 0)); var w := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8); w.fill(Color(1, 0, 0, 0)); pic.maps(ImageTexture.create_from_image(im), ImageTexture.create_from_image(w))
	pic.put(M.of("floor", [["box", Vector3(0, -0.5, 0), Vector3.ZERO, Vector3(160, 1, 160), str(a.get("floor", "7f9a52")), {"dark": 0.0, "polish": 0.1, "through": 0.1}]]), M.one(Transform3D()), "thing")
	for i in l.size(): var s: String = l[i].get_slice(":", 0); var m: String = s if s.contains("/") else "mystery/mesh/" + s; pic.put(M.get_(m), M.one(Transform3D(Basis(Vector3.UP, deg_to_rad(float(a.get("turn", "0")))), Vector3((i - (l.size() - 1) * 0.5) * gap, float(a.get("up", "0")), 0))), "thing", true, M.get_(m, 1))
	pic.put(M.of("man", [["rod", Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.5, 1.3, 0.4), "c04a5a"], ["ball", Vector3(0, 1.5, 0), Vector3.ZERO, 0.42, "f4cda0"]]), M.one(Transform3D(Basis(), Vector3(-(l.size() * 0.5) * gap - 0.4, 0, 1.5))), "thing", true)
func _process(dt: float) -> void:
	n += 1; var t: RefCounted = load("res://core/clock.gd").new(); t.setup(load("res://core/data.gd").read("day"), 5); pic.tick(dt); pic.day(t.at_hour(100.0, float(a.get("hour", "11"))), t); pic.fires([[Vector3(0, 0.9, 3.0), 8.0]] if a.has("fire") else [], [])
	pic.see(Vector3(float(a.get("x", "0")), float(a.get("y", "1")), 0), deg_to_rad(float(a.get("yaw", "0"))), deg_to_rad(float(a.get("pitch", "40"))), float(a.get("far", "14")), 38.0)
	if n == 12: await RenderingServer.frame_post_draw; pic.picture().save_png(a.get("out", "/tmp/stage.png")); get_tree().quit()
