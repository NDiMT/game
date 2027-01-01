extends RefCounted
## How each kind moves: from what a beast is doing (act, t, tell, speed, flags) to the matrices of its bones. Only for the eyes, on every machine for itself.
##   pose(b, dt)  ->  g (bones, for body.gd), off (the whole body against its place), glow 0..1 (the sign), tip (where its bill or claws carry something, in the body's space)
## b.soul keeps what swings on: springs, the step. b.m = seconds of this act, smooth
const Body := preload("res://creatures/body.gd")
var g: Array[Transform3D] = []
var off := Transform3D()
var glow := 0.0
var tip := Transform3D()
var stop := 1.0                                                 # seconds of an act's blow until it lands are the same on all machines: data
var _r := {}
var _b: Array[Basis] = []
var _o := PackedVector3Array()
var _s := {}
var _dt := 0.0
var _up: PackedInt32Array
var _at: PackedVector3Array
var _no := {}
# ------------------------------------------------------------------ tools
func _spring(k: String, to: float, hard := 60.0, soft := 9.0) -> float:
	var q: Vector2 = _s.get(k, Vector2(to, 0.0)); var h := minf(_dt, 0.08) * 0.5
	for i in 2: q.y += ((to - q.x) * hard - q.y * soft) * h; q.x += q.y * h
	_s[k] = q; return q.x
func _near(k: String, to: float, fast := 8.0) -> float: var v: float = lerpf(float(_s.get(k, to)), to, 1.0 - exp(-_dt * fast)); _s[k] = v; return v
func _rot(n: String, x: float, y := 0.0, z := 0.0) -> void: var i: int = _no[n]; _b[i] = Basis.from_euler(Vector3(x, y, z)) * _b[i]
func _move(n: String, v: Vector3) -> void: _o[_no[n]] += v
func _size(n: String, v: Vector3) -> void: var i: int = _no[n]; _b[i] = _b[i] * Basis.from_scale(v)
func _joint(i: int) -> void: var x := Transform3D(_b[i], _at[i] + _o[i] - _b[i] * _at[i]); g[i] = g[_up[i]] * x if _up[i] >= 0 else x
func _solve() -> void: for i in g.size(): _joint(i)
## two bones to a place (body space); they stand in the list behind their parents and after everything they hang on
func _limb(a: String, c: String, foot: Vector3, to: Vector3, pole := Vector3.ZERO) -> void:
	var i: int = _no[a]; var j: int = _no[c]; var root: Transform3D = g[_up[i]] if _up[i] >= 0 else Transform3D(); var h := _at[i] + _o[i]; var k := _at[j]; var t := root.affine_inverse() * to; var A := k - _at[i]; var B := foot - k; var l := A.length(); var m := B.length(); var d := t - h; var q := clampf(d.length(), absf(l - m) + 0.01, (l + m) * 0.999); d = d.normalized() if d.length() > 0.001 else Vector3.DOWN
	var bend := pole if pole != Vector3.ZERO else A - d * A.dot(d); bend = (bend - d * bend.dot(d)).normalized(); var x := (l * l - m * m + q * q) / (2.0 * q); var knee := d * x + bend * sqrt(maxf(0.0, l * l - x * x))
	var u := Basis(Quaternion(A.normalized(), knee.normalized())); var w := Basis(Quaternion(B.normalized(), (d * q - knee).normalized())); _b[i] = u; _b[j] = u.inverse() * w; _joint(i); _joint(j)
static func _ease(x: float) -> float: x = clampf(x, 0.0, 1.0); return x * x * (3.0 - 2.0 * x)
static func _bump(x: float) -> float: return sin(clampf(x, 0.0, 1.0) * PI)
func _blink(open := 1.0) -> void:
	var t: float = _s.get("blink", 1.0) - _dt; if t < -0.14: t = 1.5 + 4.0 * randf()
	_s.blink = t; _size("eyes", Vector3(1.0, maxf(0.04, open * (1.0 if t > 0.0 else absf(t + 0.07) / 0.07)), 1.0))
func pose(b: Object, dt: float) -> void:
	_r = Body.rig(b.kind); _up = _r.up; _at = _r.at; _no = _r.no; _s = b.soul; _dt = dt; var n: int = _r.n; g.resize(n); _b.resize(n); _o.resize(n); _o.fill(Vector3.ZERO); _b.fill(Basis()); off = Transform3D(); glow = 0.0; tip = Transform3D()
	var turn := angle_difference(float(_s.get("yaw", b.yaw)), b.yaw) / maxf(dt, 0.001); _s.yaw = b.yaw; _s.turn = lerpf(float(_s.get("turn", 0.0)), clampf(turn, -4.0, 4.0), minf(1.0, dt * 8.0)); _s.v = lerpf(float(_s.get("v", 0.0)), b.speed, minf(1.0, dt * 7.0)); _s.walk = float(_s.get("walk", b.id * 0.37)) + float(_s.v) * dt; _s.t = float(_s.get("t", b.id * 1.7)) + dt
	_s.down = move_toward(float(_s.get("down", 0.0)), 1.0 if b.act == "hurt" and b.flags & 1 else 0.0, dt * 4.0); call(b.kind, b)
	if b.jolt.length() > 0.01: off.origin += off.basis.inverse() * (Basis(Vector3.UP, -b.yaw) * b.jolt)
func _end(b: Object, side := 1.45, low := 0.1, sink := 0.7) -> void:
	           # falls on its side, lies, and the ground takes it
	var k := _ease(b.t / 0.45); var j := _bump((b.t - 0.42) / 0.25) * 0.08; off = Transform3D(Basis(Vector3.BACK, k * side - j), Vector3(0, low * k - sink * _ease((b.t - 1.3) / 0.8), 0))

