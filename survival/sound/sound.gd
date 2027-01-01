extends Node
## STAND-IN of FRAME, for SOUND to fill. Noises are made here out of numbers, a slice at a time; no files. The calls stay.
##   setup(a)    play(name, where: Vector3 or null, loud := 1.0)   a noise of the world, or of the page (null)    unknown names are silent and printed once with info=1
##   bed(land, hour, weather, danger)   every second or so: what the country sounds like    ear(Vector3)    on / loud (0..1, setting)    make(usec) -> bool   makes noises for so long; true when all are made    unlock()  first touch
## NAMES the game plays: see below (append freely; people, creatures and mystery may ask for more)
const NAMES := ["pick", "chop", "mine", "dig", "hit", "fall", "take", "drop", "craft", "build", "no", "eat", "feed", "fire", "cook", "ready", "break", "hurt", "die", "wake", "step", "tap", "page", "knock", "knock_back", "bell", "howl", "bite", "dusk", "dark", "hand", "splash", "open", "close", "rot", "dawn", "swing", "catch", "guard", "learn", "under", "paper", "shout"]
const RATE := 22050
var on := true
var loud := 0.8
var info := false
var _ear := Vector3.ZERO
var _s := {}
var _todo: Array = NAMES.duplicate()
var _p: Array[AudioStreamPlayer] = []
var _i := 0
var _said := {}
var _wind: AudioStreamPlayer
func setup(a: Dictionary) -> void:
	info = a.has("info"); on = not a.has("mute"); if _p: return
	for i in 14: var p := AudioStreamPlayer.new(); p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM if not OS.has_feature("web") else AudioServer.PLAYBACK_TYPE_SAMPLE; add_child(p); _p.append(p)
func unlock() -> void: pass
func ear(p: Vector3) -> void: _ear = p
# [kind of noise, pitch Hz, falls to, seconds, how much hiss 0..1, knocks]
const HOW := {"swing": [520, 180, 0.14, 0.85, 1], "catch": [1300, 900, 0.22, 0.15, 1], "guard": [260, 140, 0.16, 0.5, 1], "learn": [520, 1040, 0.7, 0.05, 3], "under": [110, 45, 1.2, 0.5, 1], "paper": [1500, 900, 0.07, 0.95, 1], "shout": [300, 420, 0.5, 0.3, 1], "pick": [900, 400, 0.09, 1.0, 2], "chop": [190, 90, 0.16, 0.6, 1], "mine": [1500, 1200, 0.14, 0.35, 1], "dig": [160, 90, 0.16, 0.9, 1], "hit": [140, 60, 0.16, 0.7, 1], "fall": [90, 40, 0.9, 0.7, 3], "take": [520, 780, 0.08, 0.1, 1], "drop": [200, 120, 0.1, 0.5, 1], "craft": [420, 380, 0.08, 0.4, 3], "build": [240, 180, 0.12, 0.5, 2], "no": [180, 150, 0.12, 0.1, 2], "eat": [300, 200, 0.07, 0.9, 3], "feed": [120, 220, 0.4, 0.95, 1], "fire": [100, 90, 0.4, 1.0, 1], "cook": [500, 400, 0.4, 1.0, 1], "ready": [660, 990, 0.25, 0.0, 1], "break": [300, 90, 0.2, 0.8, 2], "hurt": [260, 150, 0.2, 0.3, 1], "die": [220, 60, 1.2, 0.2, 1], "wake": [330, 660, 0.8, 0.0, 1], "step": [130, 90, 0.05, 1.0, 1], "tap": [700, 650, 0.04, 0.1, 1], "page": [400, 500, 0.1, 0.7, 1], "knock": [170, 120, 0.1, 0.3, 1], "knock_back": [85, 60, 0.18, 0.2, 1], "bell": [110, 109, 2.4, 0.02, 1], "howl": [330, 250, 1.6, 0.05, 1], "bite": [400, 120, 0.12, 0.8, 2], "dusk": [196, 147, 1.6, 0.02, 1], "dark": [70, 45, 1.2, 0.1, 1], "hand": [48, 40, 1.6, 0.2, 1], "splash": [500, 200, 0.25, 1.0, 1], "open": [300, 420, 0.15, 0.4, 1], "close": [420, 260, 0.12, 0.4, 1], "rot": [150, 100, 0.2, 0.6, 1], "dawn": [392, 523, 1.4, 0.0, 1]}
func make(usec: int) -> bool:
	var t := Time.get_ticks_usec()
	while _todo and Time.get_ticks_usec() - t < usec: var k: String = _todo.pop_front(); _s[k] = _noise(HOW[k])
	return _todo.is_empty()
func _noise(h: Array) -> AudioStreamWAV:
	var n := int(RATE / 2 * float(h[2])); var b := PackedByteArray(); b.resize(n * 2); var ph := 0.0; var lp := 0.0; var s := 7
	for i in n:
		var f := float(i) / n; var k := fmod(f * float(h[4]), 1.0); ph += lerpf(h[0], h[1], f) * TAU / (RATE / 2); s = (s * 1103515245 + 12345) & 0x7fffffff; lp = lerpf(lp, float(s >> 8 & 0xffff) / 32768.0 - 1.0, 0.45); b.encode_s16(i * 2, int(clampf((sin(ph) + 0.35 * sin(ph * 2.01)) * (1.0 - h[3]) + lp * h[3] * 1.4, -1.0, 1.0) * exp(-k * 5.0) * minf(1.0, i / 30.0) * 15000.0))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = RATE / 2; w.data = b; return w
func play(k: String, where: Variant = null, strong := 1.0) -> void:
	if not _s.has(k): if info and not _said.has(k): _said[k] = true; print("NO SOUND ", k)
	if not on or not _s.has(k): return
	var v := strong * loud; if where is Vector3: v *= clampf(1.0 - _ear.distance_to(where) / 34.0, 0.0, 1.0)
	if v < 0.02: return
	_i = (_i + 1) % _p.size(); _p[_i].stream = _s[k]; _p[_i].volume_db = linear_to_db(v * 0.6); _p[_i].pitch_scale = randf_range(0.93, 1.07); _p[_i].play()
func bed(_land: String, _hour: float, _weather: Dictionary, _danger: float) -> void: pass
