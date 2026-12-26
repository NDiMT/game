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
	ghost = mat("ghost"); ghost.render_priority = 9; sea_sh = "sea_tower"; snap = false; shy = 0.97; if FileAccess.file_exists("res://models/tower.glb"): _stone()
var ghost: ShaderMaterial; var inside := 0.0
var nodes := {}; var stone := []; var pond: ShaderMaterial; var wheels := []; var stones: Node3D; var tug := {"cistern3": 1.0, "basin5": 1.0}
func _stone() -> void:                                                        # the building of tools/tower/house.py: what never moves, what does, the pools' water, the wheels (surface 'cut': what is drawn only on one side of the water)
	var b := model("res://models/tower.glb"); stone = [mat("tower"), mat("tower_cut")]; pond = mat("pool"); pond.render_priority = 1
	for g: MeshInstance3D in meshes(b):
		var n := String(g.name); nodes[n] = g; var k: Dictionary = J.kit.nodes.get(n, {})
		for i in g.mesh.get_surface_count(): g.set_surface_override_material(i, pond if n.begins_with("pool_") else stone[1 if g.mesh.surface_get_material(i).resource_name == "cut" else 0])
		if n.begins_with("wheel_"): wheels.append([g, g.transform.basis, k.of, k.r, 1.0])
	var bx := []; var lo := Vector4.ONE * -99.0; var hi := lo; var i := 0
	for p in pools: var r: Array = pools[p].rect; bx.append(Vector4(r[0], r[1], r[2], r[3])); lo[i] = pools[p].bottom; hi[i] = pools[p].rim + 0.45; i += 1
	while bx.size() < 4: bx.append(Vector4.ZERO)
	stones = preload("res://round.gd").new(); add_child(stones); stones.make(self, "_tower")      # ROCKS
	for m in stone: m.set_shader_parameter("pool_box", bx); m.set_shader_parameter("pool_lo", lo); m.set_shader_parameter("pool_hi", hi)
func _more() -> void:                                                         # what floats goes with the water, wheels with their chains; the water of each pool, and its thread down the wall while it runs out
	if nodes.is_empty(): return
	var y := Vector4.ONE * -99.0; var i := 0
	for p in pools:
		var h: float = kept[p]; var on: bool = h > pools[p].bottom + 0.03; if on: y[i] = h - 0.14
		nodes["pool_" + p].position.y = h - 0.14; nodes["pool_" + p].visible = on and sea < h; nodes["spout_" + p].visible = on and not full[p]; i += 1
	var fl := []; for m in movers:
		var g: Node3D = nodes[m]; g.position.y = movers[m].y; var d: Dictionary = movers[m].d
		if d.kind == "float" and d.get("pool") == null and absf(g.position.y - sea - LIFT) < 0.02 and fl.size() < 6: var hs := 0.72 if m.begins_with("raft") else 0.40; fl.append(Vector4(g.position.x, g.position.z, hs, hs))
	while fl.size() < 6: fl.append(Vector4.ZERO)
	for w in wheels: w[0].transform.basis = w[1] * Basis(Vector3.RIGHT, movers[w[2]].y / w[3])
	for p in tug: tug[p] = minf(tug[p] + 0.03, 1.0); var pl: Node3D = nodes["pull_" + p]; pl.position.y = (movers.lift3.y if p == "cistern3" else 26.1) - (0.35 * sin(PI * tug[p]) if p == "cistern3" else 0.0)
	if way and ways[way_from + ">" + way_to][0].has("inside") and minf(pos.distance_to(place(way_from)), pos.distance_to(place(way_to))) > 0.25: inside = 1.0
	else: inside = 0.0
	hero_m.set_shader_parameter("inside", inside); ghost.set_shader_parameter("inside", inside); ghost.set_shader_parameter("at", pos); ghost.set_shader_parameter("ghost", 1.0 if lost < 0.0 and not done else 0.0)
	sea_m.set_shader_parameter("raft", fl); stones.give(self)      # ROCKS
	for m in stone: m.set_shader_parameter("pool_y", y); m.set_shader_parameter("foot", Vector4(pos.x, pos.y, pos.z, 0.4) if hero.visible else Vector4(0, -99, 0, 0.4)); m.set_shader_parameter("lit", 1.0)
