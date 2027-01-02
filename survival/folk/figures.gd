extends RefCounted
## The four of Eaves as figures: sculpted parts on joints (folk/bake/folk.mjs), moved by hand here. No faces: what they feel is in the hat, the lamp, the hand, the lead.
##   setup(pic)   one.place(p, yaw) home and where he looks by himself   one.up 0..1 (0 = only the hat on the ground, the rest is under it)   one.say(secs, speaker)   one.look(Vector3 or null)   one.tug() somebody pulls at the hat   one.lose(bool) the hat is gone altogether   one.hit(dx, dz)   one.like 0..1   tick(dt, eye)   head(k) -> Vector3 over which words stand
## The one trick: somebody who is not there has sunk by exactly the height of his hat.
const M := preload("res://core/mesh.gd")
const D := "folk/mesh/"
const HIGH := {"captain": 2.015, "sevens": 1.475, "hush": 1.33, "mark": 1.25}      # where the hat sits
const PARTS := {
	"captain": ["body", "horn", "hat", "upper", "fore"], "sevens": ["body", "bowler", "storm", "menu", "arm_h", "arm_i", "table"],
	"hush": ["body", "foot", "bonnet", "lamp"], "mark": ["body", "hat", "arm", "cord", "lead"]}
const CASTS := ["body", "hat", "bowler", "storm", "bonnet", "table", "horn"]
class One extends RefCounted:
	var k := ""
	var p := Vector3.ZERO
	var yaw := 0.0                                              # as he stands now
	var home := 0.0                                             # as he stands when nobody is there
	var up := 0.0
	var want := 0.0
	var eyes: Variant = null
	var turn := 0.0                                             # of the head, over the body
	var nod := 0.0
	var talk := 0.0
	var long := 1.0
	var who := ""                                               # which of two
	var like := 0.0
	var pull := 0.0
	var lost := false
	var jolt := Vector3.ZERO
	var t := 0.0
	var idle := 0.0                                             # seconds into what he does for himself
	var does := ""
	var cups := 4
	var out := {}                                               # part -> node
	func place(at: Vector3, y: float) -> void: p = at; home = y
	func say(secs: float, s := "") -> void: talk = secs; long = maxf(secs, 0.1); who = s
	func look(a: Variant) -> void: eyes = a
	func tug() -> void: pull = 1.0
	func lose(on: bool) -> void: lost = on
	func hit(dx: float, dz: float) -> void: jolt = Vector3(dx, 0, dz)
	func act(n: String) -> void: does = n; idle = 0.0
	func there() -> bool: return up > 0.6
var pic: Node
var all := {}
var drops: MultiMeshInstance3D
var cup: MultiMeshInstance3D
var _d: Array = []
func setup(p: Node) -> void:
	pic = p
	for k: String in PARTS:
		if all.has(k): continue
		var o := One.new(); o.k = k; o.t = hash(k) % 100; all[k] = o; if pic == null: continue
		for q: String in PARTS[k]: var n := D + k + "_" + q; o.out[q] = pic.put(M.get_(n), M.one(Transform3D()), "thing", CASTS.has(q), M.get_(n, 1))
	if pic and drops == null: drops = pic.put(M.of("folk_drop", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.022, 0.05, 0.022), "bfe4f4", {"through": 0.8, "polish": 1.0}]]), PackedFloat32Array(), "thing"); cup = pic.put(M.get_(D + "cup"), PackedFloat32Array(), "thing")
