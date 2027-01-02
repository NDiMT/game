extends Node
## All one hears. Nothing is loaded: every noise is made in code while one looks at the title (forge.gd mixes, hits.gd things, living.gd mouths, tunes.gd music, band.gd decides what the band plays).
##   setup(args)   make(usec) -> bool true when all are there (what is ready plays at once)     play(name, place or null, strong 0..1)     loop(name, 0..1 how loud, pitch)     has(name)     tick(dt, game)
##   say(who, mood, place, strong)   a crew member says something that means nothing. mood: start hit fire hole bat fall back hot red low win trinket wait gulp (data/crew.json `says`)
## Most names are played by who does the thing. What nobody has to call: foes' signs, last words of foes, voices, feet, wheels, steam, a gun that is ready again, forks in the air, the fires, music: tick() looks at the game.
## Settings: mute=1, hear=1 prints every noise, tape=<file.wav> records what comes out (sound/tools/tape.gd; measured by sound/tools/room.py).
const Forge := preload("res://sound/forge.gd")
const Hits := preload("res://sound/hits.gd")
const Living := preload("res://sound/living.gd")
const Tunes := preload("res://sound/tunes.gd")
const Band := preload("res://sound/band.gd")
const Levels := preload("res://sound/levels.gd")
const POOL := 11                                                 # of each kind: plain ones and placed ones
const CENTRE := 3.0                                               # a placed player gives each side half (-6 dB) in the middle; what is left is the room for two at once
## Plain players answer in the same frame, placed ones (left, right) a tick later and softer about where they are: what my own hands do is plain
const HANDS := ["boom", "belch", "load", "take", "cock", "no", "clank", "lift", "wind", "coal", "knock", "mended", "hook", "step", "swing", "whack", "bat", "hit", "kill", "bigkill", "click", "got", "coin", "gulp", "whistle", "horn", "bigboom", "won", "lost", "loot", "wave"]
## name -> [dB as a phone gives it (levels.gd knows how loud each wave is by itself), how much the pitch varies, s before the same may sound again, how many brothers]. The gun is the loudest thing that happens often; what one does with one's hands comes next; then foes' signs; then the rest
const RECIPES := {
	"boom": [-5.5, 0.035, 0.03, 3], "belch": [-5.5, 0.05, 0.03, 2], "bigboom": [-5.0, 0.02, 0.1, 1], "pop": [-17.0, 0.08, 0.03, 1],
	"load": [-10.5, 0.02, 0.03, 2], "take": [-17.0, 0.05, 0.03, 1], "cock": [-23.0, 0.03, 0.05, 1], "no": [-16.0, 0.0, 0.1, 1], "clank": [-13.0, 0.05, 0.04, 1], "lift": [-17.0, 0.04, 0.05, 1], "wind": [-18.0, 0.02, 0.1, 1], "coal": [-14.0, 0.05, 0.05, 1], "knock": [-17.0, 0.05, 0.03, 2], "mended": [-16.0, 0.0, 0.05, 1], "hook": [-17.0, 0.05, 0.05, 1], "step": [-31.0, 0.09, 0.08, 3],
	"swing": [-18.0, 0.06, 0.05, 2], "whack": [-10.5, 0.05, 0.03, 2], "bat": [-8.5, 0.02, 0.05, 1],
	"hit": [-13.0, 0.09, 0.02, 3], "thunk": [-12.0, 0.07, 0.02, 2], "kill": [-9.5, 0.07, 0.03, 3], "bigkill": [-7.0, 0.04, 0.08, 1], "burst": [-10.0, 0.07, 0.05, 1], "ram": [-9.0, 0.05, 0.04, 2], "crash": [-7.0, 0.03, 0.08, 1], "crunch": [-14.0, 0.10, 0.04, 1], "splat": [-14.0, 0.08, 0.04, 1], "stab": [-14.0, 0.07, 0.04, 1], "zap": [-16.0, 0.08, 0.05, 1], "whoosh": [-17.0, 0.06, 0.08, 1], "hiss": [-17.0, 0.05, 0.05, 1], "steam": [-19.0, 0.05, 0.3, 1], "tink": [-16.0, 0.08, 0.03, 1], "fork": [-19.0, 0.0, 0.02, 1], "egg": [-20.0, 0.0, 0.02, 1],
	"coin": [-22.0, 0.0, 0.03, 1], "got": [-17.0, 0.0, 0.05, 1], "click": [-22.0, 0.03, 0.02, 1], "steal": [-17.0, 0.02, 0.1, 1], "bell": [-16.0, 0.01, 0.2, 1], "gulp": [-7.5, 0.0, 1.0, 1], "whistle": [-15.0, 0.0, 0.4, 1], "horn": [-13.0, 0.0, 0.5, 1]}
