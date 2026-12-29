extends Node
## Everything one hears. main.gd: `sound = Sound.new(); add_child(sound)` as early as it can (it makes its sounds meanwhile), then `sound.setup(play, look)` when a run begins.
##   setup(play, look)     listens to play's signals and reads play, asks nothing else of anybody       leave()   the run is over, back to the menu
##   effects(x) music(x)   loudness 0..1 of the two buses "Effects" and "Music"
##   ready() -> 0..1       how much of what this run needs has been made
## Nothing here is loaded: sound/score.gd makes it, a few ms a frame, what is needed next first. In the browser it plays as "samples" (the project's default there): the page mixes them itself, so a slow frame never cracks.
## About 20 voices: 7 with a place, 5 without, 2 for the hall, 3 loops, 3 or 4 for the score. The page has no limiter, so MIX below is the whole mix: how loud each one is at arm's length, in dB as the ear weighs it (sound/measured.gd knows how loud it was made).
const Score := preload("res://sound/voices.gd")
const Measured := preload("res://sound/measured.gd")
## name: [dB at 2 m, the hall's answer ("" none), dB of that answer against it]
const MIX := {
	"step_stone": [-27, "", 0], "step_water": [-27, "", 0], "step_wood": [-26, "", 0], "scuff": [-31, "", 0], "land": [-26, "thud", -8], "cloth": [-28, "", 0], "swing": [-25, "", 0], "swing_big": [-22, "", 0], "swing_small": [-27, "", 0],
	"hit": [-15, "thud", -15], "hit_big": [-12, "thud", -12], "clang": [-16, "steel", -11], "block": [-15, "steel", -13], "bash": [-14, "thud", -11], "crack": [-19, "thud", -14], "wet": [-19, "", 0], "whirl": [-25, "", 0], "catch": [-23, "", 0], "hurt": [-15, "", 0], "fall": [-17, "thud", -10], "skull": [-24, "", 0], "bite": [-21, "", 0], "grow": [-18, "thud", -10],
	"bow": [-20, "", 0], "bow_big": [-16, "thud", -16], "creak": [-30, "", 0], "strain": [-26, "", 0], "stuck": [-23, "thud", -14], "trap": [-20, "steel", -12], "rain": [-20, "thud", -14], "bolt": [-20, "thud", -14], "fire": [-18, "boom", -14], "boom": [-11, "boom", -8], "burn": [-25, "", 0], "frost": [-16, "steel", -14], "shatter": [-16, "steel", -12], "spark": [-22, "", 0], "censer": [-24, "steel", -16], "bell": [-20, "", 0], "circle": [-22, "", 0], "light": [-16, "steel", -12], "slam": [-12, "boom", -9],
	"coin": [-25, "", 0], "paper": [-27, "", 0], "urn": [-19, "thud", -12], "lid": [-20, "thud", -12], "door": [-17, "boom", -10], "door_shut": [-15, "boom", -8], "bars": [-16, "steel", -9], "spikes": [-20, "steel", -14], "torch": [-34, "", 0], "drip": [-35, "", 0], "far": [-32, "", 0], "draught": [-44, "", 0], "chain": [-33, "steel", -8], "toll": [-20, "", 0],
	"hound_pant": [-31, "", 0], "hound_growl": [-22, "voice", -14], "hound_snap": [-15, "voice", -12], "hound_yelp": [-20, "voice", -10], "claw": [-29, "", 0],
	"slime_drag": [-30, "", 0], "slime_heave": [-23, "voice", -14], "slime_lunge": [-19, "", 0], "slime_burst": [-18, "thud", -14],
	"bats_shriek": [-24, "voice", -9], "wing": [-31, "", 0], "bats_stir": [-34, "", 0], "imp_gasp": [-22, "", 0], "imp_wheeze": [-24, "voice", -14], "sack": [-25, "", 0],
	"watcher_hum": [-28, "", 0], "watcher_loose": [-17, "voice", -10], "watcher_out": [-17, "steel", -10], "boulder_curl": [-21, "thud", -14], "boulder_roll": [-17, "", 0], "tread": [-22, "thud", -12], "boulder_crash": [-12, "boom", -9],
	"clerk_scrape": [-24, "", 0], "clerk_breath": [-29, "", 0], "clerk_lift": [-21, "voice", -13], "clerk_stamp": [-11, "boom", -8], "hollow_groan": [-25, "voice", -11], "hollow_draw": [-24, "", 0], "rattle": [-30, "", 0], "hollow_die": [-20, "voice", -11],
	"it_breath": [-25, "voice", -12], "it_roar": [-11, "voice", -5], "it_jaws": [-13, "thud", -9], "it_suck": [-17, "", 0], "it_heave": [-19, "voice", -10], "it_retch": [-15, "voice", -10], "robe": [-28, "", 0], "root": [-22, "thud", -14],
	"tail_steel": [-18, "", 0], "tail_thud": [-18, "", 0], "tail_boom": [-18, "", 0], "tail_voice": [-18, "", 0],
	"drone": [-36, "", 0], "tone": [-29, "", 0], "fight_pulse": [-25, "", 0], "fight_drums": [-24, "", 0], "fight_dread": [-27, "", 0], "king_voice": [-26, "", 0], "king_drums": [-26, "", 0], "king_fury": [-27, "", 0], "mourn": [-23, "", 0], "won": [-21, "", 0], "sting": [-21, "", 0], "last": [-24, "", 0],
	"mur_man": [-29, "", 0], "mur_woman": [-30, "", 0], "mur_old": [-29, "", 0], "cough": [-30, "", 0], "heart": [-20, "", 0], "knock": [-17, "", 0], "agnes": [-14, "", 0], "crash": [-13, "boom", -8], "splash": [-18, "", 0], "chain_run": [-18, "steel", -9], "choir": [-19, "", 0],
	"step_earth": [-28, "", 0], "door_wood": [-21, "", 0], "latch": [-24, "", 0], "wind": [-37, "", 0], "gust": [-35, "", 0], "crow": [-35, "", 0], "timber": [-35, "", 0], "rope": [-35, "", 0], "dog": [-37, "", 0], "shutter": [-35, "", 0], "hammer_far": [-36, "", 0], "stir": [-33, "", 0],
	"score_grave": [-29, "", 0], "score_town": [-31, "", 0], "score_nave": [-30, "", 0]}