func clear() -> void: for o: One in all.values(): for n: Node in o.out.values(): pic.show_(n, false)
func head(k: String) -> Vector3: var o: One = all[k]; return o.p + Vector3(0, lerpf(0.55, HIGH[k] + 0.62, o.up), 0)
static func B(x := 0.0, y := 0.0, z := 0.0) -> Basis: return Basis.from_euler(Vector3(x, y, z))
func tick(dt: float, eye: Vector3) -> void:
	for o: One in all.values():
		o.t += dt; o.idle += dt; o.talk = maxf(0.0, o.talk - dt); o.pull = maxf(0.0, o.pull - dt * 1.3); o.up = move_toward(o.up, o.want, dt * (0.55 if o.want > o.up else 0.9)); o.jolt = o.jolt.lerp(Vector3.ZERO, minf(1.0, dt * 5.0))
		var a := 0.0; var n := 0.0
		if o.eyes is Vector3: var d: Vector3 = o.eyes - o.p; a = angle_difference(o.home, atan2(d.x, d.z)); n = clampf(0.25 - (o.eyes.y + 1.3 - o.p.y - 1.5) * 0.3, -0.1, 0.4) if d.length() < 5.0 else 0.0
		var most := 0.28 if o.k == "sevens" else 2.4; var body := clampf(a * 0.75, -most, most); o.yaw = lerp_angle(o.yaw, o.home + body, 1.0 - exp(-dt * 3.0)); o.turn = lerpf(o.turn, clampf(a - angle_difference(o.home, o.yaw), -1.1, 1.1), 1.0 - exp(-dt * 6.0)); o.nod = lerpf(o.nod, n, 1.0 - exp(-dt * 4.0))
		if pic == null: continue
		var on := o.p.distance_to(eye) < 52.0 and o.p != Vector3.ZERO
		if on: call("_" + o.k, o, dt)
		for q: String in o.out: var v: bool = on and not (o.lost and q != "table") and (o.up > 0.01 or q in ["hat", "bowler", "storm", "bonnet", "table"]); if o.out[q].visible != v or not v: pic.show_(o.out[q], v)
	if pic: _drip(dt, eye)
func _lay(o: One, q: String, x: Transform3D, c := Color.WHITE) -> void: pic.set_buf(o.out[q], M.one(x, c, Color(0.5, 0, 0, 0)))
## root of a figure: swaying, breathing, sunk by how much he is not there
func _root(o: One, sway := 0.018) -> Transform3D:
	var s := sin(o.t * 0.9 + 1.0) * sway; var e := 1.0 - o.up; var j := o.jolt * 0.25
	return Transform3D(B(j.z, o.yaw, -j.x + s), o.p + Vector3(0, -e * e * (3.0 - 2.0 * e) * HIGH[o.k], 0))
func _hat(o: One, lie: Basis) -> Transform3D:                    # what the hat does besides: it lies a little crooked when nobody is under it, and is pulled back when one pulls
	var e := 1.0 - o.up; var q := sin(o.pull * PI) * 0.09 * signf(o.pull); return Transform3D(Basis().slerp(lie, smoothstep(0.7, 1.0, e)) * B(sin(o.pull * 30.0) * 0.1 * o.pull, 0, 0), Vector3(0, q + jolt_up(o), 0))
