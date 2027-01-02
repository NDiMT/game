extends "res://tools/watch.gd"
## Which shaders does the game draw, and how: single (1), as one of many (2)? Bots go through rooms, everything that draws is looked at. dark/warm.gd WAYS is written from this.
##   tools/gd.sh 170 dark/tools/ways.tscn -- cls=mage life=99999 secs=14 rooms="nave:fight,pit_of_it:boss,shop:encounter:well"      prints  WAY <shader> <1|2> <where seen first>
var seen := {}
func look_(where: String) -> void:
	for g: GeometryInstance3D in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var w := 2 if g is MultiMeshInstance3D or g is CPUParticles3D else 1; var l: Array = [g.material_override, g.material_overlay]
		if g.material_override == null:
			var m: Mesh = g.mesh if g is MeshInstance3D else g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else null
			if m: for i in m.get_surface_count(): l.append(m.surface_get_material(i)); if g is MeshInstance3D: l.append(g.get_surface_override_material(i))
		for x: Variant in l:
			if x == null: continue
			var k: String = x.shader.resource_path.trim_prefix("res://dark/").trim_suffix(".gdshader") if x is ShaderMaterial and x.shader else str(x.get_class()); k += " %d" % w
			if not seen.has(k): seen[k] = where; print("WAY ", k, " ", where)
func pass_(s: float, where: String) -> void: for i in roundi(s / DT): await step_(); if i % 6 == 0: look_(where)
func _run() -> void:
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": "5"})
	if args.has("title"):
		_menu(""); for i in 200: await get_tree().process_frame; look_("title")
	_go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; await pass_(1.0, "start")
	play.me.most = float(args.get("life", "99999")); play.me.life = play.me.most; for id in str(args.get("kit", "")).split("+", false): play.me.take(id)
	input.bot = Bot.new(play, {"seed": int(args.seed), "skill": 1.0})
	if not args.has("rooms"): await pass_(float(args.get("secs", "60")), "run")
	for r in str(args.get("rooms", "")).split(",", false):
		var q := r.split(":"); args.kind = q[1]; if q.size() > 2: args.event = q[2]
		enter_(q[0]); play.me.most = 99999.0; play.me.life = 99999.0; await pass_(float(args.get("secs", "14")), r)
	print("WAYS done ", play.path); get_tree().quit()