## What a kind does: comes (it rises out of the floor), idle [sound, s between], stride [sound, metres, speed], sees (the moment it notices), wind {move or "": [sound, speed]}, blow {..: sounds}, hurt, dies, flesh (what a blade meets)
const KINDS := {
	"slime": {"comes": "slime_drag", "idle": ["slime_drag", 4.5, 0.8], "stride": ["slime_drag", 1.5, 1.0], "sees": "slime_heave", "wind": {"": ["slime_heave", 1.0]}, "blow": {"": ["slime_lunge"]}, "dies": ["slime_burst"], "flesh": "wet"},
	"slimelet": {"comes": "slime_drag", "idle": ["slime_drag", 6.0, 1.4], "stride": ["slime_drag", 1.3, 1.5], "sees": "", "wind": {"": ["slime_heave", 1.55]}, "blow": {"": ["slime_lunge"]}, "dies": ["slime_burst"], "flesh": "wet", "pitch": 1.45},
	"bats": {"comes": "wing", "idle": ["bats_stir", 5.0, 1.0], "sees": "bats_shriek", "wind": {"": ["bats_shriek", 1.0]}, "blow": {"": ["wing", "swing_small"]}, "dies": ["crack", "bats_shriek"], "flesh": "crack"},
	"imp": {"comes": "sack", "idle": ["sack", 4.0, 0.9], "stride": ["step_stone", 0.95, 1.2], "sees": "imp_gasp", "wind": {"": ["imp_gasp", 1.0]}, "blow": {"": ["swing_small", "cloth"]}, "hurt": "imp_gasp", "dies": ["fall", "sack"], "flesh": "hit"},
	"hound": {"comes": "claw", "idle": ["hound_pant", 2.6, 0.8], "stride": ["claw", 0.62, 1.0], "sees": "hound_growl", "wind": {"snap": ["hound_growl", 1.4], "": ["hound_growl", 1.0]}, "blow": {"": ["hound_snap"]}, "hurt": "hound_yelp", "dies": ["hound_yelp", "fall"], "flesh": "hit"},
	"watcher": {"comes": "chain", "idle": ["chain", 5.0, 1.2], "sees": "chain", "wind": {"sweep": ["chain", 0.7], "": ["chain", 1.15]}, "blow": {"": ["watcher_loose"]}, "dies": ["watcher_out", "fall"], "flesh": "clang"},
	"boulder": {"comes": "boulder_curl", "idle": ["far", 14.0, 1.0], "stride": ["tread", 1.15, 1.0], "sees": "boulder_curl", "wind": {"drop": ["boulder_curl", 0.72], "": ["boulder_curl", 1.0]}, "blow": {"drop": ["boulder_crash"], "": []}, "dies": ["boulder_crash"], "flesh": "clang"},
	"clerk": {"comes": "clerk_breath", "idle": ["clerk_breath", 4.4, 1.0], "stride": ["tread", 1.25, 0.95], "sees": "clerk_lift", "wind": {"forms": ["clerk_lift", 1.25], "next": ["clerk_lift", 0.8], "": ["clerk_lift", 1.0]}, "blow": {"stamp": ["clerk_stamp"], "forms": [], "next": ["toll"], "": ["clerk_stamp"]}, "dies": ["clerk_lift", "clerk_stamp"], "flesh": "hit"},
	"hollow": {"comes": "rattle", "idle": ["hollow_groan", 9.0, 0.9], "stride": ["step_stone", 0.85, 0.85], "sees": "hollow_groan", "wind": {"": ["hollow_draw", 1.0]}, "blow": {"": ["swing"]}, "hurt": "hollow_groan", "dies": ["hollow_die"], "flesh": "hit"},
	"it": {"comes": "it_heave", "idle": ["it_breath", 4.6, 1.0], "stride": ["tread", 1.5, 0.78], "sees": "it_roar", "wind": {"swallow": ["it_suck", 1.0], "": ["it_heave", 1.0]}, "blow": {"bite": ["it_jaws"], "stomp": ["slam"], "spit": ["it_retch"], "swallow": ["it_roar"], "leap": ["swing_big", "robe"], "": ["it_jaws"]}, "dies": ["it_roar"], "flesh": "wet"},
	"grave": {"comes": "root", "idle": ["root", 5.0, 1.0], "wind": {"": ["root", 0.9]}, "blow": {"": ["wet"]}, "dies": ["root", "wet"], "flesh": "stuck"}}
const NOBODY := {"wind": {}, "blow": {}}                       # a kind nobody has given a voice yet: silent, not somebody else's
## What the King's picture says of itself (king.gd, crown.gd, dead.gd: signal heard(what, where)): [sound, dB, speed, s between]
const PICTURES := {"step": [["tread", 1.0, 0.78, 0.2], ["robe", 0.0, 1.0, 0.5]], "robe": [["robe", 6.0, 0.85, 0.12]], "slam": [["boulder_crash", 0.0, 0.8, 0.5]], "crown": [["clang", 2.0, 0.62, 0.12], ["tail_steel", 0.0, 0.8, 0.6]], "ring": [["clang", -11.0, 1.7, 0.1]]}
## What a hero's deed sounds like, his own and a friend's
const DEEDS := {"swing": ["swing"], "swing2": ["swing"], "heavy": ["swing_big"], "poke": ["swing_small"], "shieldup": ["catch"], "bash": ["bash"], "throw": ["whirl"], "catch": ["catch"], "leap": ["swing_big", "cloth"], "slam": ["land"],
	"arrow": ["bow"], "pierce": ["bow_big"], "knife": ["swing_small"], "trap": ["catch"], "volley": ["bow_big"], "bolt": ["bolt"], "ring": ["frost"], "fireball": ["fire"], "blink": ["cloth"], "censer": ["censer"], "bead": ["bolt"], "circle": ["circle"], "light": ["light"], "dodge": ["cloth"], "bite": ["bite"], "grow": ["grow"], "switch": []}
const OPENED := {"watcher": "watcher_out", "it": "it_heave", "clerk": "clerk_lift", "boulder": "clang"}       # stunned, or thrown off its feet
const WEIGHT := {"bats": 0.35, "slimelet": 0.35, "clerk": 3.0, "it": 4.0, "hound": 1.4, "boulder": 1.6}       # how much a kind counts for the danger the score follows, else 1
const FLASHES := {"slam": "slam", "burst": "boom", "block": "block", "shatter": "shatter", "spark": "spark", "nova": "frost"}
const ALWAYS := ["step_stone", "swing", "hit", "hurt", "crack", "cloth", "tail_thud", "drone", "torch", "clang", "tail_steel", "land", "sting", "bars", "fight_pulse", "fight_drums", "wet", "hit_big", "block", "draught", "last", "paper", "coin", "door", "tail_boom", "door_shut", "tone", "drip", "tail_voice", "urn", "fall", "boom", "far", "chain", "stuck", "lid", "fight_dread", "grow", "skull", "bite", "mourn", "toll", "burn", "scuff"]
const OF_CLASS := {"knight": ["swing_big", "bash", "catch", "whirl", "slam", "swing_small", "bell"], "ranger": ["bow", "bow_big", "strain", "creak", "swing_small", "trap", "rain", "catch"], "mage": ["bolt", "fire", "frost", "shatter", "spark"], "cleric": ["censer", "bolt", "circle", "light", "bell"]}
const FEET := ["step_stone", "step_water", "step_wood"]          # by floor: crypt, cistern, archive
const LEAN := -3.5                                               # dB, everything: room for the moment when all of it happens at once
const PLACED := 7
const PLAIN := 5
const TAILS := 2
const LOOPS := 3

