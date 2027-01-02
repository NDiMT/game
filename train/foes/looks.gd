extends RefCounted
## How a foe looks: stand-ins of FRAME out of plain bodies, drawn anew every frame with pic.draw. The FOES builder replaces this file and keeps:  setup(game)   foe(f, speed, dt)   throw_(throw)   colours(no) -> ["#..", ...] of the pieces it falls into
## What f tells: f.at() place, f.act, f.t, f.aim, f.size, f.side, f.flash 1 = just hit, f.sq squash (+ flat), f.run a clock that runs with its pace, f.has("burning" ...), f.shut(), f.hp / f.life. It faces the train; the ground is y = 0, the deck 1.2.
const Mesh_ := preload("res://core/mesh.gd")
const C := {"bumpkin": ["#f08a2c", "#ffd24a", "#5c8a3a"], "burr": ["#8a5a3c", "#c98f5a", "#f4ead0"], "stilter": ["#8b6b4a", "#4f6fa8", "#d8c48a"], "pufferhen": ["#f4f0e6", "#e8553a", "#f6b73c"], "lightfinger": ["#a8754a", "#f2efe4", "#33405c"], "gatecrasher": ["#6a4a3a", "#c8b08a", "#e0ddd2"], "bale": ["#e0b84a", "#b98a2e", "#f4dc8a"], "bellwether": ["#f2eee2", "#b3352c", "#ffcf4a"], "wirewalker": ["#3c4a66", "#9fd8ff", "#e8e2d2"], "aunt_thresher": ["#c43a2a", "#e0b84a", "#5a5660"], "signal": ["#d8382e", "#f2efe4", "#33405c"]}
var game: Node
var pic: Node
func setup(g: Node) -> void: game = g; pic = g.pic
func _kind(no: int) -> String: return "signal" if no == 99 else game.data.id("bosses", no - 100) if no >= 100 else game.data.id("foes", no)
func colours(no: int) -> Array: return C.get(_kind(no), ["#c0a080"])
func _mesh(k: String) -> ArrayMesh:                              # facing +x, foot at 0, about 1 high: scaled by size
	if Mesh_._all.has("foe_" + k): return Mesh_.of("foe_" + k, [])
	var c: Array = C.get(k, C.gatecrasher); var eyes := func(x: float, y: float, z: float, s: float) -> Array: return [["ball", Vector3(x, y, z), Vector3.ZERO, Vector3(s * 0.5, s, s * 0.85), "fffaf0", {"polish": 0.6}], ["ball", Vector3(x, y, -z), Vector3.ZERO, Vector3(s * 0.5, s, s * 0.85), "fffaf0", {"polish": 0.6}], ["ball", Vector3(x + s * 0.2, y - s * 0.05, z * 0.9), Vector3.ZERO, s * 0.45, "1c1420"], ["ball", Vector3(x + s * 0.2, y - s * 0.05, -z * 0.9), Vector3.ZERO, s * 0.45, "1c1420"]]
	var p: Array = []
	match k:
		"bumpkin": p = [["ball", Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(0.95, 0.74, 0.95), c[0]], ["ball", Vector3(0, 0.5, 0.2), Vector3.ZERO, Vector3(0.86, 0.72, 0.62), "f59a3a"], ["ball", Vector3(0, 0.5, -0.2), Vector3.ZERO, Vector3(0.86, 0.72, 0.62), "f59a3a"], ["disc", Vector3(0, 0.82, 0), Vector3(0, 0, 8), Vector3(0.9, 0.06, 0.9), c[1]], ["rod", Vector3(0, 0.84, 0), Vector3(0, 0, 8), Vector3(0.5, 0.26, 0.5), c[1]], ["box", Vector3(0.45, 0.36, 0), Vector3.ZERO, Vector3(0.1, 0.1, 0.46), "3a1a14"]] + eyes.call(0.42, 0.60, 0.17, 0.2)
		"burr":
			p = [["ball", Vector3(0, 0.45, 0), Vector3.ZERO, 0.8, c[0]], ["box", Vector3(0.38, 0.3, 0), Vector3.ZERO, Vector3(0.1, 0.18, 0.24), c[2]]] + eyes.call(0.34, 0.56, 0.16, 0.22)
			for i in 11: var a := i * 2.4; var y := 1.0 - i / 5.5; var h := sqrt(1.0 - y * y); var d := Vector3(cos(a) * h - 0.25, y, sin(a) * h); p.append(["cone", Vector3(0, 0.45, 0) + d * 0.34, Vector3(rad_to_deg(acos(clampf(d.normalized().y, -1, 1))) * d.normalized().z, 0, -rad_to_deg(acos(clampf(d.normalized().y, -1, 1))) * d.normalized().x), Vector3(0.16, 0.34, 0.16), c[1]])
		"stilter": p = [["rod", Vector3(0, 0, 0.1), Vector3.ZERO, Vector3(0.05, 0.62, 0.05), c[0]], ["rod", Vector3(0, 0, -0.1), Vector3.ZERO, Vector3(0.05, 0.62, 0.05), c[0]], ["cone", Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(0.34, 0.36, 0.38), c[1]], ["rod", Vector3(0, 0.66, -0.26), Vector3(90, 0, 0), Vector3(0.06, 0.52, 0.06), c[1]], ["ball", Vector3(0, 0.86, 0), Vector3.ZERO, 0.19, c[2]], ["rod", Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(0.2, 0.12, 0.2), "8a929c", {"code": 2, "polish": 0.6}]] + eyes.call(0.085, 0.865, 0.04, 0.055)
		"pufferhen": p = [["ball", Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(1.0, 0.92, 0.96), c[0], {"through": 0.4}], ["cone", Vector3(0.44, 0.52, 0), Vector3(0, 0, -90), Vector3(0.18, 0.26, 0.18), c[2]], ["ball", Vector3(0.08, 1.0, 0), Vector3.ZERO, Vector3(0.34, 0.24, 0.1), c[1]], ["ball", Vector3(0, 0.5, 0.5), Vector3.ZERO, Vector3(0.4, 0.3, 0.12), "e4dcc8"], ["ball", Vector3(0, 0.5, -0.5), Vector3.ZERO, Vector3(0.4, 0.3, 0.12), "e4dcc8"], ["rod", Vector3(0.05, -0.12, 0.12), Vector3.ZERO, Vector3(0.05, 0.2, 0.05), c[2]], ["rod", Vector3(0.05, -0.12, -0.12), Vector3.ZERO, Vector3(0.05, 0.2, 0.05), c[2]]] + eyes.call(0.38, 0.68, 0.18, 0.2)
		"lightfinger": p = [["box", Vector3(-0.1, 0.16, 0), Vector3.ZERO, Vector3(1.1, 0.12, 0.7), "7a6a5a"], ["rod", Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(0.42, 0.5, 0.42), c[1]], ["rod", Vector3(0, 0.34, 0), Vector3.ZERO, Vector3(0.44, 0.1, 0.44), c[2]], ["rod", Vector3(0, 0.54, 0), Vector3.ZERO, Vector3(0.40, 0.08, 0.40), c[2]], ["ball", Vector3(0.05, 0.85, 0), Vector3.ZERO, Vector3(0.44, 0.34, 0.34), c[0]], ["ball", Vector3(0.27, 0.81, 0), Vector3.ZERO, 0.14, "2a1a20"], ["ball", Vector3(-0.4, 0.42, 0), Vector3.ZERO, Vector3(0.42, 0.46, 0.42), "d8c48a"], ["rod", Vector3(0.1, 0.5, 0.2), Vector3(0, 0, -50), Vector3(0.03, 0.9, 0.03), "5a3a24"]] + eyes.call(0.2, 0.92, 0.09, 0.12)
		"gatecrasher": p = [["ball", Vector3(-0.1, 0.5, 0), Vector3.ZERO, Vector3(0.95, 0.66, 0.6), c[0]], ["ball", Vector3(0.36, 0.56, 0), Vector3.ZERO, Vector3(0.4, 0.42, 0.4), c[0]], ["ball", Vector3(0.54, 0.47, 0), Vector3.ZERO, Vector3(0.2, 0.2, 0.3), "d99a8a"], ["cone", Vector3(0.36, 0.7, 0.16), Vector3(35, 0, 0), Vector3(0.09, 0.3, 0.09), c[2]], ["cone", Vector3(0.36, 0.7, -0.16), Vector3(-35, 0, 0), Vector3(0.09, 0.3, 0.09), c[2]]] + eyes.call(0.5, 0.63, 0.1, 0.1)
		"gate":
			p = []; for i in 5: p.append(["box", Vector3(0.62, 0.45, -0.44 + i * 0.22), Vector3.ZERO, Vector3(0.06, 0.8, 0.13), c[1] if c.size() > 1 else "c8b08a"])
			p.append_array([["box", Vector3(0.66, 0.66, 0), Vector3.ZERO, Vector3(0.05, 0.1, 1.05), "e0ddd2"], ["box", Vector3(0.66, 0.26, 0), Vector3.ZERO, Vector3(0.05, 0.1, 1.05), "e0ddd2"], ["box", Vector3(0.71, 0.47, 0), Vector3.ZERO, Vector3(0.03, 0.2, 0.5), "d8382e"]])
		"bale": p = [["disc", Vector3(0, 0.5, 0.45), Vector3(-90, 0, 0), Vector3(1.0, 0.9, 1.0), c[0]], ["disc", Vector3(0, 0.5, 0.47), Vector3(-90, 0, 0), Vector3(0.7, 0.94, 0.7), c[1]], ["ball", Vector3(0.46, 0.42, 0), Vector3.ZERO, Vector3(0.1, 0.26, 0.24), "5a2a1a"]] + eyes.call(0.46, 0.62, 0.14, 0.16)
		"bellwether": p = [["ball", Vector3(0, 0.45, 0), Vector3.ZERO, Vector3(0.72, 0.56, 0.6), c[0]], ["rod", Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(0.66, 0.34, 0.62), c[1]], ["ball", Vector3(0.28, 0.72, 0), Vector3.ZERO, Vector3(0.3, 0.32, 0.26), "3a3038"], ["ball", Vector3(0.18, 0.9, 0), Vector3.ZERO, Vector3(0.34, 0.2, 0.32), c[0]], ["rod", Vector3(0.5, 0.28, 0), Vector3.ZERO, Vector3(0.4, 0.38, 0.4), c[2], {"code": 2, "polish": 0.8}]] + eyes.call(0.4, 0.76, 0.07, 0.09)
		"wirewalker": p = [["ball", Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(0.46, 0.56, 0.46), c[0]], ["disc", Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(0.44, 0.08, 0.44), c[1], {"polish": 0.9}], ["disc", Vector3(0, -0.1, 0), Vector3.ZERO, Vector3(0.44, 0.08, 0.44), c[1], {"polish": 0.9}], ["rod", Vector3(-0.3, 0.1, 0), Vector3(0, 0, 25), Vector3(0.06, 0.8, 0.06), c[2]], ["rod", Vector3(0.3, 0.1, 0), Vector3(0, 0, -25), Vector3(0.06, 0.8, 0.06), c[2]]] + eyes.call(0.2, 0.14, 0.1, 0.16)
		"signal": p = [["rod", Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.1, 1.5, 0.1), c[2]], ["disc", Vector3(0.0, 1.55, 0.09), Vector3(-90, 0, 0), Vector3(0.74, 0.1, 0.74), c[0], {"code": 4}], ["disc", Vector3(0.0, 1.55, 0.12), Vector3(-90, 0, 0), Vector3(0.4, 0.1, 0.4), c[1]], ["box", Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(0.7, 0.18, 0.5), "7a6a5a"]]
		"aunt_thresher":
			p = [["box", Vector3(-0.08, 0.36, 0), Vector3.ZERO, Vector3(0.44, 0.34, 0.62), c[0]], ["box", Vector3(-0.16, 0.6, 0), Vector3.ZERO, Vector3(0.26, 0.2, 0.44), "a83020"], ["disc", Vector3(-0.1, 0.14, 0.42), Vector3(-90, 0, 0), Vector3(0.34, 0.12, 0.34), c[2]], ["disc", Vector3(-0.1, 0.14, -0.30), Vector3(-90, 0, 0), Vector3(0.34, 0.12, 0.34), c[2]], ["rod", Vector3(-0.2, 0.7, 0.14), Vector3.ZERO, Vector3(0.1, 0.24, 0.1), c[2]], ["ball", Vector3(-0.2, 0.96, 0.14), Vector3.ZERO, 0.12, "e889a8"], ["ball", Vector3(-0.2, 0.96, 0.22), Vector3.ZERO, 0.1, "e889a8"], ["box", Vector3(0.15, 0.27, 0), Vector3.ZERO, Vector3(0.06, 0.08, 0.5), c[1]]] + eyes.call(0.14, 0.5, 0.13, 0.12)
		"reel":
			p = [["disc", Vector3(0, 0, 0.5), Vector3(-90, 0, 0), Vector3(0.1, 1.0, 0.1), "5a5660"]]; for i in 6: var a := TAU * i / 6.0; p.append(["box", Vector3(cos(a) * 0.15, sin(a) * 0.15, 0), Vector3(0, 0, rad_to_deg(a)), Vector3(0.05, 0.03, 0.98), "e0b84a"])
		"soft": p = [["disc", Vector3.ZERO, Vector3(-90, 0, 0), Vector3(1, 0.3, 1), "ff8a2a", {"code": 4}]]
	return Mesh_.of("foe_" + k, p)
