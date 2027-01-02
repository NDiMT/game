extends Node
## Walks through rooms and measures the picture from the hero's eye, in several places and directions (a tool; needs a window):
##   tools/shot.sh dark/tools/survey.tscn 1264x584 set="nave:fight:nave:moon,rows::archive" at=5 ways=6 tier=high [sheet=/tmp/x.png] [from=0 to=9] [csv=/tmp/x.csv]
##   set     as in dark/rooms/stage.gd (shape:kind:place:mood:end); all = every shape by turns through places and moods; from, to: which of them
##   at      places (the first is just inside the door, the others as far from each other as can be)      ways   directions in each, or door = only straight in      sheet   the first `show` directions of the door
##   black   share of pixels in the middle third (across and down) darker than 12 of 255; floor: the same below the middle, dim: darker than 22        air=1  only this: how often what one looks through (smoke, motes, marks, sparks) is painted, in whole pictures (0.2 = a fifth of all pixels once more)
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const View := preload("res://world/view.gd")
var a := {"set": "all", "at": "5", "ways": "6", "tier": "high", "sheet": "", "from": "0", "to": "99", "csv": "", "show": "1", "seed": "1", "cols": "3", "in": "1.6", "zoom": "1"}
const PLACES := ["nave", "cistern", "archive"]
const MOODS := ["moon", "fire", "hole", "candle"]
func _all() -> Array:
	var o := []; var i := 0
	for n: String in Room.shapes():
		var kind: String = Room.shapes()[n].for[0]; for k in (3 if a.has("wide") else 1): o.append("%s:%s:%s:%s" % [n, kind, PLACES[(i + k) % 3], MOODS[(i + k + i / 3) % 4] if kind in ["fight", "elite"] else ""])
		i += 1
	return o
static func dark(i: Image, r: Rect2i, under: float) -> float:
	var n := 0; var d := 0
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): n += 1; if i.get_pixel(x, y).get_luminance() * 255.0 < under: d += 1
	return float(d) / n
func places(r: Dictionary, s: RefCounted, n: int) -> Array:
	var d := Room.door(r, 0); var o := [Room.from_door(d, Vector3(0, 0, -float(a["in"])))]; var all := []; var b: Rect2 = r.inner
	for y in int(b.size.y): for x in int(b.size.x):
		var p := Vector3(b.position.x + x + 0.5, 0, b.position.y + y + 0.5); p.y = Room.height(r, p.x, p.z); if absf(p.y) < 5.0 and s.fits(p, 0.5): all.append(p)
	while o.size() < n and all:
		var best: Vector3 = all[0]; var most := -1.0
		for p: Vector3 in all:
			var m := 99.0
			for q: Vector3 in o: m = minf(m, p.distance_to(q))
			if m > most: most = m; best = p
		o.append(best)
	return o
func _ready() -> void:
	load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	Look.dark = true; var look := Look.make(); look.settle({"tier": a.tier}); add_child(look); await get_tree().process_frame
	var list: Array = _all() if a.set == "all" else Array(a.set.split(",", false)); var old: Node; var pics: Array[Image] = []; var csv := "room,place,mood,spot,way,black,floor,dim,triangles,draws\n"; var n := 0; var sum := [0.0, 0.0, 0.0, 0]
	for one: String in list:
		n += 1; if n - 1 < int(a.from) or n - 1 >= int(a.to): continue
		var s: PackedStringArray = one.split(":"); while s.size() < 6: s.append("")
		var spec := {"shape": s[0], "seed": int(a.seed) + n, "kind": s[1] if s[1] != "" else "fight", "step": 1, "floor": 0, "at": n}
		if s[2] != "": spec.place = s[2]
		if s[3] != "": spec.mood = s[3]
		if s[4] != "": spec.end = s[4]
		var r := Room.make(spec); var so := Solid.new(r); var v := View.new(); look.world.add_child(v); v.setup(r); v.step(); v.activate(); if old: old.queue_free()
		old = v; var yaw := Room.yaw_out(Room.door(r, 0)) + PI; var vp: RID = look.cam.get_viewport().get_viewport_rid(); var ways := int(a.ways) if a.ways != "door" else 1; var t := [0.0, 0.0, 0.0, 0.0, 0, 0, 0]; var k := 0; var at0 := 0.0; await get_tree().process_frame
		for p: Vector3 in places(r, so, int(a.at)):
			var j := 0
			for w in ways:
				look.cam.position = p + Vector3.UP * 1.62; look.cam.rotation = Vector3(deg_to_rad(-3.0), yaw + TAU * w / ways, 0); v.light._frame = 0; v.light._on_.clear(); v.light._u.clear()
				for i in 3: v.light.tick(0.05, look.cam.position); await get_tree().process_frame
				if a.has("air"): var o: float = await air(look); _sum += o; _most = maxf(_most, o); k += 1; j += 1; continue
				await RenderingServer.frame_post_draw; var i: Image = look.picture(); var W := i.get_width(); var H := i.get_height(); var mid := Rect2i(W / 3, H / 3, W / 3, H / 3)
				var b := dark(i, mid, 12.0); var fl := dark(i, Rect2i(W / 4, H * 6 / 10, W / 2, H * 3 / 10), 12.0); var di := dark(i, mid, 22.0); var tr := RenderingServer.viewport_get_render_info(vp, 0, 1); var dr := RenderingServer.viewport_get_render_info(vp, 0, 2)
				t[0] += b; t[1] = maxf(t[1], b); t[2] += fl; t[3] += di; if a.has("what") and tr > t[4]: list_ = await _what(look)
				t[4] = maxi(t[4], tr); t[5] = maxi(t[5], dr); t[6] += tr; if j == 0 and k == 0: at0 = b
				csv += "%s,%s,%s,%d,%d,%.3f,%.3f,%.3f,%d,%d\n" % [s[0], v._d.place.name, v._d.place.mood, j, w, b, fl, di, tr, dr]; if a.sheet != "" and (k < int(a.show) or a.has("every")): pics.append(i)
				k += 1; j += 1
		if a.has("air"): print("%-9s %-8s %-8s air mean %.2f most %.2f of the picture" % [s[0], v._d.place.name, v._d.place.mood, _sum / k, _most]); _sum = 0.0; _most = 0.0; continue
		print("%-9s %-8s %-8s %-6s black %4.1f%% (worst %5.1f%%, at the door %4.1f%%)  floor %4.1f%%  dim %4.1f%% | triangles most %6d mean %6d  draws most %3d" % [s[0], spec.kind, v._d.place.name, v._d.place.mood, t[0] / k * 100, t[1] * 100, at0 * 100, t[2] / k * 100, t[3] / k * 100, t[4], t[6] / k, t[5]])
		for q: String in list_: print(q)
		sum[0] += t[0] / k; sum[1] += t[2] / k; sum[2] += t[3] / k; sum[3] += 1
		if a.csv != "": var f := FileAccess.open(a.csv, FileAccess.WRITE); f.store_string(csv); f.close()
		if pics: _save(pics)
	if a.has("air"): get_tree().quit(); return
	print("ALL %d rooms: black %.1f%%  floor %.1f%%  dim %.1f%%" % [sum[3], sum[0] / sum[3] * 100, sum[1] / sum[3] * 100, sum[2] / sum[3] * 100]); get_tree().quit()
