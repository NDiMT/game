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
		m.set_shader_parameter("pos_t", ImageTexture.create_from_image(Image.create_from_data(W, hd[2] * hd[3], false, Image.FORMAT_RGBAH, b.slice(o, o + px * 8)))); o += px * 8; m.set_shader_parameter("nor_t", ImageTexture.create_from_image(Image.create_from_data(W, hd[2] * hd[3], false, Image.FORMAT_RGBA8, b.slice(o, o + px * 4)))); m.set_shader_parameter("rows", hd[2])
		var v := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); v.resize(n); u.resize(n); u2.resize(n)
		m.set_shader_parameter("a_up", at[0].S - at[0].e); m.set_shader_parameter("a_low", at[0].w - at[0].e)
		for i in n: u[i] = Vector2(kd[i], 0); u2[i] = Vector2(i % W, i >> 10)
		for i in range(0, ix.size(), 3): var t := ix[i]; ix[i] = ix[i + 1]; ix[i + 1] = t
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_TEX_UV2] = u2; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var g := MeshInstance3D.new(); g.mesh = me; g.material_override = m; g.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24)); return g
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
func _begin() -> void: at = "balcony"; home = "door"; again = ""; title.text = "Wake her."; sea_m.set_shader_parameter("shore_t", load("res://tex/shore.png"))
func _carry(_dt: float) -> void:                                              # her hands float on the sea
	if not done: pl = clampf(sea + LIFT, L.low, L.top); pr = clampf(sea + LIFT, R.low, R.top)
	L.pose(pl); R.pose(pr); great.set_shader_parameter("arm", PackedVector3Array([L.S, L.e, L.w, R.S, R.e, R.w]))
func place(n: String) -> Vector3:
	match n:
		"balcony": return Vector3(1.24, FLOOR, MID)
		"door": return Vector3(0.62, FLOOR, MID)
		"hand": return L.palm
		"gate": return GATE_AT
	return GATE_IN
func spots() -> Array: return ["balcony", "hand", "gate"]
func near(n: String) -> Array: return [L.palm + Vector3(0, 0.5, 0), L.tip] if n == "hand" else [place(n) + Vector3(0, 0.5, 0)]
func nexts(n: String) -> Array: return {"door": ["balcony"], "balcony": ["hand", "door"], "hand": ["balcony", "gate"], "gate": ["in"]}.get(n, [])
func shelter(n: String) -> bool: return n == "door"
func open(a: String, b: String) -> bool:                                      # onto her hand and off it only while it lies level with the floor
	if a != "hand" and b != "hand": return (a + b) in ["doorbalcony", "balconydoor", "gatein"]
	var o := b if a == "hand" else a; return absf(pl - FLOOR) < STEP if o == "balcony" else pl > TOP - STEP
func road(a: String, b: String) -> Array:                                     # her way, read anew each moment: it goes with the hand; one stretch of it is the step over the water
	if a != "hand" and b != "hand": return [place(a), place(b)]
	var o := b if a == "hand" else a; var r := [place(o), Vector3(1.24, FLOOR, MID - 0.50), L.side, L.palm] if o == "balcony" else [GATE_AT, GATE_ON, L.tip.lerp(L.palm, 0.2), L.palm]
	if a == "hand": r.reverse()
	return r
func hop(a: String, b: String) -> int: return 1 if a == "hand" or b == "hand" else -1
func on_hand() -> bool: return at == "hand" if not way else (way_from == "hand" and (way_i == 0 or waits())) or (way_to == "hand" and way_i == 2)
func _came(n: String) -> void:
	if n == "gate": trip = ["in"]
func _pace_of(to: String, i: int) -> float: return 0.8 if to == "in" else super(to, i)
func _under() -> String:
	var slip := smoothstep(0.12, -0.32, pl) if on_hand() else 0.0; lean = lerpf(lean, slip * (0.34 + 0.07 * sin(now * 11.0)), 0.2); axis = Vector3(0, 0, -1)
	return "slip" if on_hand() and pl < -0.32 else ""
