extends Node
## A minute that never happened, for the ear alone: a walk, a fight, the King, from the list below. A stand-in for game/play.gd says and shows what sound.gd listens to.
##   SCENE=sound/tools/demo.tscn sound/tools/live.sh /x.wav 61        log=/x.txt every voice   mute=Music|Effects
const Sound := preload("res://sound/sound.gd")
class Beast extends Node:
	var id := 0; var kind := ""; var rule := ""; var p := Vector3.ZERO; var up := 0.0; var state := "sleep"; var t := 0.0; var hp := 100.0; var most := 100.0; var k := {"r": 0.5, "h": 1.5}; var blow := {}; var go := Vector3.INF; var speed := 0.0
	func aware() -> bool: return not state in ["sleep", "pace"]
	func middle() -> Vector3: return p + Vector3.UP * (up + float(k.h) * 0.5)
class Me extends Node:
	var p := Vector3.ZERO; var yaw := 0.0; var life := 150.0; var most := 150.0; var skull := false; var deed_kind := "swing"; var arts: Variant = null
class Solid extends RefCounted:
	func sees(_a: Vector3, _b: Vector3) -> bool: return true
class Listed extends RefCounted:
	var list: Variant
	func _init(x: Variant) -> void: list = x
class Line extends RefCounted:
	var me := "me"
	func around(_i: String) -> Array: return []
class Stand extends Node:
	signal feel(kind: String, strength: float)
	signal number(place: Vector3, amount: int, how: String)
	signal news(kind: String, args: Array)
	signal entered
	signal got(id: String, from: String)
	signal threat(place: Vector3, side: float, secs: float)
	var cls := "knight"; var spec := {"floor": 0, "waves": [{"hound": 1, "slime": 1, "hollow": 1}]}; var offers := [{"waves": [{"it": 1}]}, {"waves": [{"clerk": 1}]}]; var room := {}; var me := Me.new(); var monsters := {}; var others := {}; var shots := Listed.new([]); var zones := Listed.new({}); var solid := Solid.new(); var link := Line.new()
	var phase := "calm"; var door := 1; var path := [1]; var _broken := {}
	func step() -> int: return path.size()

