extends "res://tools/old.gd"
## Every thing, spell and warning in the running game (a tool): the game itself with its rooms, lamps, hands and screens, no bot; monsters are gone at once.
##   tools/shot.sh dark/tools/seen.tscn 1264x584 look=dark tier=high alone=1 cls=mage seed=5 life=9999 film=/tmp/seen.png cols=4 show="thing:keg::0.5,thing:keg:smash:0.12,zone:trap:0.62:0.6,shot:arrow:0.2,flash:nova:2.4:0.15,door:1:0.9,bars::0.2"
##   thing:<kind>:<act or smash>:<t>[:metres away]   looks for a room that has one and stands before it      zone:<kind>:<r>:<t>[:life]   shot:<kind>:<t>   monster:<kind>:<t>   arc::<t>   flash:<kind>:<size>:<t>      room:<kind>[:turn]      bars, open (a door), sign: in a room that is won
##   wall=1         close before a wall
##   clock=1        no picture, the longest the engine needed to hand over one picture (translating shaders is in it, painting is not) after each came to be;    with and without warm=0: what does the first of its kind cost?
##   air=1          and how often the picture is painted once more by what one looks through (smoke, sparks, marks), in whole pictures; everything solid is black then
##   place=nave|cistern|archive  only rooms there      t = seconds after it began
const Room := preload("res://world/room.gd")
const Run := preload("res://game/run.gd")
const Spells := preload("res://art/spells.gd")
var _got: Array[Image] = []
var _names := PackedStringArray()
var _busy := false
var _base: Array = []                                            # the way down to the place wanted
func _find(ok: Callable) -> Array:                               # the nearest room behind the first doors that has it
	var l := [_base]
	for i in 400:
		if l.is_empty(): break
		var p: Array = l.pop_front(); var r := Room.make(Run.chain(play.seed_, p)[-1])
		if ok.call(r): return p
		for k in range(1, r.doors.size()): if p.size() < _base.size() + 7: l.append(p + [k])
	print("no such room"); return play.path
func _enter(p: Array) -> void:
	if play.path != p: play._enter(p, false); play.host.enter()
	for i in 4: await get_tree().process_frame
func _calm() -> void:
	for m in play.monsters.values(): if m.hp > 0.0: m.struck(1.0e6, Vector3.ZERO, "", 0); m.visible = false
	play.me.life = play.me.most; play.cards = {}; play.due.clear(); look.hud.visible = args.has("hud")
func _wait(s: float) -> void:
	var t := _t; while _t - t < s: await get_tree().process_frame; _calm()
func _look(from: Vector3, at: Vector3) -> void: from.y = play.solid.floor_at(from); play.me.place(from, atan2(from.x - at.x, from.z - at.z)); play.me.pitch = -atan2(from.y + 1.62 - at.y, Vector2(from.x - at.x, from.z - at.z).length())
func _free(p: Vector3, far: float) -> Vector3:                   # a place that far from p from which one sees it, the brightest side first
	for i in 24:
		var a := i * 2.4; var q := p + Vector3(sin(a), 0, cos(a)) * far; q.y = play.solid.floor_at(q)
		if absf(q.y - p.y) < 0.3 and play.solid.fits(q, 0.4) and play.solid.sees(q + Vector3.UP * 1.5, p + Vector3.UP * 0.8): return q
	return p + Vector3(0, 0, far)
func _open(from: Vector3) -> Vector3:                            # 5 m of free floor from here
	var best := from + Vector3(0, 0, -5); var most := -1.0
	for i in 32:
		var d := Vector3(sin(i * TAU / 32), 0, cos(i * TAU / 32)); var q := from + d * 5.0; q.y = play.solid.floor_at(q); if absf(q.y - from.y) > 0.3 or not play.solid.sees(from + Vector3.UP, from + d * 7.0 + Vector3.UP): continue
		var n := 0.0; for r: float in [0.4, 1.0, 1.8]: n += float(play.solid.fits(q, r))
		if n > most: most = n; best = q
	return best