func _face() -> float: return 0.75 if held else 1.15 if at == "balcony" else (0.7 if pl < 5.0 else -1.2)
func _meets() -> Array: return [FLOOR - LIFT] if at in ["balcony", "door"] else []
func _centre() -> float: var u := clampf((sea + 1.6) / 9.6, 0.0, 1.0); return lerpf(lerpf(0.35, 5.6, u * u * (3.0 - 2.0 * u) * 0.5 + u * 0.5), 5.9, smoothstep(0.0, 1.0, zoom))
func _back_again() -> void: pl = L.low; yaw = PI * 0.5; trip = ["balcony"]; trip_t = 0.0

func _more() -> void:
	sea_m.set_shader_parameter("sunk", smoothstep(0.02, 0.12, absf(pl - clampf(sea + LIFT, L.low, L.top))) * smoothstep(6.8, 7.4, sea))
	sea_m.set_shader_parameter("bare", Vector4(R.S.x, 0.0, R.S.z, 0.7 * smoothstep(4.45, 4.95, sea) * smoothstep(5.75, 5.35, sea)) if sea > 3.0 else Vector4(R.palm.x, 0.0, R.palm.z, 0.6 * smoothstep(0.9, 0.3, absf(sea - R.palm.y))))      # thin foam about a small thing just going under: the top of her shoulder, her free hand
	drip_m.set_shader_parameter("em", PackedVector3Array([L.nail, L.cuff, L.heel, R.nail, R.cuff, R.heel, Vector3(1.64, 0.08, 0.46), Vector3(1.63, 0.08, -0.45), Vector3(1.22, 0.08, 0.47), Vector3(-2.35, 4.26, 0.84)]))      # what the drops fall from: her nails, cuffs and hands' heels, the balcony's corners, her veil's hem
	var into := clampf((GATE_AT - pos).dot((GATE_AT - GATE_IN).normalized()), 0.0, 1.1) if pos.y > 8.3 else 0.0; var gl := smoothstep(0.08, 0.92, into); hero_m.set_shader_parameter("glow", gl); gate.set_shader_parameter("lit", 1.0 + 0.25 * gl); great.set_shader_parameter("wake", wake)
	stones.give(self)      # ROCKS
	for m in [great, gate, L.m, R.m]: m.set_shader_parameter("flow", flow); m.set_shader_parameter("foot", Vector4(pos.x, pos.y, pos.z, 0.42 if lost < 0.0 else 0.01))

func _sea_end(dt: float) -> void: sea = lerpf(sea, TOP + 0.15 + 0.03 * sin(now * 0.9), 1.0 - exp(-dt * 1.6))
func _finish(dt: float) -> void:
	if not done and at == "in": done = true; held = false; end_t = 0.0; hero.visible = false; print("SEA end")
	if not done: return
	end_t += dt; var t := end_t; if t > 12.8 and not auto: set_process(false); _on.call_deferred(); return      # and by itself on to the next
	clear = smoothstep(0.4, 3.0, t); zoom = clampf((t - 0.5) / 4.5, 0.0, 1.0); wake = smoothstep(2.2, 2.9, t); turn = lerp_angle(turn, 0.0, 1.0 - exp(-dt * 1.2)); tv = 0.0
	pl = lerpf(pl, 7.35, smoothstep(0.2, 3.0, t))                              # awake, she moves by herself: her hand comes down beside her face
	if t > 5.6 and t < 5.95: wake = 1.0 - sin((t - 5.6) / 0.35 * PI)
	white.modulate.a = smoothstep(8.0, 10.0, t) * 0.97; logo.modulate.a = smoothstep(9.4, 10.6, t)
func _next() -> Array:
	if at in ["balcony", "door"] and way: return ["Drag up", "up"] if sea < FLOOR - LIFT else ["Drag down", "down"]      # (she waits at the edge for the hand)
	if at in ["balcony", "door"]:
		if sea > FLOOR - LIFT + STEP: return ["Drag down", "down"] if idle > 0.7 else ["", ""]
		if open("balcony", "hand"): return ["Tap her hand", "tap:hand"] if absf(sv) < 5.0 or hint.ends_with("tap:hand") else ["", ""]
		return ["Drag up", "up"] if idle > (0.3 if not taught.has("hand") else 2.5) else ["", ""]
	if at == "hand":
		if open("hand", "gate"): return ["Tap the gate", "tap:gate"]
		if idle > (0.3 if not taught.has("gate") else 2.5): return ["Drag up", "up"]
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
