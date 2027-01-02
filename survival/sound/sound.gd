extends Node
## Everything one hears. Nothing is loaded: the recipes (work.gd hands and tools, living.gd beasts, voices, air, odd.gd the mystery, tunes.gd the music) make it, a slice of a frame at a time, what is needed first first. In the browser the page mixes the sounds itself ("samples"), so a slow frame never cracks.
##   setup(a)   play(name, where: Vector3 or null, strong := 1.0)   a noise of the world, or of the page (null)   NAMES / has(name)   what there is; an unknown name falls back on a near one (NEAR) or is silent, printed once with info=1
##   bed(land, hour, weather, danger)   once a second: the air, the birds, the music follow it   ear(Vector3)   on / loud (0..1, setting)   hush 0..1 (the mystery holds its breath: all that is air goes away)
##   make(usec) -> bool   makes noises for so long, true when the first ones are there; the rest comes by itself   unlock()  first touch   want([names])  these next   log_ = []  keeps what was played: [s, name, dB]
## Names: the keys of ALL in the four recipe files, and "step" (it finds its own ground). say_<who> is a whole mumbled sentence. How loud: MIX, dB(A) at four metres; sound/measured.gd knows how loud each was made (tools/measure.py).
const F := preload("res://sound/tunes.gd")
const Measured := preload("res://sound/measured.gd")
const MIX := {
	-12: "anchor_lands hand", -13: "fall thatcher_bite hit_heavy clang howl chain_near signal_wakes", -15: "slam break hit_back dig_through knock_chain chain_taut bell beat skulk_howl under all_hands score_end score_title", -17: "chop chop_last mine mine_last hit hit_flesh hit_hard hurt die plank build ground_heart count_1 count_2 count_3 count_4 count_5 heart groan chain_far skulk_bite clinker_bite thatcher_hurt thatcher_die thatcher_wind skulk_wind clinker_die hopkin_scream hand_beat rite rite_roots rite_tide lamp bubble_pop ceiling tune_answer breath",
	-19: "fire bite shout knock knock_back knock_iron dig guard catch dusk dawn dark wake learn thatcher_step thatcher_turn thatcher_lean skulk_die skulk_hurt clinker_hurt misfire rite_light splash tune_0 tune_1 tune_2 tune_3 bubble hush stagger push",
	-21: "swing_maul sling_go knock_soft tap_wood cold fit ready torch_out sputter lead last_off ting hare filch_die hopkin_die feed cook skulk_idle thatcher_idle thatcher_hum clinker_fold clinker_wind attendant_ring attendant_hooks attendant_hurt attendant_cut hand_light hand_sorry land_heavy bystander_gone creak no",
	-23: "attendant_step dodge pick craft eat drop swing swing_axe swing_spear coins give rot mend oil thin empty sling_hum filch_hurt filch_steal hopkin_hurt nib_zip nib_hurt nib_die land_wood land_soft open close say_captain say_sevens say_hush say_mark",
	-25: "take tap page paper swing_knife filch_idle clinker_idle attendant_idle hat_up hat_down tap_far nip fish say_odile say_barnaby say_tuva say_lucian drip", -28: "step_grass step_wood step_stone step_sand step_wet hopkin_idle nib_idle bystander_idle clinker_step nib_step hopkin_step skulk_step owl frog woodbird rolling timber", -31: "lark bird leaf cricket bee",
	-26: "music_danger", -27: "music_day music_deep", -30: "music_dusk music_night"}