func jolt_up(o: One) -> float: return o.jolt.length() * 0.35
func beat(o: One) -> float: return clampf(o.talk * 4.0, 0.0, 1.0) * (0.55 + 0.45 * sin(o.t * 17.0)) * (0.6 + 0.4 * sin(o.t * 6.3))      # speaking, without words
func _captain(o: One, _dt: float) -> void:
	var r := _root(o, 0.012); var b := beat(o); if o.does == "" and fmod(o.t, 19.0) < 0.05: o.act("salute")
	_lay(o, "body", r * Transform3D(Basis.from_scale(Vector3(1, 1.0 + 0.006 * sin(o.t * 1.7), 1)), Vector3.ZERO))
	var h := r * Transform3D(B(o.nod * 0.7 - 0.05 * b, o.turn, 0.02 * sin(o.t * 5.0) * b), Vector3(0, 1.56, 0)); _lay(o, "horn", h * Transform3D(Basis.from_scale(Vector3(1.0 + 0.05 * b, 1.0, 1.0 + 0.10 * b)), Vector3.ZERO))
	_lay(o, "hat", h * Transform3D(Basis(), Vector3(0, 0.455, -0.05)) * _hat(o, B(-0.14, 0, 0.06)) * Transform3D(B(-0.07, 0, 0.05), Vector3(0, 0.045 * b, 0)))
	var q := 0.0                                                # he salutes with the wrong hand, beautifully: out, up, hold, and down like a blind
	if o.does == "salute": q = smoothstep(0.0, 0.45, o.idle) * (1.0 - smoothstep(1.7, 2.0, o.idle)); if o.idle > 2.2: o.does = ""
	var w := b * 0.35 if q <= 0.0 else 0.0; var s := Vector3(0.32, 1.40, 0.0); var u := r * Transform3D(B(-0.35 * q - w, 0.0, 0.10 + 1.72 * q), s); _lay(o, "upper", u)
	_lay(o, "fore", u * Transform3D(B(-0.25 - w * 1.6, -0.5 * q, 2.05 * q), Vector3(0, -0.28, 0)))
func _sevens(o: One, _dt: float) -> void:
	var r := _root(o, 0.010); var b := beat(o); var his := b if o.who != "i" else 0.0; var hers := b if o.who == "i" else 0.0; _lay(o, "body", r)
	var x := 0.36; var t := o.t
	# he looks at the guest, she looks at him when he speaks
	var hy := o.turn + 0.12 * sin(t * 0.5); var iy := o.turn if o.who == "i" or o.talk <= 0.0 else 1.1
	var bow := r * Transform3D(B(o.nod * 0.5 + 0.16 * his, hy, 0.10 * his), Vector3(-x, 1.475, 0.0)); var l := Transform3D(Basis(), Vector3(0, 0.05 * his, 0))
	_lay(o, "bowler", bow * _hat(o, B(0.10, 0.4, 0.13)) * l); _lay(o, "storm", r * Transform3D(B(o.nod * 0.4 + 0.10 * hers, iy, -0.14 * hers), Vector3(x, 1.475, 0.0)) * _hat(o, B(-0.07, 0.2, -0.10)) * Transform3D(Basis(), Vector3(0, 0.04 * hers, 0)))
	_lay(o, "menu", r * Transform3D(B(-0.24, 0.16 * sin(t * 0.37) + 0.3 * (his - hers), 0), Vector3(0, 1.36, 0.27)))
	_lay(o, "arm_h", r * Transform3D(B(-0.62 - 0.5 * his + 0.05 * sin(t), 0.25, -0.22 - 0.25 * his), Vector3(-0.66, 1.20, 0.05)))
	_lay(o, "arm_i", r * Transform3D(B(-0.62 - 0.55 * hers + 0.05 * sin(t + 2.0), -0.25 - 0.5 * smoothstep(0.9, 1.0, sin(t * 0.6)), 0.22 + 0.2 * hers), Vector3(0.66, 1.20, 0.05)))
	_lay(o, "table", Transform3D(B(0, o.home, 0), o.p) * Transform3D(Basis(), Vector3(0, 0, 0.74)))
	if cup: var c := PackedFloat32Array()
	if cup and o.cups > 4 and o.up > 0.5: pic.set_buf(cup, M.one(Transform3D(B(0, o.home, 0), o.p) * Transform3D(Basis(), Vector3(0, 0.77, 1.07)), Color.WHITE, Color(0.5, 0, 0, 0)))
	if cup: cup.visible = o.cups > 4 and o.up > 0.5