func _begin() -> void:
	hero_m.next_pass = ghost
	var t: int = clampi(Engine.get_meta("trial", OS.get_environment("TRIAL").to_int()), 0, trials.size() - 1); at = trials[t].start; _reach(t); turn = eye_to; sea = home_sea; want = sea; cy = _high(); title.text = "The drowned house" if t == 0 else ""; dusk = 1.0; var tw := create_tween(); tw.tween_interval(3.3); tw.tween_property(title, "modulate:a", 0.0, 0.9)      # gone before the eye comes near: never over the house
	far = 1.0 if t == 0 and shot_dir == "" else 0.0
	sea_m.set_shader_parameter("shore_t", load("res://tex/shore_tower.png")); var f: Array = J.foam; sea_m.set_shader_parameter("map", Vector4(f[0], f[1], f[2], f[3])); sea_m.set_shader_parameter("body", Vector4(5.6, -10.5, -11.5, 1.15)); sea_m.set_shader_parameter("mid", mid)
func _pose(q: Dictionary) -> void:
	if q.has("b"): turn = deg_to_rad(q.b - 45.0)
	for p in pools: full[p] = p in q.get("full", []) or sea >= pools[p].rim; kept[p] = 0.0; _carry(0.0); kept[p] = q.get(p, float(pools[p].rim if full[p] else pools[p].bottom))
	_carry(0.0); pos = place(at); cy = q.get("cy", _high()); far = q.get("far", 0.0); if q.has("trial"): trial = int(q.trial)
	if q.has("trip"): trip = [q.trip]; gap_k = ""; far = 0.0; _gap(0.0); gap_t = 1.0; mark.queue_redraw()
	if q.has("end"): done = true; end_t = q.end; far = 1.0; hero.visible = false; clear = smoothstep(0.4, 3.0, end_t)
func _reach(t: int) -> void: trial = t; new_t = now; since = now; helped = false; home = trials[t].start; home_sea = trials[t].sea; shown = false; show_goal(); print("SEA trial %d %s" % [t + 1, trials[t].name])
func show_goal() -> void:                                                      # the eye looks at the door to reach first, then goes to where the puzzle is best seen
	var g := place(trials[trial].mark); var b := rad_to_deg(atan2(g.x, g.z)) if trials[trial].goal != J.goal else 45.0; look_to(trials[trial].bearing if absf(wrapf(b - trials[trial].bearing, -180.0, 180.0)) < 62.0 else lerp_angle_deg(b, trials[trial].bearing, 0.25))
func lerp_angle_deg(a: float, b: float, k: float) -> float: return a + wrapf(b - a, -180.0, 180.0) * k
var shown := false
func look_to(b: float) -> void: eye_to = turn + wrapf(deg_to_rad(b) - PI * 0.25 - turn, -PI, PI)      # the eye goes round by itself, till the finger turns it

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
		kept[p] = float(pools[p].rim) if full[p] else move_toward(kept[p], pools[p].bottom, dt * 4.0)
	for m in movers: movers[m].y = deck(m)
func place(n: String) -> Vector3:
	if n.begins_with("pull_"): return nodes[n].position + Vector3(0, 0.75, 0)
	var p: Dictionary = places[n if n != "in" else J.goal]; if p.has("on"): return Vector3(p.at[0], movers[p.on].y + p.get("up", 0.0), p.at[1])
	return Vector3(p.at[0], p.y, p.at[1])
