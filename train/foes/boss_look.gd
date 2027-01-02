extends RefCounted
## Aunt Thresher: a combine harvester with a face. Her reel is her mouth; what glows is her radiator (chest, flanks, back). Numbers and acts: foes.gd _boss.
## Bones: 0 body 1 head 2 mouth (header) 3 reel 4 5 front wheels 6 back wheels 7 chimney 8 lid of the hopper 9 10 eyelids 11 12 pupils 13 chest 14 back 15 flanks: radiators 16 19 elbows 17 18 hands (18 with the feather duster) 20 tongue 21 scarf and curlers 22 23 shoulders
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const SIZE := 1.0
const HIPS := Vector3(0, 1.0, 0)
var L: RefCounted
var pic: Node
var all := {}                                                      # one aunt: act, since, from (the pose she goes over from), yaw, roll, puffs, mood
func setup(l: RefCounted) -> void: L = l; pic = l.pic
func prepare() -> void: Mesh_.get_("foes/mesh/thresher"); Mesh_.get_("foes/mesh/thresher_low"); _straw()
func _straw() -> ArrayMesh: return Mesh_.of("foe_straw", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.95, 0.95, 0.95), "f0c54a"], ["cone", Vector3(0.3, 0.3, 0), Vector3(0, 0, -50), Vector3(0.2, 0.6, 0.2), "ffe48a"], ["cone", Vector3(-0.3, 0.25, 0.1), Vector3(20, 0, 50), Vector3(0.2, 0.55, 0.2), "c8902c"], ["cone", Vector3(0, -0.35, 0.2), Vector3(120, 0, 0), Vector3(0.2, 0.55, 0.2), "ffe48a"], ["cylinder", Vector3.ZERO, Vector3(20, 0, 0), Vector3(0.99, 0.14, 0.99), "d2523a", {"ink": 0}]])
func straw(q: Dictionary, p: Vector3, c: Color) -> void: pic.draw(_straw(), Transform3D(Fig.R(q.t * 500.0, q.t * 90.0, 0) * 1.0, p), Color.WHITE, c)
func mesh() -> ArrayMesh: return Mesh_.get_("foes/mesh/thresher" + ("_low" if pic.tier == 2 else ""))
func _aunt(f: Object) -> Dictionary:
	if not all.has(f.id): all[f.id] = {"act": "", "since": 9.0, "from": [], "fig": Fig.new(0.22, 0.5, 0.9), "yaw": 0.0, "roll": 0.0, "puffs": 0, "hot": 0.0, "blink": 0.0, "root": Transform3D(), "part": f.side, "u": 0.0, "down": 0.0, "wind": 0.0, "glow": 0.3, "start": true}
	return all[f.id]