# ------------------------------------------------------------------ one leg, one ear
func hopkin(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var hop: float = fposmod(float(_s.walk) / (1.9 if v > 3.0 else 0.8), 1.0); var go := clampf(v / 1.2, 0.0, 1.0); var air := _bump((hop - 0.25) / 0.75) * go; var press := _bump(hop / 0.28) * go; var deep := _near("deep", 1.0 if b.act == "hide" else 0.0, 7.0)
	var y := air * (0.62 if v > 3.0 else 0.22); var sq := 1.0 - 0.20 * press + 0.07 * air; var idle := sin(t * 2.1) * 0.02
	_rot("body", 0.18 * go * (1.0 - 2.0 * hop) + idle, 0.0, sin(t * 1.3) * 0.03 * (1.0 - go)); _size("body", Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq))); _rot("top", -0.10 * air + 0.05 * sin(t * 1.7), float(_s.turn) * 0.05, 0.0); _rot("leg", 0.5 * air * go, 0.0, 0.0); _rot("foot", 0.55 * air, 0.0, 0.0)
	var e := _spring("ear", -y * 1.6 + 0.03 * v, 90.0, 6.0); var up := 0.0
	match b.act:
		"look": var k := _ease(b.t / 0.25); _rot("top", -0.12 * k, sin(b.t * 5.0) * 0.5 * k, 0.16 * k); up = 0.5 * k          # looks back, which is its mistake
		"eat": var k := 0.5 + 0.5 * sin(b.t * 9.0); _rot("body", 0.45 + 0.16 * k); _rot("top", 0.25 * k); _rot("leg", -0.42)
		"hurt": _rot("top", -0.5 * _bump(b.t / 0.4), sin(b.t * 30.0) * 0.2 * (1.0 - _ease(b.t / 0.5))); up = -0.8
		"stuck": _rot("body", 0.3 * sin(b.t * 11.0), 0.0, 0.35 * sin(b.t * 7.0)); y = 0.05
		"bite": pass
	_rot("leaf", e * 0.5 + 0.25 * up, 0.0, sin(t * 2.6) * 0.05); _rot("tip", e - 0.5 * up + sin(t * 3.1 + 1.0) * 0.06); _blink(0.05 if deep > 0.5 else 1.3 if b.act == "look" else 1.0); _solve(); off.origin.y = y - 0.66 * deep
	if deep > 0.02: off.basis = Basis(Vector3.BACK, 0.05 * sin(t * 0.9) * deep)
	if b.act == "die": _end(b, 1.5, 0.22, 0.6)

