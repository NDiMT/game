extends "res://world.gd"
# A GREAT BUILDING IN THE SEA, climbed from door to door to the shining gate at its top: a run of puzzles, each opening the way to the next. Its rules are those
# of tools/tower/rules.py, to the letter (tools/tower/parity.py plays both and compares): the sea lifts what floats and drowns her, but not inside a door; what
# it covers is whole again, what it leaves a ruin; a pool keeps the sea that has stood over its rim. What stands where: models/tower.json.

var J: Dictionary; var pools := {}; var movers := {}; var places := {}; var ways := {}; var adj := {}; var trial := 0; var trials := []; var kept := {}; var full := {}; var over := {}; var said := {}; var cy := 0.0; var walls: ShaderMaterial; var pool_m := {}; var sol := []; var got := 0

func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func _build() -> void:
	J = JSON.parse_string(FileAccess.get_file_as_string("res://models/tower.json")); rest = J.sea[0]; top = J.sea[1]; home_sea = J.sea[2]; size = J.get("size", 24.0); mid = Vector2.ZERO
	pools = J.pools; places = J.places; trials = J.trials
	for p in pools: full[p] = false; kept[p] = float(pools[p].bottom); over[p] = 0.0
	for w in J.ways: ways[w.a + ">" + w.b] = [w, false]; ways[w.b + ">" + w.a] = [w, true]; for q in [[w.a, w.b], [w.b, w.a]]: adj.get_or_add(q[0], []).append(q[1])
	for m in J.movers: movers[m] = {"d": J.movers[m], "y": 0.0}
	_stone()
func _stone() -> void: pass
func _begin() -> void:
	var t := OS.get_environment("TRIAL").to_int(); at = trials[t].start; _reach(t)
func _reach(t: int) -> void: trial = t; home = trials[t].start; home_sea = trials[t].sea; print("SEA trial %d %s" % [t + 1, trials[t].name])

# ---- what the sea does
func stands(pool) -> float: return sea if pool == null or pool == "" else maxf(sea, kept[pool])      # the water in a pool, or outside
func water(p: Vector3) -> float:
	for k in pools: var r: Array = pools[k].rect; if p.x > r[0] and p.x < r[2] and p.z > r[1] and p.z < r[3] and p.y > pools[k].bottom - 0.3: return stands(k)
	return sea
func deck(m: String) -> float:
	var d: Dictionary = movers[m].d; if d.kind == "float": return clampf(stands(d.get("pool")) + LIFT, d.low, d.top)
	return maxf(d.top - (deck(d.of) - movers[d.of].d.low), d.low)
func _carry(dt: float) -> void:
	for p in pools:
		over[p] = over[p] + dt if sea >= pools[p].rim - 0.05 else 0.0; if over[p] > 0.25: full[p] = true      # it runs in over the rim
		kept[p] = move_toward(kept[p], pools[p].rim if full[p] else pools[p].bottom, dt * 5.0)
	for m in movers: movers[m].y = deck(m)
func place(n: String) -> Vector3:
	var p: Dictionary = places[n if n != "in" else J.goal]; if p.has("on"): return Vector3(p.at[0], movers[p.on].y + p.get("up", 0.0), p.at[1])
	return Vector3(p.at[0], p.y, p.at[1])
func pool_of(n: String): var p: Dictionary = places[n]; return p.get("pool", movers[p.on].d.get("pool") if p.has("on") else null)
func spots() -> Array: return places.keys()
func nexts(n: String) -> Array: return adj.get(n, [])
func shelter(n: String) -> bool: return places[n].get("door", false)
func open(a: String, b: String) -> bool:
	if not ways.has(a + ">" + b): return false
	var w: Dictionary = ways[a + ">" + b][0]; var pa: Dictionary = places[a]; var pb: Dictionary = places[b]
	if (pa.has("on") or pb.has("on")) and pa.get("on") != pb.get("on") and absf(place(a).y - place(b).y) > STEP + 0.001: return false
	if w.has("ruin"): var v := stands(w.get("pool")); if v < w.ruin or v > w.ruin + WADE: return false
	for h in w.get("deep", []): if sea > h + WADE: return false
	for g in (w.gate if w.get("gate") is Array else [w.gate] if w.has("gate") else []): var y: float = movers[g.of].y; if y < g.get("min", -99.0) or y > g.get("max", 99.0): return false
	return stands(pool_of(b)) <= place(b).y + WADE or shelter(b)
func road(a: String, b: String) -> Array:                                     # the ends go with what they stand on
	var q: Array = ways[a + ">" + b]; var w: Dictionary = q[0]; var r := [place(w.a)]; for p in w.get("pts", []): r.append(v3(p) if p.size() == 3 else Vector3(p[0], movers[p[3]].y + p[1], p[2]))
	r.append(place(w.b)); if q[1]: r.reverse()
	return r
