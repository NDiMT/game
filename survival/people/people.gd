extends Node
## STAND-IN of FRAME, for PEOPLE to fill. The calls stay; what is behind them is theirs. The game (play/me.gd, play/friend.gd) tells each figure every frame where it is; everything else is the figure's own affair.
##   setup(data, picture, country)    make(who) -> Figure    drop(figure)    tick(dt)    who: id of people.json
## Figure:  p (feet), yaw (0 looks to +z), speed m/s    act(name, secs, at := null)  one of ACTS; the blow or the grab happens at HIT of secs, at: what it is done to (Vector3)    stop() ends an act
##   hold(item or "")    wear({"off" "head" "body" "hands" "feet" "pack": item or ""})    look(at: Vector3 or null)    mood(name: "" "cold" "hungry" "afraid" "hurt" "tired")    lie(bool)    ghost(bool)    hurt(dx, dz)    hand() -> Vector3 where things fly to and from    head() -> Vector3    flame() -> Vector3 or null of a torch in the hand
const M := preload("res://core/mesh.gd")
const Looks := preload("res://country/looks.gd")
const ACTS := ["", "pick", "chop", "mine", "dig", "hit", "build", "craft", "eat", "give", "feed", "knock", "open", "plant", "wake", "sit", "cheer", "throw", "raise", "guard", "step", "stagger", "lift"]     # append only: the number goes over the line
const HIT := 0.45
const COATS := {"odile": ["6a3a9a", "2a2040", "f4d0b0", "2a2040", 1.1, 0.8], "barnaby": ["2f58b4", "7a5a3c", "f0c098", "22387f", 0.96, 1.25], "tuva": ["d8323a", "4a3a50", "f0c0a0", "c8703c", 0.98, 1.3], "lucian": ["e0a83c", "5a4a3c", "f4d4b8", "4a3040", 1.12, 0.78]}      # coat, legs, skin, hat, tall, wide
class Figure extends RefCounted:
	var who := "odile"
	var p := Vector3.ZERO
	var yaw := 0.0
	var speed := 0.0
	var item := ""
	var worn := {}
	var looks: Variant = null
	var feels := ""
	var lies := false
	var dead := false
	var name := ""                                              # of the act
	var secs := 1.0
	var t := 0.0
	var at: Variant = null
	var walk := 0.0
	var jolt := Vector3.ZERO
	var held: MultiMeshInstance3D
	var held_of := ""
	var see := true
	var _hand := Vector3.ZERO
	func act(n: String, s := 0.5, a: Variant = null) -> void: name = n; secs = maxf(s, 0.05); t = 0.0; at = a
	func stop() -> void: name = ""
	func hold(k: String) -> void: item = k
	func wear(w: Dictionary) -> void: worn = w
	func look(a: Variant) -> void: looks = a
	func mood(m: String) -> void: feels = m
	func lie(on: bool) -> void: lies = on
	func ghost(on: bool) -> void: dead = on
	func hurt(dx: float, dz: float) -> void: jolt = Vector3(dx, 0, dz) * 0.3
	func hand() -> Vector3: return _hand if _hand else p + Vector3.UP
	func head() -> Vector3: return p + Vector3.UP * 1.75
	func flame() -> Variant: return hand() + Vector3.UP * 0.7 if item == "torch" else null
var data: RefCounted
var pic: Node
var all: Array = []
var _node: MultiMeshInstance3D
var _ghosts: MultiMeshInstance3D
func setup(data_: RefCounted, picture_: Node, _country: Node) -> void:
	data = data_; pic = picture_; if _node or pic == null: return
	var ball := M.of("figure", [["ball", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"through": 0.25, "polish": 0.3, "dark": 0.3}]]); _node = pic.put(ball, PackedFloat32Array(), "thing", true); _ghosts = pic.put(ball, PackedFloat32Array(), "ghost")
func make(who: String) -> Figure: var f := Figure.new(); f.who = who if COATS.has(who) else "odile"; all.append(f); return f
func drop(f: Figure) -> void:
	all.erase(f); if f.held: pic.drop(f.held); f.held = null
func tick(dt: float) -> void:
	if pic == null: return
	var b := PackedFloat32Array(); var g := PackedFloat32Array()
	for f: Figure in all:
		f.t += dt; if f.name != "" and f.t > f.secs and f.name != "sit": f.name = ""
		f.walk += f.speed * dt * 2.9; f.jolt = f.jolt.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
		if not f.see: if f.held: f.held.visible = false
		if f.see: (g if f.dead else b).append_array(_pose(f))
	pic.set_buf(_node, b); pic.set_buf(_ghosts, g); _node.visible = not b.is_empty(); _ghosts.visible = not g.is_empty()
