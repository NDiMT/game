extends RefCounted
## The small wrong things: footprints, drag marks, a fish in a dry place, the net of light at dawn, what low mind shows, who speaks when something odd comes near.
const M := preload("res://core/mesh.gd")
const SPEAKS := ["cot", "house", "late_camp", "signal", "suitcase", "anchor", "spoon", "teacup", "stair", "tally", "wet_fish", "larder"]
var m: Node
var game: Node
var world: RefCounted
var net := 0.0                                                  # how strong the net of light is out of the hour and the mind
var sway := 0.0                                                 # plants move though there is no wind
var _slow := 0.0
var _prints: Array = []                                         # [place, turn]
var _trail: Array = []                                          # the drag marks: [place, turn]
var _still := 0.0
var _yaw := 0.0
var _spun := 0.0
var _knots := 0
var _heart := 0.0
var _seenat := Vector3(1e9, 0, 0)
var _buf := {}
var _said := {}
var _fish := 0.0
func setup(m_: Node) -> void: m = m_; game = m.game; world = m.world; _prints = []; _trail = []; _slow = 0.0; _knots = 0; _seenat = Vector3(1e9, 0, 0); _buf = {}; _fish = 0.0; for k: String in ["m:prints", "m:drag"]: learnt(k, world.fact(k)); if not game.happened.is_connected(_happened): game.happened.connect(_happened)
func _happened(what: String, _a: Variant) -> void: if what == "tree_falls": _knots += 1; if _knots == 4: game.later(2.0, game.me.remark.bind("same_knot"))
func part(d: int, p: String) -> void:                            # the host
	if p == "dawn":
		var f: Array = m.fire(); if f[1] or d > 1: m.tell("prints", [d, f[0].x, f[0].z])
		var old: Variant = m.fact("fish"); var t: Object = world.get_(int(old)) if old != null else null; if t and t.kind == "wet_fish": world.remove(t)
		var q: Vector3 = m.spot(f[0], 9.0, 16.0, 0.6); m.tell("fish", world.put("wet_fish", q, m.rng.randf() * TAU).id)
func think(_dt: float) -> void: pass
func learnt(k: String, v: Variant) -> void:
	if k == "m:prints" and v != null: _walk(m.land(v[1], v[2]), int(v[0])); _seenat = Vector3(1e9, 0, 0)
	if k == "m:drag" and v != null: _drag(m.land(v[0], v[1])); _seenat = Vector3(1e9, 0, 0)
## One pair of feet more than there are people. They come from nowhere, stand at the fire, and go: at first only to where its light ends; after the last night all the way to the shore
func _walk(f: Vector3, d: int) -> void:
	_prints = []; var h := float(hash([world.seed_, d, "feet"]) & 1023) / 1023.0 * TAU; var p := f + Vector3(cos(h), 0, sin(h)) * 2.0; var far: bool = m.fact("up") != null; var way := h + 0.3
	for id in 7: _prints.append([p + Vector3(sin(id * 2.4), 0, cos(id * 1.9)) * 0.35, h + PI + 0.5 * sin(id * 1.7)])      # somebody shifted from foot to foot here, for a long time
	for i in (90 if far else 22):
		var best := INF; var b := way
		for k in 5: var a := way + (k - 2) * 0.16; var q := p + Vector3(cos(a), 0, sin(a)) * 3.0; var c: float = (game.country.shore(q.x, q.z) if far else 0.0) + (0.0 if world.room(q, 0.3) else 6.0) + absf(k - 2) * 0.05; if c < best: best = c; b = a
		way = b; p += Vector3(cos(way), 0, sin(way)) * 0.62; if not game.country.walk_at(p.x, p.z): break
		_prints.append([p + Vector3(-sin(way), 0, cos(way)) * (0.13 if i % 2 else -0.13), PI * 0.5 - way])
## From where the suitcase stood to the foot of the stairs
func _drag(p: Vector3) -> void:
	_trail = []; var s: Variant = null
	for c: int in 256: for w: Array in game.country.things_of(c): if w[0] == "stair": var q := Vector3(w[1], 0, w[2]); if s == null or q.distance_to(p) < s.distance_to(p): s = q
	if s == null: return
	for guard in 400:
		var d: Vector3 = s - p; d.y = 0.0; if d.length() < 1.6: break
		var a := atan2(d.z, d.x) + 0.35 * sin(guard * 0.13) * minf(1.0, d.length() / 15.0); var best := INF; var b := a
		for k in 7: var e := a + (k - 3) * 0.3; var q := p + Vector3(cos(e), 0, sin(e)) * 2.4; var c := absf(k - 3) * 0.3 + (0.0 if world.room(q, 0.5) else 4.0) + (0.0 if game.country.walk_at(q.x, q.z) else 9.0); if c < best: best = c; b = e
		p += Vector3(cos(b), 0, sin(b)) * 0.96; p = m.land(p.x, p.z); _trail.append([p, PI * 0.5 - b])
func _lay(l: Array, r: float) -> PackedFloat32Array:             # those round me, lying on the slope
	var o := PackedFloat32Array(); var n := 0; var c: Node = game.country
	for q: Array in l:
		if absf(q[0].x - game.me.p.x) > r or absf(q[0].z - game.me.p.z) > r or n >= 90: continue
		var p: Vector3 = m.land(q[0].x, q[0].z); var up := Vector3(c.height_at(p.x - 0.4, p.z) - c.height_at(p.x + 0.4, p.z), 0.8, c.height_at(p.x, p.z - 0.4) - c.height_at(p.x, p.z + 0.4)).normalized(); var f := Vector3(sin(q[1]), 0, cos(q[1])); var s := up.cross(f).normalized(); n += 1
		o.append_array(M.one(Transform3D(Basis(s, up, s.cross(up)), p + up * 0.03), Color.WHITE, Color(0.13 * (n % 7), 0, 0, 0)))
	return o