const LEAN := 5.0                                                # dB on top of the whole mix, but not on the wind
const FAR := "howl skulk_howl bell fall anchor_lands chain_far chain_near chain_taut knock_chain groan beat hand under signal_wakes lamp count_1 count_2 count_3 count_4 count_5 breath tune_answer thatcher_hum all_hands shout owl lark bird woodbird timber rolling knock_back tap_far"      # these carry: 90 m instead of 34
const NEAR := {"plant": "dig", "sow": "dig", "under_": "under", "say_": "say_sevens", "attendant_wind": "attendant_idle", "attendant_bite": "attendant_hooks", "attendant_die": "stagger", "hopkin_wind": "hopkin_idle", "hopkin_bite": "bite", "filch_wind": "filch_idle", "filch_bite": "bite", "nib_bite": "nip", "nib_wind": "nib_zip", "bystander_hurt": "bystander_gone", "hand_wind": "hand_beat", "hand_bite": "hand", "hand_hurt": "hand_sorry", "hand_die": "hand_sorry", "step_land": "step_grass", "step_path": "step_sand", "step_below": "step_stone"}
const FIRST := ["tap", "step_grass", "pick", "take", "no", "open", "close", "page", "wind", "chop", "step_wood", "step_sand", "step_stone", "drop", "craft", "fire", "embers", "surf", "knock", "eat", "hit", "swing", "say_odile", "say_barnaby", "say_tuva", "say_lucian", "lark", "bird", "music_day", "leaves", "woodbird", "timber", "rolling", "leaf", "build", "feed", "break", "fall", "chop_last", "creak", "mine", "mine_last", "dig", "learn", "ready", "cook", "hurt", "bite", "swing_axe", "swing_spear", "hit_flesh", "hit_hard", "hit_back", "thin", "empty", "hopkin_scream", "hopkin_hurt", "hopkin_die", "crickets", "cricket", "dusk", "music_dusk", "owl", "hush", "beat", "count_1", "count_2", "count_3", "count_4", "count_5", "breath", "dark", "hand", "skulk_idle", "skulk_wind", "skulk_bite", "skulk_hurt", "skulk_die", "skulk_howl", "music_danger", "music_night", "heart", "ground_heart"]
## air of each place: [loop, dB(A) by day, by night]; now and then [names, from s, to s, by night too]
const AIR := {
	"honeygrass": {"bed": [["wind", -38, -40], ["crickets", -60, -37]], "day": [["lark", 7, 20], ["bird", 9, 26], ["bee", 20, 60]], "night": [["cricket", 5, 14], ["owl", 50, 120], ["frog", 20, 50]]},
	"tallowwood": {"bed": [["leaves", -36, -40], ["wind", -44, -42], ["crickets", -60, -42]], "day": [["woodbird", 8, 24], ["timber", 14, 40], ["leaf", 9, 24], ["drip", 12, 40]], "night": [["owl", 24, 70], ["timber", 12, 34], ["frog", 16, 40]]},
	"clatter": {"bed": [["wind", -34, -34]], "day": [["rolling", 14, 40], ["bird", 24, 60]], "night": [["rolling", 20, 60], ["cricket", 30, 70]]},
	"below": {"bed": [["below", -34, -34]], "day": [["drip", 4, 13], ["timber", 20, 60]], "night": [["drip", 4, 13], ["timber", 20, 60]]},
	"": {"bed": [["wind", -37, -37]], "day": [], "night": []}}
const ODD := ["step", "knock_soft", "tap_far", "say_", "hand_light", "drip", "filch_steal", "tap_wood"]      # what one hears who is not quite himself
var NAMES: Array = []
var on := true
var loud := 0.8
var hush := 0.0
var info := false
var log_: Variant = null                                        # sound=log: printed as well
var lost := 0
var _tell := false
var made := {}
var F_: RefCounted = F.new()
var _game: Node
var _ear := Vector3.ZERO
var _todo := []
var _busy := false
var _ready_ := false
var _db := {}
var _far := {}
var _said := {}
var _last := {}
var _on := {}                                                   # player -> [name, dB, ends, began]
var _placed: Array[AudioStreamPlayer2D] = []
var _plain: Array[AudioStreamPlayer] = []
var _loops := {}                                                # name -> {p, db, want}
var _spare: Array[AudioStreamPlayer] = []
var _tune: AudioStreamPlayer
var _tune_n := ""
var _tune_db := -60.0
var _tune_want := -60.0
var _rest := 9.0
var _next := []                                                 # [when, name, place, dB, rate]
var _wait := {}
var _t := 0.0
var _odd := 30.0
var _part := ""
var _danger := 0.0
var _mind := 100.0
var _land := "honeygrass"
var _night := 0.0
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize(); NAMES = F_.ALL.keys(); NAMES.append_array(["step", "plant", "sow"]); F_.budget = 2000
	for l: int in MIX: for n: String in MIX[l].split(" "): _db[n] = float(l)
	for n: String in FAR.split(" "): _far[n] = true
	want(NAMES); want(FIRST)