## seconds, what, with what.   walk: to x z, m/s   beast: id kind x z   aim: id move seconds (the wind-up, then the blow)   run: id x z m/s   strike: how strong, "" crit block, id   hurt, kill: id   the rest is a feel of play.gd
const LIST := [
	[1.0, "walk", 0, -9, 3.6], [3.6, "step", 1], [4.6, "swing", "swing"], [4.75, "urn", 0], [4.8, "smash", 1], [5.3, "gold", 1], [5.6, "walk", 5, -14, 3.6], [8.2, "land", 0.5], [9.0, "walk", 5, -20, 4.4], [11.0, "card", 1], [11.6, "beast", 1, "slime", 9, -26], [11.6, "beast", 2, "hound", 1, -27], [11.6, "beast", 3, "hollow", 4, -29], [11.6, "beast", 4, "clerk", 5, -34],
	[14.0, "phase", "fight"], [14.0, "wake", 1], [14.3, "alert", 2], [14.7, "run", 2, 4.6, -22, 5], [15.0, "alert", 1], [15.1, "run", 1, 6, -22, 2.6], [15.4, "aim", 2, "snap", 0.6], [15.5, "swing", "swing"], [15.63, "strike", 0.5, "", 2], [16.0, "swing", "swing2"], [16.12, "block", 0.6], [16.5, "strike", 0.6, "", 2], [16.4, "alert", 3], [16.6, "run", 3, 4.4, -22.2, 2.5],
	[17.0, "swing", "heavy"], [17.25, "strike", 1, "crit", 2], [17.27, "kill", 2], [17.6, "aim", 1, "hop", 0.7], [17.9, "dodge", 1], [18.6, "swing", "swing"], [18.73, "strike", 0.5, "", 1], [19.0, "aim", 3, "lunge", 0.75], [19.05, "swing", "swing"], [19.18, "strike", 0.2, "block", 3], [19.5, "swing", "bash"], [19.62, "bash", 3], [19.75, "hurt", 0.4], [20.2, "swing", "swing"], [20.33, "strike", 0.6, "", 3], [20.6, "swing", "swing2"], [20.75, "strike", 0.6, "", 3], [20.77, "kill", 3],
	[21.2, "swing", "leap"], [21.7, "swing", "slam"], [21.72, "flash", "slam"], [21.75, "strike", 1, "crit", 1], [21.78, "kill", 1], [22.4, "alert", 4], [22.6, "run", 4, 5, -23.5, 2.4], [24.0, "walk", 3, -18, 3.4], [25.6, "aim", 4, "stamp", 0.8], [25.9, "dodge", 1], [26.9, "swing", "swing"], [27.03, "strike", 0.5, "", 4], [27.4, "swing", "heavy"], [27.6, "strike", 1, "crit", 4], [28.2, "aim", 4, "stamp", 0.8], [28.95, "block", 1], [29.6, "swing", "swing"], [29.72, "strike", 0.6, "", 4], [30.1, "swing", "heavy"], [30.32, "strike", 1, "crit", 4], [30.35, "kill", 4], [30.4, "clear", 1], [30.4, "phase", "clear"],
	[33.4, "walk", 3, -30, 3.2], [35.4, "door", 1], [37.4, "beast", 9, "it", 3, -44], [38.2, "door", 0.4], [38.9, "phase", "fight"], [38.9, "wake", 1], [39.0, "alert", 9], [41.2, "run", 9, 3, -33.4, 2.8], [43.0, "aim", 9, "stomp", 1.05], [44.0, "dodge", 1], [44.9, "swing", "swing"], [45.03, "strike", 0.5, "", 9], [45.4, "swing", "swing2"], [45.53, "strike", 0.5, "", 9], [46.0, "aim", 9, "bite", 1.0], [47.0, "hurt", 0.9], [47.8, "swing", "throw"], [48.1, "strike", 0.4, "", 9], [48.6, "swing", "catch"], [48.8, "aim", 9, "spit", 0.9], [50.2, "swing", "heavy"], [50.42, "strike", 1, "crit", 9], [50.6, "low", 9, 0.3],
	[51.0, "aim", 9, "leap", 1.25], [52.0, "dodge", 1], [53.2, "swing", "swing"], [53.33, "strike", 0.6, "", 9], [53.6, "swing", "swing2"], [53.73, "strike", 0.6, "", 9], [54.2, "aim", 9, "swallow", 1.1], [55.9, "swing", "heavy"], [56.12, "strike", 1, "crit", 9], [56.15, "kill", 9], [56.2, "clear", 1], [56.2, "phase", "clear"]]
var sound: Node
var play := Stand.new()
var args := {}
var _t := -3.0                                                  # three seconds to make what is needed; cut away by the recorder's reader
var _i := 0
var _go := Vector3.INF
var _speed := 0.0
var _step := 0.0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	play.room = {"torches": [{"x": -2.6, "y": 2.0, "z": -4.0}, {"x": 7.5, "y": 2.0, "z": -15.0}, {"x": 0.0, "y": 2.0, "z": -31.0}], "things": [{"id": 0, "kind": "urn", "x": 0.8, "y": 0.0, "z": -9.6}, {"id": 1, "kind": "candles", "x": 5.8, "y": 0.0, "z": -20.5}], "doors": [{"id": 0, "x": 0.0, "y": 0.0, "z": 2.0}, {"id": 1, "x": 3.0, "y": 0.0, "z": -33.0}]}
	add_child(play); sound = Sound.new(); sound.log_ = []; add_child(sound); sound.hurry = true; sound.rng.seed = 11; sound.setup(play, null); play.entered.emit()
	if args.has("mute"): sound.effects(0.0) if args.mute == "Effects" else sound.music(0.0)
