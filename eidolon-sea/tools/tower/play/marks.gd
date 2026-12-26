extends SceneTree
# every "tap X"/"sluice P" the help can say, the eye turned everywhere: the finger set exactly on the mark; what does the game understand?
var g
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	root.size = Vector2i(390, 844); await process_frame
	Engine.set_meta("trial", 0); Engine.set_meta("begun", true); g = Node3D.new(); g.set_script(load("res://tools/tower/play/probe.gd")); root.add_child(g); await process_frame; g.set_process(false); print("view ", g.view())
	var bad := {}; var n_ := {}
	for t in g.trials.size():
		for key in g.trials[t].help:
			var at: String = key.get_slice("|", 0); var fl: PackedStringArray = key.get_slice("|", 1).split(",", false)
			for l in g.trials[t].help[key]:
				if l[2] == "lost" or l[2].begins_with("sea"): continue
				for s in [l[0], (l[0] + l[1]) * 0.5, l[1]]:
					g.sea = s; for p in g.pools: g.full[p] = p in fl or s >= g.pools[p].rim; g.kept[p] = float(g.pools[p].rim if g.full[p] else g.pools[p].bottom); g.over[p] = 0.0
					g._carry(0.0); g.at = at; g.pos = g.place(at); g.cy = g._high(); g.far = 0.0; g._more()
					var w: PackedStringArray = l[2].split(" "); var n: String = "pull_" + w[1] if w[0] == "sluice" else w[1]; var pp: Vector3 = g.place(n); var pb := rad_to_deg(atan2(pp.x, pp.z))
					for d in range(-60, 61, 5):
						g.turn = deg_to_rad(pb + d - 45.0); g.eye_to = NAN; g.tv = 0.0; g.ty = 0.0; g._eye(0.0); g.got_ = "nothing"; g.mark_what = "tap " + n; g.mark_k = 1.0; g._tap(g.cam.unproject_position(pp + Vector3(0, 0.12, 0)))
						var k: String = l[2] + " (from " + at + ")"; n_[k] = n_.get(k, 0) + 1
						if g.got_ != l[2]: bad.get_or_add(k + " => " + g.got_, {})[d] = 1
	for k in bad: var a: Array = bad[k].keys(); a.sort(); print("WRONG ", k, "  eye off the mark's bearing by ", a)
	quit()