var play: Node
var look: Node
var forge := Score.new()
var made := {}                                                  # name -> [AudioStreamWAV ..]
var log_: Variant = null                                        # tools: an Array that gets every voice as it starts
var still := false                                              # main.hold(): the game stands still, only the score goes on
var hurry := false                                              # everything at once, for tools
var lost := 0                                                    # voices that had to go or never came, for tools
var danger := 0.0                                               # 0..1, what the score follows
var _todo: Array = []
var _asked := {}
var _busy := false
var _awake := true
var _hidden := false
var _t := 0.0
var _placed: Array[AudioStreamPlayer2D] = []
var _plain: Array[AudioStreamPlayer] = []
var _tail: Array[AudioStreamPlayer] = []
var _on := {}                                                   # player -> [name, dB, when it ends, place or null]
var _last := {}                                                 # name -> [when, variant]
var _tails := {}
var _loops := {}                                                # who -> {p: AudioStreamPlayer2D, name, db, want, at, rate}
var _free_loops: Array[AudioStreamPlayer2D] = []
var _music := {}                                                # name -> AudioStreamPlayer, dB now and wanted in _fade
var _fade := {}
var _once: AudioStreamPlayer
var _duck := 0.0                                                # dB the score steps back after a heavy blow
var _since := 0.0                                               # when the loops that play now began
var _mode := ""
var _phase := ""
var _mourned := -99.0
var _quiet := 0.0                                               # s of silence still owed after a fight
var _phrase := []
var _phrase_t := 6.0
var _seen := {}                                                 # monster id -> what was true of it a frame ago
var _shots := []
var _zones := {}
var _broken := {}
var _friends := {}
var _hit := {}                                                  # the last number: {p, how}
var _next := {"drip": 3.0, "far": 14.0, "chain": 9.0}
var _drawn := 0.0                                              # how far my string was a moment ago
var _drawn_t := 0.0
var _strain := 0.0
var _string: AudioStreamPlayer
var _away := false
var _was_skull := false
var _torch := Vector3.INF
var _small := false
var _look_t := 0.0
var _up := {}
var _king := -1
var _heavy := 0.0                                               # what stands against us, see WEIGHT
var _cb: JavaScriptObject
var _doc: JavaScriptObject
var rng := RandomNumberGenerator.new()

func _init() -> void:
	name = "Sound"; process_priority = 10; rng.randomize(); forge.budget = 4000
	for b in ["Effects", "Music"]:
		if AudioServer.get_bus_index(b) < 0: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
func _ready() -> void:
	var ear := AudioListener2D.new(); add_child(ear); ear.make_current()
	for i in PLACED: _placed.append(_placed_one())
	_string = _plain_one("Effects")
	for i in LOOPS: _free_loops.append(_placed_one())
	for i in PLAIN: _plain.append(_plain_one("Effects"))
	for i in TAILS: _tail.append(_plain_one("Effects"))
	_once = _plain_one("Music")
	if OS.has_feature("web"):
		_awake = false; _doc = JavaScriptBridge.get_interface("document")
		if _doc: _cb = JavaScriptBridge.create_callback(func(_a: Array) -> void: _hush(bool(_doc.hidden))); _doc.addEventListener("visibilitychange", _cb)
	want(ALWAYS)
func _placed_one() -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new(); p.bus = "Effects"; p.max_distance = 1000000.0; p.attenuation = 0.001; p.panning_strength = 1.6; add_child(p); return p
func _plain_one(bus: String) -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.bus = bus; add_child(p); return p

func effects(x: float) -> void: _bus("Effects", x)
func music(x: float) -> void: _bus("Music", x)
func _bus(b: String, x: float) -> void: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), linear_to_db(clampf(x, 0.0001, 1.0)))

func _hush(yes: bool) -> void:                                   # the page is out of sight: nothing goes on without it
	_hidden = yes
	for b in ["Effects", "Music"]: AudioServer.set_bus_mute(AudioServer.get_bus_index(b), yes)
	for p in _music.values(): p.stream_paused = yes
	for l in _loops.values(): l.p.stream_paused = yes
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED: _hush(true)
	elif what == NOTIFICATION_APPLICATION_RESUMED: _hush(false)
func _input(e: InputEvent) -> void:                              # a browser lets nothing sound before the first touch; what was asked before would all come at once
	if not _awake and ((e is InputEventScreenTouch or e is InputEventMouseButton or e is InputEventKey) and e.is_pressed()): _awake = true
func _exit_tree() -> void:
	if _doc and _cb: _doc.removeEventListener("visibilitychange", _cb)

func setup(play_: Node, look_: Node) -> void:
	leave(); play = play_; look = look_
	for x: Array in _ties(): if not play.is_connected(x[0], x[1]): play.connect(x[0], x[1])
	_sort()
	if not play.room.is_empty(): _entered()
func _ties() -> Array: return [["feel", _feel], ["number", _number], ["news", _news], ["entered", _entered], ["got", _got]] + ([["threat", _threat]] if play.has_signal("threat") else [])
func _got(_id: String, _from: String) -> void: _sort()
func leave() -> void:
	if is_instance_valid(play): for x: Array in _ties(): if play.is_connected(x[0], x[1]): play.disconnect(x[0], x[1])
	play = null; _seen.clear(); _shots = []; _zones.clear(); _friends.clear(); _mode = ""; _phase = ""; _was_skull = false
	for w in _loops.keys(): _drop_loop(w)
	for n in _music: _fade[n][1] = -80.0

# ------------------------------------------------------------------ making
func want(l: Array, first := false) -> void:
	var o := []
	for n: String in l: if n != "" and not _asked.has(n) and forge.ALL.has(n): _asked[n] = true; o.append([n, 0])
	if first: _todo = o + _todo
	else: _todo.append_array(o)
func _sort() -> void:                                            # what this hero and these rooms need comes before everything else
	if play == null: return
	var l: Array = ["door", "door_shut", "bars", "sting", "fight_pulse", "fight_drums"]
	var kinds := {}; for o: Dictionary in [play.spec] + (play.offers if play.offers is Array else []): _kinds_of(o, kinds)
	for k: String in kinds: l.append_array(_all_of(k))
	if kinds.has("it"): l.append_array(["king_voice", "king_drums", "king_fury", "won"]); l.append_array(_all_of("grave"))
	l = [_feet()] + ALWAYS.slice(0, 13) + OF_CLASS.get(_hand(), []) + l; var o := []
	for n: String in l:
		if not forge.ALL.has(n) or o.has([n, 0]): continue
		if _asked.has(n):
			if _todo.has([n, 0]): _todo.erase([n, 0]); o.append([n, 0])
		else: _asked[n] = true; o.append([n, 0])
	_todo = o + _todo; want(ALWAYS)
func _kinds_of(o: Dictionary, k: Dictionary) -> void:
	for w: Dictionary in o.get("waves", []): for m: String in w: k[m.split(":")[0]] = true; if m.begins_with("slime"): k["slimelet"] = true
	for m: String in o.get("ambush", {}): k[m.split(":")[0]] = true
static func _all_of(kind: String) -> Array:
	var d: Dictionary = KINDS.get(kind, {}); var o := []
	for x: String in ["wind", "blow"]: for m: String in d.get(x, {}): var v: Array = d[x][m]; o.append_array(v.slice(0, 1) if x == "wind" else v)
	for x: String in ["dies"]: o.append_array(d.get(x, []))
	for x: String in ["comes", "sees", "hurt", "flesh"]: o.append(d.get(x, ""))
	for x: String in ["idle", "stride"]: if d.has(x): o.append(d[x][0])
	o.append_array({"watcher": ["watcher_hum", "watcher_out"], "boulder": ["boulder_roll", "boulder_crash"], "clerk": ["clerk_scrape", "slam"], "hollow": ["rattle"], "imp": ["imp_wheeze", "coin"], "it": ["slam", "robe", "boulder_crash"]}.get(kind, [])); return o
