extends Node
## Pictures of rooms, and what they cost (a tool).  tools/shot.sh dark/rooms/stage.tscn 1264x584 out=<png> set="nave:fight:nave:moon,well::cistern:fire" cols=2
##   set    shape:kind:place:mood:end:at, all but the first may be empty, joined with ,
##   to     instead of the door, before a sculpture of dress.gd or a kind of wall of build.gd: to=drowned far=2, to=shelf
##   in     metres inside the entrance (1.2)     turn, pitch degrees     eye=x,y,z,yaw,pitch from the middle of the room instead     seed     only=1 no things     mon=1 grey figures where monsters stand     zoom     tier
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
var a := {"out": "/tmp/rooms.png", "set": "nave", "cols": "2", "in": "1.2", "turn": "0", "pitch": "2", "seed": "1", "zoom": "1", "tier": "high", "frames": "12"}
func _ready() -> void:
	load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	Look.dark = true; var look := Look.make(); look.settle({"tier": a.tier}); add_child(look); var pics: Array[Image] = []; await get_tree().process_frame; var n := 0; var old: Node
	for one: String in a.set.split(",", false):
		var s: PackedStringArray = one.split(":"); while s.size() < 6: s.append("")
		n += 1; var spec := {"shape": s[0], "seed": int(a.seed) + n, "kind": s[1] if s[1] != "" else "fight", "step": 1, "floor": 0, "at": int(s[5]) if s[5] != "" else n}
		if s[2] != "": spec.place = s[2]
		if s[3] != "": spec.mood = s[3]
		if s[4] != "": spec.end = s[4]
		var r := Room.make(spec); if a.has("only"): r.things = r.things.filter(func(t): return t.kind == "pillar")
		var t := Time.get_ticks_usec(); var v := View.new(); look.world.add_child(v); v.setup(r); var worst := 0.0; var steps := 0
		if a.has("jobs"):                                               # which piece of work takes long
			var l := []
			for j: Callable in v._d._jobs: var u := Time.get_ticks_usec(); j.call(); l.append([(Time.get_ticks_usec() - u) / 1000.0, str(j.get_method()) + str(j.get_bound_arguments()).left(60)])
			v._d._jobs = []; l.sort_custom(func(p, q): return p[0] > q[0])
			for q in l.slice(0, 9): print("job %5.1f %s" % q)
		while true: var u := Time.get_ticks_usec(); var d: bool = v.step(4000); worst = maxf(worst, (Time.get_ticks_usec() - u) / 1000.0); steps += 1; if d: break
		var ms := (Time.get_ticks_usec() - t) / 1000; v.activate(); look.theme(0)
		if old: old.queue_free()
		old = v; var d0 := Room.door(r, 0); var p := Room.from_door(d0, Vector3(0, 1.62, -float(a.in))); var yaw := Room.yaw_out(d0) + PI + deg_to_rad(float(a.turn)); var pitch := float(a.pitch)
		if a.has("eye"): var e: PackedFloat64Array = a.eye.split_floats(","); var c: Vector2 = r.inner.get_center(); p = Vector3(c.x + e[0], e[1], c.y + e[2]); yaw = deg_to_rad(e[3]); pitch = e[4]
		if a.has("to"):                                          # to=<sculpture or kind of wall>: 'far' metres (2.5) before the first one of its kind
			var l: Array = v._d.build.dress.carved[a.to].map(func(q): return q[0]) if v._d.build.dress.get("carved") and v._d.build.dress.carved.has(a.to) else v._d.build.has_.get(a.to, [])
			if l: var f: Transform3D = l[0]; p = f.origin + f.basis.z.normalized() * float(a.get("far", "2.5")) + f.basis.x * 0.3; p.y = Room.height(r, p.x, p.z) + 1.62; yaw = atan2(f.basis.z.x, f.basis.z.z)
		look.cam.position = p; look.cam.rotation = Vector3(deg_to_rad(pitch), yaw, 0)
		if a.has("mon"): for q: Array in r.liked: var m := preload("res://art/visuals.gd").make(["slime", "imp", "bats", "clerk"][int(q[0]) % 4], int(q[2])); v.add_child(m); m.position = Vector3(q[0], q[1], q[2]); m.look_at(Vector3(p.x, q[1], p.z), Vector3.UP, true); m.set_state("idle", 0.3)
		for i in int(a.frames): v.light.tick(0.05, p); await get_tree().process_frame
		await RenderingServer.frame_post_draw; pics.append(look.picture()); if a.has("atlas"): v.light._view.get_texture().get_image().save_png(a.atlas)
		var vp: RID = look.cam.get_viewport().get_viewport_rid(); var i0 := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE
		print("%-34s %-8s %-7s %-5s built %4d ms in %3d slices, longest %5.1f | triangles %6d draws %3d | lamps %d" % [one, v._d.place.name, v._d.place.mood, v._d.place.end, ms, steps, worst, RenderingServer.viewport_get_render_info(vp, i0, 1), RenderingServer.viewport_get_render_info(vp, i0, 2), v.light.lamps.size()])
		if a.has("what"): _what(v, look, vp)
		_save(pics)
	get_tree().quit()
func _what(v: Node, _look: Node, vp: RID) -> void:                  # which node costs how much
	var l := []; var all: Array[Node] = [v]; var full: int = RenderingServer.viewport_get_render_info(vp, 0, 1); var by := {}
	while all:
		var x: Node = all.pop_back(); all.append_array(x.get_children().filter(func(q): return q.name != "Light"))
		if not x is GeometryInstance3D or not x.is_visible_in_tree(): continue
		var m: Mesh = x.mesh if x is MeshInstance3D else x.multimesh.mesh; var n: int = 1 if x is MeshInstance3D else x.multimesh.instance_count; var t := 0
		for i in m.get_surface_count(): t += (m.surface_get_array_index_len(i) if m is ArrayMesh else 6) / 3
		by[x] = [t * n, "%s x%d of %d" % [x.name, n, t]]
	for x in by: l.append(by[x])
	l.sort_custom(func(p, q): return p[0] > q[0]); print("   in view ", full)
	for q in l.slice(0, 26): print("   %6d %s" % q)
func _save(pics: Array[Image]) -> void:
	var cols := mini(int(a.cols), pics.size()); var w := pics[0].get_width(); var h := pics[0].get_height(); var o := Image.create_empty(cols * (w + 4) - 4, ceili(pics.size() / float(cols)) * (h + 4) - 4, false, Image.FORMAT_RGBA8); o.fill(Color.BLACK)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGBA8); o.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * (w + 4), (i / cols) * (h + 4)))
	var z := int(a.zoom); if z > 1: o.resize(o.get_width() * z, o.get_height() * z, Image.INTERPOLATE_NEAREST)
	o.save_png(a.out)
