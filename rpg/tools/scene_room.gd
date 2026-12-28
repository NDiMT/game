extends Node
## Pictures of rooms without the game: shape=<name> seed= theme= at=x,y,z yaw= pitch= mon=1 out=<png>
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args():
		var k := s.split("=", true, 1)
		if k.size() == 2: a[k[0]] = k[1]
	var look := Look.new(); add_child(look); look.theme(int(a.get("theme", "0")))
	var r := Room.make({"shape": a.get("shape", "nave"), "seed": int(a.get("seed", "1")), "kind": "fight", "step": 1})
	var v := View.new(); look.world.add_child(v)
	var t := Time.get_ticks_usec(); v.setup(r); var parts := 0; var worst := 0
	while true:
		var u := Time.get_ticks_usec(); var done: bool = v.step(3000); worst = maxi(worst, Time.get_ticks_usec() - u); parts += 1
		if done: break
	print("room built ms ", (Time.get_ticks_usec() - t) / 1000, " in ", parts, " parts, worst ms ", worst / 1000.0)
	v.activate()
	var d := Room.door(r, 0); var p := Room.from_door(d, Vector3(0, 1.55, float(a.get("in", "-1.5")))); var yaw := Room.yaw_out(d) + PI
	if a.has("at"): var q: PackedStringArray = a.at.split(","); p = Vector3(float(q[0]), float(q[1]), float(q[2])); yaw = 0.0
	look.cam.position = p; look.cam.rotation = Vector3(deg_to_rad(float(a.get("pitch", "0"))), yaw + deg_to_rad(float(a.get("yaw", "0"))), 0)
	if a.get("open", "") != "": v.door(int(a.open), true)
	# mon=slime:wind:0.8,slime:sleep:0  and hero=1: figures in a row, 3 m in front
	var fw := Vector3(-sin(yaw), 0, -cos(yaw)); var rt := Vector3(cos(yaw), 0, -sin(yaw)); var figs := []; var row := []
	for x in a.get("mon", "").split(",", false): row.append(x.split(":"))
	for i in int(a.get("hero", "0")): row.append(["hero"])
	for i in row.size():
		var n: Node3D
		if row[i][0] == "hero":
			n = load("res://art/hero.gd").new(); look.world.add_child(n); n.setup(i % 4, "knight")
			if i % 2: n.act("swing")
		else: n = load("res://art/visuals.gd").make(row[i][0], i); look.world.add_child(n)
		n.position = p + fw * float(a.get("dist", "3")) + rt * (i - (row.size() - 1) * 0.5) * 1.7; n.position.y = Room.height(r, n.position.x, n.position.z); n.rotation.y = yaw + float(a.get("face", "0")); figs.append(n)
	if a.has("hands"): var h: Node3D = load("res://art/hands.gd").new(); look.cam.add_child(h); h.setup("knight"); h.move(0, 0, Vector2.ZERO, 0, 0.016); figs.append(null)
	for i in int(a.get("frames", "14")):
		for j in row.size():
			if row[j][0] == "hero": figs[j].pose(3.0 * (j % 3), 0, 0, 0.016)
			else: figs[j].set_state(row[j][1] if row[j].size() > 1 else "idle", float(row[j][2]) if row[j].size() > 2 else i * 0.05)
		v.light.tick(0.016, p); await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if a.has("reach"): v.light._view.get_texture().get_image().save_png(a.reach)
	var img := look.picture()
	if a.has("zoom"): img.resize(img.get_width() * int(a.zoom), img.get_height() * int(a.zoom), Image.INTERPOLATE_NEAREST)
	img.save_png(a.get("out", "/tmp/room.png")); get_tree().quit()
