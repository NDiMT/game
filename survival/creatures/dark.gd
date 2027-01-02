extends RefCounted
## The thing in the dark. Only for the eyes of this machine: who is hurt and when is me.gd's (me.dark, seconds in full darkness).
## The hand: 0.0 s one slow beat in the ground. 1.5 s: five lights come down in a curve outside reach, as many lit as there are living players, one always out. 3.8 s they close. Any light: it draws back like somebody who walked into the wrong room. Friends in the dark have theirs, seen from here.
##   creatures.hush(secs, at): it comes to the edge of the light at `at`, and looks up. On a deep night it comes as near as the edge of the firelight and waits there.
const M := preload("res://core/mesh.gd")
const Moves := preload("res://creatures/moves.gd")
var game: Node
var all_: Node
var mat: ShaderMaterial
var node: MultiMeshInstance3D
var halo: MultiMeshInstance3D
var hands := {}                                                 # who -> {"t" seconds in the dark, "near" 0..1, "yaw", "gone", "said"}
var lights: Array = []                                          # [[Vector3, strength], ...] of this frame
var _halo := PackedFloat32Array()
func setup(g: Node, c: Node) -> void: game = g; all_ = c; hands.clear()
static func finger() -> ArrayMesh:                                # a tube of rings; the shader bends it
	var p := PackedVector3Array(); var x := PackedInt32Array(); const R := 18; const S := 9
	for i in R + 1: for j in S: var a := j * TAU / S; p.append(Vector3(cos(a), pow(float(i) / R, 1.5), sin(a)))
	for i in R: for j in S: var a := i * S + j; var b := i * S + (j + 1) % S; x.append_array([a, a + S, b, b, a + S, b + S])
	var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = p; l[Mesh.ARRAY_INDEX] = x; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); m.custom_aabb = AABB(Vector3.ONE * -12.0, Vector3.ONE * 24.0); return m
func _make(pic: Node) -> void:
	if node or not pic or not pic.has_method("quad"): return
	mat = ShaderMaterial.new(); mat.shader = load("res://creatures/finger.gdshader"); mat.render_priority = 2
	node = pic.put(finger(), PackedFloat32Array(), "thing"); node.material_override = mat; halo = pic.put(pic.quad(), PackedFloat32Array(), "spark"); pic.show_(node, false); pic.show_(halo, false)
## One of each of my shaders, to be thrown away again when they are ready
func warm(pic: Node, body: RefCounted) -> Array:
	_make(pic); var o := []
	for q: Array in [[M.get_("creatures/mesh/nib"), body.mat, 1, 0.1], [M.get_("creatures/mesh/nib"), body.cast, 2, 0.1], [finger(), mat, 1, 0.02]]:
		var i := MultiMeshInstance3D.new(); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.use_custom_data = true; m.mesh = q[0]; m.instance_count = 1; m.buffer = M.one(Transform3D(Basis().scaled(Vector3.ONE * q[3])), Color.WHITE, Color(0, 0.5, 0.5, 0)); i.multimesh = m; i.material_override = q[1]; i.layers = q[2]; i.extra_cull_margin = 16000.0; pic.cam.get_parent().add_child(i); o.append(i)
	return o
