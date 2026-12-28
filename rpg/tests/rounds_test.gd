extends SceneTree
## godot --headless --path . -s tests/rounds_test.gd [-- rounds=7 secs=6 cls=mage orphans=1]   into a run and back to the door again and again: nothing may stay behind. Counts nodes, objects, orphans, resources and audio players at the door after each round
var bad := 0
func _init() -> void: run.call_deferred()
func wait(s: float) -> void:
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < s * 1000.0: await process_frame
func count(main: Node) -> Array:                                 # nodes without those of the sound: it keeps a player for each part of the score it has ever played (10 at most)
	var o := [Performance.OBJECT_NODE_COUNT, Performance.OBJECT_COUNT, Performance.OBJECT_ORPHAN_NODE_COUNT, Performance.OBJECT_RESOURCE_COUNT, Performance.MEMORY_STATIC].map(func(m: int) -> int: return int(Performance.get_monitor(m))); o[0] -= main.sound.get_child_count(); return o
func run() -> void:
	var a := {"rounds": "7", "secs": "6"}
	for s in OS.get_cmdline_user_args(): var k := s.split("="); a[k[0]] = k[1]
	load("res://dark/ui/set.gd").on = false; load("res://game/book.gd").on = false
	var main: Node = load("res://tools/old.gd").new(); main.args = {"tier": "low", "bot": "walk", "cls": "knight"}; root.add_child(main); await wait(3.0)
	var first := []; var last := []; var names := ["nodes", "objects", "orphans", "resources", "bytes"]
	while main.sound._busy or not main.sound._todo.is_empty(): await wait(0.2)                             # its samples stay, on purpose
	for i in int(a.rounds) + 1:
		if main.play: print("BAD still playing"); bad += 1
		main.args.cls = a.get("cls", ["knight", "ranger", "mage", "cleric"][i % 4]); main.args.seed = "5"; main._go("alone", ""); await wait(0.5)
		if main.play == null: print("BAD no run"); bad += 1; break
		main.play._enter([1, 1], false); main.play.host.enter()
		await wait(float(a.secs)); var in_run := count(main); var mid: String = "%s, %d monsters" % [main.play.phase, main.play.monsters.size()]
		if i % 2: main.hud._d.over.show_page("pause"); await wait(0.3); main.hud._d.over.leave()
		else: main.leave()
		await wait(2.5)
		while main.sound._busy or not main.sound._todo.is_empty(): await wait(0.2)
		last = count(main); if i == mini(4, int(a.rounds) - 1): first = last                          # the first rounds fill caches: four classes and their weapons
		print("ROUND ", i, "  in the run ", in_run.slice(0, 2), " (", mid, ")  at the door ", last, "  voices ", main.sound._on.size(), " loops ", main.sound._loops.size(), "  playing ", main.find_children("*", "AudioStreamPlayer", true, false).filter(func(p: Node) -> bool: return p.playing).size(), "  processing ", main.is_processing())
	if a.has("orphans"): Node.print_orphan_nodes()
	for i in [0, 2]: if last[i] > first[i]: bad += 1; print("BAD ", names[i], " grew ", first[i], " -> ", last[i])
	if last[1] > first[1] + 12: bad += 1; print("BAD objects grew ", first[1], " -> ", last[1])
	print("ROUNDS bad ", bad); root.remove_child(main); main.free(); quit(1 if bad else 0)