const SAME := {"eat": "crunch", "cluck": "pop", "buy": "got"}
const MINE := {"ouch": "ouch", "fall": "aaah", "back": "yay"}       # what my own body says, with my own voice
const LOOPS := {"chug": -28.0, "rails": -31.0, "boil": -27.0, "roll": -17.0, "thresher": -25.0, "fire": -31.0}
const MOUTH := {"say": -15.0, "ouch": -11.0, "yay": -13.0, "aaah": -14.0, "die": -18.0}
const SIGNS := {"bumpkin": -13.0, "burr": -14.0, "stilter": -14.0, "pufferhen": -13.0, "lightfinger": -15.0, "gatecrasher": -13.0, "bellwether": -14.0, "wirewalker": -15.0, "reel": -11.0, "straw": -13.0, "spill": -13.0}
const DIES := ["bumpkin", "burr", "stilter", "pufferhen", "lightfinger", "gatecrasher", "bale", "bellwether", "wirewalker"]
const CREW := ["gaskell", "oona", "pim", "tipple"]
const FIRST := ["click", "whistle", "take", "load", "boom", "hit", "kill", "swing", "step", "sign_bumpkin", "home_low", "home_top", "road_low", "road_banjo", "road_war", "road_a"]
## mood -> [fewest, most syllables, s between two, pitch of the first, of the last, strong]
const MOODS := {"start": [3, 4, 0.17, 1.0, 1.05, 0.9], "hit": [1, 2, 0.15, 1.15, 0.95, 1.0], "fire": [3, 3, 0.13, 1.12, 1.25, 1.0], "hole": [2, 3, 0.16, 0.95, 1.1, 0.8], "bat": [2, 3, 0.16, 1.1, 0.92, 1.0], "back": [3, 4, 0.18, 0.95, 0.9, 0.8], "hot": [3, 4, 0.15, 1.05, 1.15, 0.9], "red": [3, 4, 0.11, 1.15, 1.35, 1.0], "low": [3, 4, 0.24, 0.92, 0.8, 0.8], "win": [3, 5, 0.15, 1.1, 1.2, 1.0], "trinket": [3, 4, 0.16, 1.05, 1.0, 0.8], "wait": [3, 3, 0.26, 1.0, 0.82, 0.7], "gulp": [3, 4, 0.12, 1.1, 0.9, 1.0]}
var waves := {}                                                 # name -> wave; brothers: name~1, name~2
var muted := false
var band: RefCounted
var missing := {}
var _f: RefCounted
var _hits := Hits.new()
var _living := Living.new()
var _tunes := Tunes.new()
var _base := {}                                                 # in the page: how much slower a wave is played than it says (see _keep)
var _plain: Array = []
var _placed: Array = []
var _loops := {}
var _last := {}
var _which := {}
var _going := false
var _ready := false
var _web := false
var _hear := false
var _slice := ""                                                 # slice=<us a frame>, for measuring
var _seen := {}                                                 # foe -> [act, its sign's player]
var _flying := {}
var _acts := {}
var _queue: Array = []                                          # [s from now, name, place, strong, pitch]
var _spoke := {}                                                # who -> s until he may speak again
var _still := 0.0                                               # s until anybody may
var _from := Vector3.ZERO
var _walked := 0.0
var _rest := false
var _t := 0.0
var _run := 0                                                   # coins one after the other climb
var _ran := 0.0
var _game: Node
var _seen_by: JavaScriptObject
func forge() -> void: _f = Forge.new(); _hits.f = _f; _living.f = _f; _tunes.f = _f
func setup(a: Dictionary) -> void:
	muted = (a.has("mute") or a.has("blank")) and not a.has("waves") and not a.has("hear") and not a.has("tape"); _hear = a.has("hear"); _slice = str(a.get("slice", "")); _web = OS.has_feature("web"); _game = get_parent().get("game") if get_parent() else null
	if AudioServer.get_bus_index("Game") < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, "Game"); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var l := AudioListener2D.new(); add_child(l); l.make_current()
	for i in POOL: var p := AudioStreamPlayer2D.new(); p.max_distance = 1.0e6; p.attenuation = 0.001; p.panning_strength = 1.0; p.bus = "Game"; p.playback_type = AudioServer.PLAYBACK_TYPE_SAMPLE if _web else AudioServer.PLAYBACK_TYPE_STREAM; add_child(p); _placed.append(p); _plain.append(one_player())
	for k: String in LOOPS: _loops[k] = one_player()
	band = Band.new(); band.setup(self); if a.has("tape"): add_child(load("res://sound/tools/tape.gd").new().begin(str(a.tape)))
	if _game: _game.happened.connect(_heard)
	if _web: _seen_by = JavaScriptBridge.create_callback(_away); JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _seen_by)