func setup(a: Dictionary) -> void:
	info = a.has("info"); on = not a.has("mute") and DisplayServer.get_name() != "headless" or a.has("sound"); _game = get_parent().get("game") if get_parent() else null; if _tune: return
	for b: String in ["Noise", "Tune"]: if AudioServer.get_bus_index(b) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	_tell = str(a.get("sound", "")) == "log"; if _tell: log_ = []
	var l := AudioListener2D.new(); add_child(l); l.make_current()
	for i in 9: var p := AudioStreamPlayer2D.new(); p.bus = "Noise"; p.max_distance = 1000000.0; p.attenuation = 0.001; p.panning_strength = 1.4; _how(p); add_child(p); _placed.append(p)
	for i in 5: _plain.append(_one("Noise"))
	for i in 5: _spare.append(_one("Noise"))
	_tune = _one("Tune")
func _one(b: String) -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.bus = b; _how(p); add_child(p); return p
func _how(p: Node) -> void: p.playback_type = AudioServer.PLAYBACK_TYPE_SAMPLE if OS.has_feature("web") else AudioServer.PLAYBACK_TYPE_STREAM
func unlock() -> void: pass                                     # the engine wakes the page's sound by itself with the first touch
func ear(p: Vector3) -> void: _ear = p
func has(n: String) -> bool: return F_.ALL.has(n) or n == "step" or NEAR.has(n)

# ------------------------------------------------------------------ making
func want(l: Array) -> void:
	for i in range(l.size() - 1, -1, -1):
		var n := str(l[i]); if not F_.ALL.has(n) or made.has(n): continue
		_todo = _todo.filter(func(x: Array) -> bool: return x[0] != n or x[1] > 0); _todo.push_front([n, 0])
func make(usec: int) -> bool:
	F_.budget = usec
	if not _busy and not _todo.is_empty(): _work()
	return made.has("chop")
func _work() -> void:                                            # the first of its kind for all, then the others of its kind
	_busy = true; F_.start()
	if F_.raw.is_empty(): await F_.ready_raw()
	F_.stop()
	while not _todo.is_empty():
		var x: Array = _todo.pop_front(); F_.start(); var w: AudioStreamWAV = await F_.make(x[0], x[1]); F_.stop()
		if not is_inside_tree(): return
		if OS.has_feature("web"): AudioServer.register_stream_as_sample(w)
		if not made.has(x[0]): made[x[0]] = []
		made[x[0]].append(w)
		if x[1] + 1 < int(F_.ALL[x[0]]): _todo.insert(mini(_todo.size(), 24) if FIRST.has(x[0]) else _todo.size(), [x[0], x[1] + 1])      # the brothers of a common one come soon
		if F_.budget > 0 and Time.get_ticks_usec() > F_._until: await get_tree().process_frame
	if info: print("SOUND all made after %.0f s, %d ms of work, longest slice %.1f ms" % [Time.get_ticks_msec() / 1000.0, F_.spent / 1000, F_.longest / 1000.0])
	_busy = false
func _wave(n: String) -> AudioStreamWAV:
	if not made.has(n): want([n]); return null
	var l: Array = made[n]; var i := 0
	if l.size() > 1: i = rng.randi() % l.size(); if _last.has(n) and i == _last[n][1]: i = (i + 1) % l.size()
	_last[n] = [_t, i]; return l[i]

# ------------------------------------------------------------------ playing
func play(k: String, where: Variant = null, strong := 1.0) -> void:
	if k == "" or not on or _tune == null: return
	if k == "step": k = "step_" + _ground(where if where is Vector3 else _ear)
	elif k.begins_with("say_") and not k in ["say_captain", "say_sevens", "say_hush", "say_mark"] and F_.ALL.has(k): _sentence(k, where, strong); return
	elif not F_.ALL.has(k):
		var q: String = NEAR.get(k, NEAR.get(k.get_slice("_", 0) + "_", "") if k.contains("_") else ""); if info and not _said.has(k): _said[k] = true; print("NO SOUND ", k, " -> ", q if q else "silence")
		if q == "": return
		k = q
	_play(k, where, linear_to_db(clampf(strong, 0.001, 2.0)))
