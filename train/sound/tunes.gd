extends RefCounted
## The crooked band of the Dumpling: tuba, banjo, two trumpets that are nearly in tune, a trombone that slides, a clarinet, a squeezebox, and the crew on pans, washboard and floorboards. Own tunes.
##   prepare(forge)   the instruments, note by note, once       stem(forge, name) -> AudioStreamWAV, a loop that fits under its sisters to the sample       jingle the same, once through
## A tune is several stems of equal length which begin together and never stop; sound/band.gd opens and closes them. Every note is a finished little recording laid down by the engine, so a stem of 15 s costs about 40 ms.
##   Road (fights, map): road_low oom-pah | road_banjo | road_a the song | road_b its second verse | road_war snare, pan, trombone: only while somebody attacks
##   Home (depot, shops, strangers): home_low | home_top, a waltz for the evening          Boss: boss_low | boss_brass | boss_mad, a tarantella with a broom
const STEP := {"road": 5012, "home": 4410, "boss": 4354}              # samples (22050 a second) of an eighth: 132, 150 and 152 beats a minute
const LONG := {"road": 64, "home": 96, "boss": 64}                    # eighths of a tune: 8 bars, 16 bars of a waltz, 8 bars
const STEMS := ["home_low", "home_top", "road_low", "road_banjo", "road_war", "road_a", "road_b", "boss_low", "boss_brass", "boss_mad"]
const JINGLES := ["won", "lost", "loot", "wave"]
const ROAD := [["C", "C3", "G3"], ["A7", "A2", "E3"], ["D7", "D3", "A3"], ["G7", "G2", "D3"], ["C", "C3", "G3"], ["E7", "E3", "B2"], ["F", "F3", "F#3"], ["C", "G3", "C3"]]
const TONES := {"C": "G3 C4 E4 G4 C5", "A7": "G3 C#4 E4 A4 C#5", "D7": "F#3 C4 D4 A4 C5", "G7": "G3 B3 F4 G4 B4", "E7": "G#3 B3 D4 E4 B4", "F": "A3 C4 F4 A4 C5", "F#o": "A3 C4 F#4 A4 D#5", "Dm": "A3 D4 F4 A4 D5", "Gm": "G3 Bb3 D4 G4 Bb4", "Bb": "Bb3 D4 F4 Bb4 D5", "C7": "G3 Bb3 E4 G4 C5"}
## one word for each eighth: a note, "-" goes on, "." nothing, "/" in front: slides up to it, "!" behind: hard
const SONG_A := "C5! C5 . E5 G5! - E5 C5   C#5! E5 . G5 /A5! - - .   F#5! F#5 . A5 C6! - A5 F#5   F5! D5 . B4 G4! - - .   C5! C5 . E5 G5! - E5 C5   B4! D5 . E5 /G#5! - - .   A5! - F5 A5 C6! A5 F#5 D#5   E5! G5 . G5! C5! - . ."
const SONG_A2 := ". . . . . . . .   . . . . . . E3 G3   . . . . . . . .   . . . . . . /G3! F3   . . . . . . . .   . . . . . . /E3! G#3   . . . . . . . .   . . . . . /G3! - C3!"
const SONG_B := "/E5 - - D#5 E5 - C5 -   /A5 - - G5 E5 - C#5 -   D5 E5 F#5 A5 /C6! - - -   B5 - - A5 G5! - - .   /E5 - - D#5 E5 - C5 -   /B5 - - G#5 E5 - D5 -   C5 F5 A5 C6! A5 F#5 D#5! -   G5 - E5 D5 C5! - . ."
const WAR := ". . G3! . . G3 G3! .   . . G3! . . G3 A3! .   . . F#3! . . F#3 F#3! .   . . F3! . F3 . /B3! -   . . G3! . . G3 G3! .   . . G#3! . . G#3 B3! .   . . A3! . . A3 A3! .   G3! . G3! . /C4! - . ."
const HOME := [["F", "F3"], ["F", "C3"], ["Gm", "G3"], ["C7", "C3"], ["F", "F3"], ["Dm", "D3"], ["G7", "G2"], ["C7", "C3"], ["F", "F3"], ["A7", "A2"], ["Dm", "D3"], ["Bb", "Bb2"], ["F", "C3"], ["C7", "C3"], ["F", "F3"], ["C7", "C3"]]
const HOME_SONG := "C5 - F5 - A5 -   G5 - - F5 E5 F5   D5 - G5 - Bb5 -   A5 - - G5 - -   C5 - F5 - A5 -   /D6 - - C6 A5 -   B5 - A5 - G5 -   /E5 - - - . .   A5 - C6 - A5 -   G5 - - E5 C#5 -   F5 - A5 - F5 -   /D5 - - F5 - -   C5 - F5 - G5 -   A5 - G5 - E5 -   F5 - - - - -   . . C5 D5 E5 -"
const BOSS := [["Dm", "D3", "A2"], ["Dm", "D3", "F3"], ["A7", "C#3", "A2"], ["Dm", "D3", "A2"], ["Gm", "G3", "D3"], ["Dm", "F3", "D3"], ["E7", "Bb2", "E3"], ["Dm", "A2", "D3"]]
const BOSS_SONG := "D5! F5 A5 F5 D5! . A4 .   D5! E5 F5 G5 /A5! - . .   C#5! E5 G5 E5 C#5! . A4 .   E5! F5 G5 E5 F5! - D5 .   G5! Bb5 D6 Bb5 G5! . D5 .   A5! G#5 A5 F5 D5! - . .   Bb5! A5 G#5 G5 F5! E5 D#5 E5   D5! . D5! D5 /D5! - . ."
const BOSS_LOW := "D3! . . D3 . . A2 .   D3! . . D3 . . F3 .   C#3! . . C#3 . . A2 .   D3! . . D3 . . A2 .   G3! . . G3 . . D3 .   F3! . . F3 . . D3 .   Bb2! . . Bb2 . . E3 .   A2! . A2! A2 /D3! - . ."
var f: RefCounted
var notes := {}                                                 # instrument -> [[Hz it was recorded at, wave], ..]
var _rng := RandomNumberGenerator.new()
static func hz(n: String) -> float:
	var s: int = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[n[0]] + (1 if n.contains("#") else -1 if n.contains("b") else 0) + 12 * (int(n.right(1)) - 4); return 261.626 * pow(2.0, s / 12.0)