func ready() -> float: return 1.0 - float(_todo.size()) / maxf(1.0, _asked.size())
func _work() -> void:                                            # one after the other; the first of its kind for all, then the others of its kind
	_busy = true
	while not _todo.is_empty():
		var x: Array = _todo.pop_front(); var w: AudioStreamWAV = await forge.make(x[0], x[1])
		if AudioServer.has_method("register_stream_as_sample") and OS.has_feature("web"): AudioServer.register_stream_as_sample(w)
		if not made.has(x[0]): made[x[0]] = []
		made[x[0]].append(w)
		if x[1] + 1 < forge.ALL[x[0]]: _todo.append([x[0], x[1] + 1])
		forge.start(); await forge.rest(); forge.stop()
	_busy = false

# ------------------------------------------------------------------ playing
func _ear() -> Vector3: return play.me.eye() if play and play.get("gaze") != null else look.cam.global_position if look and look.cam and look.cam.is_inside_tree() else play.me.p + Vector3.UP * 1.5
func _loud(n: String) -> float: return minf(MIX[n][0] + LEAN - Measured.DB.get(n, -12.0), 0.0)
func _room(db: float) -> float:                                  # nobody limits the sum in a browser: a sound that would burst it comes in lower. Two loud ones rarely peak together, so squares are added
	var sum := 0.1 if _mode in ["fight", "king"] else 0.0            # the score takes some of it
	for p: Node in _on: if p.playing: var x: Array = _on[p]; var old: float = (_t - float(x[3])) / maxf(0.1, float(x[2]) - float(x[3])); sum += db_to_linear(2.0 * float(x[1])) * (1.0 - minf(old * 1.6, 0.95))
	for l: Dictionary in _loops.values(): sum += db_to_linear(2.0 * (float(l.db) - 6.0))
	var left := sqrt(maxf(0.45 - sum, 0.02)); return minf(db, linear_to_db(left))
func _wave(n: String) -> AudioStreamWAV:
	if not MIX.has(n): return null
	if not made.has(n): want([n], true); return null
	var l: Array = made[n]; var i := 0
	if l.size() > 1: i = rng.randi() % l.size(); if _last.has(n) and i == _last[n][1]: i = (i + 1) % l.size()
	_last[n] = [_t, i]; return l[i]
func _how_far(at: Vector3) -> Array:                             # [dB, side -1..1, metres] of a place
	var d := at - _ear(); var far := d.length(); var yaw: float = play.me.yaw; var side := 0.0
	if far > 0.01: side = d.normalized().dot(Vector3(cos(yaw), 0, -sin(yaw))) * clampf(far / 1.5, 0.0, 1.0)
	var db := -8.5 * log(maxf(1.0, far / 2.0)) - (2.0 if d.dot(Vector3(-sin(yaw), 0, -cos(yaw))) < 0.0 and far > 1.5 else 0.0)
	if far > 3.0 and play.solid and not play.solid.sees(_ear(), at + Vector3.UP * 0.6): db -= 7.0
	return [db, side, far]
func _pan(p: AudioStreamPlayer2D, side: float) -> void: p.position = Vector2(side * p.get_viewport_rect().size.x * 0.5, 0.0)

## at: a place, or null = here. more: rate, gap s, end s (the sound ends then), dry
func say(n: String, at: Variant = null, db := 0.0, o := {}) -> void:
	if not _awake or _hidden: return
	var was: float = _last.get(n, [-9.0, 0])[0]
	if _t - was < float(o.get("gap", 0.045)): return
	var f := _how_far(at) if at is Vector3 else [0.0, 0.0, 0.0]; db += f[0] + rng.randf_range(-1.5, 0.8)
	if db + float(MIX.get(n, [-20])[0]) < -52.0: return
	var w := _wave(n)
	if w == null: return
	var rate: float = o.get("rate", 1.0) * rng.randf_range(0.955, 1.045); var from := 0.0
	if o.has("end"): rate = clampf(w.get_length() / maxf(o.end, 0.1), 0.85, 1.25) * float(o.get("rate", 1.0)); from = maxf(0.0, w.get_length() - o.end * rate)
	var out := _room(minf(_loud(n) + db, 0.0)); var ends := _t + (w.get_length() - from) / rate; var p: Node
	if at is Vector3 and f[2] > 0.8:
		out -= 1.3 * maxf(0.0, _placed.reduce(func(a: float, q: AudioStreamPlayer2D) -> float: return a + float(q.playing), 0.0) - 2.0)      # in a crowd nobody shouts
		p = _voice(_placed, out); if p == null: return
		_pan(p, f[1])
	else: p = _voice(_plain, out); if p == null: return
	p.stream = w; p.volume_db = out + (6.0 - 3.5 * absf(f[1]) if p is AudioStreamPlayer2D else 0.0); p.pitch_scale = rate; p.play(from); _on[p] = [n, out, ends, _t]       # the middle of a placed one is 6 dB softer than its side
	if float(MIX[n][0]) + db > -19.0: _duck = maxf(_duck, minf(5.0, float(MIX[n][0]) + db + 21.0))
	if log_ is Array: log_.append([_t, n, out])
	var tail: String = MIX[n][1]
	if tail != "" and not o.has("dry") and _t - float(_tails.get(tail, -9.0)) > 0.16: _tails[tail] = _t; _answer("tail_" + tail, float(MIX[n][0]) + db * 0.55 + float(MIX[n][2]))
func _answer(n: String, db: float) -> void:                      # the hall: from everywhere, and it hardly gets weaker with distance
	var w := _wave(n); if w == null or db < -46.0: return
	var out := _room(minf(db + LEAN - float(Measured.DB.get(n, -12.0)), 0.0)); var p: Node = _voice(_tail, out); if p == null: return
	p.stream = w; p.volume_db = out; p.pitch_scale = rng.randf_range(0.9, 1.1); p.play(); _on[p] = [n, out, _t + w.get_length(), _t]
func _voice(l: Array, db: float) -> Node:                        # a free one, else the one nobody will miss
	var worst: Node = null; var wd := INF
	for p: Node in l:
		if not p.playing: return p
		var x: Array = _on.get(p, ["", -60.0, 0.0, 0.0]); var left := clampf((float(x[2]) - _t) / 0.7, 0.0, 1.0); var d := float(x[1]) - 14.0 * (1.0 - left)
		if d < wd: wd = d; worst = p
	lost += 1; if log_ is Array: log_.append([_t, "!" + str(_on.get(worst, ["?"])[0]) if wd < db + 2.0 else "?", db])
	return worst if wd < db + 2.0 else null

func _loop(who: Variant, n: String, at: Vector3, db: float, rate := 1.0) -> void:       # goes on as long as it is asked for each frame
	if not _awake or _hidden: return
	if not _loops.has(who):
		if _free_loops.is_empty() or db < -30.0: return
		var w := _wave(n); if w == null: return
		var p: AudioStreamPlayer2D = _free_loops.pop_back(); p.stream = w; p.volume_db = -60.0; p.play(rng.randf() * w.get_length() * 0.9); _loops[who] = {"p": p, "name": n, "db": -60.0}
	var l: Dictionary = _loops[who]; var f := _how_far(at); l.want = _loud(l.name) + db + f[0] + 6.0; l.p.pitch_scale = clampf(rate, 0.3, 3.0); _pan(l.p, f[1]); l.asked = _t
func _drop_loop(who: Variant) -> void: var l: Dictionary = _loops[who]; l.p.stop(); _free_loops.append(l.p); _loops.erase(who)