# which of her blows: f.took 0 the mouth, 1 straw, 2 her Bumpkins
func foe(f: Object, dt: float) -> void:
	var a := _aunt(f); var g: RefCounted = a.fig; var t: float = pic.t; var act: String = f.act; if a.act != act: a.act = act; a.since = 0.0; a.puffs = 0
	a.since += dt; var blow: Dictionary = f.def.blows[["reel", "straw", "spill"][clampi(f.took, 0, 2)]]; var w := clampf(f.t / float(blow.sign), 0.0, 1.0) if act == "wind" else 0.0; var u := 1.0 - pow(1.0 - minf(w * 2.6, 1.0), 3.0); var mad := 1.0 - clampf(f.hp / f.life, 0.0, 1.0); var front: bool = f.side == 2
	# --- what she does, as a few numbers that glide
	var rear := 0.0; var bite := 0.0; var reel := 5.0 + 5.0 * mad; var jaw := 0.10 * sin(t * 5.0); var open := 0.0; var lid := 4.0 * absf(sin(t * 11.0)); var eyes := 0.45 - 0.2 * mad; var hands := 0; var look := Vector2(0.15 * sin(t * 0.9), -0.1); var cough := 0.0; var tongue := 0.0; var hop := 0.0; var face := 0.0
	match act:
		"wind":
			if f.took == 0: rear = u * (1.0 + 0.10 * sin(t * 40.0) * w); reel = 8.0 + 42.0 * w; eyes = -0.05; hands = 1; jaw = 0.35 * u; look = Vector2(0, -0.45); face = 1.0
			elif f.took == 1: cough = u; eyes = 0.9 - 0.9 * smoothstep(0.6, 0.9, w); hands = 2; jaw = 0.1 + 0.25 * absf(sin(t * 16.0)) * w
			else: lid = 10.0 + 46.0 * absf(sin(t * 21.0)) * w; eyes = 0.25; hands = 3; hop = 0.07 * absf(sin(t * 21.0)) * w; look = Vector2(0.0, 0.6)
		"blow": bite = 1.0; rear = 0.0; reel = 50.0; eyes = -0.1; face = 1.0; jaw = 0.5; hands = 1
		"open": bite = 1.0; open = 1.0; reel = 1.0 + 1.5 * sin(t * 3.0); eyes = 0.55 + 0.25 * sin(t * 5.0); face = 1.0; tongue = 1.0; jaw = 0.25 + 0.10 * sin(t * 9.0); hands = 4; look = Vector2(0.4 * sin(t * 4.0), 0.35 * cos(t * 4.0))
		"come": eyes = 0.3; reel = 9.0; hop = 0.05 * absf(sin(t * 9.0))
	if f.has("stunned") or f.has("frozen"): reel = 0.3
	var q := 1.0 - exp(-dt * 11.0); a.u = lerpf(a.u, rear, q); a.down = lerpf(a.down, bite, 1.0 - exp(-dt * 24.0)); a.wind += reel * dt; a.glow = lerpf(a.glow, open, 1.0 - exp(-dt * 7.0)); a.hot = lerpf(a.hot, cough, q); a.face = lerpf(a.get("face", 0.0), face, 1.0 - exp(-dt * 9.0)); a.eyes = lerpf(a.get("eyes", 0.4), eyes, 1.0 - exp(-dt * 16.0)); a.jaw = lerpf(a.get("jaw", 0.0), jaw, 1.0 - exp(-dt * 20.0)); a.tongue = lerpf(a.get("tongue", 0.0), tongue, q); a.lid = lid
	# --- where she looks: along the train and a little towards it, straight at it when she bites; her head turns to us
	var at: float = {-1: 0.0, 1: PI, 2: -PI / 2}.get(f.side, PI / 2); var along := PI / 2 if absi(f.side) == 1 else -PI / 2 + 0.25; var run := lerp_angle(at, along, 0.42 if f.side == -1 else 0.55) if absi(f.side) == 1 else along
	if act == "come" and f.vel.length() > 2.0 and not front: run = PI / 2 + clampf(-f.vel.z * 0.10, -0.7, 0.7)
	var yaw := lerp_angle(run, at, a.face); if a.start: a.yaw = yaw; a.start = false
	a.yaw = lerp_angle(a.yaw, yaw, 1.0 - exp(-dt * 7.0)); f.turn = a.yaw - PI / 2; a.roll += dt * 9.0
	var bump: float = 0.035 * sin(t * 23.0) + 0.05 * sin(t * 7.3) + hop; var pitch: float = -17.0 * a.u + 7.0 * a.down + 1.2 * sin(t * 7.3) - 3.0 * a.hot; var lean: float = 1.6 * sin(t * 5.1) - f.sq * 10.0
	var x := Transform3D(Basis(Vector3.UP, a.yaw) * SIZE, f.at() + Vector3(0, L.GROUND, 0)); a.root = x
	# --- bones
	var b := Transform3D(Fig.R(pitch, 0, lean) * Fig.sq(1.0 - f.sq * 0.6 + 0.02 * sin(t * 14.0) + 0.05 * a.hot), Vector3(0, bump + 0.25 * a.u, -0.35 * a.u)); var B := func(v: Vector3, r := Basis()) -> Transform3D: return b * Transform3D(r, v)
	g.bone(0, b); var owl: float = angle_difference(a.yaw, 0.35 if f.side != 2 else -0.5); if absf(owl) > 2.2: owl = absf(owl) * signf(a.get("head", owl))
	# like an owl: on the near side she looks over her own back at us
	a.head = lerpf(a.get("head", 0.0), clampf(owl, -3.0, 3.0), 1.0 - exp(-dt * 8.0)); var head: float = a.head * (1.0 - 0.85 * a.face if f.side == -1 else 1.0 - 0.45 * a.face if f.side == 2 else 1.0); var h: Transform3D = B.call(Vector3(0, 2.42 + 0.10 * a.u, 0.35 - 0.25 * a.u), Fig.R(-12.0 * a.u + 5.0 * a.down, rad_to_deg(head), 5.0 * sin(t * 2.3) + 9.0 * a.tongue * sin(t * 6.0)) * Fig.sq(1.0 + 0.05 * sin(t * 14.0 + 1.0) + 0.14 * a.u))
	g.bone(1, h); g.bone(21, h * Transform3D(Fig.R(-5.0 * a.u, 0, 2.5 * sin(t * 14.0)) * (1.0 + 0.0), Vector3(0, 1.02 + 0.05 * absf(sin(t * 14.0)) + 0.12 * a.hot, -0.02)))
	var wink := 1.0 if fposmod(t, 3.1) < 0.09 else 0.0
	for i in 2:
		var s := 1.0 - 2.0 * i; var e: float = maxf(a.eyes + (0.25 if i == 1 else 0.0) * (1.0 - a.u), wink); g.bone(9 + i, h * Transform3D(Fig.R(-78.0 + 92.0 * clampf(e, 0.0, 1.0), 9.0 * s, (16.0 * a.face - 12.0 * a.tongue) * -s), Vector3(0.47 * s, 0.61, 0.76))); g.bone(11 + i, h * Transform3D(Fig.R(-5, 9.0 * s, 0) * (1.0 - 0.35 * a.face + 0.6 * a.tongue * a.face), Vector3((0.47 + 0.14 * look.x) * s if a.tongue < 0.5 else 0.47 * s + 0.14 * look.x, 0.60 + 0.15 * look.y, 0.985)))
		g.bone(4 + i, Transform3D(Fig.R(rad_to_deg(a.roll), 0, 0), Vector3(1.78 * s, 0.95 + 0.5 * maxf(a.u - 0.2, 0.0), 0.15 - 0.2 * a.u)))
	g.bone(6, Transform3D(Fig.R(rad_to_deg(a.roll) * 1.6, 0, 0), Vector3(0, 0.58, -1.75)))
	g.bone(7, B.call(Vector3(0.95, 2.35, -0.25), Fig.R(-6.0 + 14.0 * a.hot * sin(t * 30.0), 0, -7.0 + 3.0 * sin(t * 9.0)) * Fig.sq(1.0 + 0.30 * a.hot * sin(t * 26.0)))); g.bone(8, B.call(Vector3(0, 2.80, -1.98), Fig.R(-lid, 0, 0)))
	var m: Transform3D = B.call(Vector3(0, 1.02, 0.60), Fig.R(-40.0 * a.u + 9.0 * a.down - pitch * 0.6 + 3.0 * sin(t * 8.0), 0, 0)); m.origin += Vector3(0, 0.28 * a.u + 0.95 * a.down, 0.45 * a.down); g.bone(2, m); g.bone(3, m * Transform3D(Fig.R(rad_to_deg(a.wind), 0, 0), Vector3(0, -0.05, 2.05)))
	g.bone(20, m * Transform3D(Fig.R(10.0 * a.tongue + 6.0 * sin(t * 9.0) * a.tongue, 12.0 * a.tongue * sin(t * 4.0), 0) * maxf(a.tongue, 0.01), Vector3(0.5, -0.38, 2.5)))
	var puls: float = 1.0 + a.glow * (0.42 + 0.14 * sin(t * 13.0)); g.bone(13, B.call(Vector3(0, 1.72, 1.14), Basis() * puls)); g.bone(14, B.call(Vector3(0, 1.62, -2.17), Fig.R(0, 180, 0) * puls)); g.bone(15, B.call(Vector3(0, 1.62, -0.35), Basis.from_scale(Vector3(1.0 + 0.12 * a.glow, puls, puls))))
	for i in 2:
		var s := 1.0 - 2.0 * i; var sh: Transform3D = B.call(Vector3(1.38 * s, 2.15, 0.75)); g.bone(22 + i, sh); var to := Vector3(1.75 * s, 1.55 + 0.06 * sin(t * 7.0 + i), 1.35); var r := Fig.R(70, 0, -20.0 * s)      # knitting hands on her hips
		match hands:
			1: to = Vector3(2.15 * s, 3.25 + 0.15 * sin(t * 30.0 + i), 0.5) if act == "wind" else Vector3(2.1 * s, 1.1, 2.0); r = Fig.R(-10, 0, -24.0 * s + 12.0 * sin(t * 24.0))
			2: to = Vector3(0.45 * s, 2.35, 1.75); r = Fig.R(-20, 0, 60.0 * s)
			3: to = Vector3(1.7 * s, 2.9 + 0.35 * absf(sin(t * 10.0)), 0.6); r = Fig.R(0, 90.0 * s, 0)
			4: to = Vector3(1.95 * s, 1.0 + 0.1 * sin(t * 6.0 + i), 1.1); r = Fig.R(150, 0, 10.0 * s)
			_: if i == 1: to = Vector3(-2.0, 2.1 + 0.25 * sin(t * 6.0), 1.5 + 0.35 * cos(t * 6.0)); r = Fig.R(20.0 + 30.0 * sin(t * 6.0), 0, 20)
		g.bone(17 + i, Transform3D((b.basis * r), b * to)); var was: Transform3D = a.get("h%d" % i, g.t[17 + i]); var k := 1.0 - exp(-dt * 15.0); g.bone(17 + i, Transform3D(Basis(was.basis.get_rotation_quaternion().slerp(g.t[17 + i].basis.get_rotation_quaternion(), k)), was.origin.lerp(g.t[17 + i].origin, k))); a["h%d" % i] = g.t[17 + i]; g.bend(16 if i == 1 else 19, 22 + i, 17 + i, 1.7, Vector3(1.0 * s, -0.5, -0.4))
	var c := Color.WHITE; if f.has("chilled"): c = c * Color(0.62, 0.86, 1.25)
	if f.has("sticky"): c = c * Color(1.1, 0.62, 0.80)
	pic.figure(mesh(), g, x, c, Color(0.0, maxf(f.flash, 0.0) * 0.7, 0.5 if f.has("burning") else (0.15 + 0.6 * w) * (0.5 + 0.5 * sin(t * (14.0 + 16.0 * w))) if act == "wind" and f.took == 0 else 0.0, 0.0))
	_steam(f, a, g, x, w, dt)