static func secs(tune: String) -> float: return (STEP[tune] * LONG[tune] + 0.5) / 22050.0
# ------------------------------------------------------------------ instruments
func prepare() -> void:
	var F := f; _rng.seed = 11
	var horn: AudioStreamWAV = F.turn([0.55, 1.0, 0.95, 0.8, 0.62, 0.46, 0.32, 0.22, 0.14, 0.08]); await F.rest(); var mild: AudioStreamWAV = F.turn([1.0, 0.7, 0.4, 0.2, 0.08]); var low: AudioStreamWAV = F.turn([0.5, 0.9, 1.0, 0.85, 0.62, 0.45, 0.3, 0.2, 0.12]); await F.rest(); var reed: AudioStreamWAV = F.turn([1.0, 0.06, 0.62, 0.08, 0.42, 0.06, 0.24, 0.05, 0.12]); await F.rest(); var box: AudioStreamWAV = F.turn([0.9, 0.7, 0.8, 0.5, 0.45, 0.3, 0.3, 0.16, 0.12])
	await F.rest(); notes = {"trumpet": [], "trombone": [], "tuba": [], "clarinet": [], "box": [], "banjo": []}
	for h: float in [466.16, 783.99]:                            # lips first, then the metal; two players, one a hair sharp
		await F.rest()
		for p: Array in [[1.0, 1.0, 0.0], [1.0055, 0.55, 0.011]]:
			_blow(h * p[0], p[2], 0.95, p[1], horn, mild, 0.035, 5.3)
		F.air(0.0, "high", 3200.0, 0.10, 0.002, 0.03); notes.trumpet.append([h, await F.bake(0.98, {"fast": 1})])
	for h: float in [196.0]: _blow(h, 0.0, 0.8, 1.0, low, mild, 0.03, 0.0); F.air(0.0, "mid", 1200.0, 0.10, 0.003, 0.04); notes.trombone.append([h, await F.bake(0.82, {"fast": 1})])
	_blow(130.81, 0.0, 0.62, 1.0, low, mild, 0.016, 0.0); F.sweep(0.0, 520.0, 260.0, 0.05, 0.5); F.air(0.0, "mid", 700.0, 0.16, 0.002, 0.04); notes.tuba.append([130.81, await F.bake(0.64, {"fast": 1, "half": 1})])
	for h: float in [587.33]: _blow(h, 0.0, 0.9, 1.0, reed, mild, 0.02, 5.8); F.air(0.0, "high", 2600.0, 0.05, 0.01, 0.1); notes.clarinet.append([h, await F.bake(0.92, {"fast": 1})])
	for h: float in [587.33]:                                     # a squeezebox: two reeds that beat against each other
		for d: float in [0.996, 1.0045]: F.lay(0.0, box, h * d * 256.0 / 22050.0, 0.5, {"env": [[0.0, 0.0], [0.05, 0.42], [0.25, 0.5], [1.1, 0.44], [1.3, 0.4]]})
		notes.box.append([h, await F.bake(1.3, {"fast": 1})])
	for h: float in [196.0, 329.63, 523.25]: notes.banjo.append([22050.0 / (int(22050.0 / h) + 0.5), await F.pluck(h, 0.5, 0.25, 0.988 if h < 500.0 else 0.984)]); await F.rest()
	# the kitchen
	F.sweep(0.0, 620.0, 190.0, 0.05, 0.9); F.sweep(0.0, 180.0, 62.0, 0.16, 1.0); F.air(0.0, "mid", 900.0, 0.35, 0.001, 0.03); notes.stomp = await F.bake(0.2, {"fast": 1, "half": 1})
	F.air(0.0, "high", 2500.0, 0.9, 0.001, 0.10); F.air(0.0, "mid", 1300.0, 0.5, 0.001, 0.05); F.sweep(0.0, 420.0, 240.0, 0.05, 0.5); notes.snare = await F.bake(0.14, {"fast": 1})
	for i in 5: F.air(i * 0.011, "high", 3400.0, 0.5 + 0.1 * i, 0.0008, 0.012)
	notes.scrape = await F.bake(0.08, {"fast": 1})
	F.air(0.0, "high", 4200.0, 0.7, 0.0006, 0.022); notes.tick = await F.bake(0.035, {"fast": 1})
	F.strike(0.0, 830.0, 0.13, 0.5); F.strike(0.0, 1270.0, 0.10, 0.45); F.strike(0.0, 2310.0, 0.06, 0.25); F.air(0.0, "high", 3000.0, 0.2, 0.0006, 0.01); notes.pan = await F.bake(0.18, {"fast": 1})
	F.air(0.0, "high", 4500.0, 0.8, 0.001, 0.9); for h: float in [1244.0, 1890.0, 2960.0, 3720.0]: F.strike(0.0, h, 0.7, 0.16)
	notes.lid = await F.bake(1.0, {"fast": 1})                    # a cymbal that used to cover the soup
	notes.boing = await F.throat(0.34, [[0.0, 74.0], [1.0, 73.0]], [[0.0, 0.0], [0.02, 1.0], [0.5, 0.45], [1.0, 0.0]], 0.02, [[[[0.0, 500.0], [0.3, 1700.0], [1.0, 700.0]], 90.0, 1.0], [[[0.0, 1400.0], [0.3, 2600.0], [1.0, 1700.0]], 130.0, 0.6], [420.0, 80.0, 0.5]], {"rough": 0.0, "drive": 2.5})
