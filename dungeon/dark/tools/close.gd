extends Node
## What one sees with the nose at a wall, and figures in the light of a place (a tool):
##   tools/shot.sh dark/tools/close.tscn 1264x584 set="nave::cistern:moon" tier=low out=/x.png kinds=plain,crack,shelf far=0.5 turn=0,50 cols=4      one picture for each kind of wall in the room (build.gd has_) and each turn
##   mon="watcher,bats:hang,hound" dist=3.5 turn=0,90,180,270      instead: these figures side by side, seen from the middle of the room into that many directions
const Look := preload("res://core/look.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
var a := {"set": "nave", "tier": "high", "out": "/tmp/close.png", "kinds": "", "far": "0.5", "turn": "0,50", "cols": "4", "seed": "1", "dist": "3.5", "most": "12"}
func _ready() -> void:
	load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	Look.dark = true; var look := Look.make(); look.settle({"tier": a.tier}); add_child(look); await get_tree().process_frame; var pics: Array[Image] = []; var n := 0; var old: Node
	for one: String in a.set.split(",", false):
		var s: PackedStringArray = one.split(":"); while s.size() < 6: s.append("")
		n += 1; var spec := {"shape": s[0], "seed": int(a.seed) + n, "kind": s[1] if s[1] != "" else "fight", "step": 1, "floor": 0, "at": n}
		if s[2] != "": spec.place = s[2]
		if s[3] != "": spec.mood = s[3]
		if s[4] != "": spec.end = s[4]
		var r := Room.make(spec); var v := View.new(); look.world.add_child(v); v.setup(r); v.step(); v.activate(); if old: old.queue_free()
		old = v; var turns: PackedFloat64Array = a.turn.split_floats(",")
		if a.has("mon"): await _figures(look, v, r, turns, pics); continue
		var has: Dictionary = v._d.build.has_; if n == 1: print("walls here: ", has.keys())
		for kind: String in (a.kinds.split(",") if a.kinds != "" else PackedStringArray(has.keys().slice(0, int(a.most)))):
			if not has.get(kind, []): continue
			var f: Transform3D = has[kind][0]
			for q: Transform3D in has[kind]: if r.inner.has_point(Vector2(q.origin.x + q.basis.z.x, q.origin.z + q.basis.z.z)): f = q; break
			var p := f.origin + f.basis.z.normalized() * float(a.far) + f.basis.x * 0.4; p.y = Room.height(r, p.x, p.z) + 1.62
			for t in turns: look.cam.position = p; look.cam.rotation = Vector3(deg_to_rad(-6), atan2(f.basis.z.x, f.basis.z.z) + deg_to_rad(t), 0); pics.append(await _take(look, v))
	var w := pics[0].get_width(); var h := pics[0].get_height(); var cols := mini(int(a.cols), pics.size()); var o := Image.create_empty(cols * (w + 4) - 4, ceili(pics.size() / float(cols)) * (h + 4) - 4, false, Image.FORMAT_RGB8)
	for i in pics.size(): pics[i].convert(Image.FORMAT_RGB8); o.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * (w + 4), (i / cols) * (h + 4)))
	o.save_png(a.out); get_tree().quit()
func _take(look: Node, v: Node) -> Image:
	v.light._frame = 0; v.light._on_.clear(); v.light._u.clear()
	for i in 4: v.light.tick(0.05, look.cam.position); await get_tree().process_frame
	await RenderingServer.frame_post_draw; return look.picture()
func _figures(look: Node, v: Node, r: Dictionary, turns: PackedFloat64Array, pics: Array[Image]) -> void:
	var c: Vector2 = r.inner.get_center(); var best := Vector3(c.x, 0, c.y); var so: RefCounted = load("res://world/solid.gd").new(r)
	for i in 200: var g := i * 0.31; var q := Vector3(c.x + cos(i * 2.4) * g * 0.4, 0, c.y + sin(i * 2.4) * g * 0.4); q.y = so.floor_at(q); if q.y > -1.0 and so.fits(q, 1.0): best = q; break
	for t in turns:
		var yaw := Room.yaw_out(Room.door(r, 0)) + PI + deg_to_rad(t); var f := Vector3(-sin(yaw), 0, -cos(yaw)); var x := Vector3(cos(yaw), 0, -sin(yaw)); var l: PackedStringArray = a.mon.split(","); var all := []
		for i in l.size():
			var w: PackedStringArray = l[i].split(":"); var m: Node3D = preload("res://art/visuals.gd").make(w[0], i + 3); v.add_child(m); var p := best + f * float(a.dist) + x * (i - (l.size() - 1) * 0.5) * float(a.get("gap", "1.9")); p.y = so.floor_at(p) + (1.0 if w[0] == "bats" else 0.0); m.position = p; m.rotation.y = yaw; m.set_state(w[1] if w.size() > 1 else "idle", float(w[2]) if w.size() > 2 else 0.5); all.append(m)
		look.cam.position = best + Vector3.UP * 1.62; look.cam.rotation = Vector3(deg_to_rad(-6), yaw, 0); pics.append(await _take(look, v))
		for m: Node3D in all: m.queue_free()