func _pose(f: Figure) -> PackedFloat32Array:
	var c: Array = COATS[f.who]; var o := PackedFloat32Array(); var w: float = f.walk; var go := clampf(f.speed / 4.5, 0.0, 1.0); var x := Transform3D(Basis(Vector3.UP, f.yaw), f.p + f.jolt); var tall: float = c[4]; var wide: float = c[5]
	if f.lies: x = x * Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 0.25, 0.8))
	var q := clampf(f.t / f.secs, 0.0, 1.0) if f.name != "" else 0.0; var swing := 0.0; var bend := 0.10 * go;
	match f.name:
		"chop", "mine", "dig", "hit", "knock", "throw": swing = lerpf(0.0, -1.9, smoothstep(0.0, 0.28, q)) if q < 0.3 else lerpf(-1.9, 0.9, smoothstep(0.3, HIT, q)) if q < HIT + 0.05 else lerpf(0.9, 0.0, smoothstep(0.5, 1.0, q)); bend += swing * 0.22
		"pick", "plant", "feed", "give", "open", "wake": var k := sin(q * PI); bend += 0.75 * k; swing = 0.8 * k
		"craft", "build": swing = -0.7 + 0.7 * absf(sin(f.t * 11.0)); bend += 0.3
		"eat": swing = -1.5
		"sit": x.origin.y -= 0.42
		"cheer", "lift": swing = -2.8
		"raise": swing = -2.2; bend -= 0.25
		"guard": swing = -1.1; bend += 0.12
		"step": bend += 0.5
		"stagger": bend -= 0.5 * sin(q * PI); swing = 0.7
	var bob := absf(sin(w)) * 0.07 * go + 0.012 * sin(f.t * 2.2); var hip := Vector3(0, 0.62 * tall + bob, 0); var up := Basis(Vector3.RIGHT, bend); var at := func(v: Vector3) -> Vector3: return hip + up * v
	var coat := Color(c[0]); var legs := Color(c[1]); var skin := Color(c[2]); var hat := Color(c[3]); var part := func(p: Vector3, r: Basis, s: Vector3, k: Color) -> void: var e := x * Transform3D(r * Basis.from_scale(s), p); var l := k.srgb_to_linear(); o.append_array(M.one(e, Color(sqrt(l.r), sqrt(l.g), sqrt(l.b), 1.0), Color(0.5 if f.dead else 0.0, 0, 0, 0)))
	for s: float in [-1.0, 1.0]:
		var a: float = sin(w + (PI if s > 0 else 0.0)) * 0.75 * go; if f.name == "sit": a = -1.4
		var r := Basis(Vector3.RIGHT, a); part.call(hip + Vector3(s * 0.14 * wide, 0, 0) + r * Vector3(0, -0.28 * tall, 0), r, Vector3(0.2, 0.62 * tall, 0.22), legs); part.call(hip + Vector3(s * 0.14 * wide, 0, 0) + r * Vector3(0, -0.56 * tall, 0.07), r, Vector3(0.22, 0.16, 0.36), legs.darkened(0.3))
	part.call(at.call(Vector3(0, 0.22, 0)), up, Vector3(0.56 * wide, 0.78, 0.46 * wide), coat); part.call(at.call(Vector3(0, -0.02, 0)), up, Vector3(0.62 * wide, 0.42, 0.52 * wide), coat.darkened(0.12))
	if f.worn.get("body", "") != "": part.call(at.call(Vector3(0, 0.26, 0)), up, Vector3(0.64 * wide, 0.7, 0.54 * wide), Color("d9b04a") if f.worn.body == "thatch_coat" else Color("7c8698") if f.worn.body == "slate_vest" else Color("a5643c"))
	if f.worn.get("pack", "") != "": part.call(at.call(Vector3(0, 0.34, -0.36 * wide)), up, Vector3(0.52, 0.66, 0.36), Color("c8a04a") if f.worn.pack == "basket" else Color("8a4e34"))
	var hy := Basis(Vector3.UP, 0.0); if f.looks is Vector3: var d: Vector3 = x.basis.inverse() * (f.looks - x.origin); hy = Basis(Vector3.UP, clampf(atan2(d.x, d.z), -1.1, 1.1))
	var head: Vector3 = at.call(Vector3(0, 0.82, 0.04)); var hr := up.slerp(Basis(), 0.6) * hy; part.call(head, hr, Vector3(0.46, 0.5, 0.46), skin)
	for s: float in [-1.0, 1.0]: part.call(head + hr * Vector3(s * 0.09, 0.03, 0.215), hr, Vector3(0.06, 0.09 if fmod(f.t + f.p.x, 3.7) > 0.12 else 0.015, 0.05), Color("201428"))
	part.call(head + hr * Vector3(0, -0.04, 0.25), hr, Vector3(0.08, 0.08, 0.13), skin.darkened(0.08)); part.call(head + hr * Vector3(0, 0.20, -0.03), hr, Vector3(0.52, 0.28, 0.52), hat); part.call(head + hr * Vector3(0, 0.15, 0.05), hr, Vector3(0.66, 0.07, 0.68), hat.darkened(0.1))
	for s: float in [-1.0, 1.0]:
		var right := s < 0.0; var a := -sin(w + (PI if s > 0 else 0.0)) * 0.7 * go + (swing if right else swing * 0.55); if right and f.item != "" and swing == 0.0: a = a * 0.3 - 0.5
		var sh: Vector3 = at.call(Vector3(s * 0.27 * wide, 0.46, 0)); var r := up * Basis(Vector3.RIGHT, a); part.call(sh + r * Vector3(s * 0.03, -0.22, 0), r, Vector3(0.17, 0.5, 0.17), coat.lightened(0.06)); var hp: Vector3 = sh + r * Vector3(s * 0.03, -0.46, 0.02); part.call(hp, r, Vector3(0.17, 0.17, 0.17), skin)
		if right: f._hand = x * hp; _hold(f, x * Transform3D(r * Basis(Vector3.RIGHT, 1.35), hp))
	return o
func _hold(f: Figure, x: Transform3D) -> void:
	if f.held_of != f.item:
		if f.held: pic.drop(f.held); f.held = null
		f.held_of = f.item; if f.item != "": var q := Looks.item(f.item); f.held = pic.put(q.mesh, M.one(Transform3D()), "thing", true); f.held.multimesh.set_instance_color(0, q.tint); f.held.set_meta("size", q.size)
	if f.held: pic.show_(f.held, not f.dead); var z: float = f.held.get_meta("size"); f.held.multimesh.set_instance_transform(0, x * Transform3D(Basis.from_scale(Vector3.ONE * z), Vector3(0, -0.25 * z, 0)))
