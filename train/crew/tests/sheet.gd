extends Node
## All acts of the crew on sheets, without a game: each row one of them, each column so many seconds later. Everything is real (picture, meshes, crew.gd), only the game around it is pretended.
##   xvfb-run -a godot --path . --rendering-driver opengl3 --audio-driver Dummy --resolution 1266x585 (as large as in the game; 844x390 tier=middle as on a phone) crew/tests/sheet.tscn -- out=/dir/ acts=swing,load who=pim n=10 step=.04 [yaw=40] [held=1] [idle=2.6 he has stood about so long] [far=30] [fear=1] [before=run] [speed=5] [from=0] [hour=8] [black=1]
##   an act may bring its own: swing:step=.03:n=12     cost=1 tells what pose() costs
class Nothing extends Node:
	var t := 0.0
	var tier := 1
	var SMOKE := 0
	var STAR := 1
	var STREAK := 3
	var smoke := Color.WHITE
	func draw(_a: Variant, _b: Variant, _c: Variant = 0, _d: Variant = 0, _e: Variant = 0) -> void: pass
	func figure(_a: Variant, _b: Variant, _c: Variant, _d: Variant = 0, _e: Variant = 0, _f: Variant = 0) -> void: pass
	func air(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant = 0, _f: Variant = 0, _g: Variant = 0) -> void: pass
	func dab(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant = 0, _f: Variant = 0) -> void: pass
	func born(_a: Variant, _b: Variant, _c: Variant, _d: Variant, _e: Variant = 0, _f: Variant = 0, _g: Variant = 0, _h: Variant = 0, _i: Variant = 0, _j: Variant = 0, _k: Variant = 0) -> void: pass
class Foes:
	var all := []
	var throws := []
class Link: var me := "none"
class Deck: 
	var mounts := {"l2": {"p": Vector3(0, 0, -900)}}
	func place(_s: String) -> Dictionary: return {"p": Vector3.ZERO}
class State:
	var guns := []
	var spare := []
	var phase := "map"
	var hull := 100.0
	var full := 100.0
	var unlocks := [1]
class Game extends Node:
	var data: RefCounted
	var pic: Variant
	var players := {}
	var link := Link.new()
	var S := State.new()
	var deck := Deck.new()
	var foes := Foes.new()
	var train: Node
	var state := "play"
	var speed := 9.0
	var fx: Node
	var me := {"gun": -1}
	var guns := []
	func gun_p(i: int) -> Vector3: return guns[i]
class Train extends Node:
	var spare_kick := 0.0
	func ammo_mesh(n: int) -> ArrayMesh: return Mesh_.of("a%d" % (n % 2), [["ball", Vector3(0, 0.12, 0), Vector3.ZERO, 0.8, "f2c14e", {"code": 2}], ["disc", Vector3(0, -0.52, 0), Vector3.ZERO, Vector3(0.66, 0.3, 0.66), "f2c14e", {"code": 2}]] if n % 2 == 0 else [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.9, 0.8, 0.9), "e8553a", {"code": 4}]])
	func gun(_i: int, _x: Transform3D, _a: float) -> void: pass
var a := {}
var pic: Node
var crew: Node
var g := Game.new()
var todo: Array = []
var wait := 0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1)
	var main: Node = load("res://picture/picture.gd").new(); pic = main; add_child(pic); pic.setup({"tier": a.get("tier", "high"), "shot": 1}); pic.day(float(a.get("hour", "10")))
	g.data = load("res://core/data.gd").new(); if g.data.has_method("load_"): g.data.load_()
	g.pic = pic; var t := Train.new(); g.train = t; add_child(g); crew = load("res://crew/crew.gd").new(); add_child(crew); crew.setup(g); crew.prepare()
	todo = Array(str(a.get("acts", "idle")).split(",")); _next()
