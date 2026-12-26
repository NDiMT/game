extends "res://world.gd"
# THE GREAT WOMAN IN THE SEA, the first level. The wish: Ione through the gate on her head, and she wakes. Her hands float on the sea, up and down, and carry
# Ione. The danger: the hand let down under her, and she slides into the water. When the sea comes over her balcony she goes in at her door till it has gone.
# x is where the great one faces, z to her right.

const FLOOR := 0.27; const TOP := 8.16; const MID := -0.14
const GATE_ON := Vector3(-0.172, 8.47, -0.328); const GATE_AT := Vector3(-0.320, 8.47, 0.129); const GATE_IN := Vector3(-1.271, 8.47, -0.181)      # where she steps onto the gate's floor, before its opening, lost in its light (tools/gate.py prints them)

class Arm:                                                                    # one arm, sleeve and hand: made ready for every height of the palm (tools/arms.py), here only looked up
	var low := 0.0; var top := 0.0; var at := []; var m: ShaderMaterial; var S: Vector3; var e: Vector3; var w: Vector3; var palm: Vector3; var tip: Vector3; var side: Vector3; var cuff: Vector3; var nail: Vector3; var heel: Vector3
	static func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
	func make(J: Dictionary, file: String, mt: ShaderMaterial) -> MeshInstance3D:
		low = J.low; top = J.top; m = mt
		for q in J.at: var o := {}; at.append(o); for k in q: o[k] = v3(q[k])
		var b := FileAccess.get_file_as_bytes(file); var hd := b.slice(0, 16).to_int32_array(); var n := hd[0]; var W := 1024; var o := 16; var ix := b.slice(o, o + hd[1] * 12).to_int32_array(); o += hd[1] * 12; var kd := b.slice(o, o + n * 4).to_float32_array(); o += n * 4; var px := W * hd[2] * hd[3]
		var lo := [0, 0, 0]; var ly := [9.0, 9.0, 9.0]      # what hangs lowest, there the drops fall from: of the sleeve and of the hand as the arm hangs, of the hand as it is held out
		for i in n:
			for k in 3: var y := b.decode_half(o + (i + (12 * hd[2] * W if k == 2 else 0)) * 8 + 2); if y < ly[k] and (kd[i] > 0.5) == (k > 0): ly[k] = y; lo[k] = i
		for f in at.size(): for k in 3: var j: int = o + (f * hd[2] * W + lo[k]) * 8; at[f][["cuff", "nail", "heel"][k]] = at[f].e + Vector3(b.decode_half(j), b.decode_half(j + 2), b.decode_half(j + 4))
		m.set_shader_parameter("pos_t", ImageTexture.create_from_image(Image.create_from_data(W, hd[2] * hd[3], false, Image.FORMAT_RGBAH, b.slice(o, o + px * 8)))); o += px * 8; m.set_shader_parameter("nor_t", ImageTexture.create_from_image(Image.create_from_data(W, hd[2] * hd[3], false, Image.FORMAT_RGBA8, b.slice(o, o + px * 4)))); m.set_shader_parameter("rows", hd[2]); m.set_shader_parameter("tint", int(J.tint))
		var v := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); v.resize(n); u.resize(n); u2.resize(n)
		m.set_shader_parameter("a_up", at[0].S - at[0].e); m.set_shader_parameter("a_low", at[0].w - at[0].e)
		for i in n: u[i] = Vector2(kd[i], 0); u2[i] = Vector2(i % W, i >> 10)
		for i in range(0, ix.size(), 3): var t := ix[i]; ix[i] = ix[i + 1]; ix[i + 1] = t
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_TEX_UV2] = u2; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var g := MeshInstance3D.new(); g.mesh = me; g.material_override = m; g.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24)); return g
	func spot(k: String, h: float) -> Vector3: var x := (clampf(h, low, top) - low) / (top - low) * (at.size() - 1); var i := mini(int(x), at.size() - 2); return at[i][k].lerp(at[i + 1][k], x - i)      # where the rules have it, with the palm just so high
	func pose(h: float) -> void:
		var x := (clampf(h, low, top) - low) / (top - low) * (at.size() - 1); var i := mini(int(x), at.size() - 2); var t := x - i; var a: Dictionary = at[i]; var b: Dictionary = at[i + 1]
		S = a.S.lerp(b.S, t); e = a.e.lerp(b.e, t); w = a.w.lerp(b.w, t); palm = a.palm.lerp(b.palm, t); tip = a.tip.lerp(b.tip, t); side = a.side.lerp(b.side, t); cuff = a.cuff.lerp(b.cuff, t); nail = a.nail.lerp(b.nail, t); heel = a.heel.lerp(b.heel, t)
		m.set_shader_parameter("f0", i); m.set_shader_parameter("f1", i + 1); m.set_shader_parameter("ft", t); m.set_shader_parameter("e0", a.e); m.set_shader_parameter("e1", b.e)