func _every(a: Dictionary, k: String, s: float, dt: float) -> bool:
	a[k] = a.get(k, 0.0) + dt; if a[k] < s: return false
	a[k] = 0.0; return true
func _steam(f: Object, a: Dictionary, g: RefCounted, x: Transform3D, w: float, dt: float) -> void:
	var ch: Vector3 = x * (g.t[7] * Vector3(0, 1.3, 0)); var back := Vector3(-3.0, 0, 0)
	if f.act == "wind" and f.took == 1:                            # three coughs of straw and soot
		if w > 0.12 + 0.30 * a.puffs and a.puffs < 3: a.puffs += 1; for i in 3: pic.born(ch, Vector3(randf() - 0.5, 1.6 + randf(), randf() - 0.5) * 2.6, pic.SMOKE, 0.8 + 0.25 * a.puffs, 0.7, Color("#4a3a55") if i else Color("#f0c54a"), -0.5, 2.5, 0.4, randf() * 6.0, 0.03 * i); pic.piece(ch, Vector3(randf() - 0.5, 1.5 + randf(), randf() - 0.5) * 4.0, 0.26, 1.4, Color("#f0c54a"), 6.0, 1.2, 0.0, 0.3)
	elif _every(a, "smoke", 0.16, dt): pic.born(ch, back * 0.5 + Vector3(0, 2.2, 0), pic.SMOKE, 0.75, 0.9, Color("#6a5a78"), -0.7, 1.5, 0.7, randf() * 6.0)
	if f.act == "open" and _every(a, "pant", 0.13, dt):            # she pants: this is the time to shoot
		for s: float in [-1.0, 1.0]: pic.born(x * (g.t[0] * Vector3(1.75 * s, 1.9, -0.35)), x.basis * Vector3(2.6 * s, 1.8, 0), pic.SMOKE, 0.6, 0.55, Color("#fff4e2"), -0.6, 2.5, 0.4, randf() * 6.0)
		pic.born(x * (g.t[0] * Vector3(randf() - 0.5, 2.0, -2.3)), x.basis * Vector3(0, 2.0, -2.0), pic.SMOKE, 0.6, 0.55, Color("#fff4e2"), -0.6, 2.5, 0.4, randf() * 6.0)
	if f.act == "blow" and a.puffs == 0: a.puffs = 1; for i in 5: pic.born(x * Vector3(i - 2.0, 0.3, -1.6), Vector3(randf() - 0.5, 0.8, randf() - 0.5) * 3.0, pic.SMOKE, 0.9, 0.6, Color("#e9cf9a"), -0.3, 2.5, 0.3, randf() * 6.0)
	if f.hp < f.life * 0.33 and _every(a, "fire", 0.3, dt): pic.born(x * (g.t[0] * Vector3(randf() * 1.6 - 0.8, 2.6, -1.0)), Vector3(-1.0, 2.0, 0), pic.FIRE, 0.7, 0.5, Color.WHITE, -1.0, 1.5, 0.4, randf() * 6.0)