func _sentence(k: String, where: Variant, strong: float) -> void:      # three to seven noises of a mouth
	var t := _t; var n := rng.randi_range(3, 7)
	for i in n: _next.append([t, k, where, linear_to_db(clampf(strong, 0.001, 2.0)) - (2.0 if i % 2 else 0.0), rng.randf_range(0.94, 1.06) * (1.05 if i == 0 else 0.95 if i == n - 1 else 1.0)]); t += rng.randf_range(0.17, 0.25) + (0.16 if rng.randf() < 0.15 else 0.0)
func _ground(p: Vector3) -> String:
	if p.x > 200.0: return "stone"
	if _game == null or not _game.country: return "grass"
	var c: Node = _game.country
	if p.y < 0.06: return "wet"
	if c.has_method("shore") and c.shore(p.x, p.z) < 4.0: return "sand"
	if _game.time and float(_game.time.weather(_game.world.clock).get("rain", 0.0)) > 0.5 and rng.randf() < 0.4: return "wet"
	return {"tallowwood": "wood", "clatter": "stone", "below": "stone"}.get(c.land_at(p.x, p.z), "grass")
func _side(d: Vector3) -> float: var y: float = _game.eye.yaw if _game and _game.eye else 0.0; return d.normalized().dot(Vector3(cos(y), 0, -sin(y))) * clampf(d.length() / 2.0, 0.0, 1.0)
func _play(n: String, where: Variant, db: float, rate := 1.0) -> void:
	if _t - float(_last.get(n, [-1e6])[0]) < 0.04: return
	var side := 0.0; var far := 0.0
	if where is Vector3:
		var d: Vector3 = where - _ear; d.y *= 0.5; far = d.length(); side = _side(d); var end := 90.0 if _far.has(n) else 34.0
		if far > end: return
		db += -6.5 * log(maxf(1.0, far / 4.0)) / log(2.0) * (0.55 if _far.has(n) else 0.85) + linear_to_db(clampf((end - far) / (end * 0.3), 0.001, 1.0))
	var out := minf(float(_db.get(n, -23.0)) + LEAN - float(Measured.DB.get(n, -15.0)) + db + rng.randf_range(-1.2, 0.8), 0.0)
	if out + float(Measured.DB.get(n, -15.0)) < -54.0: return
	var was: float = _last.get(n, [-1e6])[0]; var w := _wave(n); if w == null: return
	if w.get_length() > 1.2 and _t - was < w.get_length() * 0.4 and not n.begins_with("say") and not n.begins_with("knock") and not n.begins_with("tune"): _last[n][0] = was; return      # a long one does not begin anew while it has hardly begun
	out = _room(out); var long := w.get_length() > 3.5; var p: Node = _voice(_placed if far > 0.8 and not long else _plain, out); if p == null: return
	if p is AudioStreamPlayer2D: p.position = Vector2(side * p.get_viewport_rect().size.x * 0.5, 0.0)
	p.stream = w; p.volume_db = out + (6.0 - 3.5 * absf(side) if p is AudioStreamPlayer2D else 0.0); p.pitch_scale = clampf(rate * (rng.randf_range(0.95, 1.05) if not long and not n.begins_with("tune") and not n.begins_with("count") else 1.0), 0.3, 3.0); p.play(); _on[p] = [n, out, _t + w.get_length() / p.pitch_scale, _t]      # the middle of a placed one is 6 dB softer than its side
	if log_ is Array: log_.append([_t, n, out + float(Measured.DB.get(n, -15.0))]); if _tell: print("HEARD %.1f %s %.0f" % log_[-1])
func _room(db: float) -> float:                                  # nobody limits the sum in a browser: a sound that would burst it comes in lower
	var sum := 0.06
	for p: Node in _on: if p.playing: var x: Array = _on[p]; var old: float = (_t - float(x[3])) / maxf(0.1, float(x[2]) - float(x[3])); sum += db_to_linear(2.0 * float(x[1])) * (1.0 - minf(old * 1.6, 0.95)) * 0.7
	return minf(db, linear_to_db(sqrt(maxf(0.66 - sum, 0.03))))
