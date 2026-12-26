extends SceneTree
# the building's rules as the game has them, in many states of the sea and the pools (tools/tower/parity.py compares them with the solver's)
func _initialize() -> void: _r.call_deferred()
func _r() -> void:
	var g = load("res://tower.tscn").instantiate(); root.add_child(g); g.set_process(false); var out := []
	for q in JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("STATES"))):
		g.sea = q.s; for p in g.pools: g.full[p] = p in q.full; g.kept[p] = float(g.pools[p].rim if g.full[p] else g.pools[p].bottom); g.over[p] = 0.0
		for m in g.movers: g.movers[m].y = g.deck(m)
		var r := {"y": {}, "open": [], "alive": []}
		for m in g.movers: r.y[m] = g.movers[m].y
		for k in g.ways: var ab: PackedStringArray = k.split(">"); if g.open(ab[0], ab[1]): r.open.append(k)
		for n in g.places: if g.shelter(n) or g.water(g.place(n) + Vector3(0, 0.01, 0)) <= g.place(n).y + g.WADE + 0.001: r.alive.append(n)
		out.append(r)
	print("PARITY " + JSON.stringify(out)); quit()