# ------------------------------------------------------------------ the end: she looks down, waves, everything comes off, the scarf sails down when she has long gone
func fall_begin(q: Dictionary) -> void: var a: Dictionary = all.get(q.id, {}); q.from = a.fig.t.duplicate() if a else []; q.x = a.get("root", q.x); q.fig = Fig.new(0.22, 0.5, 0.9); all.erase(q.id)
func fall(q: Dictionary, dt: float) -> void:
	if q.from.is_empty(): return
	var t: float = q.t; var g: RefCounted = q.fig; for i in 24: g.bone(i, q.from[i])
	var E := L.ends as Object; var x: Transform3D = q.x; var s := 1.0 - clampf((t - 1.1) / 1.6, 0.0, 1.0); var shake := 0.12 * clampf(t / 0.9, 0.0, 1.0) if t < 1.1 else 0.0; x.origin += Vector3(sin(t * 61.0), absf(sin(t * 47.0)), cos(t * 53.0)) * shake; var c := x.affine_inverse() * (x.origin + Vector3(-1, 0, 0)) - Vector3.ZERO
	if t < 1.1:                                                   # everything rattles, bolts fly, she knows
		for i in [1, 21]: g.bone(i, Transform3D(Fig.R(0, 0, 8.0 * sin(t * 50.0)) * (1.0 + 0.15 * t), Vector3(0, 0.1 * absf(sin(t * 40.0)), 0)) * g.t[i])
		for i in 2: g.bone(9 + i, Transform3D(g.t[9 + i].basis * 0.001, g.t[9 + i].origin)); g.bone(17 + i, Transform3D(g.t[17 + i].basis, Vector3(2.0 * (1 - 2 * i), 3.2 + 0.4 * sin(t * 30.0 + i * 2.0), 0.6))); g.bend(16 if i == 1 else 19, 22 + i, 17 + i, 1.7, Vector3(1 - 2 * i, 0, 0))
		if int(t * 9.0) != int((t - dt) * 9.0): var o: Vector3 = x * Vector3(randf() * 3.0 - 1.5, 1.0 + randf() * 2.0, randf() * 3.0 - 1.5); pic.born(o, Vector3.ZERO, pic.STAR, 1.6, 0.2, Color.WHITE); pic.born(o, Vector3(-1, 1.5, 0), pic.FIRE, 1.3, 0.5, Color.WHITE, -1.0, 2.0, 0.3, randf() * 6.0); for i in 4: pic.piece(o, Vector3(randf() - 0.5, randf() + 0.3, randf() - 0.5) * 9.0, 0.3, 1.2, Color(["#b93226", "#f0c54a", "#5b6ea6", "#fff0d6"][i]), 14.0, 0.6, 0.0, 0.3)
	else:
		var e := t - 1.1; if q.n == 0: q.n = 1; var o: Vector3 = x * Vector3(0, 1.8, 0); pic.born(o, Vector3.ZERO, pic.STAR, 6.0, 0.28, Color.WHITE); pic.born(o, Vector3.ZERO, pic.RING, 6.5, 0.4, Color.WHITE); for i in 12: var v := Vector3(cos(i * 0.52), 0.35 + 0.5 * randf(), sin(i * 0.52)) * 7.0; pic.born(o + v * 0.12, v, pic.FIRE if i % 2 else pic.SMOKE, 2.0, 0.9, Color.WHITE if i % 2 else Color("#6a5a78"), -0.5, 3.0, 0.5, randf() * 6.0, 0.05 * (i % 3))
		var k := clampf((2.5 - t) / 0.3, 0.001, 1.0)
		for i: int in [0, 2, 3, 4, 5, 6, 7, 8, 13, 14, 15, 20]:      # each part its own way
			var o: Vector3 = q.from[i].origin; var v := Vector3((o.x + (L._r(i) - 0.5)) * 2.2, 5.0 + 4.5 * L._r(i + 3.0), (o.z + (L._r(i + 7.0) - 0.5)) * 1.6); if i == 0: v = Vector3(0, 3.0, -1.0)
			g.bone(i, Transform3D(Fig.R(e * 300.0 * (L._r(i) - 0.4), e * 120.0 * (L._r(i + 1.0) - 0.5), e * 260.0 * (L._r(i + 2.0) - 0.5)) * q.from[i].basis * k, E.toss(o, v, e, 0.3, 14.0)))
		var fly := Vector3(0, 2.4, 0.3) + Vector3(0, 9.0 * e - 7.5 * e * e, 0) ; var h := Transform3D(Fig.R(0, e * 260.0, 16.0 * sin(e * 9.0)) * k, fly); g.bone(1, h); for i in 2: var w := 1.0 - 2.0 * i; g.bone(11 + i, h * Transform3D(Basis() * 0.7, Vector3(0.47 * w, 0.6, 0.985))); g.p(9 + i, L.AWAY); g.bone(22 + i, h * Transform3D(Basis(), Vector3(0.9 * w, 0.2, 0))); g.bone(17 + i, h * Transform3D(Fig.R(0, 0, 30.0 * sin(t * 26.0)), Vector3(1.6 * w, 1.0 + 0.3 * sin(t * 26.0 + i), 0.3))); g.bend(16 if i == 1 else 19, 22 + i, 17 + i, 1.4, Vector3(w, 0, 0))
		var z := Vector3(1.2 * sin(e * 3.0), maxf(4.6 + 2.6 * (1.0 - exp(-e * 3.0)) - 2.9 * maxf(e - 0.5, 0.0), 0.15), 0.4); g.bone(21, Transform3D(Fig.R(14.0 * cos(e * 3.0), e * 60.0, 20.0 * cos(e * 3.0)) * clampf((3.6 - t) / 0.25, 0.001, 1.0), z))      # the scarf takes its time
	pic.figure(mesh(), g, x, q.c, Color(0, 0.9 if t < 0.05 or t > 1.1 and t < 1.16 else 0.0, 0.3 * clampf(t, 0.0, 1.0), 0))
