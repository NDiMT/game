extends RefCounted
## What the band plays, and when. All stems of a tune start in the same moment and run for ever; only their strengths change, on a bar line, so nothing ever stumbles and the tune is never cut.
##   setup(sound)   tick(dt, game)   duck(0..1) makes room for a bang   pitch of now (noises with a note follow it)   room dB it gives way at the moment
##   title, depot, shop, stranger: the waltz | map, junction: banjo | fight: tuba and banjo, and as soon as somebody comes snare, pan, trombone and the song | his lordship the boss: the tarantella, a stem more with each act
##   Against getting tired of it: every fight has its own key (and so its own pace), the song goes away again and again, the second verse comes at other times each run, a hot boiler makes them hurry, a cold one drags.
const Tunes := preload("res://sound/tunes.gd")
const SETS := {"home": ["home_low", "home_top"], "road": ["road_low", "road_banjo", "road_war", "road_a", "road_b"], "boss": ["boss_low", "boss_brass", "boss_mad"]}
const NEED := {"home": ["home_low", "home_top"], "road": ["road_low", "road_banjo", "road_war", "road_a"], "boss": ["boss_low", "boss_brass", "boss_mad"]}
const LOUD := {"home_low": 4.5, "home_top": 1.0, "road_low": 2.0, "road_banjo": 2.5, "road_war": 1.0, "road_a": -1.5, "road_b": -2.5, "boss_low": 2.0, "boss_brass": -1.0, "boss_mad": 0.0}      # as loud as a phone needs them, see tools/band.py
const BASE := -13.0
const KEYS := [0, 2, -1, 3, 1, -2, 4, 0, 2, 5]                   # half tones, journey by journey
const LEADS := ["a", "", "b", "a", "b", "", "a", "a", "", "b"]
var pitch := 1.0
var room := 0.0
var master := 1.0                                               # 0..1, for a slider some day
var tune := ""
var state := ""
var _sound: Node
var _decks: Array = [[], []]                                    # two sets of players: one plays, one fades
var _names: Array = [[], []]
var _vol: Array = [{}, {}]
var _deck := 0
var _pos := 0.0
var _loops := 0
var _want := {}
var _now := {}
var _key := 1.0
var _hurry := 1.0
var _hush := 0.0
var _fight := -1
var _wave := 0
var _seed := 0
var _part := 0
var _phase := ""
func setup(s: Node) -> void: _sound = s; for d: Array in _decks: for i in 5: d.append(s.one_player())
func duck(k: float) -> void: room = minf(room, -7.0 * k)
func hush(secs: float) -> void: _hush = maxf(_hush, secs)
func _bar() -> float: return float(Tunes.STEP[tune]) / 22050.0 * (6.0 if tune == "home" else 8.0)
func _start(t: String) -> void:                                  # the other deck begins, this one fades
	_deck = 1 - _deck; tune = t; _pos = 0.0; _loops = 0; _now = {}; _names[_deck] = []; _vol[_deck] = {}
	for p: AudioStreamPlayer in _decks[_deck]: p.stop()
	if t == "": return
	var on := []; for k: String in SETS[t]: if _sound.waves.has(k): on.append(k)
	AudioServer.lock()
	for i in on.size(): var p: AudioStreamPlayer = _decks[_deck][i]; p.stream = _sound.waves[on[i]]; p.volume_db = -60.0; p.pitch_scale = pitch * _sound.speed(on[i]); p.play()
	AudioServer.unlock(); _names[_deck] = on; for k: String in on: _vol[_deck][k] = 0.0
	if _sound._hear: for k: String in on: print("STEM %.3f %s start" % [_sound._t, k])