var L := Arm.new(); var R := Arm.new(); var pl := -1.25; var pr := -1.25; var great: ShaderMaterial; var gate: ShaderMaterial; var drip_m: ShaderMaterial; var wake := 0.0; var stones: Node3D

func _build() -> void:
	mid = Vector2(-0.6, -0.07); var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/arms.json"))
	var b := model("res://models/great.glb"); great = mat("great"); for n in ["stone", "alive", "open", "shade"]: great.set_shader_parameter(n + "_t", load("res://tex/%s.webp" % n))
	for g in meshes(b): g.material_override = great; g.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24))
	stones = preload("res://round.gd").new(); add_child(stones); stones.make(self)      # ROCKS
	b = model("res://models/gate.glb"); gate = mat("gate"); for g in meshes(b): g.material_override = gate
	for q in [[L, "l"], [R, "r"]]: var am := mat("arm"); am.set_shader_parameter("ball_t", load("res://tex/ball.png")); add_child(q[0].make(J[q[1]], "res://models/arm_%s.bin" % q[1], am))
	pl = L.low; pr = R.low; top = L.top - LIFT
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var dq := QuadMesh.new(); dq.size = Vector2(2, 2); mm.mesh = dq; mm.instance_count = 40; for i in 40: mm.set_instance_transform(i, Transform3D())
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; drip_m = mat("drip"); drip_m.render_priority = 1; mi.material_override = drip_m; mi.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24)); add_child(mi)
func _on() -> void:                                                          # she is awake: on to the great building
	if FileAccess.file_exists("res://models/tower.glb"): get_tree().change_scene_to_file("res://tower.tscn")
	else: super()
func _begin() -> void: froths = true; at = "balcony"; home = "door"; again = ""; title.text = "Wake her."; sea_m.set_shader_parameter("shore_t", load("res://tex/shore.png"))
var rl := Ride.new(); var rr := Ride.new(); var hp: Vector3; var hs: Vector3; var ht: Vector3      # (palm, side and tip of her hand as the rules have them; L.palm is where it is seen)
func _float(q: Ride, m: Arm, y: float, dt: float) -> float:                    # how a hand is seen to float: it rides the swell, lags a little behind the sea as it goes fast and swings back as it stops, gives under Ione; at the end of its way it comes to rest softly. (It is the whole arm that moves so: its poses are ready for every height)
	var j := q.moved(y, dt); if (y <= m.low or y >= m.top) and absf(j) > 0.4: q.v.y += clampf(-j * 0.05, -0.30, 0.30)
	var afloat := smoothstep(0.35, 0.0, absf(y - sea - LIFT)) if not done else 0.0; q.go(Vector3(0, afloat * swell(Vector2(m.palm.x, m.palm.z)) * 0.8 - 0.10 * q.run - 0.045 * q.on + soft(sea + LIFT, m.low, m.top) * float(not done), 0), 6.0, 0.36, dt); return y + clampf(q.x.y, -0.22, 0.22)
func _carry(dt: float) -> void:                                              # her hands float on the sea
	if not done: pl = clampf(sea + LIFT, L.low, L.top); pr = clampf(sea + LIFT, R.low, R.top)
	hp = L.spot("palm", pl); hs = L.spot("side", pl); ht = L.spot("tip", pl); _misses(dt); rl.on = move_toward(rl.on, 1.0 if bears == "hand" else 0.0, dt * 5.0); L.pose(_float(rl, L, pl, dt)); R.pose(_float(rr, R, pr, dt)); great.set_shader_parameter("arm", PackedVector3Array([L.S, L.e, L.w, R.S, R.e, R.w]))
func place(n: String) -> Vector3:
	match n:
		"balcony": return Vector3(1.24, FLOOR, MID)
		"door": return Vector3(0.36, FLOOR - 0.06, MID)      # (far enough in that her head is within the robe, not over the arch)
		"hand": return hp
		"gate": return GATE_AT
	return GATE_IN