func prepare() -> bool:
	for k: String in C: _mesh(k)
	for k: String in ["gate", "reel", "soft"]: _mesh(k)
	return true
func foe(f: Object, _v: Vector3, _dt: float) -> void:
	if pic == null: return
	var p: Vector3 = f.at(); var s: float = f.size; var in_: Vector3 = -game.foes.out(f); var face: float = atan2(-in_.z, in_.x); var sq := clampf(f.sq, -0.5, 0.6); var tilt := 0.0; var up := 0.0; var wob := 0.0; var grow := Vector3.ONE
	if f.side == 3: face = -PI / 2
	match f.act:
		"run", "come", "back", "leave": up = absf(sin(f.run * 1.3)) * 0.16 * s; wob = sin(f.run * 1.3) * 0.12; tilt = -0.12; face = lerp_angle(face, 0.0, 0.55) if absi(f.side) == 1 else face
		"wind": var k := clampf(f.t / maxf(float(f.def.get("sign", 1.2)), 0.1), 0.0, 1.0); tilt = 0.34 * k; wob = sin(f.t * 46.0) * 0.07 * k; grow = Vector3.ONE * (1.0 + 0.18 * k)
		"blow": tilt = -0.55; grow = Vector3(1.25, 0.86, 0.9)
		"leap": tilt = -f.t * 11.0
		"aboard": up = absf(sin(f.run * 1.8)) * 0.14; wob = sin(f.run * 1.8) * 0.2; var d: Vector3 = f.aim - f.p; face = atan2(-d.z, d.x) if d.length() > 0.2 else f.turn
		"gnaw": up = absf(sin(f.t * 24.0)) * 0.1; tilt = -0.35 + 0.2 * sin(f.t * 24.0); face = f.turn
		"stun": wob = sin(f.t * 20.0) * 0.4; tilt = 0.6
	f.turn = lerp_angle(f.turn, face, 0.25); var c := Color(1.0, 0.86, 0.35) if f.gold else Color.WHITE
	if f.has("chilled"): c = c * Color(0.6, 0.85, 1.25)
	if f.has("sticky"): c = c * Color(1.15, 0.6, 0.8)
	if f.def.get("how", "") == "egg" and f.act == "wind": c = c * Color(1.3, 0.6, 0.5); grow *= 1.0 + 0.2 * f.t
	var b := Basis(Vector3.UP, f.turn) * Basis(Vector3.BACK, tilt) * Basis(Vector3.RIGHT, wob); b = b * Basis.from_scale(Vector3(1.0 + sq * 0.5, 1.0 - sq, 1.0 + sq * 0.5) * grow * s); var k := Color(0.0, maxf(f.flash, 0.0), (1.0 if f.has("burning") else -1.0 if f.has("frozen") else 0.0) * 0.55, 0.0); var x := Transform3D(b, p + Vector3(0, up, 0))
	if f.kind == "stilter": pass
	elif f.kind == "signal": x = Transform3D(Basis.from_scale(Vector3.ONE * s), p)
	pic.draw(_mesh(f.kind), x, c, k)
	if f.kind == "gatecrasher": var o := 0.0 if f.shut() else 1.0; pic.draw(_mesh("gate"), x * Transform3D(Basis(Vector3.UP, -1.9 * o), Vector3(0.1 * o, 0, 0.55 * o)), Color.WHITE, k)
	if f.boss:
		var lift := 0.0; if f.act == "wind" and f.took == 0: lift = clampf(f.t / 1.2, 0.0, 1.0) * 0.28
		pic.draw(_mesh("reel"), x * Transform3D(Basis(Vector3.BACK, -f.run * (1.6 if f.act in ["wind", "blow"] else 0.5)), Vector3(0.33, 0.16 + lift, 0)), Color.WHITE, k)
		var hot := 1.0 if f.act == "open" else 0.35; pic.draw(_mesh("soft"), x * Transform3D(Basis.from_scale(Vector3.ONE * 0.17 * (1.0 + (0.15 * sin(f.t * 14.0) if f.act == "open" else 0.0))), Vector3(0.05, 0.42, 0.34)), Color(hot, hot, hot), Color(0, f.flash, 0, 0), false)
	if f.has("frozen"): pic.draw(Mesh_.of("foe_ice", [["box", Vector3(0, 0.5, 0), Vector3(4, 9, 0), Vector3(1.15, 1.15, 1.15), "9fe4ff", {"code": 3, "polish": 0.95, "through": 0.8}]]), Transform3D(Basis.from_scale(Vector3.ONE * s * 0.98), p - Vector3(0, 0.1, 0)), Color(1, 1, 1), Color(0, 0.1, 0, 0))
	if f.def.get("lane", "") == "wire" and f.kind != "signal": pass
	if f.hp < f.life and not f.boss and f.life > 24.0:           # how much is left: a small bar over it
		var q := p + Vector3(0, s * (1.15 if f.kind != "stilter" else 1.05) + 0.35, 0); var w := 0.9; pic.draw(_bar(), Transform3D(Basis.from_scale(Vector3(w, 0.11, 0.05)), q), Color(0.16, 0.1, 0.16), Color(0, 0, 0, 0), false); var h := clampf((f.hp - f.soft) / f.life, 0.0, 1.0); pic.draw(_bar(), Transform3D(Basis.from_scale(Vector3(w * h, 0.08, 0.07)), q + Vector3(-w * (1.0 - h) * 0.5, 0, 0.02)), Color(1.0, 0.45, 0.28), Color(0, 0, 0, 0), false)