func hides(_n: String) -> bool: return false                                # (in a drowned doorway, or under the bell's dome, she stands in its light and is seen)
func spot_of(n: String) -> Vector3: return place(n) + Vector3(0, 0.62 if places.has(n) and shelter(n) and hides_in(n) else 0.12, 0)      # (a door's mark stands in its opening, never on what is before its foot)
func hides_in(n: String) -> bool: return not places[n].has("on")
func _why() -> String: return "The sea went over her head." if how == "drown" else "What the sea leaves\nfalls to ruin."
func pool_of(n: String): var p: Dictionary = places[n]; return p.get("pool", movers[p.on].d.get("pool") if p.has("on") else null)
func spots() -> Array: return places.keys()
func nexts(n: String) -> Array: return adj.get(n, [])
func shelter(n: String) -> bool: return places[n].get("door", false)
func open(a: String, b: String) -> bool:
	if not ways.has(a + ">" + b): return false
	var w: Dictionary = ways[a + ">" + b][0]; var pa: Dictionary = places[a]; var pb: Dictionary = places[b]
	if (pa.has("on") or pb.has("on")) and pa.get("on") != pb.get("on") and absf(place(a).y - place(b).y) > STEP + 0.05: return false
	if w.has("ruin"): var v := stands(w.get("pool")); if v < w.ruin - 0.05 or v > w.ruin + WADE + 0.04: return false
	for h in w.get("deep", []): if sea > h + WADE: return false
	for g in (w.gate if w.get("gate") is Array else [w.gate] if w.has("gate") else []): var y: float = movers[g.of].y; if y < g.get("min", -99.0) or y > g.get("max", 99.0): return false
	return stands(pool_of(b)) <= place(b).y + WADE + 0.04 or shelter(b)
func road(a: String, b: String) -> Array:                                     # the ends go with what they stand on
	var q: Array = ways[a + ">" + b]; var w: Dictionary = q[0]; var r := [place(w.a)]; for p in w.get("pts", []): r.append(v3(p) if p.size() == 3 else Vector3(p[0], movers[p[3]].y + p[1], p[2]))
	r.append(place(w.b)); if q[1]: r.reverse()
	return r
func hop(a: String, b: String) -> int:
	var q: Array = ways[a + ">" + b]; var w: Dictionary = q[0]; if not w.has("hop"): return -1
	return int(w.hop) if not q[1] else w.get("pts", []).size() - int(w.hop)
func to_edge(a: String, b: String) -> bool:                                    # not where the ruin lies before the edge
	var q: Array = ways[a + ">" + b]; var h := hop(a, b); if h <= 0 or not q[0].has("ruined"): return h > 0
	var n: int = q[0].get("pts", []).size(); return (q[0].ruined[0] if not q[1] else n - q[0].ruined[1]) > h
func jumps(a: String, b: String, i: int) -> bool: var q: Array = ways[a + ">" + b]; return i == hop(a, b) or (q[0].has("hop2") and i == (int(q[0].hop2) if not q[1] else q[0].pts.size() - int(q[0].hop2)))
func back_ok() -> bool:                                                        # is the ruin behind her still under water
	var q: Array = ways[way_from + ">" + way_to]; var w: Dictionary = q[0]; if not w.has("ruined"): return true
	var behind: bool = way_i > int(w.ruined[0]) if not q[1] else way_i > w.pts.size() - int(w.ruined[1]); return not behind or stands(w.get("pool")) >= w.ruin - 0.05
func hidden(p: Vector3) -> bool:                                               # the house's core stands between it and the eye
	var o := Vector2(p.x, p.z); var t := -o.dot(ev); return t > 0.0 and (o + ev * t).length() < 2.0 and p.y + (t - sqrt(maxf(0.0, 4.0 - (o + ev * t).length_squared()))) * 0.577 < 28.0
func _under() -> String:                                                      # the ruined part of a way, and the water gone from it
	if not way: return ""
	var q: Array = ways[way_from + ">" + way_to]; var w: Dictionary = q[0]; if not w.has("ruin"): return ""
	var i: int = way_i if not q[1] else w.get("pts", []).size() - way_i; var z: Array = w.get("ruined", [0, 99]); return "fall" if i >= z[0] and i <= z[1] and stands(w.get("pool")) < w.ruin - 0.12 else ""