func tick(dt: float) -> void:
	var me: RefCounted = game.me; var mind: float = me.meters.mind / maxf(1.0, me.most("mind")) * 100.0; var p: String = m.part()
	# a net of light over the meadow, as on the floor of a pool: at dawn; and the whole day for who has lost some of his mind
	var dawn := (1.0 - smoothstep(12.0, 24.0, game.time.into(world.clock))) * smoothstep(0.0, 4.0, game.time.into(world.clock)) if p == "dawn" else 0.0
	net = maxf(0.24 * dawn, 0.5 * smoothstep(66.0, 45.0, mind)); sway = 1.0 * smoothstep(46.0, 30.0, mind)
	_mind(dt, mind, p)
	# the ground has a heart; one hears it lying down
	_heart -= dt; if _heart < 0.0: _heart = 4.0; if me.lies and m.places._dream < 0.0: m.sound("ground_heart")
	# turn the picture quickly, and they look up
	var w := absf(angle_difference(_yaw, game.eye.yaw)) / maxf(dt, 0.001); _yaw = game.eye.yaw; _spun = _spun + dt if w > 2.6 else maxf(0.0, _spun - dt * 2.0)
	if _spun > 0.30 and not me.dead and me.doing.is_empty() and me.fight.ring == false:
		_spun = -3.0
		if "gaze" in me: me.gaze = [m.pic.cam.position, 1.6]
		if _said.get("up", 0) != m.day(): _said.up = m.day(); game.later(0.6, me.remark.bind("look_up"))
	if me.p.distance_to(_seenat) > 5.0: _seenat = me.p; _buf = {"prints": _lay(_prints, 28.0), "drag": _lay(_trail, 26.0) if _digs() else PackedFloat32Array()}
	var old: float = world.clock - game.time.at(int(m.fact("prints", [1])[0]), "dawn"); m.put("prints", "print", _buf.prints if old < 300.0 else PackedFloat32Array(), "thing", false); m.put("drag", "drag", _buf.drag, "thing", false)
	_slow -= dt; if _slow > 0.0 or me.dead or me.p.x > 200.0: return
	_slow = 0.4
	for t: Object in world.near(me.p, 7.0):
		var b: String = t.def.get("base", t.kind); if b in SPEAKS and (b != "late_camp" or m.places.burning()) and t.p.distance_to(me.p) < 2.6 + t.def.solid * t.size: me.remark("%s:%s" % [b, t.def.get("state", "")] if t.def.get("state", "") != "" and me.line("%s:%s" % [b, t.def.state]) != "" else b)
	if old < 200.0: for q: Array in _prints.slice(0, 8): if m.near_me(q[0]) < 2.2: me.remark("footprints"); break
func _digs() -> bool:                                            # they stay until somebody has dug at the stairs
	if _trail.is_empty(): return false
	var t: Object = world.at(_trail[-1][0], 4.0, "stair"); return t == null or t.kind != "stair:opened"
func _mind(dt: float, mind: float, p: String) -> void:
	var me: RefCounted = game.me; var t := Time.get_ticks_msec() * 0.001; var b := PackedFloat32Array(); var f := PackedFloat32Array(); var l := PackedFloat32Array()
	if mind < 46.0 and not me.dead:                                # one breathes out, and it goes up
		var h: Vector3 = me.fig.head() if me.fig else me.p + Vector3.UP * 1.7; var fwd := Vector3(sin(me.yaw), 0, cos(me.yaw)); var n := 5 if mind < 25.0 else 3
		for i in n: var q := fposmod(t * 0.45 + i / float(n) * 0.35, 1.0); if fposmod(t * 0.45, 1.0) > 0.0: b.append_array(M.one(m.at(h + fwd * 0.28 + Vector3(sin(t * 3.0 + i * 2.0) * 0.1 * q, q * 2.6 + 0.02, cos(t * 2.6 + i) * 0.1 * q), (0.05 + 0.02 * (i % 3)) * minf(1.0, q * 6.0)), Color(0.8, 0.97, 1.0), Color(0, 1.1 * (1.0 - q), 0, 0)))
	if mind < 25.0 and not me.dead:                                # silver fish swim round who stands still, and they bite
		_still = _still + dt if me.v.length() < 0.3 else 0.0; _fish = move_toward(_fish, 1.0, dt * 0.4)
		if _still > 6.0: _still = 0.0; m.sound("nip", me.p); me.hurt(4.0, sin(t), cos(t), "fish")
	else: _fish = move_toward(_fish, 0.0, dt * 0.5)
	if _fish > 0.0: for i in 6: var a := t * (0.9 + 0.11 * i) + i * 1.05; var r := lerpf(5.0, 1.7 - 0.10 * minf(6.0, _still), _fish) + 0.3 * sin(t * 0.7 + i); var q: Vector3 = me.p + Vector3(cos(a) * r, 0.7 + 0.28 * i * 0.9 + 0.2 * sin(t * 1.3 + i * 2.0), sin(a) * r); f.append_array(M.one(Transform3D(Basis(Vector3.UP, -a + PI * 0.5 + 0.25 * sin(t * 9.0 + i)).rotated(Vector3.UP, 0.0).scaled(Vector3.ONE * 1.25 * _fish), q), Color.WHITE, Color(0.15 * i, 0.12, 0, 0)))
	if mind < 11.0 and p == "dusk": for i in 5: l.append_array(m.night._tip(me.p, i, 5.5 + 1.2 * sin(t * 0.5), 0.8, t * 0.12))
	m.put("breath", "ball", b, "veil"); m.put("silver", "wet_fish", f); m.put("mindtips", "grid", l, "veil")