func _process(dt: float) -> void:
	_t += dt
	while _i < LIST.size() and LIST[_i][0] <= _t: _do(LIST[_i]); _i += 1
	if _go != Vector3.INF:
		var d: Vector3 = _go - play.me.p; var s := minf(_speed * dt, d.length()); play.me.p += d.normalized() * s; _step += s
		if d.length() > 0.5 and play.phase != "fight": play.me.yaw = lerp_angle(play.me.yaw, atan2(-d.x, -d.z), dt * 5.0)
		if s >= d.length(): _go = Vector3.INF
		if _step > 1.55: _step = 0.0; play.feel.emit("step", _speed / 5.2)
	for m: Beast in play.monsters.values().duplicate():
		m.t += dt
		if m.go != Vector3.INF and not m.state in ["wind", "strike"]:
			var d: Vector3 = m.go - m.p; m.p += d.normalized() * minf(m.speed * dt, d.length()); m.state = "walk"
			if d.length() < 0.1: m.go = Vector3.INF; m.state = "idle"
		if m.state == "wind" and m.t >= m.blow.wind: m.state = "strike"; m.t = 0.0; m.blow.done = true
		elif m.state == "strike" and m.t > 0.3: m.state = "after"; m.t = 0.0
	if _t > float(args.get("secs", "64")) - 3.0:
		if args.has("log"): var f := FileAccess.open(args.log, FileAccess.WRITE); for x: Array in sound.log_: f.store_line("%.2f %s %.0f" % [x[0] - 3.0, x[1], x[2]])
		print("made in %d ms; %d voices began, %d had to go or never came" % [sound.forge.spent / 1000, sound.log_.size(), sound.lost]); get_tree().quit()
func _do(e: Array) -> void:
	var what: String = e[1]
	match what:
		"walk": _go = Vector3(e[2], 0, e[3]); _speed = e[4]
		"beast":
			var m := Beast.new(); add_child(m); m.id = e[2]; m.kind = e[3]; m.p = Vector3(e[4], 0, e[5]); m.k = {"r": 1.7, "h": 4.2} if m.kind == "it" else {"r": 0.6, "h": 1.6}; play.monsters[m.id] = m
		"alert": play.monsters[e[2]].state = "idle"
		"run": play.monsters[e[2]].go = Vector3(e[3], 0, e[4]); play.monsters[e[2]].speed = e[5]
		"aim": var m: Beast = play.monsters[e[2]]; m.state = "wind"; m.t = 0.0; m.blow = {"what": e[3], "at": roundi(_t * 1000.0), "wind": e[4], "dur": 0.3, "done": false, "x": []}
		"low": play.monsters[e[2]].hp = play.monsters[e[2]].most * float(e[3])
		"strike": var m: Beast = play.monsters[e[4]]; play.number.emit(m.middle(), 20, e[3]); play.feel.emit("hit", e[2]); m.hp -= 5.0 if m.kind in ["it", "clerk"] else 25.0
		"bash": play.number.emit(play.monsters[e[2]].middle(), 30, ""); play.feel.emit("hit", 0.7); play.monsters[e[2]].state = "stun"
		"kill": var m: Beast = play.monsters[e[2]]; play.monsters.erase(e[2]); play.feel.emit("kill", 1.0); play.news.emit("dead", [e[2], "me", false, false]); m.queue_free()
		"phase": play.phase = e[2]
		"urn": play._broken[e[2]] = 0
		"flash": play.news.emit("fx", [e[2], play.me.p, play.me.p, 1.0])
		"swing": play.me.deed_kind = e[2]; play.feel.emit("swing", 1.0)
		"hurt": play.me.life -= 45.0 * float(e[2]); play.feel.emit("hurt", e[2])
		_: play.feel.emit(what, e[2])
