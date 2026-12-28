extends "res://tools/old.gd"
## The running game in any room, drawn only when a picture is due (so minutes of play take seconds):
##   STEP=30 TIME=170 tools/shot.sh tools/watch.tscn 1688x780 dpr=2 tier=high cls=knight out=/x shape=graveyard kind=fight task=roots seed=5 from=2 every=4 n=9 [life=9999] [kit=id+id] [cols=3] [bot=0] [sheet=844: how wide a picture is on the sheet] [when=fight: only while somebody is awake; loot: only when a thing lies before his eyes] [event=well] [floor=0] [skill=1] [stand=x:z:degrees] [mon=boulder:2.6:0+slime:4:-1 (kind : ahead : right : state)] [drops=6] [lamps=1: which lamps shine] [cost=16: time so many pictures]
##   /x.jpg is the sheet, /x_0.png ... the pictures; every picture prints the moment, who is awake, triangles, draws, script ms (middle, 99 of 100, worst)
class Clock extends "res://net/link.gd":
	var ms := 1000.0
	func now() -> int: return int(ms)
const Run := preload("res://game/run.gd")
const List := preload("res://game/events/list.gd")
const Set := preload("res://dark/ui/set.gd")
const DT := 1.0 / 30.0
var _ms := []; var _pics: Array[Image] = []
func _ready() -> void:
	Set.on = false; Set._read = true
	if not "lessons=1" in OS.get_cmdline_user_args(): Set.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry", "pull"]
	super(); args.merge({"shot": "", "at": "1e9", "dpr": "1"}); link = Clock.new(); link.changed.connect(_changed); _run.call_deferred()
func _process(_dt: float) -> void: pass
func step_(draw := false) -> void:
	RenderingServer.render_loop_enabled = draw; link.ms += DT * 1000.0; var t := Time.get_ticks_usec(); super._process(DT); _ms.append((Time.get_ticks_usec() - t) / 1000.0); await get_tree().process_frame
func go_(s: float) -> void: for i in roundi(s / DT): await step_()
func snap(note := "") -> void:
	for i in 2 if args.get("tier", "high") == "high" else 20: await step_(true)      # the lower tiers need some pictures to find out how much there is
	await RenderingServer.frame_post_draw
	var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); i.save_png("%s_%d.png" % [args.out, _pics.size()]); _pics.append(i); _ms.sort(); var n := _ms.size()
	var r: RID = look._v3.get_viewport_rid(); var tri := RenderingServer.viewport_get_render_info(r, 0, 1); var dr := RenderingServer.viewport_get_render_info(r, 0, 2)
	var up: int = play.monsters.values().filter(func(m): return m.hp > 0.0 and not m.state in ["sleep", "hang"]).size() if play else 0
	if play: print("PIC %d  %.1f s  %s  %s  life %d  alive %d up %d  task %s  marks %s  p %s  tri %d draws %d  ms %.1f %.1f %.1f %s" % [_pics.size() - 1, play.stay, play.phase, play.spec.shape, play.me.life, play.monsters.size(), up, play.task, play.marks.map(func(m): return [m.kind, roundi(m.far)]), play.me.p.snapped(Vector3.ONE * 0.1), tri, dr, _ms[n / 2], _ms[n * 99 / 100], _ms[-1], note])
	if args.has("what"): await _what(tri)
	if args.has("lamps") and play: for id: int in play.view.light._on_: var l: Dictionary = play.view.light.lamps[id]; var q: Vector3 = l.p - play.me.p; print("  LAMP ", id, " ahead %.1f right %.1f up %.1f  power %.1f reach %.1f haze %s shadow %s " % [q.dot(play.me.forward()), play.side_of(l.p), q.y, l.s, l.r, l.h, l.sh], l.c)
	_ms.clear()
func _what(all: int) -> void:                                    # what=1: what is dear in this picture. Everything that draws is left out once, by the first script or name above it
	var by := {}; var out := {}; look.set_process(false); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw      # the coarse meshes stay where they are while one counts
	all = RenderingServer.viewport_get_render_info(look._v3.get_viewport_rid(), 0, 1)
	for g: GeometryInstance3D in look.world.find_children("*", "GeometryInstance3D", true, false):
		if not g.is_visible_in_tree(): continue
		var n: Node = g; var k := ""
		while n and n != look.world:
			if n.get_script(): k = str(n.get_script().resource_path).get_file()
			if k in ["view.gd", ""]: k = str(g.name).rstrip("0123456789@") if k == "view.gd" else ""; if k: break
			else: if k != "": break
			n = n.get_parent()
		by.get_or_add(k if k else str(g.name).left(14), []).append(g)
	var r: RID = look._v3.get_viewport_rid()
	for k in by:
		for g in by[k]: if is_instance_valid(g): g.visible = false
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; out[k] = all - RenderingServer.viewport_get_render_info(r, 0, 1)
		for g in by[k]: if is_instance_valid(g): g.visible = true
	var l := out.keys(); l.sort_custom(func(a, b): return out[a] > out[b]); print("  WHAT lod %.1f  " % look._v3.mesh_lod_threshold, l.slice(0, 16).map(func(k): return "%s x%d %d" % [k, by[k].size(), out[k]])); look.set_process(true)