func _meets() -> Array:                                                       # the heights at which something that floats stands level with her
	var r := []; if at == "in": return r
	for n in nexts(at):
		var a: Dictionary = places[at]; var b: Dictionary = places[n]; var m = b.get("on", a.get("on")); if m == null or (a.has("on") and b.has("on")): continue
		var y: float = (a if b.has("on") else b).y; var d: Dictionary = movers[m].d
		if d.kind == "float": if (d.get("pool") == null): r.append(y - LIFT)
		else: var f: Dictionary = movers[d.of].d; if f.get("pool") == null: r.append(d.top - y + f.low - LIFT)
	return r
func _came(n: String) -> void:
	since = now; got += 1; for t in trials.size(): if trials[t].start == n and t > trial: _reach(t)
	if n == "arch3" and way_from == "lift3" and trip.is_empty(): trip = ["door3"]
	if n == J.goal: at = "in"
	elif places[n].has("sluice") and trip.size() == 0 and want_sluice == n: _drain(n)
var want_sluice := ""
func _drain(n: String) -> void:                                               # she pulls the chain: the pool lets its water go
	var p: String = places[n].sluice; tug[p] = 0.0; want_sluice = ""; idle = 0.0
	if sea < pools[p].rim: since = now if full[p] else since; full[p] = false; print("SEA sluice %s" % p)
func _other(p: Vector2) -> bool:
	want_sluice = ""; var k := view().y / cam.size
	for n in places:
		if not places[n].has("sluice"): continue
		var sp: Vector3 = nodes["spout_" + places[n].sluice].position; var on_it := not hidden(sp) and p.distance_to(cam.unproject_position(sp)) < 0.8 * k; if on_it: for m in spots(): if m != at and not hidden(place(m)) and p.distance_to(cam.unproject_position(place(m) + Vector3(0, 0.5, 0))) < p.distance_to(cam.unproject_position(sp)): on_it = false      # the lion's mouth is the chain's other end
		if on_it or not hidden(place("pull_" + places[n].sluice)) and p.distance_to(cam.unproject_position(place("pull_" + places[n].sluice))) < 0.95 * k and (at == n or p.distance_to(cam.unproject_position(place(n) + Vector3(0, 0.5, 0))) > 0.55 * k):
			if at == n and not way: _drain(n)
			else: want_sluice = n; call_to(n)
			return true
	return false
func call_to(n: String) -> void: gap = []; idle = 0.0; super(n)
func _marked(n: String) -> void:
	want_sluice = ""; if not n.begins_with("pull_"): call_to(n); return
	for q in places:
		if places[q].get("sluice", "") == n.substr(5):
			if at == q and not way: _drain(q)
			else: want_sluice = q; call_to(q)
func _back_again() -> void:
	since = now - (8.0 if deaths > 1 else 0.0); look_to(trials[trial].bearing)
	for p in pools: full[p] = p in trials[trial].get("full", []) or home_sea >= pools[p].rim; kept[p] = float(pools[p].rim if full[p] else pools[p].bottom); over[p] = 0.0
func _centre() -> float: return cy
func _pace_of(to: String, i: int) -> float: return 11.0 if ways[way_from + ">" + way_to][0].has("inside") else super(to, i)
func _high() -> float: return (maxf(pos.y, minf(sea - 1.5, pos.y + 6.0)) if lost < 0.0 else maxf(home_sea, pos.y)) * 0.866 + 2.6      # the eye goes up with her, and with the sea over her
func sun_by() -> Vector3: return Vector3(ex.x * 2.7, cy / 0.866 + 6.5, ex.y * 2.7)
var was_way := false; var far := 0.0                                          # far: the eye stands back and sees the whole house, as the level begins and as it ends
func _process(dt: float) -> void:
	var h := minf(dt, 0.25); cy = lerpf(cy, _high(), 1.0 - exp(-h * 2.2)); if done: far = smoothstep(1.0, 6.5, end_t)
	elif far > 0.0:                                                             # first the whole house, still, with its name; then down to her, and only then the words
		if now > (2.9 if not held else 1.4): far = maxf(0.0, far - h / (3.4 if not held else 1.6))
		if far == 0.0: new_t = now; since = now
	super(dt); if way and not was_way: _follow()
	_gap(h); if helped and held and told != 0.0 and sv * told > 0.3: prog = now
	if mode == 2: shown = true; pointed = ""; turned = now                       # the finger always wins; the help brings its mark back into view only later
	if not shown and now - new_t > 4.6 and mode != 2: shown = true; if not way: look_to(trials[trial].bearing)
	was_way = way