func hop(a: String, b: String) -> int:
	var q: Array = ways[a + ">" + b]; var w: Dictionary = q[0]; if not w.has("hop"): return -1
	return int(w.hop) if not q[1] else w.get("pts", []).size() - int(w.hop)
func _under() -> String:                                                      # the ruined part of a way, and the water gone from it
	if not way: return ""
	var q: Array = ways[way_from + ">" + way_to]; var w: Dictionary = q[0]; if not w.has("ruin"): return ""
	var i: int = way_i if not q[1] else w.get("pts", []).size() - way_i; var z: Array = w.get("ruined", [0, 99]); return "fall" if i >= z[0] and i <= z[1] and stands(w.get("pool")) < w.ruin - 0.12 else ""
func _meets() -> Array:                                                       # the heights at which something that floats stands level with her
	var r := []; if places[at].has("on"): r = []
	for n in nexts(at):
		var a: Dictionary = places[at]; var b: Dictionary = places[n]; var m = b.get("on", a.get("on")); if m == null or (a.has("on") and b.has("on")): continue
		var y: float = (a if b.has("on") else b).y; var d: Dictionary = movers[m].d
		if d.kind == "float": if (d.get("pool") == null): r.append(y - LIFT)
		else: var f: Dictionary = movers[d.of].d; if f.get("pool") == null: r.append(d.top - y + f.low - LIFT)
	return r
func _came(n: String) -> void:
	got += 1; for t in trials.size(): if trials[t].start == n and t > trial: _reach(t)
	if n == J.goal: at = "in"
	elif places[n].has("sluice") and trip.size() == 0 and want_sluice == n: _drain(n)
var want_sluice := ""
func _drain(n: String) -> void: var p: String = places[n].sluice; if sea < pools[p].rim: full[p] = false; print("SEA sluice %s" % p)
func _back_again() -> void:
	for p in pools: full[p] = p in trials[trial].get("full", []); kept[p] = float(pools[p].rim if full[p] else pools[p].bottom); over[p] = 0.0
func _centre() -> float: return cy
func _process(dt: float) -> void:
	var y := maxf(pos.y, minf(sea - 1.5, pos.y + 6.0)) if lost < 0.0 else maxf(home_sea, pos.y); cy = lerpf(cy, y * 0.866 + 2.6, 1.0 - exp(-minf(dt, 0.25) * 2.2)); super(dt)

# ---- the end: she goes into the light, and the sea makes the whole building whole
func _sea_end(dt: float) -> void: sea = lerpf(sea, J.get("sea_end", top), (1.0 - exp(-dt * 0.9)) * smoothstep(0.2, 1.5, end_t))
func _finish(dt: float) -> void:
	if not done and at == "in": done = true; held = false; end_t = 0.0; hero.visible = false; print("SEA end")
	if not done: return
	end_t += dt; var t := end_t; clear = smoothstep(0.4, 3.0, t); white.modulate.a = smoothstep(9.0, 11.0, t) * 0.97; logo.modulate.a = smoothstep(10.2, 11.4, t)
func _face() -> float:
	var n := nexts(at); if n.size() == 0: return 0.8
	var d := place(n[0]) - pos; return atan2(d.x, d.z) if Vector2(d.x, d.z).length() > 0.3 else yaw

# ---- plays itself, by the solver's own moves (models/tower.json: solution of each trial); it says where she stands after each
var step := -1; var moves := []; var settle := 0.0
func _auto(dt: float) -> void:
	beat_t += dt
	if step < 0:
		if beat_t < 2.6: return
		for t in range(trial, trials.size()): moves.append_array(trials[t].solution)
		step = 0; beat_t = 0.0
	if done: if end_t > 13.0: get_tree().quit()
	if done or step >= moves.size() or lost >= 0.0: return
	var m: PackedStringArray = moves[step].split(" "); var ok := false
	if m[0] == "sea":
		if not held: _press(view() * 0.5); moved = 18.0; mode = 1
		pull += clampf((float(m[1]) - want) * view().y * 0.866 / cam.size * 0.5, -0.02 * view().y, 0.02 * view().y); ok = absf(sea - float(m[1])) < 0.05 and beat_t > 0.0; settle = settle + dt if ok else 0.0; ok = settle > 0.4
		if ok: held = false; mode = 0; let_go = 9.0
	elif m[0] == "tap":
		if beat_t < 0.05 or (not way and trip.size() == 0 and at != m[1] and at != "in"): call_to(m[1])
		ok = (at == m[1] or at == "in") and not way
	else: _drain(at); ok = true
	idle = 0.0
	if ok: print("SEA move %d %s: at %s sea %.1f full %s" % [step + 1, moves[step], at, sea, "".join(pools.keys().filter(func(p): return full[p]))]); step += 1; beat_t = 0.0; settle = 0.0
	elif beat_t > 25.0: print("SEA STUCK at move %d %s: at %s sea %.2f way %s trip %s" % [step + 1, moves[step], at, sea, way, trip]); get_tree().quit(1)