func num(o: Dictionary, k: String, d: float) -> float: return float(o.get(k, a.get(k, str(d))))
func _next() -> void:
	if todo.is_empty(): get_tree().quit(); return
	var l: PackedStringArray = str(todo.pop_front()).split(":"); var o := {"act": l[0]}; for i in range(1, l.size()): o[l[i].get_slice("=", 0)] = l[i].get_slice("=", 1)
	var who: Array = ["gaskell", "oona", "pim", "tipple"]; if o.has("who") or a.has("who"): who = Array(str(o.get("who", a.get("who", ""))).split("+"))
	var n := int(num(o, "n", 10)); var step := num(o, "step", 0.04); var from := num(o, "from", 0.0); var rows := who.size(); var per := 1; if rows == 1 and n > 12: per = ceili(n / 12.0); rows = per
	var cols := ceili(float(n) / per); var wide := num(o, "wide", 2.3); var deep := num(o, "deep", 3.0); crew._f.clear(); crew._carts.clear(); g.players.clear(); g.guns.clear(); g.S.guns.clear(); g.speed = num(o, "train", 9.0); g.foes.all.clear()
	var act: String = o.act; var speed := num(o, "speed", 5.2 if act == "run" else 0.0); var yaw := deg_to_rad(num(o, "yaw", 35.0)); var when := {}
	for r in who.size() if per == 1 else 1:
		for c in n:
			var id := "%d_%d" % [r, c]; var cc := c % cols; var rr := r if per == 1 else c / cols; var p := Vector3((cc - (cols - 1) * 0.5) * wide, 1.2, (rr - (rows - 1) * 0.5) * deep); var q := {"who": who[r], "p": p, "yaw": yaw, "speed": 0.0, "act": o.get("before", a.get("before", "idle")), "actn": 0, "act_t": 0.0, "held": [], "gun": -1, "at": -1, "aim": PI / 2 - yaw, "hearts": 5, "off": false, "safe": 0.0}
			if q.act == "run": q.speed = 5.2
			if act in ["load", "aim", "fire"] or o.has("gun"): g.guns.append(p + Vector3(sin(yaw), 0, cos(yaw)) * 0.8 + Vector3(cos(yaw), 0, -sin(yaw)) * 0.62 * (0.0 if act == "load" else -1.0)); g.S.guns.append([0, 1, [], 0.0]); q.gno = g.guns.size() - 1
			for k in int(num(o, "held", 1.0 if act == "load" else 0.0)): q.held.append([0, 1, 5][k % 3])
			if o.has("carry"): q.gun = 0; 
			g.players[id] = q; when[id] = c * step + from
	# every one begins a little earlier than the next, so that one picture shows all times
	var longest := (n - 1) * step + from; var t := -0.6
	var dt := 1.0 / 60.0; var no := Nothing.new(); crew.pic = no; g.pic = no; var us := 0; var worst := 0; var k := 0
	while t < longest:
		for id: String in g.players:
			var q: Dictionary = g.players[id]
			if q.actn == 0 and t >= longest - when[id] - 0.0001:
				q.act = act; q.actn = 1; q.speed = speed; if act == "load": q.held = []
				if act in ["aim", "fire"]: q.at = q.gno
				if o.has("idle") and crew._f.has(id): crew._f[id].idle = float(o.idle)
				if act == "take": q.held = [0]
				if act in ["handcar", "fall_off"]: q.off = true
			elif q.actn == 1 and act == "mend":
				q.mt = q.get("mt", 0.0) + dt
				if q.mt > 0.275: q.mt = 0.0; q.actn = 2
			elif q.actn == 2: q.actn = 1
			if act == "aim" and false: q.at = q.gno
		var t0 := Time.get_ticks_usec(); crew.pose(dt); var t1 := Time.get_ticks_usec() - t0; us += t1; worst = maxi(worst, t1); k += 1; t += dt; no.t += dt
		if a.has("fear") or o.has("fear"): for id: String in crew._f: crew._f[id].fear = num(o, "fear", 1.0)
	print(act, " us each: ", us / k / g.players.size(), " worst ", worst / g.players.size())
	crew.pic = pic; g.pic = pic; pic.run(3.0); _out = str(a.get("out", "/tmp/")) + str(o.get("name", act)) + ".png"; wait = 5; _far = num(o, "far", 17.0)
var _out := ""
var _far := 30.0
func _process(_dt: float) -> void:
	if wait <= 0: return
	pic.land({"dist": 0.0, "speed": 0.0}); pic.G("g_air", Vector4(900, 999, 0, 0)); pic.see(Vector3(0, 1.9, 0), deg_to_rad(float(a.get("eye", "0"))), deg_to_rad(float(a.get("pitch", "38"))), _far, 38.0); pic.draw(Mesh_.of("floor", [["box", Vector3(0, 1.15, 0), Vector3.ZERO, Vector3(70, 0.1, 40), a.get("floor", "d98a48"), {"ink": 0}]]), Transform3D(), Color.WHITE, Color.BLACK, false)
	if a.has("guns") or true: for p: Vector3 in g.guns: pic.draw(Mesh_.get_("train/mesh/mount"), Transform3D(Basis(), p), Color.WHITE)
	if g.guns: for id: String in g.players: var q: Dictionary = g.players[id]; _gun(q)
	crew.pose(0.00001); pic.tick(0.01); pic.flush(); wait -= 1
	if wait == 0: await RenderingServer.frame_post_draw; pic.picture().save_png(_out); print("SHEET ", _out, " ", pic.stats()); _next()
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
var _gf := {}
func _gun(q: Dictionary) -> void:                                # a gun as train.gd draws it, standing still
	if not q.has("gno"): return
	var f: RefCounted = _gf.get_or_add(q.gno, Fig.new(0.1, 0.6, 1.0)); var y := Basis(Vector3.UP, q.yaw - PI / 2); f.bone(0, Transform3D()); f.bone(1, Transform3D(y, Vector3.ZERO)); f.bone(2, Transform3D(y * Fig.R(0, 0, 3), Vector3(0, 0.8, 0))); f.bone(3, Transform3D(y, y * Vector3(-0.02, 0.5, 0.46))); pic.figure(Mesh_.get_("train/mesh/gun"), f, Transform3D(Basis.from_scale(Vector3.ONE * 1.3), g.guns[q.gno]))