func _blow(h: float, t: float, long: float, g: float, bright: AudioStreamWAV, dull: AudioStreamWAV, lips: float, shake: float) -> void:
	var bend := [[0.0, 0.955], [lips, 1.006], [lips * 2.0, 1.0]]; if shake > 0.0: for i in 9: bend.append([0.32 + i * 0.5 / shake, 1.006 if i % 2 else 0.995])
	f.lay(t, dull, h * 256.0 / 22050.0, g, {"env": [[0.0, 0.0], [lips * 0.5, 0.6 * g], [0.12, 0.42 * g], [long, 0.34 * g]], "bend": bend}); f.lay(t, bright, h * 256.0 / 22050.0, g, {"env": [[0.0, 0.0], [lips, 0.62 * g], [lips * 2.5, 0.42 * g], [0.3, 0.46 * g], [long, 0.3 * g]], "bend": bend})
# ------------------------------------------------------------------ playing
func _note(t: float, who: String, h: float, g: float, hold: float, slide := 0.0) -> void:
	var l: Array = notes[who]; var z: Array = l[0]; for q: Array in l: if absf(log(q[0] / h)) < absf(log(z[0] / h)): z = q
	var rate: float = h / z[0] * (1.0 + _rng.randf_range(-0.0035, 0.0035)); t = maxf(0.0, t + _rng.randf_range(-0.004, 0.005))
	if hold <= 0.0: f.lay(t, z[1], rate, g); return
	var m := {"h": hold, "d": 0.10, "slow": 1}; if slide != 0.0: m.bend = [[0.0, 1.0 - slide], [0.03, 1.0 - slide], [0.12, 1.0]]
	f.lay(t, z[1], rate, g, m)
