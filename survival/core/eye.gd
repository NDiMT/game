extends RefCounted
## The raised camera: turned by a swipe, a little nearer or further by pinching, pulled a little towards where one walks. It frames by itself:
##   a fight (me.fight.ring): the middle moves towards who means me, and back as far as they stand apart; it never turns by itself, for the stick would turn with it
##   a talk (folk.now): down and near, from the side, the two of them in the upper half of the glass (the words need the lower one); afterwards it goes back to where it was
##   show_(place, secs, far, pitch): for whoever has something to show (mystery, ruin); the player may walk on meanwhile      aim = Vector3 holds it there until aim = null      shake 0..1      nudge(v)
##   dir(push on the glass) -> way on the ground      ground(pic, country, point of the glass) -> the land there or null
const PITCH := 47.0
const FAR := 17.0
const FOV := 38.0
var yaw := 0.0                                                 # as it is seen now
var pitch := deg_to_rad(PITCH)
var far := FAR
var at := Vector3.ZERO
var shake := 0.0
var aim: Variant = null
var _y := 0.0                                                  # where the player has turned it
var _z := FAR
var _talk := 0.0                                               # 0..1 how much of that picture
var _side := 0.0                                               # its yaw
var _mid := Vector3.ZERO
var _ring := 0.0
var _lean := Vector3.ZERO
var _apart := 0.0
var _show := {}
var _push := Vector3.ZERO
var _pushv := Vector3.ZERO
func nudge(v: Vector3) -> void: _pushv += v * 28.0              # a push that swings back in about 0.15 s; v in metres
func jump(p: Vector3) -> void: at = p + Vector3(0, 0.7, 0); _lean = Vector3.ZERO; _talk = 0.0; _ring = 0.0; _show = {}
func show_(p: Vector3, secs: float, far_ := FAR, pitch_ := PITCH) -> void: _show = {"p": p, "t": secs, "far": far_, "pitch": deg_to_rad(pitch_)}
func _talks(g: Node) -> Variant:                               # where the other one stands, or null
	if g.face == null or g.face.page != "talk" or g.folk == null or g.folk.now.is_empty() or g.folk.at == null: return null
	return g.folk.where() if g.folk.has_method("where") else g.folk.at.p
func _blocked(g: Node, mid: Vector3, y: float) -> float:       # how much of what is large stands between there and the lens
	var n := 0.0; var l: Array = g.world.near(mid, 15.0, func(t: Object) -> bool: return float(t.def.get("solid", 0.0)) > 0.35 and float(t.def.get("tall", 0.0)) > 1.2)
	for i in 5:
		var p := mid + Vector3(sin(y), 0, cos(y)) * (2.0 + i * 1.5)
		for t: Object in l: var far_ := Vector2(t.p.x - p.x, t.p.z - p.z).length(); n += clampf(1.0 - (far_ - float(t.def.solid)) / 1.6, 0.0, 1.0)
	return n
func tick(dt: float, g: Node) -> void:
	var me: Vector3 = g.me.p; var v: Vector3 = g.me.v; var input: Node = g.input
	_y += input.take_turn(); _z = clampf(_z * input.take_zoom(), 11.5, 21.0)
	# a talk
	var o: Variant = _talks(g)
	if o is Vector3:
		var d: Vector3 = o - me; d.y = 0.0; if d.length() < 0.3: d = Vector3(0.3, 0, 0)
		if _talk < 0.02:                                       # from my side of it, half over one shoulder: then the house is behind the one who speaks and not before the lens. Of four places the freest, and of those the nearest turn
			var back := atan2(-d.x, -d.z); var best := INF
			for a: float in [0.85, -0.85, 0.5, -0.5]:
				var w := _blocked(g, (me + o) * 0.5, back + a) * 10.0 + absf(angle_difference(_y, back + a)) + (0.3 if absf(a) < 0.6 else 0.0)
				if w < best: best = w; _side = back + a
		_mid = (me + o) * 0.5
	_talk = move_toward(_talk, 1.0 if o is Vector3 else 0.0, dt * 1.7); var t := smoothstep(0.0, 1.0, _talk)
	# a fight
	var lean := Vector3.ZERO; var apart := 0.0; var ring: bool = g.me.fight.ring and not g.me.dead
	if ring:
		var n := 0.0
		for b: Object in g.creatures.foes(me, 10.0): var d: Vector3 = b.p - me; d.y = 0.0; var w := 1.0 / (1.0 + d.length() * 0.25); lean += d * w; n += w; apart = maxf(apart, d.length())
		if n > 0.0: lean = (lean / n * 0.45).limit_length(2.6)
	_ring = move_toward(_ring, 1.0 if ring else 0.0, dt * 1.2); _lean = _lean.lerp(lean, 1.0 - exp(-dt * 2.5)); _apart = lerpf(_apart, apart, 1.0 - exp(-dt * 1.5))
	var to := me + v * (0.22 - 0.12 * _ring) + Vector3(0, 0.7, 0) + _lean; var z := _z + _ring * clampf(_apart * 0.7 - 3.4, -2.2, 2.6); var p := deg_to_rad(PITCH)
	if aim is Vector3: to = aim + Vector3(0, 0.7, 0)
	var slow := 2.0 if aim is Vector3 else 7.0
	if _show:
		_show.t -= dt; to = _show.p; z = _show.far; p = _show.pitch; slow = 1.8
		if _show.t <= 0.0: _show = {}
	at = at.lerp(to, 1.0 - exp(-dt * slow)) if at.distance_to(to) < 60.0 else to
	yaw = lerp_angle(yaw, lerp_angle(_y, _side, t), 1.0 - exp(-dt * 16.0)); far = lerpf(far, z, 1.0 - exp(-dt * (10.0 if slow > 3.0 else 1.8))); pitch = lerpf(pitch, p, 1.0 - exp(-dt * 2.5))
	_pushv += (-_push * 900.0 - _pushv * 42.0) * minf(dt, 0.02); _push += _pushv * minf(dt, 0.02)
	shake = maxf(0.0, shake - dt * 3.0); var s := Time.get_ticks_msec() * 0.001; var q := at.lerp(_mid + Vector3(0, -0.5, 0), t); var f := lerpf(far, 8.8, t); var k := lerpf(pitch, deg_to_rad(25.0), t)
	for i in 6:                                                # never into a hill
		var c := q + Vector3(sin(yaw) * cos(k), sin(k), cos(yaw) * cos(k)) * f; if c.y > g.country.height_at(c.x, c.z) + 1.2 or k > 1.2: break
		k += 0.09
	g.picture.see(q + Vector3(sin(s * 47.0), cos(s * 53.0), 0.0) * shake * 0.14 + _push, yaw, k, f, FOV)
func dir(m: Vector2) -> Vector3: return Vector3(m.x, 0, -m.y).rotated(Vector3.UP, yaw)      # a push on the glass -> a way on the ground
func ground(pic: Node, country: Node, p: Vector2) -> Variant:  # the land under a point of the glass
	var r: Array = pic.ground_ray(p); var o: Vector3 = r[0]; var d: Vector3 = r[1]; if d.y > -0.05: return null
	var t := (o.y - 8.0) / -d.y
	for i in 80:
		var q: Vector3 = o + d * t; var h: float = country.height_at(q.x, q.z); if q.y <= h: return Vector3(q.x, h, q.z)
		t += maxf(0.06, (q.y - h) * 0.7)
	return null