func one_player() -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.bus = "Game"; p.playback_type = AudioServer.PLAYBACK_TYPE_SAMPLE if _web else AudioServer.PLAYBACK_TYPE_STREAM; add_child(p); return p
func _away(_a: Array) -> void: AudioServer.set_bus_mute(AudioServer.get_bus_index("Game"), str(JavaScriptBridge.get_interface("document").visibilityState) == "hidden")      # nobody wants a brass band in his pocket
func _notification(w: int) -> void: if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_RESUMED]: AudioServer.set_bus_mute(AudioServer.get_bus_index("Game"), w == NOTIFICATION_APPLICATION_PAUSED)
func has(n: String) -> bool: return RECIPES.has(n) or SAME.has(n) or MINE.has(n)
# ------------------------------------------------------------------ making
func order() -> Array:                                           # what one needs first comes first; the boss last
	var o: Array = FIRST.duplicate(); var rest := RECIPES.keys(); for w: String in CREW: for i in 6: rest.append("say_%s%d" % [w, i])
	for w: String in CREW: for k: String in ["ouch_", "yay_", "aaah_"]: rest.append(k + w)
	rest += ["chug", "rails", "die_bumpkin"]; for k: String in SIGNS: rest.append("sign_" + k)
	for k: String in DIES: rest.append("die_" + k)
	rest += LOOPS.keys() + Tunes.JINGLES + Tunes.STEMS; for k: String in rest: if not o.has(k): o.append(k)
	var all := o.duplicate(); for k: String in o: if RECIPES.has(k): for i in int(RECIPES[k][3]) - 1: all.append("%s~%d" % [k, i + 1])
	return all
func one(k: String) -> AudioStreamWAV:
	if Tunes.STEMS.has(k): return await _tunes.stem(k)
	if Tunes.JINGLES.has(k): return await _tunes.jingle(k)
	if k.get_slice("_", 0) in ["say", "ouch", "yay", "aaah", "sign", "die"]: return await _living.wave(k)
	return await _hits.wave(k.get_slice("~", 0), int(k.get_slice("~", 1)) if k.contains("~") else 0)
func make(usec: int) -> bool:
	if muted: return true
	if _f == null: forge()
	_f.budget = int(_slice) if _slice != "" else usec if _game and _game.state == "play" else usec * 2      # on the title nothing else is in a hurry
	if not _going: _going = true; _all()
	return _ready
func _all() -> void:
	_f.start(); await _f.ready_raw(); var l := order(); var tuned := false
	while not l.is_empty():
		var k: String = l.pop_front()
		if k.begins_with("home_") and _fighting() and not waves.has("road_a") and l.size() > 4: l.append(k); continue      # straight into a fight: the song of the road first
		if _web and Tunes.STEMS.has(k) and waves.has("road_a") and _fighting():      # to hand a long wave to the page costs 10 to 50 ms at once: never while somebody fights
			if l.all(func(q: String) -> bool: return Tunes.STEMS.has(q)): _f.stop(); await get_tree().process_frame; _f.start()
			l.append(k); continue
		if not tuned and Tunes.STEMS.has(k): tuned = true; await _tunes.prepare()
		_f.now = k; var w: AudioStreamWAV = await one(k); if not is_inside_tree(): return
		await _f.rest(); var t := Time.get_ticks_usec(); _keep(k, w); t = Time.get_ticks_usec() - t; if t > _dear: _dear = t; _dear_one = k
		await _f.rest()
	_f.stop(); _ready = true; _tunes.notes = {}; if _hear or _game and _game.args.has("info"): print("SOUND made ", waves.size(), " in ", _f.spent / 1000, " ms of work, longest piece ", _f.longest / 1000.0, " ms (", _f.worst, "), handing over ", _dear / 1000.0, " ms (", _dear_one, "), at ", Time.get_ticks_msec())