func spots() -> Array: return ["balcony", "hand", "gate"]
func near(n: String) -> Array: return [L.palm + Vector3(0, 0.5, 0), L.tip] if n == "hand" else [place(n) + Vector3(0, 0.5, 0)]
func nexts(n: String) -> Array: return {"door": ["balcony"], "balcony": ["hand", "door"], "hand": ["balcony", "gate"], "gate": ["in"]}.get(n, [])
func shelter(n: String) -> bool: return n == "door"
func open(a: String, b: String) -> bool:                                      # onto her hand and off it only while it lies level with the floor, its palm still flat, and does not rush past; out of the door only when the balcony is dry
	if a != "hand" and b != "hand": return (a + b) in ["balconydoor", "gatein"] or (a + b == "doorbalcony" and sea < FLOOR + 0.25)
	var o := b if a == "hand" else a; return pl > FLAT and pl < FLOOR + STEP and absf(sv) < 3.0 if o == "balcony" else pl > TOP - STEP
func road(a: String, b: String) -> Array:                                     # her way, read anew each moment: it goes with the hand; one stretch of it is the step over the water
	if a != "hand" and b != "hand": return [place(a), place(b)]
	var edge := Vector3(1.24, FLOOR, MID - 0.50); var o := b if a == "hand" else a; var r := [place(o), edge, hs.lerp(edge, miss), hp] if o == "balcony" else [GATE_AT, GATE_ON, ht.lerp(hp, 0.2), hp]
	if a == "hand": r.reverse()
	return r
func bearer(a: String, b: String, i: int) -> String: return "hand" if ((a == "hand" and i < 2) or (b == "hand" and i > 1)) and miss == 0.0 else ""
func rests(n: String) -> String: return "hand" if n == "hand" else ""
func ride(m: String, _p: Vector3) -> Vector3: return L.palm - hp if m == "hand" else Vector3.ZERO
func alight(_m: String, _p: Vector3, k: float) -> void: rl.v.y -= 0.42 * k
func thinks() -> Vector3: return GATE_AT + Vector3(0, 0.8, 0) if at == "hand" else (L.palm if at == "balcony" else NOWHERE)
func hop(a: String, b: String) -> int: return 1 if a == "hand" or b == "hand" else -1
func on_hand() -> bool: return at == "hand" if not way else (way_from == "hand" and (way_i == 0 or waits())) or (way_to == "hand" and way_i == 2 and miss == 0.0)
func _came(n: String) -> void:
	if n == "gate": trip = ["in"]
func _pace_of(to: String, i: int) -> float: return 0.8 if to == "in" else super(to, i)
const FLAT := 0.08; const TIPS := -0.10      # her palm, by its height: down to FLAT it lies level enough to step on; from there it turns down, under TIPS nobody stands on it
var slid := 0.0; var miss := 0.0
func _misses(dt: float) -> void:                                              # the hand gone from under her leap before she is half way over: she comes down on the edge she left
	var over := way and way_from + way_to == "balconyhand" and way_i > 0; var goes := over and way_i == 1 and way_u > 0.0 and way_u < 0.65 and (absf(pl - FLOOR) > 0.9 or pl < TIPS); miss = minf(miss + dt * 6.0, 1.0) if goes or miss > 0.0 else 0.0
	if miss > 0.0 and way_i == 2: way_i = 1; way_u = 0.0; miss = 0.0; tail = []
	if not over: miss = 0.0
func _under() -> String:
	var slip := smoothstep(0.15, TIPS, pl) if on_hand() else 0.0; slid = maxf(0.0, slid + get_process_delta_time() * (slip - 0.3)); body.fear = slip; axis = Vector3(0, 0, -1); lean = lerpf(lean, slip * (0.10 + 0.13 * sin(now * 5.5)), 1.0 - exp(-get_process_delta_time() * 10.0)); seen += Vector3(sin(yaw), -0.15, cos(yaw)) * 0.26 * slip * slip      # the palm turns down under her: her arms go out, her feet slide toward its edge
	return "slip" if on_hand() and (pl < TIPS or slid > 0.5) else ""
func _face() -> float: return 0.75 if held else 1.15 if at == "balcony" else (0.7 if pl < 5.0 else -1.2)
func _meets() -> Array: return [FLOOR - LIFT] if at in ["balcony", "door"] or (at == "hand" and pl < 0.15) else []
func _centre() -> float: var u := clampf((sea + 1.6) / 9.6, 0.0, 1.0); return lerpf(lerpf(0.35, 5.6, u * u * (3.0 - 2.0 * u) * 0.5 + u * 0.5), 5.9, smoothstep(0.0, 1.0, zoom))
func _back_again() -> void: pl = L.low; yaw = PI * 0.5; trip = ["balcony"]; trip_t = 0.0