func _voice(l: Array, db: float) -> Node:                        # a free one, else the one nobody will miss
	var worst: Node = null; var wd := INF
	for p: Node in l:
		if not p.playing: return p
		var x: Array = _on.get(p, ["", -60.0, 0.0, 0.0]); var left := clampf((float(x[2]) - _t) / 0.7, 0.0, 1.0); var d := float(x[1]) - 14.0 * (1.0 - left)
		if d < wd: wd = d; worst = p
	lost += 1; if _tell: print("LOST at %.0f dB, worst %s" % [db, _on.get(worst, ["?"])[0]])
	return worst if wd < db + 2.0 else null
func air(n: String, db: float) -> void:                          # a loop: this loud from now on, in dB(A); below -50 it goes
	var v := db - float(Measured.DB.get(n, -15.0))
	if _loops.has(n): _loops[n].want = v; return
	if db < -50.0 or _spare.is_empty(): return
	var w := _wave(n); if w == null: return
	var p: AudioStreamPlayer = _spare.pop_back(); p.stream = w; p.volume_db = -60.0; p.play(rng.randf() * w.get_length() * 0.9); _loops[n] = {"p": p, "db": -60.0, "want": v}

# ------------------------------------------------------------------ the country
func bed(land: String, hour: float, weather: Dictionary, dark: float) -> void:
	_land = land if AIR.has(land) else ""; _night = clampf(smoothstep(19.5, 21.5, hour) + smoothstep(6.5, 5.0, hour), 0.0, 1.0); var a: Dictionary = AIR[_land]; var has_ := {}; var wet := float(weather.get("rain", 0.0))
	var sea := 99.0; var me: Object = _game.me if _game else null; var run: bool = _game != null and _game.state == "play"; _mind = 100.0; _danger = 0.0
	if not run: _next.clear()
	if run:
		if land != "below" and _game.country.has_method("shore"): sea = maxf(0.0, _game.country.shore(_ear.x, _ear.z))
		_mind = float(me.meters.get("mind", 100.0)); if _game.creatures.has_method("foes") and not me.dead: _danger = minf(1.0, _game.creatures.foes(_ear, 15.0).size())
	for b: Array in a.bed: has_[b[0]] = lerpf(float(b[1]), float(b[2]), _night) + (float(weather.get("wind", 0.4)) * 9.0 - 4.0 if b[0] in ["wind", "leaves"] else -14.0 * wet if b[0] == "crickets" else 0.0)
	if land != "below": has_["surf"] = lerpf(-29.0, -56.0, clampf(sea / 26.0, 0.0, 1.0)); has_["rain"] = -27.0 + 8.0 * wet if wet > 0.05 else -90.0
	has_["embers"] = -90.0
	if run: for t: Object in _game.world.lights(): var d: float = t.p.distance_to(_ear); if d < 14.0 and _game.world.reach(t) > 0.0: has_["embers"] = maxf(has_["embers"], -31.0 - d * 1.5)
	if hush > 0.0: for n: String in has_: has_[n] -= 30.0 * hush
	for n: String in _loops: if not has_.has(n): has_[n] = -90.0
	for n: String in has_: air(n, has_[n])
	if run and hush < 0.3: for x: Array in a.night if _night > 0.5 else a.day: _now(x, wet)
	if run and _mind < 40.0 and hush < 0.3: _odd -= 1.0 + (40.0 - _mind) / 20.0; if _odd < 0.0: _odd = rng.randf_range(14.0, 34.0); _wrong()
	if run: _music(_game.time.part(_game.world.clock), hour)
	elif _tune_n != "" and _game and _game.state != "over": _tune_want = -60.0
func _now(x: Array, wet: float) -> void:
	var k := str(x[0]); if not _wait.has(k): _wait[k] = rng.randf_range(1.0, float(x[2]))
	_wait[k] -= 1.0; if _wait[k] > 0.0: return
	_wait[k] = rng.randf_range(float(x[1]), float(x[2])); if wet > 0.3 and k in ["lark", "bird", "bee", "cricket"]: return
	var w := rng.randf() * TAU; var d := rng.randf_range(6.0, 24.0); _play(k, _ear + Vector3(cos(w) * d, 3.0, sin(w) * d), 2.0)
