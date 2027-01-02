extends Node
## tools/shot.sh land/make/sheet.tscn 1400x700 m=barn,mill out=/x.png [hour=8 pitch=30 far=20 gap=6 folder=land/mesh turn=0]   some meshes side by side, as the game draws them
func _ready() -> void:
	var a := {}; for s: String in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var pic: Node = load("res://picture/picture.gd").new(); add_child(pic); pic.setup({"tier": "high"}); var l: PackedStringArray = str(a.m).split(","); var gap := float(a.get("gap", "5")); var row := int(a.get("row", "99")); var far := float(a.get("far", "18"))
	pic.put(load("res://core/mesh.gd").get_("land/mesh/ground"), load("res://core/mesh.gd").one(Transform3D()), "ground"); var t := 0
	for f in 5:
		for i in l.size():
			var n: int = mini(l.size(), row); var m: ArrayMesh = load("res://core/mesh.gd").get_("%s/%s" % [a.get("folder", "land/mesh"), l[i]])
			if f == 0: t += int(m.get_meta("t"))
			pic.draw(m, Transform3D(Basis(Vector3.UP, deg_to_rad(float(a.get("turn", "0")))), Vector3((i % row - (n - 1) * 0.5) * gap, float(a.get("up", "0")), -(i / row) * gap)))
		pic.land({}); pic.day(float(a.get("hour", "8"))); pic.see(Vector3(0, float(a.get("y", "2")), 0), 0.0, deg_to_rad(float(a.get("pitch", "30"))), far); pic.flush(); pic.tick(0.1); pic.run(0.1); await get_tree().process_frame
	await RenderingServer.frame_post_draw; pic.picture().save_png(a.out); print("SHEET ", t, " ", pic.stats()); get_tree().quit()