func _hit(t: float, what: String, g: float, rate := 1.0) -> void: f.lay(maxf(0.0, t + _rng.randf_range(-0.003, 0.004)), notes[what], rate * _rng.randf_range(0.985, 1.015), g * _rng.randf_range(0.88, 1.0))
func _sing(who: String, song: String, step: float, swing: float, g: float, short := 0.92, up := 1.0, from := 0) -> void:
	var w := song.split(" ", false); var i := 0
	while i < w.size():
		var n := w[i]; var j := i + 1
		while j < w.size() and w[j] == "-": j += 1
		if n not in [".", "-"]:
			var t := from * step + i * step + (swing * step if i % 2 else 0.0); var e := from * step + j * step + (swing * step if j % 2 else 0.0); var hard := n.ends_with("!"); var s := n.begins_with("/")
			_note(t, who, hz(n.trim_suffix("!").trim_prefix("/")) * up, g * (1.0 if hard else 0.78), maxf(0.05, (e - t) * short - 0.05), (0.16 if who == "trombone" else 0.07) if s else 0.0)
		i = j
		if i % 8 == 0: await f.rest()
func _strum(t: float, chord: String, g: float, up := 1.0) -> void: var l: PackedStringArray = TONES[chord].split(" "); for i in range(1, 5): _note(t + 0.007 * i, "banjo", hz(l[i]) * up, g, 0.0)
func stem(k: String) -> AudioStreamWAV:
	var tune := k.get_slice("_", 0); var s: float = STEP[tune] / 22050.0; var sw := 0.16; _rng.seed = hash(k)
	match k:
		"road_low":
			for b in 8:
				await f.rest(); var t := b * 8 * s; var c: Array = ROAD[b]; _note(t, "tuba", hz(c[1]), 0.50, s * 1.5); _note(t + 4 * s, "tuba", hz(c[2]), 0.44, s * 1.4)
				if b in [3, 7]: for i in 2: _note(t + (6 + i) * s + sw * s * i, "tuba", hz([["A2", "B2"], ["A2", "B2"]][0][i]) , 0.40, s * 0.7)
				for i in 2: _strum(t + (2 + 4 * i) * s, "F#o" if b == 6 and i == 1 else c[0], 0.15); _hit(t + 4 * i * s, "stomp", 0.42); _hit(t + (2 + 4 * i) * s, "scrape", 0.30)
				for i in 4: _hit(t + (2 * i + 1 + sw) * s, "tick", 0.13 if i % 2 else 0.18)
		"road_banjo":
			var rolls := [[0, 2, 4, 1, 3, 4, 2, 3], [1, 3, 4, 2, 3, 4, 1, 4], [0, 3, 4, 2, 4, 3, 2, 1], [2, 4, 3, 4, 2, 3, 1, 0]]
			for b in 8:
				await f.rest(); var r: Array = rolls[[0, 1, 0, 2, 0, 1, 3, 2][b]]
				for i in 8: var l: PackedStringArray = TONES["F#o" if b == 6 and i > 3 else ROAD[b][0]].split(" "); _note((b * 8 + i + (sw if i % 2 else 0.0)) * s, "banjo", hz(l[r[i]]) * (2.0 if r[i] < 2 else 1.0), 0.42 if i in [0, 3, 6] else 0.27, 0.0)
				if b % 2 == 1: _note((b * 8 + 7.5) * s, "banjo", hz("G5"), 0.22, 0.0)
		"road_a": await _sing("trumpet", SONG_A, s, sw, 0.46); await _sing("trombone", SONG_A2, s, sw, 0.42)
		"road_b": await _sing("clarinet", SONG_B, s, sw, 0.46, 0.98); await _sing("trumpet", ". . . . . . . .   . . . . . . . .   . . . . E5 E5! . .   . . . . . . D5 F5!   . . . . . . . .   . . . . . . . .   . . . . . . . .   . . . . . E5 G5! .", s, sw, 0.26)
		"road_war":
			await _sing("trombone", WAR, s, sw, 0.40, 0.7)
			for i in 128:                                         # the snare is the train: ta-ka-ta-ka TA-ka-ta-ka
				if i % 16 == 0: await f.rest()
				var q := i % 8; var fill := i >= 120 or (i >= 60 and i < 64); var g := 0.34 if q == 4 else 0.10 if q % 2 else 0.17; _hit((i * 0.5 + (0.08 if i % 2 else 0.0)) * s, "snare", 0.12 + 0.22 * (i % 8) / 7.0 if fill else g, 1.0 if q != 4 else 0.94)
			for b in 8: for i: float in [0.0, 3.0, 6.0]: _hit((b * 8 + i) * s, "pan", 0.22 if i == 0.0 else 0.15, 1.0 if i != 6.0 else 1.26)
			for b in 8: _hit((b * 8) * s, "stomp", 0.45); _hit((b * 8 + 3) * s, "stomp", 0.30); _hit((b * 8 + 4) * s, "stomp", 0.38)
			_hit(0.0, "lid", 0.16); _hit(32 * s, "lid", 0.12)
		"home_low":
			for b in 16:
				await f.rest(); var t := b * 6 * s; _note(t, "tuba", hz(HOME[b][1]), 0.40, s * 2.2); _hit(t, "stomp", 0.16)
				for i in 2: _strum(t + (2 + 2 * i) * s, HOME[b][0], 0.13 if i else 0.16); _hit(t + (2 + 2 * i) * s, "tick", 0.07)
		"home_top":
			await _sing("box", HOME_SONG, s, 0.0, 0.40, 1.02)
			for b: int in [3, 7, 11, 14]: var l: PackedStringArray = TONES[HOME[b][0]].split(" "); for i in 4: _note((b * 6 + 2 + i) * s, "banjo", hz(l[1 + i]) * 2.0, 0.20, 0.0)
		"boss_low":
			await _sing("tuba", BOSS_LOW, s, 0.0, 0.56, 0.9)
			for b in 8:
				await f.rest(); var t := b * 8 * s; for i: int in [2, 6]: _strum(t + i * s, BOSS[b][0], 0.13)
				_hit(t, "stomp", 0.5); _hit(t + 3 * s, "stomp", 0.4); _hit(t + 6 * s, "stomp", 0.34); _hit(t + 4 * s, "snare", 0.30); _hit(t + 2 * s, "boing", 0.26, [1.0, 1.0, 0.944, 1.0, 1.335, 1.19, 1.122, 1.0][b]); for i in 8: _hit(t + i * s, "scrape" if i % 2 else "tick", 0.16)
		"boss_brass": await _sing("trumpet", BOSS_SONG, s, 0.0, 0.46, 0.8); await _sing("trombone", ". . . . . . . .   . . . . . . /A3! -   . . . . . . . .   . . . . . . /A3! F3   . . . . . . . .   . . . . . . /D4! -   /E3! - - - - - . .   D3! . D3! D3 /A3! - . .", s, 0.0, 0.42)
		"boss_mad":
			var l := BOSS_SONG.split(" ", false)
			for b in 8:                                           # a clarinet that has seen the reel
				await f.rest(); var c: PackedStringArray = TONES[BOSS[b][0]].split(" ")
				for i in 16: if b % 2 == 0 or i < 8: _note((b * 8 + i * 0.5) * s, "clarinet", hz(c[[1, 2, 3, 2, 3, 4, 3, 2][i % 8]]) * 2.0, 0.24 if i % 4 == 0 else 0.15, s * 0.3)
				if b % 2: _note((b * 8 + 4) * s, "clarinet", hz(c[4]) * 1.0595 * 2.0, 0.26, s * 2.6, 0.12)
			await f.rest(); for i in 128: _hit(i * 0.5 * s, "snare", 0.24 if i % 8 == 4 else 0.19 if i % 16 in [6, 12] else 0.08)
			for b in 8: _hit((b * 8 + 1) * s, "pan", 0.2); _hit((b * 8 + 5) * s, "pan", 0.2, 1.26); _hit((b * 8 + 7) * s, "pan", 0.16, 1.5)
			_hit(0.0, "lid", 0.2); _hit(48 * s, "lid", 0.16)
	return await f.bake(secs(tune), {"long": 1, "wrap": 0.45, "loop": 1})