func _wrong() -> void:                                          # behind you, always behind you
	var y: float = _game.me.yaw; var p := _ear - Vector3(sin(y), 0, cos(y)) * rng.randf_range(2.5, 6.0); var k: String = ODD[rng.randi() % ODD.size()]
	match k:
		"step": for i in 3: _next.append([_t + i * 0.42, "step_" + _ground(_ear), p, 3.0, 0.82])
		"say_": var who: String = ["say_odile", "say_barnaby", "say_tuva", "say_lucian"][rng.randi() % 4]; for i in 3: _next.append([_t + i * 0.3, who, p, -2.0, 0.72])
		_: _play(k, p, 0.0, 0.85)

# ------------------------------------------------------------------ the music
func _music(part: String, hour: float) -> void:
	_rest -= 1.0
	if part != _part: _part = part; _rest = {"dusk": 6.0, "night": 70.0, "dawn": 24.0}.get(part, _rest)
	if _danger > 0.0: _want("music_danger"); _cool = 5.0
	elif _tune_n == "music_danger":
		_cool -= 1.0
		if _cool < 0.0: _tune_want = -60.0; _rest = maxf(_rest, 30.0)
	elif _tune_n == "" and _rest < 0.0 and hush < 0.05:
		var n := "music_deep" if _mind < 25.0 or part == "night" and hour > 1.0 and hour < 4.0 and rng.randf() < 0.4 else "music_dusk" if part == "dusk" else "music_night" if part == "night" or _land == "below" else "music_day"
		if made.has(n): _want(n); _rest = rng.randf_range(75.0, 160.0)
		else: want([n])
	if hush > 0.3 and _tune_n != "": _tune_want = -60.0
var _cool := 0.0
func _want(n: String) -> void:
	if _tune_n == n: _tune_want = float(_db[n]) + LEAN - float(Measured.DB.get(n, -15.0)); return
	if _tune_n != "" and _tune_db > -45.0: _tune_want = -60.0; return      # first the old one goes
	var w := _wave(n); if w == null: return
	_tune_n = n; _tune.stream = w; _tune_want = float(_db[n]) + LEAN - float(Measured.DB.get(n, -15.0)); _tune_db = -30.0 if n == "music_danger" else _tune_want; _tune.volume_db = _tune_db; _tune.pitch_scale = 1.0; _tune.play(); if log_ is Array: log_.append([_t, n, _tune_db])

func _process(dt: float) -> void:
	_t += dt; if _tune == null: return
	var play_: bool = _game != null and _game.state == "play"; if _ready_ != play_: _ready_ = play_; F_.budget = 60000 if _tell else 1400 if play_ else 2500
	if not _busy and not _todo.is_empty() and made.size() > 0: _work()
	var v := linear_to_db(maxf(loud, 0.0001)) + 1.9 if on else -80.0; AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Noise"), v); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Tune"), v)
	for i in range(_next.size() - 1, -1, -1): if float(_next[i][0]) <= _t: var x: Array = _next[i]; _next.remove_at(i); _play(x[1], x[2], x[3], x[4])
	for n: String in _loops.keys():
		var l: Dictionary = _loops[n]; l.db = move_toward(l.db, l.want, dt * (14.0 if l.db > -45.0 else 60.0)); l.p.volume_db = l.db
		if l.db < -44.0 and l.want < -44.0: l.p.stop(); _spare.append(l.p); _loops.erase(n)
	if _tune_n != "":
		_tune_db = move_toward(_tune_db, _tune_want, dt * (22.0 if _tune_want > _tune_db else 14.0)); _tune.volume_db = _tune_db - 24.0 * hush
		if _mind < 30.0: _tune.pitch_scale = 1.0 - 0.035 * (1.0 - _mind / 30.0) * (1.0 + sin(_t * 0.9))      # the squeezebox is not quite himself either
		if not _tune.playing or _tune_db < -50.0 and _tune_want < -50.0: _tune.stop(); _tune_n = ""