# ------------------------------------------------------------------ what the game says
func _hand() -> String: return str(play.me.arts.stance) if play.me and play.me.arts and play.me.arts.get("stance") else play.cls      # what he holds, not what he was buried as
func _feet() -> String: return FEET[int(play.spec.get("floor", 0)) % 3] if play else FEET[0]
func _feel(kind: String, k: float) -> void:
	var me: Node = play.me
	match kind:
		"step": say(_feet(), null, lerpf(-5.0, 0.0, clampf(k, 0.0, 1.0)), {"gap": 0.12}); if rng.randf() < 0.18: say("rattle" if _hand() == "knight" else "scuff", null, -8.0, {"gap": 0.7})
		"swing": _deed(str(me.deed_kind), null)
		"dodge": say("cloth"); say("scuff", null, 3.0)
		"miss": say("swing_small", null, 3.0, {"rate": 0.8})
		"land": say("land", null, lerpf(-9.0, 0.0, k)); say(_feet(), null, 2.0)
		"hurt": say("hurt", null, clampf(lerpf(-5.0, 1.5, k), -6.0, 2.0)); if k > 0.55: say("crack", null, -5.0)
		"block": say("block", null, 0.0 if k > 0.8 else -5.0, {"gap": 0.09})
		"notch": say("clang", null, -13.0 + 5.0 * k, {"rate": 0.9 + 0.55 * k, "gap": 0.05})          # one more is lit: higher every time
		"full": say("catch", null, -7.0, {"rate": 1.6, "gap": 0.2})          # the string is at the cheek, and holds
		"unnotch": say("clang", null, -9.0 - 3.0 * k, {"rate": 0.42 + 0.22 * k, "gap": 0.05})      # one goes out: lower every time
		"hit": _strike(k)
		"kill": say("crack", _hit.get("p"), -2.0, {"rate": 0.8})
		"death": say("fall"); say("skull", null, 0.0, {"gap": 0.0})
		"grow": say("grow")
		"drop": say("cloth", null, -9.0, {"gap": 0.1}); say("coin", null, -10.0 + k, {"rate": 0.75 + 0.1 * k, "gap": 0.1}); if k > 2.5: say("bell", null, -9.0 if k < 3.5 else 0.0, {"rate": 1.5 if k < 3.5 else 0.75}); if k > 3.5: say("toll", null, -3.0, {"rate": 1.2})      # what falls: the rarer the brighter, and a bell for the best two
		"found": if k > 1.5: say("tone", null, -10.0 + 2.0 * k, {"rate": 0.8 + 0.15 * k, "gap": 0.3})
		"wear": say("cloth", null, 1.0); say("catch", null, -5.0 + k, {"rate": 0.85}); if k > 3.5: say("bell", null, -4.0, {"rate": 1.25})
		"poor": say("clang", null, -14.0, {"rate": 0.6, "gap": 0.2})
		"bite": say("bite")
		"wake": _alarm()
		"clear": _over_now()
		"door": say("door" if k > 0.8 else "door_shut", _door_at(play.door))
		"smash", "boom": _things()
		"wave": say("toll")
		"card": say("paper", null, linear_to_db(clampf(k, 0.1, 1.0)))
		"gold": say("coin", null, linear_to_db(clampf(k, 0.1, 1.0)))
func _number(at: Vector3, _n: int, how: String) -> void: _hit = {"p": at, "how": how, "t": _t}
func _strike(k: float) -> void:                                  # what of mine met what of theirs
	var at: Variant = _hit.get("p"); var how: String = _hit.get("how", ""); var cls: String = _hand(); var flesh := "hit"; var best := 3.0; var db := lerpf(-7.0, 0.0, clampf(k * 1.3, 0.0, 1.0))
	for m: Node in play.monsters.values():
		var d: float = m.middle().distance_to(at) if at is Vector3 else 9.0
		if d < best: best = d; flesh = KINDS.get(m.kind, {}).get("flesh", "hit")
	if at is Vector3 and cls in ["knight", "cleric"] and at.distance_to(_ear()) < 6.0: at = null                  # my own arm: it sounds where I stand, however thick he is
	if how == "block": say("clang", at, db); say("hit", at, db - 7.0); return
	match cls:
		"ranger": say("stuck", at, db + 3.0); say("wet" if flesh == "wet" else "crack", at, db - 5.0)
		"mage": say("burn" if k < 0.35 else "hit", at, db); say("wet" if flesh == "wet" else "crack", at, db - 5.0, {"gap": 0.1})
		_:
			if how == "crit" or k > 0.95: say("hit_big", at, db); say("crack", at, db - 3.0, {"gap": 0.1})
			else: say("hit", at, db)
			if flesh == "clang": say("clang", at, db - 4.0)
			elif flesh != "hit": say(flesh, at, db - 2.0, {"gap": 0.09})
func _threat(at: Vector3, _side: float, secs: float) -> void:   # a blow begins behind me: cloth and grit there, close, before it falls
	var d := at - _ear(); var near := _ear() + d.normalized() * minf(d.length(), 2.2); say("whirl", near, 5.0, {"end": minf(secs, 0.5) + 0.05, "gap": 0.25, "rate": 0.8}); say("scuff", near, 9.0, {"gap": 0.25})
func _deed(n: String, at: Variant) -> void:
	var off := 0.0 if at == null else -3.0
	if n.begins_with("bash"):                                        # one hears how many notches were in it
		var k := n.substr(4).to_int(); say("bash", at, off - 7.0 + 1.8 * k, {"gap": 0.04, "rate": 1.16 - 0.07 * k})
		if k > 1: say("clang", at, off - 8.0 + 1.5 * k, {"rate": 1.05 - 0.08 * k})
		if k > 2: say("slam", at, off - 7.0 + 2.0 * k, {"rate": 1.1 - 0.05 * k})
		if k > 4: say("boom", at, off - 2.0, {"rate": 0.8}); say("bell", at, off - 4.0, {"rate": 0.5})
		return
	if n == "parry": say("bell", at, off + 5.0, {"rate": 1.5, "gap": 0.05}); say("clang", at, off + 3.0, {"rate": 1.35, "gap": 0.03}); say("block", at, off, {"rate": 1.2, "gap": 0.03}); return
	if n == "aside": say("clang", at, off, {"rate": 0.6, "gap": 0.05}); say("whirl", at, off, {"rate": 0.8}); return
	for s: String in DEEDS.get(n, []): say(s, at, 0.0 if at == null else -3.0, {"gap": 0.04})
func _alarm() -> void:
	var king := false; for m: Node in play.monsters.values(): king = king or m.kind == "it"
	say("bars", _door_at(0)); _play_once("sting", 1 if king else 0)
func _over_now() -> void: _play_once("last"); _quiet = 6.0; _mode = "silence"
func _door_at(i: int) -> Variant:
	for d: Dictionary in play.room.get("doors", []): if d.id == i: return Vector3(d.x, d.y + 1.2, d.z)
	return null
func _hums() -> void:                                            # the nearest good thing on the floor hums: one, and quietly
	var best: Node3D = null; var far := 8.0
	for n: Node3D in get_tree().get_nodes_in_group("drops"):
		var d: float = n.global_position.distance_to(play.me.p) - n.rare; if n.rare > 1 and d < far: far = d; best = n
	if best: _loop("drop", "watcher_hum", best.global_position + Vector3.UP, -9.0 + 1.5 * best.rare, 1.35 + 0.18 * best.rare)
