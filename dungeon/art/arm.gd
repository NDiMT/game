extends Node3D
## One weapon, the same picture in one's own hands and in a friend's. Grip at the origin, along +y; what shoots points along -z.
##   setup(id, who, near)   id "w:<family>:<element or ->:<grade 0..3>" as in game/items.gd, or "shield:<grade>"
##   draw 0..1  string pulled   loaded  an arrow lies on it   open 0..1  the book   clap  the bell rings   pose(dt) every frame
const Rig := preload("res://art/rig.gd")
const Mats := preload("res://art/mats.gd")
const Files := preload("res://core/files.gd")
const ELEMENTS := ["-", "fire", "frost", "spark", "rot"]
const CHAINS := {"flail": [0.37, 0.76], "censer": [0.08, 0.46], "beads": [0.07, 0.35]}      # where the chain begins, where the thing at its end hangs
const HALF := {"bow": 0.5, "longbow": 0.72}
const TIP := {"sword": 0.85, "mace": 0.55, "spear": 1.55, "wand": 0.47, "staff": 0.93, "candlestick": 0.85, "bell": 0.3, "bow": 0.0, "longbow": 0.0, "crossbow": 0.0, "tome": 0.1, "skulls": 0.05, "knives": 0.2}
var fam := "sword"
var grade := 0
var mat: ShaderMaterial
var rig: RefCounted
var draw := 0.0
var loaded := true
var open := 1.0
var clap := 0.0
var calm := false                                               # the chain hangs still (sheets)
var frame: Node3D                                               # the chain swings in the space of this node; null = the world
var down := Vector3.DOWN                                        # there
var _t := randf() * 9.0
var _p := Vector3.INF
var _q := Vector3.INF
var _lie := 0.0

static func parse(id: String) -> Array:                          # [family, element, grade]
	var s := id.split(":")
	if s[0] == "shield": return ["shield", "-", clampi(int(s[1]) if s.size() > 1 else 0, 0, 3)]
	return [s[1], s[2], clampi(int(s[3]), 0, 3)] if s.size() == 4 else ["sword", "-", 0]
func setup(id: String, who: int, near := false) -> void:
	var a := parse(id); fam = a[0]; grade = a[2]; mat = Mats.flesh(who); mat.set_shader_parameter("near", 1.0 if near else 0.0); mat.set_shader_parameter("book", 1.0 if fam == "tome" else 0.0); mat.set_shader_parameter("elem", maxi(0, ELEMENTS.find(a[1])))
	rig = Rig.new("%s_%d" % [fam, grade], mat); var m := MeshInstance3D.new(); m.mesh = rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); add_child(m); pose(0.016)
func tip() -> Vector3:                                           # where its magic leaves, in the world
	if CHAINS.has(fam): return global_transform * (rig.at("ball").origin)
	return global_transform * Vector3(0, TIP.get(fam, 0.0), -0.4 if fam in ["crossbow", "bow", "longbow"] else 0.0)

func pose(dt: float) -> void:
	_t += dt; var r := rig; r.rest()
	if CHAINS.has(fam): _chain(dt)
	match fam:
		"bow", "longbow":
			var l: float = HALF[fam]; var bend := 0.05 + 0.33 * draw; r.turn("limbu", Vector3(bend, 0, 0)); r.turn("limbd", Vector3(-bend, 0, 0))
			var nock := Vector3(0, 0, 0.14 + (0.02 if loaded else 0.0) + 0.40 * draw); var z0 := 0.14 - (0.048 if grade >= 2 else 0.0)
			for s in [1.0, -1.0]:                                        # the string goes from the tip, wherever that is now, to the nock
				var t := Vector3(0, 0.08 * s, -0.02) + Basis(Vector3.RIGHT, bend * s) * Vector3(0, (l - 0.08) * s, z0 + 0.02); var b := "su" if s > 0 else "sd"; var d := nock - t
				r.shift(b, t - Vector3(0, l * s, 0.14)); r.turn(b, Vector3(atan2(d.z, -d.y * s) * -s, 0, 0)); r.size(b, Vector3(1, d.length() / l, 1))
			r.shift("arrow", Vector3(0, 0, nock.z - 0.14)); r.size("arrow", Vector3.ONE if loaded else Vector3.ONE * 0.001)
		"crossbow", "knives": r.size("arrow", Vector3.ONE if loaded else Vector3.ONE * 0.001)
		"tome":
			var shut := 1.0 - open; r.turn("right", Vector3(0, 0, 0.16 + 1.35 * shut)); r.turn("left", Vector3(0, 0, -0.16 - 1.35 * shut)); var f := fmod(_t * 0.55, 1.0); f = smoothstep(0.55, 1.0, f)
			r.turn("page", Vector3(0, 0, 0.16 + 2.75 * f)); r.size("page", Vector3.ONE if open > 0.6 else Vector3.ONE * 0.001)
		"skulls":
			for i in 2: var b: String = ["a", "b"][i]; r.shift(b, Vector3(0.012 * sin(_t * 1.7 + i * 2.0), 0.02 * sin(_t * 2.3 + i * 2.4), 0)); r.turn(b, Vector3(0.1 * sin(_t * 1.1 + i), 0.35 * sin(_t * 0.7 + i * 3.0) + [-0.25, 0.25][i] + [-2.7, 2.7][i] * smoothstep(0.0, 0.5, sin(_t * 0.55 + i * 2.5) - 0.5), 0.12 * sin(_t * 1.4 + i))); r.turn("j" + b, Vector3(-0.28 * absf(sin(_t * 7.0 + i * 1.3)) * maxf(0.0, sin(_t * 0.9 + i * 2.6)) - 0.05, 0, 0))
		"bell": clap = move_toward(clap, 0.0, dt * 1.6); r.turn("clap", Vector3(0.0, 0, 0.5 * sin(_t * 26.0) * clap))
		"candlestick": for i in 3: var h := 1.0 + 0.18 * sin(_t * (9.0 + i * 2.0) + i) + 0.1 * sin(_t * 23.0 + i * 4.0); r.size("f%d" % i, Vector3(1.0 / sqrt(h), h, 1.0 / sqrt(h)) * 1.25); r.turn("f%d" % i, Vector3(0, 0, 0.12 * sin(_t * 6.0 + i)))
	r.pose(dt, 0.0)

func _chain(dt: float) -> void:
	var a: float = CHAINS[fam][0]; var l: float = CHAINS[fam][1] - a; if not is_inside_tree(): return
	var to: Transform3D = global_transform if frame == null else frame.global_transform.affine_inverse() * global_transform
	var root := to * Vector3(0, a, 0); var k := to.basis.get_scale().y; var h := l * k
	if _p == Vector3.INF or calm or _p.distance_to(root) > h * 4.0: _p = root + down * h; _q = _p
	var n := clampi(ceili(dt / 0.012), 1, 4); var s := dt / n
	for i in n:
		var v := (_p - _q) * (1.0 - 2.2 * s); _q = _p; _p += v + down * 15.0 * s * s; var d := _p - root; if d.length() > h * 0.001: _p = root + d.normalized() * minf(maxf(d.length(), h * 0.8), h)
	var dir := (to.basis.inverse() * (_p - root)).normalized(); _lie = lerpf(_lie, clampf((_p - _q).length() / maxf(s, 0.001) * 0.09, 0.0, 0.5), 0.2)
	var q := Quaternion(Vector3.UP, dir) if dir.y > -0.999 else Quaternion(Vector3.RIGHT, PI); rig.turn("c1", Basis(q).get_euler())