func enter_(shape: String) -> void:
	var past: Array = Run.chain(int(args.get("seed", "5")), []).duplicate(); var s: Dictionary = past[0].duplicate(); var kind: String = args.get("kind", "fight"); var large: bool = play.Room.large(shape) and kind == "fight"
	s.merge({"shape": shape, "seed": int(args.get("seed", "5")), "kind": kind, "step": 1, "floor": int(args.get("floor", "0")), "at": int(args.get("no", "3")), "exits": 3, "pay": "item", "lead": "hollow", "luck": 1, "large": large, "waves": [] if large else [{"hollow": 2, "slime": 1}, {"bats": 4}]}, true)
	for k in ["place", "mood"]: if args.has(k): s[k] = args[k]                   # place=nave|cistern|archive mood=moon|fire|hole|candle
	if large: s.task = args.get("task", "packs")
	if kind == "encounter": s.event = args.event; s.mood = List.MOOD[s.event]; s.pay = List.PAY[s.event]
	if kind == "boss": s.at = Run.ROOMS; s.lead = "it"; s.waves = [{"it": 1}]
	s.exits = play.Room.doors_of(shape) if kind != "boss" else 1; past.append(s)
	play.seed_ = 800000 + hash([shape, args.get("seed", "5")]) % 99999; Run._known[str(play.seed_, [1])] = past; play._next = {}; play._enter([1], true); play.host.enter()
func _run() -> void:
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": "5"}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; await go_(0.5)
	if args.has("shape"): enter_(args.shape)
	for id in str(args.get("kit", "")).split("+", false): play.me.take(id)
	if args.has("life"): play.me.most = float(args.life); play.me.life = play.me.most
	if args.get("bot", "1") != "0": input.bot = Bot.new(play, {"seed": int(args.seed), "skill": float(args.get("skill", "1"))})
	if args.has("stand"): var q: PackedStringArray = args.stand.split(":"); var at := Vector3(float(q[0]), 0.0, float(q[1])); at.y = play.solid.floor_at(Vector3(at.x, 9.0, at.z)); play.me.place(at, deg_to_rad(float(q[2])))
	if args.has("mon"):                                             # mon=boulder:2.6:0:wind+slime:4:-1   kind : how far before the eyes : to the right : state
		play.host.waves = []; play.host._wave_t = -999.0
		for w: String in args.mon.split("+"):
			var q := w.split(":"); var p: Vector3 = play.me.p + play.me.forward() * float(q[1]) + Vector3(cos(play.me.yaw), 0, -sin(play.me.yaw)) * (float(q[2]) if q.size() > 2 else 0.0); p.y = play.solid.floor_at(p + Vector3.UP * 0.5)
			var m: Node = play.host._new(q[0], p, play.me.yaw + PI, "", 1.0); m.enter(q[3] if q.size() > 3 else "idle"); m.rest = 99.0
	if args.has("drops"):                                           # drops=6: so many things lie before one, of all rarities
		for i in int(args.drops): var way: Vector3 = play.me.forward().rotated(Vector3.UP, (i - (int(args.drops) - 1) * 0.5) * 0.17); var id: String = play.Drops.Gear.roll(_dice(), play.cls, "" if i % 2 else ["helm", "chest", "hands", "feet"][i / 2 % 4], 0.0, 1); var s := id.split(":"); s[3] = str((i + 1) % 5); var at: Vector3 = play.me.p + way * (3.0 + i % 3); at.y = play.solid.floor_at(at + Vector3.UP * 0.5); play.fallen.put(":".join(s), at, at + Vector3.UP)
	await go_(float(args.get("from", "2")))
	if args.has("cost"):                                            # cost=16: so many pictures are drawn and timed, middle and best (software drawing: only to compare two states of the project, run alone)
		var l := []; for i in int(args.cost) + 4: var t := Time.get_ticks_usec(); await step_(true); await RenderingServer.frame_post_draw; if i > 3: l.append((Time.get_ticks_usec() - t) / 1000.0)
		l.sort(); print("COST ms a picture: middle %.0f best %.0f" % [l[l.size() / 2], l[0]])
	for k in int(args.get("n", "9")):
		var most := 1200
		while args.has("when") and (play.drops.all(func(d): return d.p.distance_to(play.me.p) > 7.0 or absf(play.side_of(d.p)) > 0.6) if args.when == "loot" else play.phase != args["when"]) and most > 0: most -= 1; await step_()
		await snap(); await go_(float(args.get("every", "3")))
		if play.phase in ["over"]: print("OVER"); break
	await finish()
func _dice() -> RandomNumberGenerator: var r := RandomNumberGenerator.new(); r.seed = randi(); return r
func finish() -> void:
	var w := int(args.get("sheet", "640")); var cols := int(args.get("cols", "3")); var h := roundi(w * _pics[0].get_height() / float(_pics[0].get_width())); var o := Image.create(cols * (w + 4), ceili(_pics.size() / float(cols)) * (h + 4), false, Image.FORMAT_RGB8)
	for i in _pics.size(): var q: Image = _pics[i].duplicate(); q.resize(w, h, Image.INTERPOLATE_LANCZOS); o.blit_rect(q, Rect2i(0, 0, w, h), Vector2i(i % cols * (w + 4), i / cols * (h + 4)))
	o.save_jpg(str(args.out) + ".jpg", 0.88); get_tree().quit()