func _things() -> void:                                          # which thing was it? The game keeps a list of what is broken
	for id: int in play._broken:
		if _broken.has(id): continue
		_broken[id] = true; var t: Dictionary = play.room.things[id]; var at := Vector3(t.x, t.y + 0.4, t.z)
		say("boom" if t.kind == "keg" else "urn", at, 0.0, {"gap": 0.03})
		if t.kind == "keg": say("urn", at, -4.0, {"rate": 0.7})
func _entered() -> void:
	_seen.clear(); _shots = []; _zones.clear(); _broken.clear(); _friends.clear(); _hit = {}; _sort()
	for i: int in play._broken: _broken[i] = true
	if play.path.is_empty(): _quiet = 1.0
func _news(kind: String, a: Array) -> void:
	match kind:
		"dead":
			var s: Dictionary = _seen.get(a[0] if a.size() > 0 else -1, {})
			if s.is_empty(): return
			if a.size() > 3 and a[3] == true: say("imp_wheeze", s.p, 4.0); say("sack", s.p); return
			var d: Dictionary = KINDS.get(s.kind, {}); for n: String in d.get("dies", ["fall"]): say(n, s.p, 0.0, {"rate": d.get("pitch", 1.0), "gap": 0.07})
		"fx":
			if a.size() >= 3 and a[1] is Vector3 and FLASHES.has(a[0]): say(FLASHES[a[0]], a[1], -3.0)
		"chest": say("lid")
		"fell": say("fall", null, -8.0)

# ------------------------------------------------------------------ every frame
func _process(dt: float) -> void:
	_t += dt
	if not is_instance_valid(play): play = null
	if _hidden: return
	forge.budget = 0 if hurry else 9000 if play == null else 2500 if play.phase == "fight" else clampi(int(dt * 80000.0), 3500, 12000)       # in the menu nobody minds
	if not _busy and not _todo.is_empty(): _work()
	if play and not still and is_instance_valid(play) and play.room and play.me:
		_beasts(dt); _flying(); _on_the_floor(); _friends_do(); _mine(); _place(dt); _hums()
	for w: Variant in _loops.keys():
		var l: Dictionary = _loops[w]; var goal: float = l.want if l.get("asked", -1.0) >= _t - 0.05 else -70.0; l.db = move_toward(l.db, goal, dt * (90.0 if goal > l.db else 60.0)); l.p.volume_db = l.db
		if goal <= -70.0 and l.db < -58.0: _drop_loop(w)
	_score(dt)

func _beasts(dt: float) -> void:
	_heavy = 0.0; _king = -1
	for id: int in play.monsters:
		var m: Node = play.monsters[id]; var at: Vector3 = m.middle(); var d: Dictionary = KINDS.get(m.kind, NOBODY); var st: String = m.state; var what: String = m.blow.get("what", "") if m.blow else ""; var pitch: float = d.get("pitch", 1.0) * (0.88 if m.rule != "" else 1.0)
		if not _seen.has(id): _seen[id] = {"p": at, "kind": m.kind, "state": st, "hp": m.hp, "aware": m.aware(), "walk": rng.randf(), "idle": rng.randf_range(0.5, 4.0), "cry": 0.0, "foot": 0}; _listen(m); if st == "rise": say(d.get("comes", ""), at, 0.0, {"gap": 0.1})
		var s: Dictionary = _seen[id]; var went: float = Vector2(at.x - s.p.x, at.z - s.p.z).length(); s.p = at; s.cry -= dt
		if m.hp <= 0.0: continue
		if m.kind == "it": _king = id
		if m.aware(): _heavy += float(WEIGHT.get(m.kind, 1.0)) * (1.7 if m.rule != "" else 1.0)
		if m.aware() and not s.aware and not (m.kind == "it" and st == "rise" and m.t < 0.74 * m.rise_time()): s.aware = true; s.cry = 1.0; if d.get("sees", "") != "": say(d.sees, at, 0.0, {"rate": pitch, "gap": 0.35})
		if st != s.state:
			if st == "wind" and what != "":
				var left := maxf(0.15, m.blow.wind - m.t); var w: Array = d.wind.get(what, d.wind.get("", []))
				if what == "call": say("toll", at, 2.0, {"rate": 1.3})
				elif w: say(w[0], at, 1.5, {"rate": w[1] * (0.93 if m.rule != "" else 1.0), "end": left, "gap": 0.1}); s.cry = 1.2
			elif st == "rise": say(d.get("comes", ""), at, 0.0, {"rate": 0.8 if m.kind == "it" else 1.0, "gap": 0.3})
			elif s.state == "strike" or st in ["stun", "open"]:
				if m.kind == "it" and what == "leap" or m.kind == "boulder" and st == "open": say("boulder_crash", at)
				elif st in ["stun", "open"]: say(OPENED.get(m.kind, d.get("hurt", "crack")), at, 0.0, {"rate": pitch, "gap": 0.15})
			s.state = st
		if m.blow and m.blow.done and s.get("blow") != m.blow.at:
			s.blow = m.blow.at; for n: String in d.blow.get(what, d.blow.get("", [])): say(n, at, 0.0, {"rate": 0.8 if m.kind == "it" and n == "slam" else pitch, "gap": 0.05})
			if what == "forms": for q: Variant in m.blow.get("x", []).slice(0, 3): say("slam", _spot(q, at), -2.0, {"gap": 0.0})
		if m.hp < s.hp - 0.5:
			if _t - float(_hit.get("t", -9.0)) > 0.25: say(d.get("flesh", "hit"), at, -4.0, {"gap": 0.1})                     # somebody else's
			if d.get("hurt", "") != "" and s.cry <= 0.0 and m.hp > 0.0 and rng.randf() < clampf((s.hp - m.hp) / m.most * 4.0, 0.15, 0.8): s.cry = 1.6; say(d.hurt, at, -2.0, {"rate": pitch, "gap": 0.2})
		s.hp = m.hp
		# feet, wings, plates
		if d.has("stride") and not s.get("speaks", false) and went < 1.0 and not st in ["wind"]:
			s.walk += went / float(d.stride[1])
			if s.walk >= 1.0:
				s.walk = fmod(s.walk, 1.0); s.foot += 1; say(d.stride[0], at, 0.0 if st != "pace" else -4.0, {"rate": d.stride[2], "gap": 0.07})
				if m.kind == "hollow" and s.foot % 3 == 0: say("rattle", at, 0.0, {"gap": 0.6})
				elif m.kind == "it": say("robe", at, 0.0, {"gap": 0.5})
				elif m.kind == "clerk" and s.foot % 2 == 0: say("chain", at, 4.0, {"rate": 0.8})
				elif m.kind == "imp" and st == "flee": say("sack", at, 0.0, {"gap": 0.3})
		if m.kind == "bats" and m.aware():
			s.walk += dt / 0.27
			if s.walk >= 1.0: s.walk = 0.0; say("wing", at, 0.0, {"gap": 0.13})
		match m.kind:
			"clerk": var v := went / maxf(dt, 0.001); s.drag = lerpf(s.get("drag", 0.0), v, minf(1.0, dt * 7.0)); if s.drag > 0.3: _loop(id, "clerk_scrape", at - Vector3.UP * 0.8, lerpf(-9.0, 0.0, clampf(s.drag / 2.4, 0.0, 1.0)), 0.85 + 0.12 * s.drag)
			"boulder": if st == "strike" and what == "roll": _loop(id, "boulder_roll", at, 0.0, 1.05)
			"watcher":
				if m.aware():
					var k: float = clampf(m.t / m.blow.wind, 0.0, 1.0) if st == "wind" and m.blow else 0.0; _loop(id, "watcher_hum", at, lerpf(-7.0, 7.0, k), 1.0 + 0.95 * k * k)
		# habits
		if not m.aware() or m.kind in ["it", "clerk", "hound"]:
			s.idle -= dt
			if s.idle <= 0.0 and d.has("idle") and st != "wind" and st != "strike": s.idle = float(d.idle[1]) * rng.randf_range(0.8, 1.3); say(d.idle[0], at, 0.0 if m.aware() else 3.0, {"rate": d.idle[2] * pitch, "gap": 0.5})
	for id: int in _seen.keys():                                      # remembered a little longer than they live: the news of a death comes without a place
		if play.monsters.has(id): continue
		if not _seen[id].has("gone"): _seen[id].gone = _t
		elif _t - float(_seen[id].gone) > 2.0: _seen.erase(id)

