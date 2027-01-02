extends "res://sound/sound.gd"
## The ears of THE LOW SKY on top of Dead Party's: people murmur when they speak (no words; story/people.json voice says how), what the story makes sound (world.heard: heart knock bell crash choir, or any name of MIX), feet and doors of others, and for each place its air and its calm piece.
const Story := preload("res://rpg/story.gd")
## place -> {feet, door, bed [loop, dB], now [[sound, from s, to s, dB, how far]..], score, over dB of the draught}
const HOME := {
	"graveyard": {"feet": "step_earth", "door": "door_wood", "bed": [["wind", 3.0]], "now": [["gust", 9, 24, 0.0, 5.0], ["crow", 16, 44, 0.0, 12.0], ["timber", 24, 60, -2.0, 6.0], ["dog", 50, 120, -3.0, 9.0]], "score": "score_grave"},
	"town": {"feet": "step_stone", "door": "door_wood", "bed": [["wind", -4.0]], "now": [["shutter", 14, 40, -2.0, 6.0], ["dog", 22, 70, 0.0, 9.0], ["rope", 12, 34, -4.0, 5.0], ["cough", 30, 80, -4.0, 8.0], ["hammer_far", 40, 100, -2.0, 9.0], ["gust", 20, 60, -4.0, 5.0]], "score": "score_town"},
	"nave": {"feet": "step_stone", "door": "door", "bed": [["draught", 3.0]], "now": [["stir", 7, 20, 0.0, 6.0], ["timber", 14, 40, 0.0, 7.0], ["drip", 4, 12, -2.0, 4.0], ["chain", 18, 50, -4.0, 5.0], ["cough", 45, 120, -3.0, 8.0]], "score": "score_nave"}}
const NOWHERE := {"door": "door", "bed": [["draught", 0.0]], "now": [["drip", 4, 10, -2.0, 1.6], ["far", 24, 60, 0.0, 1.6], ["chain", 16, 40, -2.0, 1.6]], "score": ""}
const REST := 70.0                                               # s without the piece between two times of it
var _says := []                                                  # what is still to come: [when, name, place or null, dB, more]
var _air := {}
var _walk := {}                                                  # person -> m since his last step
var _tune := 8.0                                                 # s until the piece begins, below 0: it plays that long
var _at_place := ""

func _ties() -> Array: return super() + ([["spoke", _spoke], ["barked", _barked], ["heard", _heard]] if play.has_signal("spoke") else [])
func home() -> Dictionary: return HOME.get(play.here, NOWHERE) if play and play.get("here") != null else NOWHERE
func leave() -> void: super(); _says = []; _walk.clear(); _at_place = ""
func _sort() -> void:
	super(); if play == null or play.get("here") == null: return
	var h := home(); var l: Array = h.bed.map(func(x: Array) -> String: return x[0]) + [_feet(), "mur_man", "mur_woman", "mur_old", h.door, "latch", "drone"] + ([h.score] if h.score != "" else []) + ["heart"] + h.now.map(func(x: Array) -> String: return x[0]) + ["knock"]      # first the air of the place: silence is what one hears at once
	if play.here == "nave": l.append_array(["chain_run", "crash", "splash", "agnes"])
	want(l, true); want(["step_earth", "door_wood", "wind", "gust", "crow", "timber", "rope", "cough", "dog", "shutter", "hammer_far", "stir", "score_town", "score_nave", "agnes", "choir", "crash", "splash", "chain_run"])
func _feet() -> String: return home().get("feet", super()) if play else super()
func _entered() -> void:
	super(); if play.get("here") == null or play.here == _at_place: return
	_at_place = play.here; _tune = minf(_tune, 6.0) if _tune > 0.0 else 4.0; _air.clear(); _walk.clear(); 
	for x: Array in home().now: _air[x[0]] = rng.randf_range(x[1] * 0.4, x[2])

# ------------------------------------------------------------------ voices
func _spoke(who: String, line: String) -> void: _murmur(who, line, 0.0)
func _barked(who: String, line: String, _at: Vector3) -> void: _murmur(who, line, -3.0)
func _murmur(who: String, line: String, db: float) -> void:        # as many syllables as the line has, the tune of the sentence over them: down at a stop, up at a question
	_says = _says.filter(func(x: Array) -> bool: return not str(x[1]).begins_with("mur_")); var p: Node = play.people.get(who) if play.get("people") else null; if who in ["none", "you", ""] or p == null: return
	var v: Dictionary = Story.person(who).get("voice", {}); var pitch := float(v.get("pitch", 1.0)); var pace := float(v.get("pace", 1.0)); var woman: bool = Story.person(who).get("body", "man") == "woman"
	var n := "mur_woman" if woman else "mur_old" if float(v.get("grain", 0.0)) >= 0.5 else "mur_man"; var t := _t + 0.06; var most := 22; var up := 1.06; if woman: pitch = lerpf(pitch, 1.0, 0.2)
	for part: String in line.replace("?", "?|").replace(".", ".|").replace("!", "!|").replace(",", ",|").split("|", false):
		var k := 0; var was := false
		for c: String in part.to_lower():
			var is_: bool = c in "aeiouy"; k += int(is_ and not was); was = is_
		k = maxi(1, k) if part.strip_edges().length() > 1 else 0
		for i in k:
			most -= 1; if most < 0: return
			var f := float(i) / maxf(1.0, k - 1.0); var tune := lerpf(up, 0.90, f) if not part.ends_with("?") else lerpf(0.98, 1.16, f * f); var loud := db + (0.0 if not part.ends_with("!") else 2.5) - 3.0 * f + rng.randf_range(-2.0, 0.6)
			_says.append([t, n, p, loud, {"rate": pitch * tune * rng.randf_range(0.97, 1.03), "gap": 0.0, "dry": true}]); t += (0.172 + 0.05 * f) / pace * rng.randf_range(0.8, 1.2)
		t += (0.12 if part.ends_with(",") else 0.32) / pace; up = lerpf(up, 1.02, 0.4)