func _more() -> void:
	sea_m.set_shader_parameter("sunk", smoothstep(0.02, 0.12, absf(pl - clampf(sea + LIFT, L.low, L.top))) * smoothstep(6.8, 7.4, sea))
	sea_m.set_shader_parameter("bare", Vector4(R.S.x, 0.0, R.S.z, 0.7 * smoothstep(4.45, 4.95, sea) * smoothstep(5.75, 5.35, sea)) if sea > 3.0 else Vector4(R.palm.x, 0.0, R.palm.z, 0.6 * smoothstep(0.9, 0.3, absf(sea - R.palm.y))))      # thin foam about a small thing just going under: the top of her shoulder, her free hand
	drip_m.set_shader_parameter("em", PackedVector3Array([L.nail, L.cuff, L.heel, R.nail, R.cuff, R.heel, Vector3(1.64, 0.08, 0.46), Vector3(1.63, 0.08, -0.45), Vector3(1.22, 0.08, 0.47), Vector3(-2.35, 4.26, 0.84)]))      # what the drops fall from: her nails, cuffs and hands' heels, the balcony's corners, her veil's hem
	var into := clampf((GATE_AT - seen).dot((GATE_AT - GATE_IN).normalized()), 0.0, 1.1) if pos.y > 8.3 else 0.0; var gl := smoothstep(0.08, 0.92, into); hero_m.set_shader_parameter("glow", gl); gate.set_shader_parameter("lit", 1.0 + 0.25 * gl); great.set_shader_parameter("wake", wake)
	stones.give(self)      # ROCKS
	for m in [great, gate, L.m, R.m]: m.set_shader_parameter("flow", flow); m.set_shader_parameter("foot", Vector4(seen.x, seen.y, seen.z, 0.42 if lost < 0.0 else 0.01))

func _sea_end(dt: float) -> void: sea = lerpf(sea, TOP + 0.15 + 0.03 * sin(now * 0.9), 1.0 - exp(-dt * 1.6))
func _finish(dt: float) -> void:
	if not done and at == "in": done = true; held = false; end_t = 0.0; hero.visible = false; mode = 0; eye_to = turn + wrapf(-turn, -PI, PI); print("SEA end")
	if not done: return
	end_t += dt; var t := end_t; if t > 12.8 and not auto: set_process(false); _on.call_deferred(); return      # and by itself on to the next
	clear = smoothstep(0.4, 3.0, t); zoom = clampf((t - 0.5) / 4.5, 0.0, 1.0); wake = smoothstep(2.2, 2.9, t)
	pl += clampf((7.35 - pl) * (1.0 - exp(-dt * 3.0 * smoothstep(0.2, 2.4, t))), -4.0 * dt, 4.0 * dt)                              # awake, she moves by herself: her hand comes down beside her face
	if t > 5.6 and t < 5.95: wake = 1.0 - sin((t - 5.6) / 0.35 * PI)
	white.modulate.a = smoothstep(8.0, 10.0, t) * 0.97; logo.modulate.a = smoothstep(9.4, 10.6, t)
var takes := 1.08; var drawn := 0.0; var from := 0.0                          # how far the sea goes for a stroke copied from the one that is drawn: at first for an easy finger; then as this finger did it, hasty or long
func _press(p: Vector2) -> void: super(p); from = want; drawn = reach - 18.0 / view().y if mark_k > 0.5 and mark_what in ["up", "down"] else 0.0
func _release(p: Vector2) -> void:
	if held and mode == 1 and drawn > 0.0: takes = clampf(absf(want - from) * 0.866 / cam.size / drawn, 1.0, 2.4)
	super(p)
func _why() -> String: return "The sea went over her head." if how == "drown" else "Her hand went down."
var shown := ["", ""]                                                         # what the screen says now. It stays till it is done: a look round, or a stroke that is not yet enough, neither takes it away nor brings it again
func _next() -> Array:
	if mode != 2 and absf(tv) < 0.2 or shown[1] == "round" and not _behind(): shown = _tell()
	return shown