# ------------------------------------------------------------------ four posts and a roof
func thatcher(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var w: float = float(_s.walk) / (2.1 if v > 2.5 else 1.25) * TAU; var go := clampf(v / 0.7, 0.0, 1.0); var run := clampf((v - 2.0) / 2.0, 0.0, 1.0); var pitch := 0.0; var y := 0.0; var z := 0.0; var head := 0.0; var jaw := 0.0; var legs := PackedFloat32Array([0, 0, 0, 0]); var yaw := 0.0; var open := 1.0; var sleep := _near("sleep", 1.0 if b.act == "sleep" else 0.0, 1.5); var graze := _near("graze", 1.0 if b.act == "eat" else 0.0, 3.0)
	var l := ["fl", "fr", "bl", "br"]; var ph := [0.0, PI, PI * 1.5, PI * 0.5] if run < 0.5 else [0.0, 0.5, PI, PI + 0.5]
	for i in 4: legs[i] = sin(w + ph[i]) * (0.24 + 0.28 * run) * go
	y = absf(sin(w)) * 0.05 * go + 0.10 * run * absf(sin(w * 0.5 + 0.4)); var roll := sin(w) * 0.045 * go; pitch = 0.05 * run * sin(w + 0.8); head = 0.05 * sin(t * 0.9) + 0.06 * sin(w) * go
	match b.act:
		"wind":
			if b.tell == 1: var k := _ease(b.t / 1.05); pitch = -0.62 * k; y = 0.36 * k; z = -0.35 * k; legs[0] = -0.7 * k + 0.15 * sin(b.t * 9.0) * k; legs[1] = -0.55 * k - 0.15 * sin(b.t * 9.0) * k; legs[2] = 0.60 * k; legs[3] = 0.60 * k; head = -0.35 * k; jaw = 0.3 * k; glow = k      # the roof goes up
			else: var k := _ease(b.t / 0.35); pitch = 0.20 * k; y = -0.14 * k; z = -0.22 * k; head = 0.42 * k; legs[1] = -0.55 * _bump((b.t - 0.2) / 0.3) + 0.5 * _bump((b.t - 0.5) / 0.35); legs[0] = -0.15 * k; yaw = 0.18 * k; glow = k; open = 1.0 - 0.45 * k
		"bite":
			if b.tell == 1: var k := _ease(b.t / 0.12); var q := _ease((b.t - 0.25) / 0.4); pitch = lerpf(-0.62, 0.16, k) * (1.0 - q); y = lerpf(0.36, -0.10, k) * (1.0 - q); z = lerpf(-0.35, 0.35, k) * (1.0 - q); head = 0.3 * (1.0 - q); jaw = 0.5 * (1.0 - q)
			else: var k := _ease(b.t / 0.14); var q := _ease((b.t - 0.2) / 0.4); z = 0.55 * k * (1.0 - q); yaw = (0.18 - 0.62 * k) * (1.0 - q); head = (0.42 - 0.75 * k) * (1.0 - q); pitch = (0.20 - 0.28 * k) * (1.0 - q)
		"hurt": var k := _bump(b.t / 0.45); head = -0.5 * k; pitch = -0.08 * k; jaw = 0.4 * k; open = 1.3; roll += 0.06 * sin(b.t * 24.0) * (1.0 - _ease(b.t / 0.5))
		"look": head = -0.28 * _ease(b.t / 0.5); open = 1.15
	var d: float = _s.down; pitch += 0.20 * d; y -= 0.34 * d; legs[0] -= 0.9 * d; legs[1] += 0.5 * d; head += 0.25 * sin(t * 6.0) * d
	y += sin(t * 1.5) * 0.012 - 0.06 * sleep; var hum: float = sleep * 0.03 * sin(t * 2.1)
	_rot("body", pitch, yaw, roll); _o[_no.body] = Vector3(0, y, z); for i in 4: _rot(l[i], legs[i] - pitch, 0.0, -roll); _o[_no[l[i]]].y += maxf(0.0, cos(w + ph[i])) * 0.10 * go
	_rot("head", head + 0.62 * graze + 0.34 * sleep + 0.05 * sin(t * 3.0) * graze, float(_s.turn) * 0.16 + 0.22 * sin(t * 0.37 + b.id) * (1.0 - go) * (1.0 - sleep), 0.0); _move("head", Vector3(0, -0.16 * graze - 0.05 * sleep, 0.06 * graze)); _rot("jaw", jaw + 0.13 * maxf(0.0, sin(t * 6.0)) * graze + 0.05 * sleep); _move("jaw", Vector3(0.05 * sin(t * 3.0) * graze, 0, 0))
	var rf := _spring("roof", pitch + roll * 0.5, 70.0, 7.0) - pitch; _rot("roof", rf * 0.35, 0.0, _spring("roll", -roll * 1.5 - float(_s.turn) * 0.03, 60.0, 6.0)); _size("roof", Vector3(1.0, 1.0 + hum + 0.05 * clampf(y * 2.0, -1.0, 1.0), 1.0)); _rot("fringe", _spring("fringe", head * 0.5 + 0.4 * graze, 50.0, 5.0) * 0.7); _rot("tail", 0.15 + 0.3 * run + 0.10 * sin(t * 1.9), 0.0, 0.35 * sin(t * 1.3 + b.id) * (1.0 - sleep))
	# the bird: sits, hops, turns its head; goes when it gets wild up there, and comes back as if nothing had been
	var wild: bool = b.act in ["wind", "bite", "hurt", "die"] or v > 3.0; var fl: float = clampf(float(_s.get("fly", 0.0)) + (_dt * 0.9 if wild else -_dt * 0.25), 0.0, 1.0); _s.fly = fl; var beat := sin(t * 34.0); var hp: float = _bump(fposmod(t * 0.31, 1.0) * 6.0) * 0.06
	_move("bird", Vector3(sin(fl * 5.0) * 1.3 * fl, hp + 3.4 * fl, -2.6 * fl * fl)); _rot("bird", -0.4 * minf(fl * 5.0, 1.0), floorf(t * 0.31) * 2.2 + fl * 3.0, 0.35 * beat * minf(fl * 6.0, 1.0)); _size("bird", Vector3.ONE * maxf(0.01, 1.0 - smoothstep(0.7, 1.0, fl)) * (0.0 if b.flags & 4 else 1.0) + Vector3.ONE * 0.001)
	_blink(lerpf(open, 0.05, sleep)); _solve()
	if b.act == "die": _end(b, 1.35, 0.35, 1.9)

# ------------------------------------------------------------------ slate
func clinker(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var w: float = float(_s.walk) / 0.5 * TAU; var go := clampf(v / 0.6, 0.0, 1.0); var f := _near("fold", 1.0 if b.act in ["hide", "sleep"] else 0.0, 14.0 if b.act == "hide" else 5.0); var rear := 0.0; var open := 0.12 + 0.08 * sin(t * 1.6); var z := 0.0; var y := 0.02 * sin(t * 1.9) + 0.02 * absf(sin(w)) * go; var reach := 0.0; var wide := 0.0
	match b.act:
		"wind": var k := _ease(b.t / 0.3); rear = 0.46 * k; open = 0.95 * k + 0.1 * sin(b.t * 24.0) * k; z = -0.14 * k; y += 0.10 * k; wide = 0.55 * k; glow = _ease(b.t / 0.25)
		"bite": var k := _ease(b.t / 0.08); var q := _ease((b.t - 0.22) / 0.3); rear = lerpf(0.46, -0.12, k) * (1.0 - q); z = lerpf(-0.14, 0.34, k) * (1.0 - q); open = 0.9 * (1.0 - _ease((b.t - 0.05) / 0.05)); wide = lerpf(0.55, -0.2, k) * (1.0 - q); reach = 0.14 * k * (1.0 - q); glow = 1.0 - k
		"hurt": var k := _bump(b.t / 0.35); rear = 0.2 * k; z = -0.10 * k
		"eat": rear = -0.20; open = 0.3 + 0.3 * sin(b.t * 10.0)
	var d: float = _s.down; y -= 0.16 * d; var carry := 1.0 if b.item != "" else 0.0
	_o[_no.body] = Vector3(0, y - 0.235 * f, z); _rot("body", -rear + 0.03 * sin(w) * go, 0.0, 0.03 * cos(w) * go + 0.10 * d)
	for i in 6:
		var n: String = ["l1", "l2", "l3", "r1", "r2", "r3"][i]; var s := 1.0 if i < 3 else -1.0; var ph: float = w + (PI if i % 2 else 0.0) + (PI if i >= 3 else 0.0); var lift := maxf(0.0, cos(ph)) * 0.35 * go + (0.8 * rear if i % 3 == 0 else 0.0) + 0.5 * d * (0.5 + 0.5 * sin(t * 15.0 + i * 2.0))
		_rot(n, 0.0, sin(ph) * 0.34 * go * s, s * (lift + 1.05 * f)); _size(n, Vector3.ONE * (1.0 - 0.62 * f)); _rot(n, rear * 0.9 * (1.0 - f))
	for s: float in [1.0, -1.0]:
		var e := "l" if s > 0.0 else "r"; _rot("c" + e, -rear * 0.2 - 0.9 * f - 0.25 * carry, s * (wide + 0.10 * sin(t * 1.2 + s)) - s * 1.3 * f - s * 0.35 * carry, 0.0); _move("c" + e, Vector3(-s * 0.06 * f, 0.10 * rear - 0.02 * f, reach - 0.18 * f)); _size("c" + e, Vector3.ONE * (1.0 - 0.45 * f)); _rot("p" + e, 0.0, -s * open * (1.0 - f), 0.0)
		var ey := _spring("e" + e, 0.06 * sin(t * (1.1 + 0.3 * s)) + 0.05 * go, 80.0, 8.0); _rot("e" + e, ey - 0.25 * rear, 0.0, -s * 0.10 * sin(t * 0.7 + s)); _move("e" + e, Vector3(0, -0.34 * f - 0.20 * d, -0.08 * f)); _size("e" + e, Vector3.ONE * (1.0 - 0.5 * f))
	_rot("front", -0.10 * rear + 0.12 * f); _move("front", Vector3(0, 0.02 * f, -0.02 * f)); _rot("back", 0.16 * rear - 0.12 * f); _solve(); tip = Transform3D(Basis(), Vector3(0, 0.42, 0.62)) * g[_no.body]
	if b.act == "die": _end(b, 2.7, 0.62, 1.0)

# ------------------------------------------------------------------ the landlord
func filch(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var run := clampf((v - 2.4) / 2.0, 0.0, 1.0); var step := lerpf(0.52, 1.05, run); var w: float = fposmod(float(_s.walk) / (step * 2.0), 1.0); var go := clampf(v / 0.5, 0.0, 1.0); var y := 0.0; var z := 0.0; var pitch := 0.28 * run; var neck := 0.0; var nod := 0.0; var look := 0.0; var bill := 0.0; var wings := run * 0.9; var bow := 0.0; var open := 1.0
	var bob := fposmod(w * 2.0, 1.0); var hold := (0.5 - bob) * step * 0.55 * go * (1.0 - run)                                      # the head waits while the body goes on, as with all landlords
	match b.act:
		"wind": var k := _ease(b.t / 0.18); look = (0.95 if b.t < 0.3 else -0.95) * k; neck = -0.45 * k; nod = -0.15 * k; z = -0.10 * k; glow = k; open = 1.25
		"bite": var k := _ease(b.t / 0.08); var q := _ease((b.t - 0.15) / 0.3); neck = lerpf(-0.45, 0.85, k) * (1.0 - q); nod = 0.35 * k * (1.0 - q); z = 0.28 * k * (1.0 - q); bow = 0.35 * k * (1.0 - q); bill = 0.3 * (1.0 - q)
		"steal", "eat": var k := _bump(b.t / 1.1); bow = 0.95 * k; neck = 0.75 * k; nod = 0.55 * k; bill = 0.45 * _bump((b.t - 0.3) / 0.3)
		"hurt": var k := _bump(b.t / 0.5); wings = k; neck = -0.3 * k; bill = 0.5 * k; open = 1.35; look = 0.3 * sin(b.t * 30.0) * k
		"look": look = 1.0 * signf(sin(b.t * 1.7)) * _ease(b.t / 0.2); neck = -0.18
	var d: float = _s.down; y -= 0.30 * d; wings = maxf(wings, d); look += 0.5 * sin(t * 9.0) * d; var gaze: float = (0.55 * sin(floorf(t * 0.6 + b.id) * 2.4) if go < 0.5 else 0.12 * sin(t)); look += _near("gaze", gaze, 9.0) * (1.0 - absf(look))
	y += -0.035 * go * absf(cos(w * TAU)) + 0.10 * run * absf(sin(w * TAU)); _o[_no.body] = Vector3(0, y - 0.10 * bow, z); _rot("body", pitch + bow * 0.8 + 0.02 * sin(t * 1.7), 0.05 * sin(w * TAU) * go, 0.07 * cos(w * TAU) * go * (1.0 - run))
	_rot("neck", neck - pitch * 0.4 + 0.25 * run + hold * 0.8, look * 0.35, 0.0); _rot("head", nod - neck * 0.5 - hold * 0.8 - pitch * 0.6, look * 0.75, 0.06 * sin(t * 0.8)); _rot("bill", bill + (0.06 if b.item != "" else 0.0)); _rot("crest", _spring("crest", -0.5 * run + (0.5 if b.act in ["wind", "hurt", "look"] else 0.0) + 0.1 * neck, 90.0, 7.0))
	for s: float in [1.0, -1.0]: var e := "l" if s > 0.0 else "r"; var flap := sin(t * (22.0 if run > 0.3 else 14.0)) * 0.5; _rot("w" + e, -0.25 * wings, s * (0.10 + 0.5 * wings), s * (1.05 + flap) * wings)
	_rot("tail", -0.15 * sin(t * 2.2) * 0.3 + 0.35 * wings - 0.3 * bow); _blink(open)
	for n: String in ["body", "neck", "head", "bill", "wl", "wr", "tail", "crest", "eyes"]: _joint(_no[n])
	for s: float in [1.0, -1.0]:                                     # the stilts: each foot has its place on the ground
		var e := "l" if s > 0.0 else "r"; var p := fposmod(w + (0.0 if s > 0.0 else 0.5), 1.0); var sw := clampf((p - 0.58) / 0.42, 0.0, 1.0); var fz := lerpf(0.5, -0.5, p / 0.58) if p < 0.58 else lerpf(-0.5, 0.5, _ease(sw)); var up := _bump(sw) * lerpf(0.30, 0.26, run) * go; var foot := Vector3(0.12 * s, 0.05, 0.0); var to := foot + Vector3(-0.02 * s * go, up, fz * step * go) + Vector3(s * 0.10, 0, 0.18 * s) * d
		_limb("t" + e, "s" + e, foot, to, Vector3(0, 0, -1)); var i: int = _no["f" + e]; _b[i] = g[_no["s" + e]].basis.inverse() * Basis(Vector3.RIGHT, 0.9 * _bump(sw) * go); _joint(i)
	tip = g[_no.head] * Transform3D(Basis(), Vector3(0, 1.44, 0.82))
	if b.act == "die": _end(b, 1.5, 0.15, 0.8)

# ------------------------------------------------------------------ fox in front of a pike
func skulk(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var run := clampf((v - 2.2) / 2.0, 0.0, 1.0); var step := lerpf(0.62, 1.35, run); var w: float = fposmod(float(_s.walk) / (step * 2.0), 1.0); var go := clampf(v / 0.5, 0.0, 1.0); var y := 0.0; var z := 0.0; var pitch := 0.0; var chest := 0.0; var head := 0.0; var jaws := 0.0; var wag := 1.0; var spread := 0.0; var roll := 0.0; var open := 1.0; var fore := Vector3.ZERO; var aft := Vector3.ZERO; var low := _near("low", 1.0 if b.flags & 2 else 0.0, 5.0); var look := 0.0
	glow = 0.10 + 0.06 * sin(t * 2.0) + 0.12 * low; y = -0.13 * low; head = 0.12 * low
	match b.act:
		"wind":
			if b.tell == 1: var k := _ease(b.t / 0.3); y = -0.36 * k; z = -0.18 * k; spread = 0.15 * k; wag = 0.0; head = 0.06 * k; chest = 0.10 * k; glow = 0.15 + 0.85 * k * (0.5 + 0.5 * sin(b.t * b.t * 26.0)); jaws = 0.10 * k; fore.z = 0.14 * k; aft.z = 0.10 * k      # lies flat, tail still
			else: var k := _ease(b.t / 0.28); z = -0.26 * k; pitch = -0.20 * k; y = 0.02 * k; head = -0.16 * k + 0.03 * sin(b.t * 40.0) * k; jaws = 0.62 * k; glow = k; wag = 0.4; open = 1.2
		"bite":
			if b.tell == 1: var k := clampf(b.t / 0.36, 0.0, 1.0); y = 0.55 * _bump(k) - 0.15 * (1.0 - _ease((b.t - 0.36) / 0.3)) * signf(k - 1.0 + 0.001); pitch = lerpf(-0.45, 0.35, k) * (1.0 - _ease((b.t - 0.36) / 0.2)); jaws = 0.66 * (1.0 - _ease((b.t - 0.30) / 0.07)); fore = Vector3(0, 0.30, 0.34) * _bump(k); aft = Vector3(0, 0.20, -0.45) * _bump(k); glow = 1.0 - 0.7 * _ease((b.t - 0.3) / 0.3); wag = 0.0
			else: var k := _ease(b.t / 0.09); var q := _ease((b.t - 0.18) / 0.3); z = lerpf(-0.26, 0.62, k) * (1.0 - q); pitch = lerpf(-0.20, 0.12, k) * (1.0 - q); jaws = 0.62 * (1.0 - _ease((b.t - 0.06) / 0.05)); glow = 1.0 - 0.8 * _ease(b.t / 0.35); head = 0.10 * sin(b.t * 32.0) * (1.0 - q)
		"hurt": var k := _bump(b.t / 0.35); z = -0.12 * k; head = -0.35 * k; look = 0.5 * k; jaws = 0.25 * k; open = 0.5
		"howl": var k := _ease(b.t / 0.5) * (1.0 - _ease((b.t - 2.3) / 0.4)); chest = -0.30 * k; head = -0.85 * k; jaws = (0.34 + 0.06 * sin(b.t * 26.0)) * k; glow = 0.2 + 0.8 * k; wag = 0.1; open = 1.0 - 0.9 * k
		"eat": var k := _ease(b.t / 0.3); chest = 0.28 * k; head = 0.62 * k; jaws = 0.20 * absf(sin(b.t * 7.0)) * k; look = 0.25 * sin(b.t * 7.0) * k; y = -0.10 * k; wag = 1.6
		"sleep": var k := _near("nap", 1.0, 2.0); y = -0.46 * k; head = 0.25 * k; spread = 0.14 * k; fore.z = 0.20 * k; aft.z = 0.22 * k; open = 0.05; glow = 0.10 + 0.08 * sin(t * 1.3); wag = 0.2
		"look": head = -0.10; look = 0.6 * sin(b.t * 2.0)
	if b.act != "sleep": _s.nap = 0.0
	var d: float = _s.down; roll = 1.1 * d; y -= 0.36 * d; head += 0.25 * sin(t * 13.0) * d; jaws = maxf(jaws, 0.25 * d); glow = lerpf(glow, 0.5 + 0.5 * sin(t * 18.0), d)
	var g1 := sin(w * TAU); y += lerpf(0.018 * absf(g1), 0.10 * maxf(0.0, sin(w * TAU + 0.6)), run) * go; pitch += 0.13 * run * sin(w * TAU + 1.6) * go; chest += -0.10 * run * sin(w * TAU + 1.2) * go; y += 0.008 * sin(t * 2.4)
	_o[_no.hips] = Vector3(0, y, z); _rot("hips", pitch, 0.05 * g1 * go * (1.0 - run), roll); _rot("chest", chest, float(_s.turn) * 0.07 - 0.05 * g1 * go * (1.0 - run)); _rot("head", head - pitch * 0.7 - chest * 0.5 + 0.04 * sin(t * 1.1), look + float(_s.turn) * 0.10 + 0.16 * sin(t * 0.8 + b.id) * (1.0 - go) * (1.0 if b.act == "" else 0.0)); _rot("jl", 0.0, jaws, 0.0); _rot("jr", 0.0, -jaws, 0.0)
	var ta := _spring("t1", sin(t * 3.0 + w * TAU) * 0.16 * wag - float(_s.turn) * 0.14, 70.0, 7.0); var tb := _spring("t2", ta * 1.4, 60.0, 5.0); _rot("t1", 0.10 - 0.25 * run + 0.15 * low, ta); _rot("t2", 0.05 * sin(t * 2.0), tb); _rot("fin", 0.0, tb * 1.3, 0.25 * sin(t * 2.3) * wag); _rot("dors", -0.35 * run - 0.5 * low + (0.35 if b.act in ["wind", "howl"] else 0.0)); _blink(open)
	for n: String in ["hips", "chest", "head", "jl", "jr", "t1", "t2", "fin", "dors", "eyes"]: _joint(_no[n])
	var lean := Vector3(0, 0, z * 0.15)
	for i in 4:
		var s := 1.0 if i % 2 == 0 else -1.0; var front := i < 2; var ph: float = ([0.0, 0.5, 0.5, 0.0][i]) if run < 0.5 else ([0.0, 0.14, 0.52, 0.66][i]); var p := fposmod(w + ph, 1.0); var stand := lerpf(0.60, 0.42, run); var sw := clampf((p - stand) / (1.0 - stand), 0.0, 1.0); var fz := lerpf(0.5, -0.5, p / stand) if p < stand else lerpf(-0.5, 0.5, _ease(sw)); var foot := Vector3(0.17 * s, 0.045, 0.34) if front else Vector3(0.18 * s, 0.045, -0.46)
		var to := foot + lean + Vector3(s * spread - 0.03 * s * go, _bump(sw) * lerpf(0.13, 0.22, run) * go, fz * step * lerpf(0.9, 0.72, run) * go) + (fore if front else aft); if d > 0.0: to = to.lerp(g[0] * (foot + Vector3(0, 0.10 + 0.08 * sin(t * 16.0 + i * 1.9), 0.10 * sin(t * 12.0 + i))), d)
		_limb(("fa" if front else "ha") + ("l" if s > 0.0 else "r"), ("fb" if front else "hb") + ("l" if s > 0.0 else "r"), foot, to, Vector3(0, 0, -1))
	tip = g[_no.head] * Transform3D(Basis(), Vector3(0, 0.74, 1.40))
	if b.act == "die": glow = (1.0 - _ease(b.t / 0.9)) * (0.6 + 0.4 * sin(b.t * 30.0)); _end(b, 1.5, 0.16, 0.9)

# ------------------------------------------------------------------ somebody
func bystander(b: Object) -> void:
	var t: float = _s.t; var sit := _near("sit", 1.0 if b.flags & 8 else 0.0, 4.0); _size("coat", Vector3(1.0 + 0.10 * sit, 1.0 - 0.30 * sit, 1.0 + 0.10 * sit)); _rot("coat", 0.0, 0.0, 0.014 * sin(t * 0.7)); _rot("chest", 0.03 * sin(t * 0.9), 0.05 * sin(t * 0.31), 0.0); _rot("collar", 0.0, 0.12 * sin(t * 0.23)); _rot("hat", 0.03 * sin(t * 0.5), 0.08 * sin(t * 0.23)); _solve()
	if b.act == "die": var k := _ease(b.t / 0.5); off = Transform3D(Basis.from_scale(Vector3(1.0 + 0.7 * k, maxf(0.02, 1.0 - k), 1.0 + 0.7 * k)), Vector3(0, -0.05 * _ease((b.t - 0.8) / 0.8), 0))      # he was never as solid as he looked

# ------------------------------------------------------------------ a thumb of moss
func nib(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var go := clampf(v / 0.8, 0.0, 1.0); var w: float = float(_s.walk) * 11.0; var sq := 1.0 + 0.05 * sin(t * 3.0) + 0.06 * sin(w * 2.0) * go; var lid := 0.0; var z := 0.0; var y := 0.0; var curl := 0.0
	match b.act:
		"wind": var k := _ease(b.t / 0.25); sq = 1.0 - 0.28 * k + 0.05 * sin(b.t * 50.0) * k; lid = 0.95 * _ease((b.t - 0.16) / 0.22) * (1.0 + 0.10 * sin(b.t * 44.0)); z = -0.06 * k; glow = k * 1.4; curl = k
		"bite": var k := _ease(b.t / 0.08); var q := _ease((b.t - 0.16) / 0.25); lid = 0.95 * (1.0 - _ease((b.t - 0.10) / 0.05)); z = 0.34 * k * (1.0 - q); y = 0.16 * _bump(b.t / 0.2); glow = 1.0 - q
		"hurt": sq = 1.0 + 0.25 * _bump(b.t / 0.3)
		"eat": lid = 0.3 * absf(sin(b.t * 12.0))
	_o[_no.body] = Vector3(0, y + 0.02 * absf(sin(w)) * go, z); _rot("body", 0.0, 0.10 * sin(w) * go, 0.06 * cos(w) * go); _size("body", Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq))); _rot("lid", -lid); _rot("fa", 0.28 * sin(w) * go, 0.22 * sin(w) * go); _rot("fb", -0.28 * sin(w) * go, -0.22 * sin(w) * go); _size("fa", Vector3.ONE * (1.0 - 0.45 * curl)); _size("fb", Vector3.ONE * (1.0 - 0.45 * curl)); _solve()
	if b.act == "die": _end(b, 2.9, 0.30, 0.5)

# ------------------------------------------------------------------ the one who sorts
const ARMS := ["ul", "dl", "ur", "dr"]                          # which arm is which: b.arm, the bits of b.busy
func attendant(b: Object) -> void:
	var v: float = _s.v; var t: float = _s.t; var w: float = float(_s.walk) / 0.75 * TAU * 0.5; var go := clampf(v / 0.7, 0.0, 1.0); var up := 0.0; var lean := 0.10 + 0.02 * sin(t * 1.1); var twist := 0.0; var y := 0.03 * absf(sin(w)) * go; var z := 0.0; var swing := 0.0; var nod := 0.0; var bell := 0.15 * sin(w) * go; var sweep := 0.0; var k := 0.0; var q := 0.0; var sit := _near("sit", 1.0 if b.act == "bow" else 0.0, 1.6); var nap := _near("nap", 1.0 if b.act == "sleep" else 0.0, 2.0)
	var tell: int = b.tell if b.act in ["wind", "bite"] else -1
	match b.act:
		"wind":
			k = _ease(b.t / 0.45)
			match tell:
				0: lean += 0.16 * k; twist = 0.0; nod = -0.10 * k; glow = k * (0.55 + 0.45 * sin(b.t * 5.0))
				1: lean += 0.06 * k; z = -0.12 * k; glow = k
				2: twist = 0.95 * _ease(b.t / 0.8); lean -= 0.05 * k; sweep = -1.0 * _ease(b.t / 0.8); glow = k
				3: up = _ease(b.t / 0.9); lean = lerpf(lean, -0.16, up); glow = 0.0
		"bite":
			k = _ease(b.t / 0.12); q = _ease((b.t - 0.30) / 0.45)
			match tell:
				1: z = 0.25 * k * (1.0 - q); lean += 0.22 * k * (1.0 - q)
				2: twist = lerpf(0.95, -1.05, _ease(b.t / 0.26)) * (1.0 - q); sweep = lerpf(-1.0, 1.0, _ease(b.t / 0.26)) * (1.0 - q); lean += 0.14 * (1.0 - q)
				3: up = 1.0 - k; lean = lerpf(-0.16, 0.48, k) * (1.0 - q) + lean * q; y -= 0.10 * k * (1.0 - q); nod = 0.3 * k * (1.0 - q)
		"gift": k = _ease(b.t / 0.5); nod = 0.28 * _bump(b.t / 1.2); bell = 0.5 * sin(b.t * 9.0) * (1.0 - _ease(b.t / 1.2))
		"hurt": k = _bump(b.t / 0.5); lean -= 0.16 * k; nod = -0.2 * k; bell = 0.7 * sin(b.t * 16.0) * (1.0 - _ease(b.t / 0.8))
		"look": twist = 0.55 * sin(b.t * 1.3); nod = 0.08
		"bow": lean = lerpf(lean, 0.34 + 0.30 * _bump((b.t - 2.4) / 1.8), _ease(b.t / 1.0)); nod = 0.35 * _ease((b.t - 2.4) / 0.6)
	var d: float = _s.down; lean += 0.28 * d; y -= 0.32 * d; twist += 0.10 * sin(t * 5.0) * d; var full: bool = b.busy & 15 == 15; if full and b.act == "": nod = 0.12; twist = 0.5 * sin(t * 1.4)      # its head goes from one to the other, full of reproach
	_o[_no.hips] = Vector3(0.03 * sin(w) * go, y + 0.20 * up - 0.62 * sit - 0.02 * nap, z); _rot("hips", 0.0, twist * 0.3, 0.025 * sin(w) * go); _rot("chest", lean + 0.16 * nap, twist * 0.7, 0.03 * cos(w) * go); _rot("rack", _spring("rack", nod - lean * 0.6, 60.0, 6.0) + 0.10 * nap, _spring("rackt", twist * 0.25 + 0.5 * float(_s.turn) * 0.1, 40.0, 5.0), 0.05 * sin(t * 0.8)); _rot("bell", _spring("bell", 0.5 * lean + bell, 50.0, 2.5) - 0.3 * lean, 0.0, _spring("bellz", 0.06 * sin(w) * go + 0.3 * (_s.turn * 0.1), 50.0, 2.5))
	if tell == 3: _s.bell = Vector2.ZERO                                  # the bell stops
	for i in 3: var c: String = ["coatl", "coatm", "coatr"][i]; _rot(c, 0.10 + lean * -0.8 + 0.25 * go + _spring(c, clampf(v * 0.10, 0.0, 0.4) + 0.05 * sin(t * 1.3 + i), 40.0, 5.0) * 0.6, 0.0, _spring(c + "z", sweep * -0.7 + 0.12 * float(_s.turn), 46.0 - i * 6.0, 4.0))
	_rot("shl", 0.0); _o[_no.shl] += Vector3(0, maxf(0.0, cos(w)) * 0.12 * go, sin(w) * 0.26 * go + 0.42 * sit); _o[_no.shr] += Vector3(0, maxf(0.0, -cos(w)) * 0.12 * go, -sin(w) * 0.26 * go + 0.42 * sit); _o[_no.shl].y += 0.62 * sit - y; _o[_no.shr].y += 0.62 * sit - y
	for n: String in ["hips", "chest", "rack", "bell", "coatl", "coatm", "coatr", "shl", "shr"]: _joint(_no[n])
	for i in 4:
		var n: String = ARMS[i]; var s := 1.0 if i < 2 else -1.0; var top := i % 2 == 0; var wrist := _at[_no["h" + n]]; var rest := Vector3(s * (0.50 if top else 0.34), (1.52 if top else 1.22) + 0.03 * sin(t * 1.3 + i * 1.6), 0.78 if top else 0.62); var palm := Vector3(0.25, -s * 0.5, 0.0); var curl := 0.25 + 0.12 * sin(t * 1.5 + i * 2.2)      # patient fingers
		if b.act == "" and go < 0.5 and not (b.busy >> i) & 1: rest += Vector3(0.10 * sin(t * 0.6 + i * 2.0), 0.10 * sin(t * 0.9 + i * 1.3), 0.08 * sin(t * 0.7 + i))
		var to := rest; var mine: bool = b.arm == i or b.act in ["wind", "bite"] and tell == 1 and (b.open_arms >> i) & 1
		if (b.busy >> i) & 1: to = Vector3(s * (0.95 if top else 0.75), (2.35 if top else 1.55) + 0.03 * sin(t * 2.0 + i), 0.45); palm = Vector3(-0.3, 0, PI * s); curl = 0.5      # carries what it was given, held away like a wet dog
		elif tell == 0 and (b.open_arms >> i) & 1: var e := _ease(b.t / 0.6); to = rest.lerp(Vector3(s * 0.30 + (0.28 if top else -0.05) * s, 1.05 + 0.05 * sin(b.t * 3.0), 1.95), e); palm = Vector3(0.05, 0, PI * s * e); curl = 0.18 + 0.10 * sin(b.t * 6.0)       # open, and waits
		elif tell == 1 and mine: to = Vector3(s * 0.30, 1.15, 1.75).lerp(Vector3(s * 0.40, 1.45, 1.35), _ease(b.t / 0.5)) if b.act == "wind" else Vector3(s * 0.40, 1.45, 1.35).lerp(Vector3(s * 0.05, 0.95, 2.15), k).lerp(rest, q); palm = Vector3(-0.35, 0, 0); curl = -0.35 if b.act == "wind" else 1.35 * k
		elif tell == 2 and s > 0.0: var a := lerpf(0.3, 2.35, _ease(b.t / 0.8)) if b.act == "wind" else lerpf(2.35, -1.3, _ease(b.t / 0.26)); to = Vector3(sin(a) * 1.75, 1.05 if top else 0.80, cos(a) * 1.75).lerp(rest, q); to = Basis(Vector3.UP, -twist) * to if b.act == "wind" else to; palm = Vector3(0, a * 0.6, -1.4); curl = 0.1
		elif tell == 3 and top: to = rest.lerp(Vector3(s * 0.28, 3.55, 0.30), up) if b.act == "wind" else Vector3(s * 0.28, 3.55, 0.30).lerp(Vector3(s * 0.16, 0.42, 1.75), k).lerp(rest, q); palm = Vector3(-1.1 * up + 0.5 * (1.0 - up), 0, 0); curl = 1.5
		elif b.act == "sleep": to = Vector3(s * 0.52, 0.95 if not top else 1.15, 0.42); palm = Vector3(1.1, 0, 0)
		elif b.act == "bow": var e := _ease((b.t - 0.5 - i * 0.45) / 0.5); to = rest.lerp(Vector3(-s * 0.10, 1.05 + 0.16 * (1 if top else 0), 0.72), e); var h := _ease((b.t - 2.6) / 0.8) if i == 2 else 0.0; to = to.lerp(Vector3(-0.15, 1.0, 1.75), h); palm = Vector3(0.2, -s * 1.2, 0).lerp(Vector3(0, 0, PI * s), h)       # holds out your hat
		elif b.act == "gift" and b.arm == i: to = Vector3(s * 0.35, 1.05, 1.9).lerp(Vector3(s * 0.9, 2.3 if top else 1.55, 0.5), k); palm = Vector3(-0.3, 0, PI * s); curl = 0.7
		if d > 0.0: to = to.lerp(Vector3(s * (0.8 if top else 0.55), 0.45, 0.95), d)
		for c in 3: var key := "%d%d" % [i, c]; to[c] = _spring(key, to[c], 260.0 if b.act == "bite" else 90.0, 26.0 if b.act == "bite" else 15.0)
		_limb("a" + n, "f" + n, wrist, to, Vector3(s * 1.0, -0.5, -0.35)); var hi: int = _no["h" + n]; _b[hi] = g[_no["f" + n]].basis.inverse() * Basis.from_euler(palm); _joint(hi); var gi: int = _no["g" + n]; _b[gi] = Basis(Vector3.RIGHT, curl); _joint(gi)
	if b.act == "die": _end(b, 0.0, 0.0, 3.6)