func _heard(what: String) -> void:
	match what:
		"heart": for i in 14: var t := _t + 0.3 + i * 0.49; _says.append([t, "heart", null, 2.0 - 0.9 * maxf(0.0, i - 6.0), {"rate": 1.12, "gap": 0.0}])      # too quick for him
		"knock": for i in 3: _says.append([_t + 0.05 + i * 0.95, "knock", play.me.p - Vector3.UP * 1.2, 0.0, {"gap": 0.0}])
		"bell": _says.append([_t, "agnes", null, 0.0, {}])
		_: say(what if MIX.has(what) else "far")
func _said() -> void:
	for x: Array in _says.duplicate():
		if x[0] > _t: continue
		_says.erase(x); if x[2] is Object and not is_instance_valid(x[2]): continue
		say(x[1], x[2].face() if x[2] is Node else x[2], x[3], x[4])

# ------------------------------------------------------------------ others, doors, the hero on his knee
func _feel(kind: String, k: float) -> void:
	match kind:
		"door":
			var at: Variant = null; if play.get("_ajar"): at = _door_at(play._ajar.keys()[-1])
			if k > 0.7: say(home().door, at if at != null else _door_at(play.door))
			elif k > 0.45: say("latch", at); say(home().door, at, -3.0)
			else: say("latch", at, -4.0)
		"kneel": say("cloth", null, 2.0); say("land", null, -9.0); _far_note(-7); _says.append([_t + 1.7, "cloth", null, 0.0, {}])
		"level": _heard("choir")
		"swap": say("cloth", null, 0.0); say("catch", null, -5.0)
		"drink": say("slime_lunge", null, -12.0, {"rate": 1.7})
		_: super(kind, k)
func _process(dt: float) -> void:
	super(dt); if play == null or _hidden or still or not is_instance_valid(play) or play.get("people") == null: return
	_said()
	for w: String in play.people:
		var p: Node = play.people[w]; if not p.visible or p.v < 0.25: continue
		_walk[w] = _walk.get(w, 0.0) + p.v * dt; if _walk[w] > 0.42 + 0.24 * p.v: _walk[w] = 0.0; if p.p.distance_to(play.me.p) < 13.0: say(_feet(), p.p, -5.0, {"gap": 0.09, "rate": 0.92 if p.body and p.alive and p.body._size > 1.0 else 1.05})

# ------------------------------------------------------------------ the air of the place, and its piece
func _place(dt: float) -> void:
	if play.get("here") == null: super(dt); return
	var ear := _ear(); _look_t -= dt; var quiet_: bool = _mode in ["fight", "king"]
	if _look_t <= 0.0:
		_look_t = 0.2; var bd := 9.0; _torch = Vector3.INF
		for t: Dictionary in play.room.get("torches", []): var q := Vector3(t.x, t.y, t.z); var d := q.distance_to(ear); if d < bd: bd = d; _torch = q; _small = false
	if _torch != Vector3.INF: _loop("torch", "torch", _torch, 0.0)
	var h := home(); for b: Array in h.bed: _loop("bed_" + b[0], b[0], ear, float(b[1]) - (8.0 if quiet_ else 0.0))
	for x: Array in h.now:
		_air[x[0]] = _air.get(x[0], x[2]) - dt; if _air[x[0]] > 0.0: continue
		_air[x[0]] = rng.randf_range(x[1], x[2]); if quiet_ or play.talk != null: continue
		var a := rng.randf() * TAU; say(x[0], ear + Vector3(cos(a), 0.1, sin(a)) * x[4] * rng.randf_range(0.6, 1.0), x[3] + 3.0 * log(maxf(1.0, x[4] / 2.0)), {"rate": rng.randf_range(0.88, 1.1)})
func _calm(dt: float) -> Array:                                     # the drone lies low; the piece comes, stays for one round and goes for a while
	var n: String = home().score; if n == "" or not made.has(n): return [["drone", 0.0]]
	_tune -= dt; if _tune < -made[n][0].get_length(): _tune = REST * rng.randf_range(0.7, 1.3)
	var down := -5.0 if play.get("talk") != null or not _says.is_empty() else 0.0; return [["drone", -5.0], [n, down]] if _tune < 0.0 else [["drone", 0.0]]
func _stems(mode: String) -> Array: return ["score_grave"] if play == null else ["drone", home().score] if mode == "calm" and home().score != "" and _tune < 0.0 else super(mode)
func _front(_l: Array) -> Array: want(["wind", "score_grave"], true); return [["score_grave", 2.0]]