func _behind() -> bool: return absf(wrapf(turn - 0.87, -PI, PI)) > 1.85         # from there neither the hand nor Ione is seen
func _long(t: float, what: String) -> bool: return idle > t or shown[1] == what
func _tell() -> Array:
	if _behind() and not (at == "hand" and open("hand", "gate")): return ["Drag sideways", "round"] if _long(0.3, "round") else ["", ""]
	if not held or mark_k < 0.05: reach = clampf(absf((top if at == "hand" else FLOOR - LIFT) - sea) * 0.866 / cam.size / takes + 18.0 / view().y, 0.032, 0.30)      # the stroke that is drawn is as long as it must be: copied, it brings the sea where it is to be (18: so far the finger goes before it takes the sea)
	if at in ["balcony", "door"] and way: return ["", ""] if absf(sea - FLOOR + LIFT) < STEP else ["Drag up", "up"] if sea < FLOOR - LIFT else ["Drag down", "down"]      # (she waits at the edge for the hand)
	if at in ["balcony", "door"]:
		if sea > FLOOR - LIFT + STEP: return ["Drag down", "down"] if _long(0.7, "down") else ["", ""]
		if open("balcony", "hand"): return ["Tap her hand", "tap:hand"]
		return ["Drag up", "up"] if _long(0.3 if not taught.has("hand") else 2.5, "up") else ["", ""]
	if at == "hand":
		if open("hand", "gate"): return ["Tap the gate", "tap:gate"]
		if _long(0.3 if not taught.has("gate") else 2.5, "up"): return ["Drag up", "up"]
	return ["", ""]
func _teach(dt: float) -> void: super(dt); title.modulate.a = move_toward(title.modulate.a, 0.0 if (at != "balcony" and at != "door") or done else title.modulate.a, dt * 1.2)
func _pose(q: Dictionary) -> void: wake = q.get("wake", 0.0)

func _pull_to(to: float, k := 1.0) -> bool:                                   # (plays itself: the finger goes on till the sea is there)
	var c := Vector2(view().x * 0.6, view().y * 0.5); if not held: _press(c); moved = 18.0; mode = 1
	pull += clampf((to - want) * view().y * 0.866 / cam.size * 0.5, -0.02 * view().y * k, 0.02 * view().y * k); idle = 0.0; return absf(sea - to) < 0.12
func _auto(dt: float) -> void:                                                # auto: the way; sway: the sea down and up again on it; fall, drown: the ways to go wrong first; monkey: a careless thumb
	beat_t += dt; if play == "monkey": _monkey(); return
	match beat:
		0: if beat_t > 3.2: _beat()
		1: if _pull_to(5.0 if play == "drown" else FLOOR - LIFT): _release(press_at + Vector2(0, 99)); _beat()
		2:
			if play == "drown" and beat_t > 2.0: play = "auto"; beat = 0; _beat()
			elif play != "drown" and beat_t > 1.0: _tap(cam.unproject_position(L.palm)); _beat()
		3: if not way and at == "hand" and beat_t > 0.8: beat = 3 if play != "fall" else 29; _beat()
		4: if _pull_to(top): _release(press_at + Vector2(0, 99)); _beat()
		5:
			if play == "sway" and beat_t > 1.0: beat = 39; _beat()
			elif beat_t > 1.2: _tap(cam.unproject_position(place("gate") + Vector3(0, 0.5, 0))); _beat()
		6: if done: beat = 9; _beat()
		10: if beat_t > 12.0: get_tree().quit()
		30: _pull_to(-3.0); if lost >= 0.0: play = "auto"; beat = 31; held = false
		31: if lost < 0.0 and not way and at == "balcony": beat = 0; _beat()
		40: if _pull_to(3.0, 0.5): _release(press_at + Vector2(0, 99)); _beat()
		41: if beat_t > 2.0: play = "auto"; beat = 3; _beat()
func _beat() -> void: beat += 1; beat_t = 0.0; print("SEA beat %d t %.1f sea %.2f l %.2f at %s" % [beat, now, sea, pl, at])
var mk_p := Vector2.ZERO; var mk_v := Vector2.ZERO; var mk_n := 0
func _monkey() -> void:
	var s := view(); if beat_t > 0.0 and not held and randf() < 0.1: mk_p = Vector2(randf() * s.x, randf() * s.y); mk_v = Vector2(randf_range(-14, 14), randf_range(-26, 26)); _press(mk_p); mk_n += 1
	elif held:
		mk_p += mk_v * randf(); _drag(mk_p)
		if randf() < 0.06: _release(mk_p)
	if not way and lost < 0.0 and randf() < 0.05: _tap(cam.unproject_position([L.palm, place("gate"), place("balcony")].pick_random()))
	assert(is_finite(sea) and pos.is_finite() and sea >= rest - 0.2 and sea <= 8.4 and pos.length() < 30.0, "the sea or Ione is lost for good")
	if done or now > 400.0: print("SEA monkey: strokes %d, lost %d, %.0f s, done %s, at %s" % [mk_n, deaths, now, done, at]); get_tree().quit()
