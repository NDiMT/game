extends "res://game/host.gd"
## The rules of a hand-made place, on the base of Dead Party's (game/host.gd): packs with habits live where the story puts them and stay dead. Nothing has to be cleared, no door waits for anybody.
## Phases: "calm" | "fight" somebody is after him | "shut" a door has fallen to behind him and the next place takes over | "over" he lies there
var won := {}                                                   # packs of this place that are over, by index
var _packs := []                                                # their entries in story/places.json, by index
var _look_t := 0.0

## The packs of a place as game/packs.gd wants them; {} never, or the machine thinks it is in a small room
static func plan(place: RefCounted) -> Dictionary:
	var l := []
	for e: Dictionary in place.all("packs"):
		var to: Vector3 = place.at(str(e.get("at", "")) + "_to"); var habit := "guard"                      # "does" may be a sentence: the first of the habits it names
		for h: String in Packs.HABITS: if str(e.get("does", "sleep")).contains(h): habit = h; break
		l.append({"at": place.at(e.get("at", "")), "to": to, "habit": habit if habit != "patrol" or to.is_finite() else "guard", "size": 2})
	return {"task": "", "packs": l, "roots": [], "key": []}
static func who(e: Dictionary) -> Array:                           # {"hound": 2} or ["hound", "hound:loud"] -> a list
	var w: Variant = e.get("who", []); if w is Array: return w
	var o := []
	for k: String in w: for i in int(w[k]): o.append(k)
	return o.slice(0, Packs.EACH - 1)

func enter() -> void:
	carried.clear(); smashed.clear(); _spiked.clear(); _views.clear(); _fallen.clear(); _called.clear(); _calls.clear(); _feet.clear(); won.clear()
	waves = []; _up_at = -1; place_t = 0.0; _quiet_t = 0.0; rng.seed = hash([play.spec.seed, "who"]); _packs = play.place.all("packs"); _next = play.spec.step * 1000 + 1 + Packs.LATER
	for i in _packs.size(): if play.tale.has_note(play.here, "won", _packs[i].id) and not _packs[i].get("again", false): won[i] = true
	var taken := []; for i in _packs.size(): if not won.has(i) and (_deep(_packs[i]) or str(_packs[i].get("wakes", "sight")) != "call" and play.tale.test(_packs[i].get("if", ""))): _pack(i, taken)
	set_phase("calm")
## Whoever lies in the earth is there from the beginning, so that nothing is made while one plays; game/monsters/riser.gd keeps him down till he is called or his hour has come
static func _deep(e: Dictionary) -> bool: var d := str(e.get("does", "")); return d.begins_with("climbs out") or d.begins_with("help each other")
func _pack(i: int, taken := [], up := false) -> void:             # one pack takes its place
	var e: Dictionary = _packs[i]; var home: Dictionary = play.den.packs[i]; var d0: Dictionary = play.room.doors[0]; var keep := _next; var l := who(e)
	for j in l.size():
		if play.tale.has_note(play.here, "dead", "%s:%d" % [e.id, j]) and not e.get("again", false): continue
		var s: PackedStringArray = str(l[j]).split(":"); if not Table.MONSTERS.has(s[0]): push_warning("%s: no monster is called %s" % [e.id, s[0]]); continue
		var r: float = Table.MONSTERS[s[0]].r * (1.15 if s.size() > 1 else 1.0); var p := _stand(home, j, r, taken); taken.append([p, r]); var yaw := rng.randf() * TAU
		if home.habit in ["feed", "pray"] and p.distance_to(home.at) > 0.3: yaw = atan2(p.x - home.at.x, p.z - home.at.z)
		elif home.habit == "guard": yaw = play.place.turn(e.at, atan2(p.x - d0.x, p.z - d0.z)) + rng.randf_range(-0.4, 0.4)
		if str(e.get("does", "")).begins_with("sit"): yaw = rng.randf_range(-0.2, 0.2); var seat: Vector3 = play.place.at("%s_%d" % [e.at, j + 1]); if seat.is_finite(): p = seat; yaw = play.place.turn("%s_%d" % [e.at, j + 1], yaw)      # a place of his own
		_next = play.spec.step * 1000 + 1 + i * Packs.EACH + j; _new(s[0], p, yaw, s[1] if s.size() > 1 else "", 2.2 if s.size() > 1 else 1.0).enter("rise" if up else "sleep")
	_next = keep
	if play.alive_in(i) == 0: _won(i)
func call_pack(id: String) -> void:                               # fight:id
	for i in _packs.size():
		if _packs[i].id != id or won.has(i): continue
		if play.alive_in(i) == 0: _pack(i, [], true)
		for m in play.monsters.values(): if m.pack_ == i and m.hp > 0.0: wake(m); break
func _won(i: int) -> void:
	if won.has(i): return
	won[i] = true; play.tale.note(play.here, "won", _packs[i].id); play.tale.run(_packs[i].get("then"))

func tick(dt: float) -> void:
	since += dt; _wave_t += dt; place_t = minf(place_t + dt, 60.0); _crowd(dt)
	for m in play.monsters.values(): if m.hp > 0.0: m.host_tick(dt)
	_spikes(); _lost(dt); _again(dt)
	if phase in ["calm", "fight"]: _den(dt)
	_look_t -= dt
	if _look_t <= 0.0 and phase != "over":
		_look_t = 0.4; _late(); for i in _packs.size(): if play.had_pack.has(i) and not won.has(i) and play.alive_in(i) == 0 and _fallen.is_empty(): _won(i)
	if play.me.skull and phase != "over" and (play.me.lying > 1.6): set_phase("over")
func _late() -> void:                                            # the story has let one more pack come, out of his sight
	for i in _packs.size():
		if won.has(i) or play.had_pack.has(i) or str(_packs[i].get("wakes", "sight")) == "call" or not play.tale.test(_packs[i].get("if", "")): continue
		if play.den.packs[i].at.distance_to(play.me.p) > 9.0 or play.me.unseen > 0.0: _pack(i); return
func _den(dt: float) -> void:                                     # as there, but nothing is ever done and nobody hurries him
	var up := awake(); _quiet_t = 0.0 if up > 0 else _quiet_t + dt
	if up > 0 and phase == "calm": set_phase("fight")
	elif phase == "fight" and _quiet_t > 1.2: set_phase("calm")
	for c in _calls.duplicate():
		c[0] -= dt
		if c[0] <= 0.0: _calls.erase(c); _answer(c[1], c[2], c[3])
	_den_t -= dt
	if _den_t <= 0.0: _den_t = 0.2; _steps(); _losing(0.2)
func noticed(m: Node) -> Dictionary:                              # nobody wakes while two people talk; who only hears does not see
	if play.quiet(): return {}
	var o: Dictionary = super(m)
	return {} if o and m.pack_ >= 0 and m.pack_ < _packs.size() and str(_packs[m.pack_].get("wakes", "")) == "noise" and o.far > 1.8 else o
func turn_for(m: Node) -> bool: return not play.quiet() and super(m)
func cleared() -> void: pass
func chest() -> void: pass