func _listen(m: Node) -> void:                                   # a picture that tells when its foot comes down, when the robe falls, when the crown rings: also after its death
	var v: Variant = m.get("visual"); if v == null or not is_instance_valid(v): return
	for x: Variant in [v, v.get("crown")]: if x is Node and x.has_signal("heard") and not x.is_connected("heard", _pictured): x.connect("heard", _pictured)
	if v.has_method("say"): _seen[m.id].speaks = true
func _pictured(what: String, where: Vector3) -> void:
	if play == null or not is_instance_valid(play) or play.me == null or still: return
	for x: Array in PICTURES.get(what, []): say(x[0], where, x[1], {"rate": x[2], "gap": x[3]})
static func _spot(q: Variant, or_: Vector3) -> Vector3:          # places in a blow come as vectors or as lists
	if q is Vector3: return q
	return Vector3(float(q[0]), float(q[1]) if q.size() > 2 else or_.y, float(q[-1])) if q is Array and q.size() > 1 and q[0] is float else or_

func _flying() -> void:                                          # shots that end, and those that pass one's ear
	var now := []; if play.shots: now = play.shots.list
	for s: Dictionary in _shots:
		if not s.get("gone", false): continue
		match s.kind:
			"fireball": say("boom", s.p, -2.0)
			"arrow", "pierce", "knife": if s.t < s.life and _t - float(_hit.get("t", -9.0)) > 0.03: say("stuck", s.p, -3.0)
			"orb": say("burn", s.p, 5.0)
			"shield": say("clang", s.p, -4.0)
			"eye", "bone": say("burn" if s.kind == "eye" else "crack", s.p, 0.0)
	for s: Dictionary in now:
		if s.get("foe", false) and not s.has("heard") and s.p.distance_to(_ear()) < 2.4: s.heard = true; say("swing_small", s.p, 6.0, {"rate": 0.75})
	_shots = now.duplicate()
func _on_the_floor() -> void:
	if play.zones == null: return
	var l: Dictionary = play.zones.list
	for id: String in l:
		var z: Dictionary = l[id]
		if not _zones.has(id):
			_zones[id] = 0.0
			match z.kind:
				"volley": say("rain", z.p)
				"snare": say("trap", z.p, 3.0)
				"trap": say("catch", z.p, 2.0)
				"frost": say("frost", z.p, -6.0)
				"circle": if z.get("by", "") != play.link.me: say("circle", z.p, -2.0)
				"decoy", "smoke": say("cloth", z.p, 0.0)
		if z.kind == "fire" and _t - float(_zones[id]) > 0.45: _zones[id] = _t; say("burn", z.p, 0.0, {"rate": rng.randf_range(0.75, 1.0), "gap": 0.2})
	for id: String in _zones.keys(): if not l.has(id): _zones.erase(id)
func _friends_do() -> void:                                      # a friend's deed, his feet, his fall
	for id: String in play.others:
		var o: Node = play.others[id]
		if o.where != play.step(): _friends.erase(id); continue
		if not _friends.has(id): _friends[id] = {"deed": o._deed, "p": o.p, "walk": 0.0, "mode": o.mode}
		var f: Dictionary = _friends[id]; var went: float = f.p.distance_to(o.p); f.p = o.p
		if o._deed != f.deed:
			f.deed = o._deed; var a: Array = play.link.around(id); if a.size() > 1: var s: Variant = play.Pack.at(play.Pack.list(play.Pack.at(a[1], 0)), 3); if s is Array and s.size() > 9: _deed(str(s[9]), o.p + Vector3.UP * 1.2); if s[9] == "hurt": say("hurt", o.p + Vector3.UP, -6.0)
		if o.mode != f.mode: f.mode = o.mode; if o.mode < 2: say("fall" if o.mode == 1 else "bell", o.p)
		if o.mode == 0 and went < 1.0:
			f.walk += went / 1.65; if f.walk >= 1.0: f.walk = 0.0; say(_feet(), o.p, 1.0, {"gap": 0.05})
func _strains(k: float, dt: float) -> void:                       # the wood sounds for as long as the string moves back, and is as far in its sound as the string is; held still it is silent
	var on := k > _drawn and k > 0.12 and k < 1.0 and dt > 0.0
	if _string.playing:
		_string.volume_db = move_toward(_string.volume_db, _strain + lerpf(-9.0, 0.0, k) if on else -80.0, dt * (400.0 if on else 700.0))
		if _string.volume_db < -60.0: _string.stop()
	elif on and _awake and not _hidden:
		var w := _wave("strain"); if w == null: return
		_strain = _room(_loud("strain")); _string.stream = w; _string.volume_db = _strain - 12.0; _string.pitch_scale = clampf(w.get_length() * (k - _drawn) / dt, 0.55, 2.0); _string.play(w.get_length() * k * 0.95)
		if log_ is Array: log_.append([_t, "strain", _strain])
func _mine() -> void:
	var a: Variant = play.me.arts
	if a == null: return
	var dr: Variant = a.get("drawn")
	if dr is float: _strains(dr, minf(_t - _drawn_t, 0.1)); _drawn = dr; _drawn_t = _t
	var aw: Variant = a.get("_away")
	if aw is bool:
		if _away and not aw: say("catch")
		_away = aw
	if play.me.skull and not _was_skull: _mourned = _t; _play_once("mourn")
	elif _was_skull and not play.me.skull: say("bell")
	_was_skull = play.me.skull