func _fighting() -> bool: return _game != null and _game.state == "play" and _game.S.phase == "fight"
var _dear := 0
var _used := 0
var _owed := 0.0
var _rolled := true
var _ticks := 0
var _dear_one := ""
func _keep(k: String, w: AudioStreamWAV) -> void:
	waves[k] = w; if not _web: return
	var out := AudioServer.get_mix_rate(); _base[k] = w.mix_rate / out; w.mix_rate = int(out)      # the page keeps two floats for every moment of the loudspeaker: 8 bytes a sample at 44 kHz. Said to be that fast already and played slower, a wave takes a half or a quarter of it
	AudioServer.register_stream_as_sample(w)
func speed(k: String) -> float: return _base.get(k, 1.0)
# ------------------------------------------------------------------ playing
func play(n: String, at: Variant = null, strong := 1.0) -> void:
	n = SAME.get(n, n); if muted: return
	if MINE.has(n): shout(MINE[n], _game.me.who if _game and _game.me else "pim", at, strong); return
	if not RECIPES.has(n): if not missing.has(n): missing[n] = true; print("NO SOUND ", n)
	if not RECIPES.has(n) or not waves.has(n): return
	var r: Array = RECIPES[n]; if _t - _last.get(n, -9.0) < r[2]: return
	_last[n] = _t; var pitch := 1.0 + randf_range(-r[1], r[1]); var w := n
	if r[3] > 1: var i: int = (int(_which.get(n, 0)) + 1 + randi() % (int(r[3]) - 1)) % int(r[3]); _which[n] = i; w = n if i == 0 or not waves.has("%s~%d" % [n, i]) else "%s~%d" % [n, i]      # never the same twice
	match n:
		"coin", "got", "mended", "whistle": pitch = band.pitch      # in tune with the band
		"load": _rest = false
	if n == "coin": _run = _run + 1 if _t - _ran < 0.5 else 0; _ran = _t; pitch *= pow(2.0, [0, 2, 4, 7, 9, 12][mini(_run, 5)] / 12.0)
	if n in ["boom", "belch", "bigboom", "crash", "gulp", "bigkill"]: band.duck(1.0 if n != "bigkill" else 0.6)
	elif n in ["bat", "ram"]: band.duck(0.5)
	_put(w, float(r[0]) + linear_to_db(clampf(strong, 0.05, 1.5)), pitch, at, strong)
func _put(w: String, db: float, pitch: float, at: Variant = null, strong := 1.0) -> Node:
	if not waves.has(w): return null
	var far: bool = at is Vector3 and _game and (strong < 0.99 or not HANDS.has(w.get_slice("~", 0))); var pool := _placed if far else _plain; var p: Node = null; var old: Node = pool[0]
	for q: Node in pool:
		if not q.playing: p = q; break
		if float(q.get_meta("t", 0.0)) + float(q.get_meta("worth", 0.0)) < float(old.get_meta("t", 0.0)) + float(old.get_meta("worth", 0.0)): old = q
	if p == null: p = old                                          # the oldest and quietest makes room
	var x := 0.0; if far: x = clampf((at.x - _game.me.p.x * 0.5) / 12.0, -1.0, 1.0) * get_viewport().get_visible_rect().size.x * 0.24; p.position = Vector2(x, 0)
	p.stream = waves[w]; p.volume_db = minf(db - float(Levels.HEARD.get(w, -10.0)), 0.0) + (CENTRE if far else CENTRE - 6.0); p.pitch_scale = clampf(pitch, 0.3, 3.0) * speed(w); p.set_meta("t", _t); p.set_meta("worth", db * 0.05); p.set_meta("foe", -1); p.play()
	if _hear: print("HEAR %.3f %s %.1f %.3f %.0f" % [_t, w, db, pitch, x])
	return p
func loop(n: String, loud: float, pitch := 1.0) -> void:
	if muted or not waves.has(n): return
	var p: AudioStreamPlayer = _loops[n]; if loud < 0.02: if p.playing: p.stop(); _tell(n, -80.0, 1.0)
	if loud < 0.02: return
	p.volume_db = linear_to_db(loud) + float(LOOPS[n]) - float(Levels.HEARD.get(n, -12.0)) + band.room * 0.5; p.pitch_scale = clampf(pitch, 0.4, 2.4) * speed(n); _tell(n, p.volume_db, pitch)
	if not p.playing: p.stream = waves[n]; p.play()