var list_ := []
var _most := 0.0
var _sum := 0.0
static func air(look: Node) -> float:                                 # everything solid black, everything else one step brighter for each layer, thrown away or not
	for n in look.world.find_children("*", "GeometryInstance3D", true, false):
		var m: Material = n.material_override; if not m is ShaderMaterial: continue
		var s: Shader = m.shader; if s.code.ends_with("//air"): continue
		if s.resource_path.ends_with("/air.gdshader"): n.visible = false; continue
		var c := s.code; var thin := c.contains("depth_draw_never"); var e := c.rfind("}")
		if thin: for q: String in ["blend_add,", "blend_add", "blend_mix,", "blend_mul,", "blend_premul_alpha,"]: c = c.replace(q, "")
		if thin: c = c.replace("depth_draw_never", "depth_draw_never,blend_add").replace("discard", ""); e = c.rfind("}")
		s.code = c.substr(0, e) + ("ALBEDO=vec3(.05);ALPHA=1.;" if thin else "ALBEDO=vec3(0.);") + "}//air"
	for i in 2: await RenderingServer.frame_post_draw
	var i: Image = look._v3.get_texture().get_image(); i.convert(Image.FORMAT_RGB8); var b := i.get_data(); var t := 0
	for x in range(0, b.size(), 3): t += b[x]
	return t / 7.5 / (b.size() / 3)          # .05 comes out as 7.5 of 255 for each layer
func _what(look: Node) -> Array:                                # what=1: everything in the dearest picture of each room, by the number of its triangles (as fine as it can be) and copies; what=2: the triangles really drawn for it
	var o := []; var c: Camera3D = look.cam
	for id in RenderingServer.instances_cull_convex(c.get_frustum(), c.get_world_3d().scenario):
		var x := instance_from_id(id); if not x is GeometryInstance3D or not x.is_visible_in_tree(): continue
		var m: Mesh = x.mesh if x is MeshInstance3D else x.multimesh.mesh; if m == null: continue
		var n: int = 1 if x is MeshInstance3D else x.multimesh.visible_instance_count if x.multimesh.visible_instance_count >= 0 else x.multimesh.instance_count; var t := 0
		for i in m.get_surface_count(): t += (m.surface_get_array_index_len(i) if m is ArrayMesh else 6) / 3
		if a.what == "2":                                             # what it really costs: the picture without it
			var vp := c.get_viewport().get_viewport_rid(); await RenderingServer.frame_post_draw; var full := RenderingServer.viewport_get_render_info(vp, 0, 1); x.layers = 0; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; t = full - RenderingServer.viewport_get_render_info(vp, 0, 1); x.layers = 1; n = 1; await RenderingServer.frame_post_draw
		o.append([t * n, "   %6d  %s x%d  %s" % [t * n, x.name if not str(x.name).begins_with("@") else str(x.get_parent().name) + "/" + (x.material_override.shader.resource_path.get_file() if x.material_override else ""), n, x.get_parent().get("kind") if x.get_parent().get("kind") else ""]])
	o.sort_custom(func(p, q): return p[0] > q[0]); return o.map(func(q): return q[1])
func _save(pics: Array[Image]) -> void:
	var cols := mini(int(a.cols), pics.size()); var w := pics[0].get_width(); var h := pics[0].get_height(); var o := Image.create_empty(cols * (w + 4) - 4, ceili(pics.size() / float(cols)) * (h + 4) - 4, false, Image.FORMAT_RGBA8); o.fill(Color.BLACK)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGBA8); o.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * (w + 4), (i / cols) * (h + 4)))
	o.save_png(a.sheet)