func _up() -> float: return game.eye.yaw                         # the far side of the picture
func _dir(a: float) -> Vector3: return Vector3(-sin(a), 0, -cos(a))
func tick(dt: float) -> void:
	lights.clear(); var c: float = game.world.clock; var night: bool = game.time.part(c) == "night"; var living := 0; for k: String in game.players: if not game.players[k].dead: living += 1
	var buf := PackedFloat32Array(); _halo.clear(); var seen := {}
	if all_.quiet() and all_._hush_at is Vector3: _hand(buf, "hush", all_._hush_at + _dir(_up() + 0.5) * 1.2, 1.0, living, dt, 0.75, 1.0); seen.hush = true
	else:
		for k: String in game.players:
			var q: Dictionary = game.players[k]; if q.p.distance_to(game.me.p) > 30.0 or game.under(q.p): continue
			var h: Dictionary = hands.get(k, {"t": 0.0, "near": 0.0, "gone": 9.0, "on": false, "said": 0}); hands[k] = h; var mine: bool = k == game.link.me; var dark: bool = night and not q.dead and not q.get("mercy", false) and (game.me.dark > 0.0 if mine else game.light_at(q.p) <= 0.0)
			if dark:
				if not h.on: h.on = true; h.t = 0.0; h.said = 0; h.yaw = _up() + 0.35 * (1.0 if hash(k) % 2 else -1.0); if mine: _snd("hand_beat", q.p)
				h.t = game.me.dark if mine else h.t + dt; h.gone = 0.0
				if h.t > 1.5 and mine and h.said < 5 and h.t > 1.5 + h.said * 0.22: h.said += 1; if h.said <= living: _snd("hand_light", q.p, 0.5 + 0.1 * h.said)
				var grace: float = float(game.data.day.fire.dark_grace) + (float(game.me.skill("dark_grace", 0.0)) if mine else 0.0); var s: float = h.t; var late := grace - 1.2; var want := 0.0
				if s > 1.5: want = 0.62 * smoothstep(1.5, 2.6, s) + 0.38 * smoothstep(late, grace, s)
				h.grab = maxf(0.0, h.get("grab", 0.0) - dt); if mine and h.get("was", 0.0) > h.t + 1.0: h.grab = 0.7                                                  # it has closed
				h.was = h.t; h.near = lerpf(h.near, want if h.grab <= 0.0 else 1.25, minf(1.0, dt * (14.0 if h.grab > 0.0 else 3.0)))
			elif h.on: h.on = false; h.gone = 0.0; if h.near > 0.25 and mine: _snd("hand_sorry", q.p)
			if not dark: h.gone += dt; if h.gone > 0.4: h.near = move_toward(h.near, 0.0, dt * 1.1)                                                         # stands there a moment, like somebody in the wrong room
			if h.near > 0.02: _hand(buf, k, q.p, h.near, living if dark else maxi(0, living - int(h.gone * 7.0)), dt, clampf(h.near * 1.6, 0.0, 1.0), h.near)
			elif mine and night and game.time.deep(c) and not dark: _waits(buf, living, dt)
	node_(node, buf)
func _waits(buf: PackedFloat32Array, living: int, dt: float) -> void:      # a deep night: at the edge of the firelight, and no further
	var l: Array = all_.mind.light(game.me.p); if l.is_empty() or l[1] < 3.0: return
	var into: float = game.time.into(game.world.clock); var a: float = sin(into * 0.05) * 0.9; var s := smoothstep(8.0, 16.0, into) * smoothstep(0.0, 6.0, game.time.left(game.world.clock)); if s > 0.02: _hand(buf, "deep", l[0] + _dir(_up() + a) * (l[1] + 1.2), 0.46 + 0.05 * sin(into * 0.4), living, dt, 0.8 * s, 1.0)
func _hand(buf: PackedFloat32Array, k: String, p0: Vector3, near: float, lit: int, _dt: float, seen: float, _x: float) -> void:
	var p := p0 + Vector3.UP * (0.0 if hands.has(k) else 0.6)                # over the grass, when it only stands and looks
	var yaw: float = hands[k].yaw if hands.has(k) and hands[k].has("yaw") else _up() + 0.3; var t: float = Time.get_ticks_msec() * 0.001; var r := lerpf(5.4, 2.2, minf(near / 0.62, 1.0)) - 1.7 * clampf((near - 0.62) / 0.38, 0.0, 1.0); var up := lerpf(7.0, 1.9, minf(near / 0.62, 1.0)) - 1.15 * clampf((near - 0.62) / 0.5, 0.0, 1.0)
	for i in 5:
		var a := (i - 2) * 0.50 + 0.04 * sin(t * 0.9 + i); var tip := p + _dir(yaw + a) * maxf(0.55, r * (1.0 - 0.10 * absf(i - 2))) + Vector3.UP * (up + 0.16 * sin(t * 1.1 + i * 1.9) + 0.14 * absf(i - 2)); var on := 1.0 if i < mini(lit, 4) else 0.0
		var wrist := p + _dir(yaw) * (r + 9.0) - tip; buf.append_array(M.one(Transform3D(Basis(Vector3.UP, atan2(-wrist.x, -wrist.z)), tip), Color.WHITE, Color(i, on, seen, clampf(near, 0.0, 1.2))))
		var s := seen * (0.85 + 0.15 * sin(t * 3.0 + i * 2.0))
		if on > 0.0: _halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 0.42), tip), Color(1.0, 0.86, 0.62), Color(1, i, 3.2 * s, 0))); _halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 2.1), tip), Color(1.0, 0.62, 0.34), Color(1, i, 0.45 * s, 0)))
		else: _halo.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 0.36), tip), Color(0.55, 0.75, 0.85), Color(1, i, 0.8 * s, 0)))
func node_(n: MultiMeshInstance3D, b: PackedFloat32Array) -> void:
	if n == null and game.people.pic: _make(game.picture); n = node
	if n == null: return
	if not b.is_empty(): game.picture.set_buf(n, b)
	game.picture.show_(n, not b.is_empty())
func glow(h: PackedFloat32Array) -> void: h.append_array(_halo); node_(halo, h)
func _snd(k: String, p: Vector3, v := 1.0) -> void: game.sound.play(k, p, v)