var _told := {}
func _tell(n: String, db: float, pitch: float) -> void:
	if not _hear: return
	var q: Array = _told.get(n, [-99.0, 0.0]); if absf(q[0] - db) < 0.8 and absf(q[1] - pitch) < 0.01: return
	_told[n] = [db, pitch]; print("LOOP %.3f %s %.1f %.4f" % [_t, n, db, pitch])
# ------------------------------------------------------------------ mouths
func shout(what: String, who: String, at: Variant = null, strong := 1.0) -> void: _spoke[who] = maxf(_spoke.get(who, 0.0), 1.4); _still = maxf(_still, 0.6); _put("%s_%s" % [what, who], float(MOUTH[what]) + linear_to_db(clampf(strong, 0.05, 1.5)), randf_range(0.96, 1.05), at)
func say(who: String, mood: String, at: Variant = null, strong := 1.0) -> void:
	if muted or not CREW.has(who) or not MOODS.has(mood) or _still > 0.0 or _spoke.get(who, 0.0) > 0.0: return
	var m: Array = MOODS[mood]; var n := randi_range(m[0], m[1]); var t := 0.05; var was := -1; var key := randf_range(0.95, 1.06)
	for i in n:
		var k := randi() % 6; if k == was: k = (k + 1) % 6
		was = k; var x := float(i) / maxf(n - 1, 1.0); _queue.append([t, "say_%s%d" % [who, k], at, float(MOUTH.say) + linear_to_db(strong * float(m[5])) - (1.5 if i % 2 else 0.0), key * lerpf(m[3], m[4], x)]); t += float(m[2]) * randf_range(0.9, 1.2)
	_spoke[who] = 5.0; _still = t + 0.5
func _heard(w: String, a: Variant) -> void:                       # what the game tells everybody
	if muted or _game == null or _game.me == null: return
	var me: Object = _game.me; var who: String = me.who
	match w:
		"kill":
			if a is Array and a.size() > 7:
				var k: String = _game.data.id("foes", int(a[7])) if int(a[7]) < 90 and int(a[7]) >= 0 else ""; if DIES.has(k): _queue.append([0.05, "die_" + k, Vector3(a[1], a[2], a[3]), float(MOUTH.die), randf_range(0.95, 1.06)])
				if str(a[4]) == "bat": say(who, "bat", me.p)
		"lit": say(who, "fire", me.p)
		"blow": if a is Array and a.size() > 3 and randf() < 0.45: say(_near(a[2], a[3]), "hole")
		"bought", "had": say(who, "trinket", me.p)
		"begin", "came": say(who, "start", me.p)
		"hurt": pass
		"boiler": say(who, "red", me.p)
		"phase":
			match str(a):
				"fight": if _game.S.fight and _game.data.id("fights", _game.S.fight[0]) == "in_the_gulp": say(who, "gulp", me.p)
				"loot": say(who, "win", me.p); _put("loot", -14.0, band.pitch)
				"won": for p: Dictionary in _game.players.values(): shout("yay", p.who, p.p, 0.8)
func _near(x: float, z: float) -> String:
	var b := INF; var o: String = _game.me.who; for p: Dictionary in _game.players.values(): var l := Vector2(p.p.x - x, p.p.z - z).length(); if l < b: b = l; o = p.who
	return o
# ------------------------------------------------------------------ what one hears without anybody calling
func tick(dt: float, g: Node) -> void:
	if muted: return
	var began := Time.get_ticks_usec(); var real := minf(get_process_delta_time(), 0.25); _t += real; _still -= real; for k: String in _spoke: _spoke[k] -= real
	for i in range(_queue.size() - 1, -1, -1): _queue[i][0] -= real; if _queue[i][0] <= 0.0: var q: Array = _queue[i]; _queue.remove_at(i); _put(q[1], q[3], q[4], q[2])
	_owed += real; if _ticks % 2 == 0 or band.room < -6.0: band.tick(_owed, g); _owed = 0.0
	if _ticks % 3 == 0: _train(g)
	_foes(g); _throws(g); _crew(g, real); g.heavy.sound = maxf(g.heavy.get("sound", 0.0), (Time.get_ticks_usec() - began) / 1000.0); _used += Time.get_ticks_usec() - began; _ticks += 1