func _hush(o: One, _dt: float) -> void:
	var rock := sin(o.t * 1.5); var r := _root(o, 0.0) * Transform3D(B(0.035 * rock, 0, 0.025 * sin(o.t * 0.75)), Vector3.ZERO); var b := beat(o)
	_lay(o, "body", r * Transform3D(Basis.from_scale(Vector3(1, 1.0 + 0.010 * sin(o.t * 1.5), 1)), Vector3.ZERO))
	_lay(o, "foot", Transform3D(B(0, o.yaw, 0), o.p + Vector3(0, -(1.0 - o.up) * 1.2, 0)) * Transform3D(B(-0.30 * maxf(0.0, rock), 0.15, 0), Vector3(0.17, 0.0, 0.40)))
	var h := r * Transform3D(B(o.nod + 0.05 + 0.08 * b, o.turn, 0.07 * sin(o.t * 0.75)), Vector3(0, 1.33, 0)); var e := _hat(o, B(-0.9, 0.3, 0.1)); _lay(o, "bonnet", h * e)
	var k := (0.30 + 0.55 * o.like + 0.5 * b) * o.up; _lay(o, "lamp", h * Transform3D(B(0, 0, 0.12 * sin(o.t * 1.5)), Vector3(0, 0.19, 0.04)), Color(k, k * 0.92, k * 0.75))
func _mark(o: One, _dt: float) -> void:
	var r := _root(o, 0.014); var b := beat(o); _lay(o, "body", r)
	_lay(o, "hat", r * Transform3D(B(o.nod * 0.5 + 0.10 * b, o.turn, 0.03 * sin(o.t * 0.8)), Vector3(0, 1.235, 0)) * _hat(o, B(0.08, 0.9, -0.12)) * Transform3D(Basis(), Vector3(0, 0.02 * b, 0)))
	# the lead: down, it touches, up by a hand; when he speaks it taps the numbers
	var c := fmod(o.t, 6.0); var deep := smoothstep(0.4, 2.2, c) * (1.0 - smoothstep(4.6, 5.6, c)); if o.talk > 0.0: deep = 0.75 + 0.22 * absf(sin(o.t * 2.4))
	var lift := -0.25 - 0.22 * (1.0 - deep); var arm := r * Transform3D(B(lift, 0.10 + 0.15 * sin(o.t * 0.33), 0), Vector3(-0.17, 1.08, 0.16)); _lay(o, "arm", arm)
	var hand: Vector3 = arm * Vector3(0, 0.05, 0.64); var l := maxf(0.05, (hand.y - o.p.y - 0.18) * (0.35 + 0.65 * deep) + 0.10); var sw := B(0.05 * sin(o.t * 2.1) * (1.0 - deep * 0.7), 0, 0.05 * cos(o.t * 1.9) * (1.0 - deep * 0.7))
	_lay(o, "cord", Transform3D(sw * Basis.from_scale(Vector3(1, l, 1)), hand)); _lay(o, "lead", Transform3D(sw, hand + sw * Vector3(0, -l, 0)))
func _drip(dt: float, eye: Vector3) -> void:                      # water runs from Old Mark's brim in dry weather
	var o: One = all.mark; var on := o.p.distance_to(eye) < 24.0 and not o.lost and o.p != Vector3.ZERO; drops.visible = on; if not on: return
	if _d.size() < 9 and randf() < dt * 5.0 * (0.25 + o.up): var a := randf() * TAU; var back := 0.5 - 0.5 * cos(a); var R := 0.37 + 0.15 * back; var s := o.yaw + o.turn + a; _d.append([o.p + Vector3(sin(s) * R, lerpf(0.06, HIGH.mark - 0.02 - 0.1 * back, o.up), cos(s) * R), 0.0, 0.25])
	var b := PackedFloat32Array()
	for q: Array in _d: if q[2] > 0.0: q[2] -= dt
	else: q[1] += 9.0 * dt; q[0].y -= q[1] * dt
	_d = _d.filter(func(q: Array) -> bool: return q[0].y > o.p.y)
	for q: Array in _d: b.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * (1.25 - 0.9 * maxf(0.0, q[2]) * 4.0)), q[0])))
	pic.set_buf(drops, b); drops.visible = not b.is_empty()
