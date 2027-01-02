extends Node
## Whole rooms, one art picture each, in one run, with what they cost.
## tools/art/rooms.sh out=<png> set="shop:merchant:0,pit_of_it:boss:1:it" cols=3 zoom=2      shape : kind : theme : monsters joined with + : turn : heroes      what=1 what costs how much, hands=<cls>, in=-9 metres inside the door
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
var a := {}
func _ready() -> void:
	seed(5)
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	var look := Look.new(); add_child(look); var pics: Array[Image] = []; await get_tree().process_frame
	for one in String(a.get("set", "nave")).replace(" ", ",").split(",", false):
		var s: PackedStringArray = one.split(":"); while s.size() < 6: s.append("")
		look.theme(int(s[2])); var r := Room.make({"shape": s[0], "seed": int(a.get("seed", "1")), "kind": s[1] if s[1] != "" else "fight", "step": 1}); var t := Time.get_ticks_usec()
		var v := View.new(); look.world.add_child(v); v.setup(r); var worst := 0
		while true: var u := Time.get_ticks_usec(); var d: bool = v.step(3000); worst = maxi(worst, Time.get_ticks_usec() - u); if d: break
		var ms := (Time.get_ticks_usec() - t) / 1000; v.activate(); var d0 := Room.door(r, 0); var p := Room.from_door(d0, Vector3(0, 1.55, float(a.get("in", "-1.2")))); var yaw := Room.yaw_out(d0) + PI; var figs := []; var row := s[3].split("+", false); var f := Vector3(-sin(yaw), 0, -cos(yaw)); var rt := Vector3(cos(yaw), 0, -sin(yaw))
		for i in row.size():
			var n: Node3D = load("res://art/visuals.gd").make(row[i], i); v.add_child(n); n.position = p + f * (float(a.get("dist", "5")) + (i % 2) * 1.8) + rt * (i - (row.size() - 1) * 0.5) * float(a.get("gap", "1.5")); n.position.y = Room.height(r, n.position.x, n.position.z); n.rotation.y = yaw; figs.append(n)
			if row[i] == "it": n.position = Vector3(r.boss[0], r.boss[1], r.boss[2])
		var heroes := []
		for i in int(s[5]): var h: Node3D = load("res://art/hero.gd").new(); v.add_child(h); h.setup(i, ["knight", "ranger", "mage", "cleric"][i % 4]); h.position = p + f * 3.0 + rt * (i - 1.5) * 1.3; h.position.y = Room.height(r, h.position.x, h.position.z); h.rotation.y = yaw + (PI if i % 2 else 0.4); heroes.append(h)
		look.cam.position = p; look.cam.rotation = Vector3(deg_to_rad(float(a.get("pitch", "0"))), yaw + deg_to_rad(float(s[4]) if s[4] != "" else 0.0), 0)
		var hands: Node3D = null
		if a.has("hands"): hands = load("res://art/hands.gd").new(); look.cam.add_child(hands); hands.setup(a.hands)
		for i in 40:
			for n in figs: n.set_state("idle" if i < 30 else "walk", i * 0.05)
			for h in heroes: h.pose(0.0, 0.0, 0.0, 0.016)
			if hands: hands.move(0.0, 0.0, Vector2.ZERO, 0.0, 0.016)
			v.light.tick(0.016, p); await get_tree().process_frame
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; pics.append(look.picture())
		var vp: RID = look.cam.get_viewport().get_viewport_rid()
		if a.has("what"):                                               # what costs how much: hide one kind after another
			var by := {}; var all: Array[Node] = [look.world]; var seen: Array = []
			while all: var x: Node = all.pop_back(); all.append_array(x.get_children()); if x is GeometryInstance3D and x.is_visible_in_tree(): seen.append(x)
			for x in seen: var m: Mesh = x.mesh if x is MeshInstance3D else x.multimesh.mesh if x is MultiMeshInstance3D else null; var key := "none"; if m: key = "%s %d" % [x.get_class().left(6), (m.surface_get_array_index_len(0) if m.get_surface_count() and m is ArrayMesh else 0) / 3]; key = key + (" near" if m is ArrayMesh else ""); by[key] = by.get(key, []) + [x]
			var full: int = RenderingServer.viewport_get_render_info(vp, 0, 1); var l := []
			for key in by:
				for x in by[key]: x.visible = false
				await get_tree().process_frame; await get_tree().process_frame
				l.append([full - RenderingServer.viewport_get_render_info(vp, 0, 1), key, by[key].size()])
				for x in by[key]: x.visible = true
			l.sort_custom(func(u, v): return u[0] > v[0]); for q in l.slice(0, 16): print("   ", q)
		print("%-22s built %d ms, worst step %.1f ms | triangles %d, draws %d" % [one.left(22), ms, worst / 1000.0, RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)])
		v.queue_free(); if hands: hands.queue_free()
		await get_tree().process_frame
	var cols := mini(int(a.get("cols", "3")), pics.size()); var w := pics[0].get_width(); var h := pics[0].get_height(); var o := Image.create_empty(cols * (w + 2), ceili(pics.size() / float(cols)) * (h + 2), false, Image.FORMAT_RGBA8)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGBA8); o.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * (w + 2), (i / cols) * (h + 2)))
	var z := int(a.get("zoom", "2")); o.resize(o.get_width() * z, o.get_height() * z, Image.INTERPOLATE_NEAREST); o.save_png(a.get("out", "/tmp/rooms.png")); get_tree().quit()