func _place(dt: float) -> void:                                  # torches near one, blades in the floor, water, stone and iron far away
	var ear := _ear(); _look_t -= dt
	if _look_t <= 0.0:
		_look_t = 0.2; var bd := 9.0; _torch = Vector3.INF
		for t: Dictionary in play.room.get("torches", []): var q := Vector3(t.x, t.y, t.z); var d := q.distance_to(ear); if d < bd: bd = d; _torch = q; _small = false
		for t: Dictionary in play.room.get("things", []):
			if t.kind == "candles": var q := Vector3(t.x, t.y + 0.3, t.z); var d := q.distance_to(ear) * 2.5; if d < bd: bd = d; _torch = q; _small = true
			elif t.kind == "spikes" and play.has_method("spike"): _blades(t, ear)
	if _torch != Vector3.INF: _loop("torch", "torch", _torch, -7.0 if _small else 0.0, 1.5 if _small else 1.0)
	_loop("draught", "draught", ear, -14.0 if _mode in ["fight", "king"] else -6.0)
	for n: String in _next:
		_next[n] -= dt
		if _next[n] > 0.0: continue
		var wet: bool = int(play.spec.get("floor", 0)) % 3 == 1; _next[n] = {"drip": rng.randf_range(1.2, 4.0) if wet else rng.randf_range(3.5, 10.0), "far": rng.randf_range(24.0, 60.0), "chain": rng.randf_range(16.0, 40.0)}[n]
		if _mode in ["fight", "king"] and n != "drip": continue
		var a := rng.randf() * TAU; var at := ear + Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(1.4, 1.9)      # its distance is in the sound already
		say(n, at, rng.randf_range(-6.0, 0.0), {"rate": rng.randf_range(0.8, 1.15)})
func _blades(t: Dictionary, ear: Vector3) -> void:
	var k: float = play.spike(t) if play.phase in ["calm", "fight"] else 0.0; var up: bool = k >= 1.0
	if up and not _up.get(t.id, false) and Vector2(t.x - ear.x, t.z - ear.z).length() < 9.0: say("spikes", Vector3(t.x, t.y, t.z), 0.0, {"gap": 0.12})
	_up[t.id] = up

# ------------------------------------------------------------------ the score
const STEMS := {"calm": ["drone"], "fight": ["fight_pulse", "fight_drums", "fight_dread"], "king": ["king_voice", "king_drums", "king_fury"]}
const PHRASES := [[0, -4], [-7, -5, -4], [1, 0], [0, 1, 0, -4], [-5, -4, -7], [3, 1, 0], [-7], [0, -5]]        # half tones from a'
func _score(dt: float) -> void:
	_duck = move_toward(_duck, 0.0, dt * 9.0); var was := _mode; var l := []; var ph: String = play.phase if play else ""
	if play and play.me:
		var x := _heavy; var king: Node = play.monsters.get(_king) if _king >= 0 else null
		x = clampf(x / 7.5, 0.0, 0.75) + 0.5 * clampf(1.0 - 1.6 * float(play.me.life) / maxf(1.0, play.me.most), 0.0, 1.0); danger = move_toward(danger, clampf(x, 0.0, 1.0), dt * 0.35)
		if ph == "fight": _mode = "king" if king and king.aware() or _mode == "king" else "fight"; _quiet = 2.0
		elif _quiet > 0.0 or ph in ["over", "won"]: _quiet -= dt; _mode = "silence"
		else: _mode = "calm"
		if ph != _phase:
			if ph == "won": _play_once("won")
			elif ph == "over" and _t - _mourned > 14.0: _mourned = _t; _play_once("mourn")
			_phase = ph
		var down := -9.0 if play.me.skull else 0.0
		match _mode:
			"calm": l = _calm(dt)
			"fight": l = [["fight_pulse", down], ["fight_drums", down + lerpf(-16.0, 0.0, smoothstep(0.12, 0.45, danger))], ["fight_dread", down + lerpf(-50.0, 0.0, smoothstep(0.5, 0.85, danger))]]
			"king": var part: float = king.hp / king.most if king else 0.5; l = [["king_voice", down], ["king_drums", down + (0.0 if part > 0.66 or part < 0.33 else -5.0)], ["king_fury", down + (0.0 if part < 0.33 else -60.0)]]
	if _mode != was and STEMS.has(_mode): _begin(_stems(_mode))
	if play == null: l = _front(l)
	for n: String in _music:
		var goal := -80.0
		for x: Array in l: if x[0] == n: goal = x[1]
		var f: Array = _fade[n]; f[1] = goal; var slow := 7.0 if n == "drone" else 26.0; f[0] = move_toward(f[0], goal, dt * (slow if goal > f[0] else 150.0 if _mode == "silence" else 30.0)); _music[n].volume_db = _loud(n) + f[0] - _duck
		if f[0] <= -60.0 and goal <= -60.0 and not _together(n): _music[n].stop()
	for x: Array in l: if x[1] > -45.0 and (not _music.has(x[0]) or not _music[x[0]].playing): _begin(_stems(_mode)); break
	if _mode == "calm" and _awake and l.size() < 2:
		_phrase_t -= dt
		if _phrase_t <= 0.0:
			if _phrase.is_empty(): _phrase = PHRASES[rng.randi() % PHRASES.size()].duplicate(); _phrase_t = rng.randf_range(9.0, 17.0)
			else: var n: int = _phrase.pop_front(); _far_note(n); _phrase_t = rng.randf_range(2.1, 3.0) if _phrase else rng.randf_range(9.0, 17.0)
func _calm(_dt: float) -> Array: return [["drone", 0.0]]          # sound/around.gd knows more
func _front(l: Array) -> Array: return l                           # what plays at the title
func _stems(mode: String) -> Array: return STEMS.get(mode, [])
func _together(n: String) -> bool: return _mode != "calm" and STEMS.get(_mode, []).has(n)      # loops of one piece run on silently, or they would lose each other
func _begin(l: Array) -> void:
	if not _awake or _hidden: return
	want(l, true)
	if l.slice(0, 2).any(func(n: String) -> bool: return not made.has(n)): return                 # the first two must start at the same moment
	if not l.any(func(n: String) -> bool: return _music.has(n) and _music[n].playing): _since = _t
	for n: String in l:
		if not made.has(n) or _music.has(n) and _music[n].playing: continue
		if not _music.has(n): _music[n] = _plain_one("Music"); _music[n].stream = made[n][0]; _fade[n] = [-60.0, -80.0]
		if log_ is Array: log_.append([_t, n, 0.0])
		_fade[n][0] = -40.0; _music[n].volume_db = -60.0; _music[n].play(fmod(_t - _since, made[n][0].get_length()))                  # who comes late joins where the others are
func _far_note(n: int) -> void:
	if not made.has("tone") or _once.playing: return
	var l: Array = made.tone; var low: bool = n < -3 and l.size() > 1; _once.stream = l[1] if low else l[0]; _once.pitch_scale = pow(2.0, (n + (7 if low else 0)) / 12.0); _once.volume_db = _loud("tone") + rng.randf_range(-5.0, 0.0); _once.play(); if log_ is Array: log_.append([_t, "tone", _once.volume_db])
	_once = _other_once()
var _onces: Array[AudioStreamPlayer] = []
func _other_once() -> AudioStreamPlayer:                         # two take turns, so that a note may ring into the next one
	if _onces.is_empty(): _onces = [_once, _plain_one("Music")]
	return _onces[1] if _once == _onces[0] else _onces[0]
func _play_once(n: String, v := 0) -> void:
	if not _awake or _hidden: return
	if not made.has(n): want([n], true); return
	_once.stop(); _once.stream = made[n][mini(v, made[n].size() - 1)]; _once.pitch_scale = 1.0; _once.volume_db = _room(_loud(n)); _once.play(); _on[_once] = [n, _once.volume_db, _t + _once.stream.get_length(), _t]; if log_ is Array: log_.append([_t, n, _once.volume_db])
	_once = _other_once()