func jingle(k: String) -> AudioStreamWAV:
	var s: float = STEP.road / 22050.0; _rng.seed = hash(k); var long := 4.0
	match k:
		"won":                                                   # the song's last line, everybody, and a soup lid
			await _sing("trumpet", "G4 C5! . C5 E5! . G5 C6! - - A5 F#5! G5! - - - . . /C6! - - -", s, 0.16, 0.42); await _sing("trumpet", "E4 G4 . G4 C5 . E5 G5! - - F#5 D5! E5! - - - . . /E5! - - -", s, 0.16, 0.26); await _sing("trombone", ". . C3! . G3 . . /E4! - - D4! . /C4! - - - G3! G3! /C4! - - -", s, 0.16, 0.40)
			for i in 7: _note([0, 2, 4, 6, 12, 16, 18][i] * s, "tuba", hz(["C3", "G3", "C3", "C3", "C3", "G2", "C3"][i]), 0.5, s * 1.2); _hit([0, 2, 4, 6, 12, 16, 18][i] * s, "stomp", 0.45)
			for i in 34: _hit(i * 0.5 * s, "snare", 0.10 + 0.16 * float(i % 12) / 12.0)
			_hit(12 * s, "lid", 0.22); _hit(18 * s, "lid", 0.30); _strum(18 * s, "C", 0.24, 2.0); long = 5.4
		"lost":                                                  # down the stairs, one after the other; the banjo is last and has lost a string
			await _sing("trombone", "/E4! - . /D#4! - . /D4! - . /C#4! - - - - -", s, 0.0, 0.46, 1.0); await _sing("trumpet", "G5! - . F#5! - . F5! - . /E5! - - - . .", s, 0.0, 0.30, 1.0)
			for i in 4: _note(i * 3 * s, "tuba", hz(["C3", "B2", "Bb2", "A2"][i]), 0.5, s * 2.0); _hit((i * 3 + 1.5) * s, "stomp", 0.4); _hit((i * 3 + 2) * s, "pan", 0.24, 1.0 - 0.1 * i)
			for i in 5: _note((15 + i * 0.5) * s, "banjo", hz(["A4", "E4", "C#4", "G3", "C3"][i]), 0.34, 0.0)
			_hit(18.5 * s, "boing", 0.5, 0.9); _hit(20 * s, "pan", 0.3, 0.8); long = 5.3
		"loot": await _sing("trumpet", "G4 C5 E5 G5! . E5 /C6! - - -", s * 0.62, 0.0, 0.44); await _sing("trombone", "C4 . . E4! . . /G4! - - -", s * 0.62, 0.0, 0.36); _hit(6 * s * 0.62, "lid", 0.2); _hit(0.0, "stomp", 0.3); _hit(3 * s * 0.62, "snare", 0.3); _hit(6 * s * 0.62, "stomp", 0.4); long = 2.0
		"wave": await _sing("trumpet", "G4! . G4 G4 . G4 /G5! - - - .", s * 0.55, 0.0, 0.40); await _sing("trombone", "G3! . G3 G3 . G3 /G4! - - - .", s * 0.55, 0.0, 0.34); for i in 12: _hit(i * 0.5 * s * 0.55, "snare", 0.08 + 0.02 * i)
	if k == "wave": long = 1.35
	return await f.bake(long, {"long": 1})