func _eye(dt: float) -> void: var c := cy; var u := smoothstep(0.0, 1.0, far); size = lerpf(SIZE, 40.0 if not done else 31.0, u); cy = lerpf(c, 14.6 if not done else 17.5, u); super(dt); cy = c
const SIZE := 22.0

# ---- where she cannot go: the way she was sent shows in dots, and in red what is missing of it (a ledge still in ruins, a floor too high or too low, a place under the water)
var gap := []; var gap_k := ""; var gap_t := 9.0
func _gap(dt: float) -> void:
	var a := at; var b := ""; if not way and trip.size() > 0 and at != "in" and not open(at, trip[0]): b = trip[0]
	elif waits(): a = way_from; b = way_to
	if b == "" or lost >= 0.0 or done or far > 0.0 or auto: gap_k = ""
	elif gap_k != a + ">" + b or gap.is_empty(): gap_k = a + ">" + b; gap_t = 0.0
	gap_t += dt; if gap_k != "": gap = _dots(a, b)
func _dots(a: String, b: String) -> Array:
	var w: Dictionary = ways[a + ">" + b][0]; var back: bool = ways[a + ">" + b][1]; var r := road(a, b); var n: int = r.size() - 1; var z: Array = w.get("ruined", [0, n]); var v := stands(w.get("pool")); var broken: bool = w.has("ruin") and v < w.ruin - 0.05; var out := []; var red := false
	for i in n:
		var p: Vector3 = r[i]; var q: Vector3 = r[i + 1]; var j: int = i if not back else n - 1 - i; var bad: bool = (broken and j >= z[0] and j <= z[1]) or (jumps(a, b, i) and absf(p.y - q.y) > STEP + 0.05); var m := maxi(1, int(round(p.distance_to(q) / 0.42)))
		for e in m: var c := p.lerp(q, (e + 0.5) / m); var x := bad or water(c) - c.y > WADE + 0.04; red = red or x; out.append([c, x])
	if not red: for o in out: o[1] = true
	return out
var near_k := {}                                                                # where she can step now, from where she stands: a small quiet light, that comes as it comes level; and how high the water stands about her, a ring that fills
func _here(k: float) -> void:
	var on := []; if not way and at != "in" and trip.is_empty(): on = nexts(at).filter(func(n): return open(at, n) and not (mark_k > 0.2 and mark_what == "tap " + n))
	for n in nexts(at) if at != "in" else []: near_k[n] = move_toward(near_k.get(n, 0.0), 1.0 if n in on else 0.0, minf(get_process_delta_time(), 0.1) * 3.0)
	for n in near_k:
		var u: float = near_k[n]; if u <= 0.0 or n not in nexts(at) or hidden(place(n)): continue
		var up := spot_of(n).y - place(n).y > 0.3; mark.draw_set_transform(cam.unproject_position(spot_of(n)), 0.0, Vector2(1.0, 1.0 if up else 0.5)); var r := k * 0.13 * (1.0 + 1.1 * sin(PI * u)); mark.draw_circle(Vector2.ZERO, r + 3.0, Color(0.30, 0.16, 0.30, 0.30 * u), true, -1.0, true); mark.draw_circle(Vector2.ZERO, r, Color(1, 1, 1, 0.85 * u), true, -1.0, true)
	mark.draw_set_transform(Vector2.ZERO)
	var f := clampf((water(pos) - pos.y) / (WADE + 0.03), 0.0, 1.0); if f > 0.35 and breath <= 0.05 and not shelter(way_to if way else at): mark.draw_arc(cam.unproject_position(pos + Vector3(0, 0.7, 0)), 46.0, -PI * 0.5, -PI * 0.5 + TAU * f, 48, Color(1, 1, 1, 0.85 * smoothstep(0.35, 0.6, f)), 5.0, true)