func _ready_(t: String) -> bool: return NEED[t].all(func(k: String) -> bool: return _sound.waves.has(k))
func _decide(g: Node) -> String:                                 # which tune; fills _want and _key
	var S: RefCounted = g.S; _want = {"home_low": 1.0, "home_top": 0.0 if _loops % 3 == 2 else 1.0}; _key = 1.0; state = "home"
	if g.state != "play" or S.phase == "home": return "home"
	var n: int = S.run[4] if S.run.size() > 4 else 0; var semi: float = KEYS[n % KEYS.size()]
	match str(S.phase):
		"stop":
			if S.speed < 4.0: _key = 1.06 if S.stands.any(func(s: Array) -> bool: return s[6] > 0) else 0.945; state = "stop"; return "home"
			_want = {"road_low": 0.7, "road_banjo": 0.8}; state = "map"; return "road"
		"over", "won": _want = {}; state = S.phase; return ""
		"fight":
			var boss: Object = null; var n2 := 0; for f: Object in g.foes.all: if not f.dead and f.kind != "signal": n2 += 1; if f.boss: boss = f
			_key = pow(2.0, semi / 12.0)
			if boss or (tune == "boss" and S.fight[1] > 3.0):
				if boss: _part = boss.part
				state = "boss"; _key = [1.0, 1.0, 1.0595][_part]; _want = {"boss_low": 1.0, "boss_brass": 0.0 if _loops % 4 == 3 and _part < 2 else 1.0, "boss_mad": 0.0 if _part == 0 and _loops % 2 == 0 else 0.85 if _part < 2 else 1.0}; return "boss"
			if n2 > 0 or _sound._t - _quiet < 1.5:
				if n2 > 0: _quiet = _sound._t
				state = "wave"; var lead: String = LEADS[(_loops + n * 3 + _seed) % LEADS.size()]; if _loops == 0 or _hull(S): lead = lead if lead else "a"
				_want = {"road_low": 1.0, "road_war": 1.0, "road_banjo": 0.55 if lead else 0.95, "road_a": 1.0 if lead == "a" else 0.0, "road_b": 1.0 if lead == "b" else 0.0}; return "road"
			state = "calm"; _want = {"road_low": 0.9, "road_banjo": 0.95}; return "road"
		"loot": _key = pow(2.0, semi / 12.0); state = "loot"; _want = {"road_low": 0.8, "road_banjo": 0.7, "road_b": 0.8}; return "road"
	_key = pow(2.0, KEYS[(n + 1) % KEYS.size()] / 12.0); state = "map"; _want = {"road_low": 0.4, "road_banjo": 1.0}; return "road"
var _quiet := -9.0
func _hull(S: RefCounted) -> bool: return S.hull < S.full * 0.3
func tick(dt: float, g: Node) -> void:
	var S: RefCounted = g.S; var was := state; var t := _decide(g); if S.run: _seed = int(S.run[0]) % 7
	if S.phase != _phase:
		_phase = S.phase
		match _phase:
			"won": _sound._put("won", -12.0, 1.0); _part = 0
			"over": _sound._queue.append([1.25, "lost", null, -13.0, 1.0]); _part = 0      # first the gulp and its burp
			"loot": hush(1.5)
			"fight": _wave = 0; _quiet = -9.0; _loops = 0; if tune == "road" and _ready_("road"): pitch = _key; _start("road")      # a new fight: from the top, in its own key
	if t != tune and (t == "" or _ready_(t)): pitch = _key; _start(t)
	if state != was and _sound._hear: print("BAND %.3f %s tune %s pitch %.3f" % [_sound._t, state, tune, pitch])
	if S.phase == "fight" and S.fight.size() > 2 and int(S.fight[2]) != _wave: _wave = int(S.fight[2]); if _wave > 0: _sound._put("wave", -17.0, pitch)
	room = minf(0.0, room + dt * (22.0 if room > -4.0 else 34.0)); _hush = maxf(0.0, _hush - dt)
	_hurry = move_toward(_hurry, (1.045 if S.heat() == "red" else 1.02 if S.heat() == "hot" else 0.965 if S.heat() == "cold" else 1.0) if S.phase == "fight" and g.state == "play" else 1.0, dt * 0.04); pitch = move_toward(pitch, _key * _hurry, dt * 0.25)
	if tune != "":
		var bar := _bar(); var before := int(_pos / bar); _pos += dt * pitch; var at := int(_pos / bar); var whole: float = Tunes.secs(tune)
		if _pos >= whole:
			_pos -= whole; _loops += 1; at = 0; before = -1
			if SETS[tune].any(func(k: String) -> bool: return _sound.waves.has(k) and not _names[_deck].has(k)): var l := _loops; var v: Dictionary = _vol[_deck]; _start(tune); _loops = l; for k: String in v: _vol[_deck][k] = v[k]
		if at != before or _now.is_empty(): for k: String in _want: if not k in ["road_a", "road_b", "home_top", "boss_brass"] or at % 4 == 0 or _now.is_empty(): _now[k] = _want[k]
		for k: String in _now: if not _want.has(k): _now[k] = 0.0
	for d in 2:
		for i in _names[d].size():
			var k: String = _names[d][i]; var to: float = _now.get(k, 0.0) if d == _deck else 0.0; var v: float = move_toward(_vol[d][k], to, dt * (9.0 if to > _vol[d][k] else 2.2)); _vol[d][k] = v
			var p: AudioStreamPlayer = _decks[d][i]; var db := maxf(-60.0, BASE + float(LOUD[k]) + linear_to_db(maxf(v, 0.001)) + room + (-9.0 if _hush > 0.0 else 0.0) + linear_to_db(maxf(master, 0.001)))
			if absf(p.volume_db - db) > 0.2: p.volume_db = db; _sound._tell(k, db, pitch)
			p.pitch_scale = pitch * _sound.speed(k)
		if d != _deck and _names[d] and _names[d].all(func(k: String) -> bool: return _vol[d][k] <= 0.0): _names[d] = []; for p: AudioStreamPlayer in _decks[d]: p.stop()