func _train(g: Node) -> void:
	var v: float = g.speed / 14.0; var S: RefCounted = g.S; var fight: bool = S.phase == "fight"; var low := clampf(1.6 - v, 0.35, 1.0)      # when she starts one hears every stroke, when she runs it is the wheels
	loop("chug", clampf(v * 3.0, 0.0, 1.0) * low * (1.2 if S.heat() in ["hot", "red"] else 1.0), 0.42 + 0.62 * v); loop("rails", clampf(v, 0.0, 1.2), (0.3 + 0.7 * v) * (1.0 + 0.12 * g.land.tunnel))
	if _rolled and v < 0.02: _rolled = false; _put("steam", -17.0, 0.9)                     # she stands: a long breath
	elif not _rolled and v > 0.06: _rolled = true; _put("steam", -16.0, 1.2); _queue.append([0.45, "steam", null, -19.0, 1.35])      # she pulls: two short ones
	loop("boil", 0.9 if fight and S.heat() == "red" else 0.0); loop("fire", minf(S.fires.size(), 4) * 0.3)
func _foes(g: Node) -> void:
	var roll := 0.0; var motor := 0.0; var here := {}
	for f: Object in g.foes.all:
		if f.dead: continue
		here[f.id] = true; var was: String = _seen.get(f.id, ["", null])[0]
		if f.kind == "bale": roll = maxf(roll, 0.15 + 0.85 * clampf(f.t / float(f.def.sign), 0.0, 1.0))
		elif f.boss: motor = 1.0
		if was == f.act: continue
		var p: Node = _seen.get(f.id, ["", null])[1]
		if was == "wind" and p and f.act not in ["blow", "leap"] and p.playing and p.get_meta("foe", -1) == f.id and f.t < 0.2: p.stop()      # he was stopped: so is his noise
		p = null
		if f.act == "wind" and f.kind != "bale" or f.act == "gnaw":
			var k: String = (["reel", "straw", "spill"][clampi(f.took, 0, 2)] if f.boss else f.kind); if SIGNS.has(k): p = _put("sign_" + k, float(SIGNS[k]) - (3.0 if f.act == "gnaw" else 0.0), randf_range(0.98, 1.03), f.p); if p: p.set_meta("foe", f.id)
		elif f.act == "leap": _put("swing", -18.0, 1.3, f.p)
		_seen[f.id] = [f.act, p]
	for id: int in _seen.keys(): if not here.has(id): var p: Node = _seen[id][1]; if p and p.playing and p.get_meta("foe", -1) == id: p.stop()
	for id: int in _seen.keys(): if not here.has(id): _seen.erase(id)
	loop("roll", roll, 0.75 + 0.6 * roll); loop("thresher", motor, 1.0)
func _throws(g: Node) -> void:
	for q: Dictionary in g.foes.throws:
		if _flying.has(q.id): continue
		_flying[q.id] = true; if _flying.size() > 60: _flying.clear(); _flying[q.id] = true
		var egg: bool = q.how == "egg"; _put("egg" if egg else "fork", float(RECIPES.egg[0] if egg else RECIPES.fork[0]), clampf((0.6 if egg else 0.8) / maxf(q.flight - q.t, 0.2), 0.6, 1.5), q.b)
func _crew(g: Node, dt: float) -> void:
	var me: Object = g.me; if me == null or g.state != "play": return
	var d: Vector3 = me.p - _from; _from = me.p; d.y = 0.0; if me.off <= 0.0 and d.length() < 1.0: _walked += d.length()
	if _walked > 0.95: _walked = 0.0; play("step", me.p)
	var r: float = me.ready_in(); if me.at >= 0 and r > 0.05: _rest = true
	elif _rest and me.at >= 0 and g.S.guns[me.at][2].size() > 0: _rest = false; play("cock", me.p)
	elif me.at < 0: _rest = false
	for id: String in g.players:                                 # friends: one hears them fall, cheer and come back
		var p: Dictionary = g.players[id]; var was: int = _acts.get(id, -1); _acts[id] = p.actn; if was == -1 or was == p.actn or id == g.link.me: continue
		match str(p.act):
			"knocked": shout("ouch", p.who, p.p, 0.6)
			"fall_off": shout("aaah", p.who, p.p, 0.7)
			"swing": play("swing", p.p, 0.6)
			"take": play("take", p.p, 0.5)
			"load": play("load", p.p, 0.55)
			"coal": play("coal", p.p, 0.5)
	if g.S.phase == "fight" and g.S.full > 0.0 and g.S.hull < g.S.full * 0.25 and randf() < dt * 0.08: say(me.who, "low", me.p)