func _draw_mark() -> void:
	super(); var k := view().y / cam.size; if not done and lost < 0.0 and far <= 0.0: _here(k)
	if gap_t > 2.4 or gap.is_empty(): return
	var al := smoothstep(0.0, 0.2, gap_t) * (1.0 - smoothstep(1.7, 2.4, gap_t)); var i := 0
	for o in gap:
		var p := cam.unproject_position(o[0] + Vector3(0, 0.10, 0)); var u := clampf(gap_t * 9.0 - i * 0.6, 0.0, 1.0); var rr: float = k * (0.105 if o[1] else 0.07) * u * (1.0 + (0.22 * sin(gap_t * 9.0) if o[1] else 0.0)); i += 1
		mark.draw_circle(p, rr + 3.0, Color(0.30, 0.16, 0.30, 0.45 * al * u), true, -1.0, true); mark.draw_circle(p, rr, Color(0.95, 0.27, 0.17, al * u) if o[1] else Color(1, 1, 1, al * u), true, -1.0, true)
func _follow() -> void:                                                       # she goes round the house, out of sight: the eye goes with her
	var p := place(way_to); var off := absf(wrapf(atan2(p.x, p.z) - PI * 0.25 - turn, -PI, PI)); if off > 1.15: look_to(rad_to_deg(atan2(p.x, p.z)))

# ---- what to do: at each new puzzle the door to reach and what there is to work with; the next step itself only to one who has been stuck for long (models/tower.json, help: it knows it from everywhere)
var new_t := -9.0; var since := 0.0; var helped := false; var pointed := ""; var turned := -9.0; var told := 0.0; var prog := -99.0
func _next() -> Array:
	var t: Dictionary = trials[trial]; var a := now - maxf(new_t, 2.6 if trial == 0 else -9.0); if a < 0.4 or far > 0.05: return ["", ""]
	if a < 4.6: return [t.aim, "tap " + t.mark]
	if a < 11.5: return [t.say, ""]
	if now - since < (12.0 if helped else float(t.wait)) or held or idle < (2.2 if now - prog < 9.0 else 7.0): return ["", ""]      # never while one is trying things; soon again only for one who does as it shows
	var m := _help(); if m == "": return ["", ""]
	helped = true; var w := m.split(" "); if w[0] == "sea": reach = clampf(absf(float(w[1]) - sea) * 0.866 / cam.size / 1.05, 0.03, 0.21)
	told = 0.0 if w[0] != "sea" else signf(float(w[1]) - sea); if w[0] == "sea": return ["", "up" if told > 0.0 else "down"]
	var n := "pull_" + w[1] if w[0] == "sluice" else w[1]; if pointed != n and now - turned > 7.0: pointed = n; var p := place(n); if absf(wrapf(atan2(p.x, p.z) - PI * 0.25 - turn, -PI, PI)) > 1.1: look_to(rad_to_deg(atan2(p.x, p.z)))
	return ["", "tap " + n]
func _help() -> String:
	var f := []; for p in J.pools.keys(): if full[p]: f.append(p)
	f.sort(); var s := snappedf(sea, 0.1); var best := ""; var bd := 0.21       # (the nearest of what it knows: a finger stops between two of its steps)
	for l in trials[trial].help.get(at + "|" + ",".join(f), []): var d := maxf(maxf(l[0] - s, s - l[1]), 0.0); if d < bd: bd = d; best = l[2]
	return "" if best == "lost" else best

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
		for t in range(trial, trial + 1 if OS.has_environment("ONLY") else trials.size()): moves.append_array(trials[t].solution)
		step = 0; beat_t = 0.0
	if done and end_t > 13.0 or (step >= moves.size() and not done and beat_t > 3.0): get_tree().quit()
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