func _keep(name_: String) -> void:
	if args.has("air"): print("AIR %.3f  %s" % [await load("res://dark/tools/survey.gd").air(look), name_])
	await RenderingServer.frame_post_draw; var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); _got.append(i); _names.append(name_); print("%5.1f s  %s" % [Time.get_ticks_msec() / 1000.0, name_])
func _run() -> void:
	_busy = true; var in_place := func(r: Dictionary) -> bool: return not args.has("place") or r.spec.get("place", "") == args.place or load("res://dark/rooms/place.gd").of(r.spec).name == args.place
	if args.has("place"):
		for i in 30:
			var spec: Dictionary = Run.chain(play.seed_, _base)[-1]; if load("res://dark/rooms/place.gd").of(spec).name == args.place and spec.get("kind", "") != "boss": break
			_base = _base + [1]
	if args.has("path"): var p := []; for x in str(args.path).split(","): p.append(int(x)); await _enter(p)
	else: await _enter(_find(func(r: Dictionary) -> bool: return r.spec.get("kind", "fight") == "fight" and in_place.call(r)))
	print("%5.1f s  room %s" % [Time.get_ticks_msec() / 1000.0, play.path]); await _wait(1.2); var home: Array = play.path; var d0 := Room.door(play.room, 0)
	if args.has("clock"): while not look.cold and not load("res://dark/warm.gd").done: await get_tree().process_frame
	print("BEGIN %.1f" % Time.get_unix_time_from_system())
	for one: String in str(args.show).split(",", false):
		var w: PackedStringArray = one.split(":"); while w.size() < 6: w.append("")
		if w[0] in ["zone", "shot", "flash", "monster", "arc"]:
			await _enter(home); var from := Room.from_door(d0, Vector3(0, 0, -1.8)); var ahead := _open(from); if args.has("wall"): var wl: Dictionary = play.room.walls[play.room.walls.size() / 2]; var wn := Vector3(-Room.DIRS[wl.dir].x, 0, -Room.DIRS[wl.dir].y); ahead = Vector3(wl.x, 0, wl.z) + wn * 0.9; from = ahead + wn * 2.0; ahead.y = play.solid.floor_at(ahead)
			_look(from, ahead + Vector3.UP * 0.7); await _wait(0.4); var n: Node3D; var t := 0.0; _worst = 0.0
			if w[0] == "zone":
				n = Spells.zone(w[1], float(w[2])); play.view.add_child(n); n.position = ahead + (Vector3(0, 0, 0) if not w[1] in ["cone", "line"] else (from - ahead).normalized() * -2.0); n.look_at(from + Vector3(0.01, n.position.y - from.y, 0)); var life := float(w[4]) if w[4] != "" else 1.0
				while t < float(w[3]):
					await get_tree().process_frame; t += minf(get_process_delta_time(), 0.1); _calm()
					if w[1] == "ring": n.reach(float(w[2]) * clampf(t / life, 0.0, 1.0))
					else: n.age(clampf(t / life, 0.0, 1.0))
			elif w[0] == "arc":                                             # as a blade would call it: across the picture from the right to the left
				while t < float(w[2]):
					var u := t / float(w[2]); var right := (ahead - from).normalized().cross(Vector3.UP); var dir := ((ahead - from).normalized() + right * lerpf(1.0, -1.0, u)).normalized(); var h := from + Vector3.UP * lerpf(1.55, 1.15, u) + dir * 0.45
					get_tree().call_group("fx", "arc", self, h, h + dir * 1.0, Color(1.6, 1.7, 1.8)); await get_tree().process_frame; t += minf(get_process_delta_time(), 0.03); _calm()
			elif w[0] == "monster":
				n = load("res://dark/figures.gd").monster(w[1], 3); play.view.add_child(n); n.position = ahead; n.look_at(from + Vector3(0.01, n.position.y - from.y, 0)); await _wait(float(w[2]))
			elif w[0] == "shot":
				n = Spells.shot(w[1]); play.view.add_child(n); var side := (ahead - from).normalized().cross(Vector3.UP); var a := from + (ahead - from) * 0.75 + side * -1.7 + Vector3.UP * 1.3; n.position = a; n.look_at(a + side + (ahead - from).normalized() * 0.4)
				while t < float(w[2]): await get_tree().process_frame; var dt := minf(get_process_delta_time(), 0.05); t += dt; n.position -= n.basis.z * dt * 5.0; _calm()
			else:
				Spells.flash(play, w[1], ahead + Vector3.UP * (0.05 if w[1] in ["nova", "slam", "heal"] else 0.9), from + Vector3.UP * 1.0 + (ahead - from).cross(Vector3.UP).normalized() * 1.5, float(w[2])); await _wait(float(w[3]))
			if args.has("clock"): print("LONGEST %6.1f ms  %s   until %.1f" % [_worst, one, Time.get_unix_time_from_system()])
			else: await _keep(one)
			if n: n.queue_free()
			await _wait(0.5); continue
		if w[0] == "thing":
			var kind := w[1]; var has := func(r: Dictionary) -> bool: return r.things.any(func(t: Dictionary) -> bool: return t.kind == kind)
			if not has.call(play.room) or not play.room.things.any(func(t: Dictionary) -> bool: return t.kind == kind and play.view.things.has(t.id)): await _enter(_find(func(r: Dictionary) -> bool: return has.call(r) and in_place.call(r))); await _wait(1.0)
			for t: Dictionary in play.room.things:
				if t.kind != kind or not play.view.things.has(t.id): continue
				var p := Vector3(t.x, t.y, t.z); var far := float(w[4]) if w[4] != "" else 2.6; var front := p + Vector3(sin(float(t.yaw)), 0, cos(float(t.yaw))) * far
				_look(front if play.solid.fits(front, 0.4) and absf(play.solid.floor_at(front) - p.y) < 0.5 else _free(p, far), p + Vector3.UP * (0.6 if kind not in ["wheel", "shrine", "stall"] else 1.3)); await _wait(0.5)
				if w[2] == "up": t.kind = "held"                              # else the game itself pulls them in again
				if w[2] == "smash": play.link.tell("smash", [t.id])
				elif w[2] != "": var k := 0.0; var secs := maxf(float(w[3]), 0.05); while k < 1.0: k = minf(1.0, k + get_process_delta_time() / secs); if is_instance_valid(play.view.things[t.id]): play.view.things[t.id].act(w[2], k * (0.17 if w[2] == "up" and w[5] == "warn" else 1.0)); await get_tree().process_frame
				await _wait(float(w[3])); await _keep(one); break
			continue
		if w[0] == "room": var k2 := w[1]; await _enter(_find(func(r: Dictionary) -> bool: return r.spec.get("kind", "fight") == k2 and in_place.call(r))); await _wait(1.0); play.me.yaw += deg_to_rad(float(w[2]))
		else:
			await _enter(home); var d := Room.door(play.room, 1); var p := Room.from_door(d, Vector3(0.7, 0, -4.4)); _look(p, Room.from_door(d, Vector3(0, 2.2, 0))); await _wait(0.5)
			match w[0]:
				"bars": play.view.bars(true)
				"rise": play.view.bars(false)
				"open": play.view.door(1, true)
		await _wait(float(w[3]) if w[3] != "" else 0.6); await _keep(one)
	if _got.is_empty(): get_tree().quit(); return
	var W := _got[0].get_width(); var H := _got[0].get_height(); var cols := int(args.get("cols", "4")); var o := Image.create(cols * (W + 4), ceili(_got.size() / float(cols)) * (H + 4), false, Image.FORMAT_RGB8)
	for i in _got.size(): o.blit_rect(_got[i], Rect2i(0, 0, W, H), Vector2i(i % cols * (W + 4), i / cols * (H + 4)))
	o.save_png(args.film); print("SEEN ", ", ".join(_names)); get_tree().quit()
var _worst := 0.0
func _process(dt: float) -> void:
	if args.has("clock") and look: var v: RID = look._v3.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true); _worst = maxf(_worst, RenderingServer.viewport_get_measured_render_time_cpu(v))
	super(dt)
	if play and not _busy and _t > 1.0: _run()