func _bar() -> ArrayMesh: return Mesh_.of("foe_bar", [["box", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"code": 4, "dark": 0.0}]])
func throw_(q: Dictionary) -> void:
	if pic == null: return
	var k: float = clampf(q.t / q.flight, 0.0, 1.0); var p: Vector3 = game.foes.way_of(q, k); var n: Vector3 = game.foes.way_of(q, minf(k + 0.05, 1.05)) - p; var hot := 1.0 if q.flight - q.t < 0.34 else 0.0      # it flashes when the shovel would meet it
	if q.how == "egg": pic.draw(Mesh_.of("foe_egg", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.5, 0.66, 0.5), "fff6e0", {"polish": 0.7}], ["ball", Vector3(0, -0.1, 0), Vector3.ZERO, Vector3(0.53, 0.36, 0.53), "ff7a3a", {"code": 4}]]), Transform3D(Basis(Vector3.RIGHT, q.t * 5.0), p), Color.WHITE, Color(0, hot * 0.5, 0, 0)); return
	var b := Basis.looking_at(n.normalized() if n.length() > 0.001 else Vector3.DOWN, Vector3.RIGHT)
	if q.how == "straw": pic.draw(Mesh_.of("foe_straw", [["ball", Vector3.ZERO, Vector3.ZERO, 0.9, "e0b84a"], ["box", Vector3.ZERO, Vector3(30, 40, 10), 0.7, "b98a2e"]]), Transform3D(Basis(Vector3.RIGHT, q.t * 6.0), p), Color.WHITE, Color(0, hot * 0.5, 0, 0)); return
	pic.draw(Mesh_.of("foe_fork", [["rod", Vector3(0, 0, 0.9), Vector3(-90, 0, 0), Vector3(0.11, 1.5, 0.11), "a87a4a"], ["box", Vector3(0, 0, -0.62), Vector3.ZERO, Vector3(0.5, 0.08, 0.08), "9aa4ae", {"code": 2, "polish": 0.8}], ["box", Vector3(0.2, 0, -0.86), Vector3.ZERO, Vector3(0.07, 0.07, 0.5), "9aa4ae", {"code": 2, "polish": 0.8}], ["box", Vector3(0, 0, -0.86), Vector3.ZERO, Vector3(0.07, 0.07, 0.5), "9aa4ae", {"code": 2, "polish": 0.8}], ["box", Vector3(-0.2, 0, -0.86), Vector3.ZERO, Vector3(0.07, 0.07, 0.5), "9aa4ae", {"code": 2, "polish": 0.8}]]), Transform3D(b, p), Color.WHITE, Color(0, hot * 0.5, 0, 0))
