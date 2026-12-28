extends "res://sound/beasts.gd"
## The score. Everything stands on D; one falling line (a, b flat, a, f - e, f, d) runs through it: broken into single far notes while it is quiet, whole when somebody dies, turned into the King's bass.
## fight_* are three loops of the same length (4 bars of 88 beats a minute) that start together, king_* three of 8 bars at 72: sound.gd only moves their loudness.
const BEAT := 60.0 / 88.0
const SLOW := 60.0 / 72.0
func _init() -> void:
	super(); ALL.merge({"drone": 1, "tone": 2, "fight_pulse": 1, "fight_drums": 1, "fight_dread": 1, "king_voice": 1, "king_drums": 1, "king_fury": 1, "mourn": 1, "won": 1, "sting": 2, "last": 1})
static func note(n: float) -> float: return 440.0 * pow(2.0, (n - 69.0) / 12.0)        # 69 is a', 62 d', 38 the low D

func bow(t: float, n: float, secs: float, g: float, o := {}) -> void:        # gut strings, three of them, not quite together
	var hz := note(n); var a: float = o.get("a", 0.35); var e := [[0.0, 0.0], [a, 1.0], [secs * 0.6, 0.85], [secs, 0.7], [secs + float(o.get("off", 0.5)), 0.0]]
	for d: float in o.get("many", [0.9965, 1.0, 1.0045]):
		var b := []; var u := 0.0; var p := rng.randf()
		while u < secs + 0.6: b.append([u, d * (1.0 + 0.0035 * minf(1.0, u / 0.9) * sin(TAU * (p + u * 4.7)))]); u += 0.07
		lay(t + r(0.0, 0.02), raw.gut, hz * 256.0 / R, g * r(0.8, 1.1), {"env": e, "bend": b})
	air(t, "thin", minf(hz * 5.0, 2600.0), g * 0.05, 0, 0, {"env": e})
func _mouth(hz: float) -> AudioStreamWAV:                         # one turn of a voice on "o"
	var l := []
	for k in 28: var h := hz * (k + 1); l.append((exp(-pow((h - 430.0) / 170.0, 2)) + 0.5 * exp(-pow((h - 820.0) / 200.0, 2)) + 0.12 * exp(-pow((h - 2500.0) / 500.0, 2)) + 0.05) / sqrt(k + 1.0) if h < 5000.0 else 0.0)
	return turn(l)
func choir(t: float, n: float, secs: float, g: float, a := 0.5) -> void:
	var hz := note(n); var w := _mouth(hz); var e := [[0.0, 0.0], [a, 1.0], [secs * 0.75, 0.9], [secs, 0.6], [secs + 0.45, 0.0]]
	for i in 4:
		var b := []; var u := 0.0; var p := rng.randf(); var d := r(0.994, 1.006); var v := r(4.2, 5.6)
		while u < secs + 0.6: b.append([u, d * (1.0 + 0.006 * sin(TAU * (p + u * v)) + 0.003 * sin(TAU * (p * 3.0 + u * 0.7)))]); u += 0.07
		lay(t + r(0.0, 0.09), w, hz * 256.0 / R, g * 0.45, {"env": e, "bend": b})
	air(t, "thin", 900.0, g * 0.05, 0, 0, {"env": e})
func drum(t: float, g: float, hz := 58.0) -> void:                # a skin wider than a man, struck with wood; most of what one hears of it is between 150 and 600
	lay(t, raw.sine, hz * 1.18 * 256.0 / R, g * 0.7, {"a": 0.003, "d": 0.5, "bend": [[0.0, 1.9], [0.02, 1.25], [0.09, 1.02], [0.6, 0.97]]}); lay(t, raw.sine, hz * 2.05 * 256.0 / R, g * 0.6, {"a": 0.002, "d": 0.36, "bend": [[0.0, 1.5], [0.05, 1.0]]})
	strike(t, hz * 3.1, 0.3, g * 0.42); strike(t, hz * 4.3, 0.22, g * 0.34); strike(t, hz * 5.6, 0.16, g * 0.28); strike(t, hz * 7.9, 0.1, g * 0.2); air(t, "mid", hz * 8.0, g * 0.5, 0.001, 0.07); air(t, "mid", 1500, g * 0.16, 0.0006, 0.025); lay(t, raw.wood, 2.2, g * 0.55)
func rim(t: float, g: float) -> void: lay(t, raw.wood, 4.2, g); bone(t, 1300, g * 0.4)
func iron(t: float, g: float, hz := 300.0) -> void: plate(t, hz, g, 1.3, 0.3)
func _strings() -> void:
	if raw.has("gut"): return
	var l := []
	for k in 30: l.append(pow(k + 1.0, -1.15) * (1.0 + 0.7 * exp(-pow((k - 5.0) / 2.5, 2))) * (0.55 if k % 7 == 6 else 1.0))
	raw.gut = turn(l)

func _drone(_v: int) -> AudioStreamWAV:                           # a loop of 12 s; all pitches make whole turns in it
	_strings(); var T := 12.0; var f := func(hz: float) -> float: return roundf(hz * T) / T
	for x: Array in [[36.71, 0.7, 0.0], [73.42, 0.5, 0.3], [73.59, 0.35, 0.6], [110.0, 0.2, 0.1], [110.17, 0.16, 0.5], [146.83, 0.07, 0.8]]:
		var e := []; for i in 13: e.append([i * 1.0 + (0.02 if i == 12 else 0.0), 0.72 + 0.28 * sin(TAU * (float(i) / 12.0 * (1.0 if x[0] < 100.0 else 2.0) + x[2]))])
		lay(0.0, raw.gut, f.call(x[0]) * 256.0 / R, x[1], {"env": e})
	return await bake(T, {"half": true, "loop": true, "lp": 420.0, "hp": 25.0})
func _tone(v: int) -> AudioStreamWAV:                             # one far note, a' or d': something between a glass and a flute, and the hall behind it
	var n: float = [69.0, 62.0][v]; var hz := note(n); var w := turn([1.0, 0.1, 0.22, 0.03, 0.06, 0.0, 0.02]); var e := [[0.0, 0.0], [0.3, 0.5], [0.9, 1.0], [1.8, 0.6], [2.7, 0.0]]
	for d: float in [0.9985, 1.0015]:
		var b := []; for i in 50: b.append([i * 0.055, d * (1.0 + 0.004 * clampf(i * 0.055 - 0.6, 0.0, 1.0) * sin(i * 0.055 * TAU * 4.3))])
		lay(0.0, w, hz * 256.0 / R, 0.4, {"env": e, "bend": b})
	air(0.0, "thin", hz, 0.09, 0, 0, {"env": e}); air(0.0, "thin", hz * 2.02, 0.05, 0, 0, {"env": e}); var dry := await bake(2.8, {"half": true, "lp": 3500.0}); var wet := await hall(dry, 4.6, 2200.0, 0.9, true); lay(0.0, dry, 1.0, 0.5); lay(0.0, wet, 1.0, 0.6); return await bake(4.8, {"half": true, "peak": 0.8})

# ------------------------------------------------------------------ a fight
func _fight_pulse(_v: int) -> AudioStreamWAV:                     # the low strings walk, short bows, a heart under them
	_strings(); var line := [38, 0, 38, 38, 39, 0, 38, 0, 38, 0, 38, 38, 41, 0, 39, 38, 38, 0, 38, 38, 39, 0, 38, 0, 36, 0, 36, 38, 33, 0, 33, 36]
	for i in 32:
		var t := i * BEAT * 0.5; var g := 1.0 if i % 8 == 0 else 0.72 if i % 4 == 0 else 0.55
		if line[i] > 0:
			for d: float in [0.997, 1.004]: lay(t + r(0.0, 0.008), raw.gut, note(line[i]) * d * 256.0 / R, 0.34 * g, {"a": 0.018, "h": 0.05, "d": 0.42}); lay(t, raw.gut, note(line[i] + 12) * d * 256.0 / R, 0.24 * g, {"a": 0.014, "h": 0.04, "d": 0.3})
			air(t, "mid", 1500, 0.035 * g, 0.004, 0.07)
		if i % 8 in [0, 1]: drum(t, [0.55, 0.34][i % 8], 52.0)
	return await bake(16.0 * BEAT, {"loop": true, "seam": 0.05, "lp": 3600.0, "hp": 35.0})
func _fight_drums(_v: int) -> AudioStreamWAV:
	for bar in 4:
		var t := bar * 4.0 * BEAT; for x: Array in ([[0.0, 1.0], [0.75, 0.45], [1.5, 0.7], [2.0, 0.85], [2.75, 0.4], [3.0, 0.6], [3.5, 0.5]] if bar % 2 == 0 else [[0.0, 0.9], [1.0, 0.5], [1.5, 0.7], [2.5, 0.8], [3.0, 0.55], [3.25, 0.5], [3.5, 0.7], [3.75, 0.8]]): drum(t + x[0] * BEAT + r(0.0, 0.006), x[1] * r(0.92, 1.05), 60.0 if x[1] > 0.65 else 82.0)
		for i in 8: if i % 2 == 1 or bar == 3: rim(t + i * 0.5 * BEAT + r(0.0, 0.007), 0.16 * r(0.5, 1.0))
	iron(0.0, 0.16, 260.0); return await bake(16.0 * BEAT, {"loop": true, "seam": 0.05, "lp": 4600.0, "hp": 35.0, "drive": 0.7})
func _fight_dread(_v: int) -> AudioStreamWAV:                     # when it goes badly: tremolo on two notes that do not fit, and horns that lean on them
	_strings(); var t := 0.0
	while t < 15.9 * BEAT:
		var u := fposmod(t / BEAT, 8.0) / 8.0; var g := 0.25 + 0.75 * u
		for n: float in [74.0, 75.0, 69.0]: lay(t + r(0.0, 0.02), raw.gut, note(n) * r(0.997, 1.003) * 256.0 / R, 0.09 * g * r(0.6, 1.0), {"a": 0.02, "h": 0.03, "d": 0.12})
		t += BEAT / 6.0 * r(0.95, 1.05)
	for x: Array in [[0.0, 39, 38], [8.0, 41, 39]]: for n: float in [x[1], x[1] + 7.0, x[1] + 12.0]: bow(x[0] * BEAT, n, 3.4 * BEAT, 0.2, {"a": 0.9, "off": 0.4}); bow((x[0] + 4.0) * BEAT, n - (x[1] - x[2]), 3.2 * BEAT, 0.24, {"a": 0.15, "off": 0.5})
	return await bake(16.0 * BEAT, {"half": true, "loop": true, "seam": 0.2, "lp": 4200.0, "hp": 45.0})

# ------------------------------------------------------------------ the King
const KING := [[50, 0.0, 3.0], [51, 3.0, 1.0], [50, 4.0, 2.0], [45, 6.0, 2.0], [46, 8.0, 3.0], [48, 11.0, 1.0], [45, 12.0, 4.0], [50, 16.0, 3.0], [53, 19.0, 1.0], [51, 20.0, 2.0], [50, 22.0, 2.0], [48, 24.0, 2.0], [46, 26.0, 2.0], [45, 28.0, 2.5], [49, 30.5, 1.5]]
func _king_voice(_v: int) -> AudioStreamWAV:
	_strings()
	for x: Array in KING: choir(x[1] * SLOW, x[0], x[2] * SLOW * 0.96, 0.5, 0.22); choir(x[1] * SLOW, x[0] + 12.0, x[2] * SLOW * 0.96, 0.16, 0.4); bow(x[1] * SLOW, x[0] - 12.0, x[2] * SLOW * 0.96, 0.22, {"a": 0.12, "off": 0.3}); await rest()
	for i in 8: var n: float = [38, 38, 34, 33, 38, 39, 36, 33][i]; bow(i * 4.0 * SLOW, n, 3.9 * SLOW, 0.2, {"a": 0.2, "off": 0.3, "many": [0.998, 1.003]}); choir(i * 4.0 * SLOW, n + 19.0, 3.8 * SLOW, 0.16, 0.8); await rest()
	return await bake(32.0 * SLOW, {"half": true, "loop": true, "seam": 0.25, "lp": 3800.0, "hp": 35.0})
func _king_drums(_v: int) -> AudioStreamWAV:                      # half as long as the others
	for bar in 4:
		var t := bar * 4.0 * SLOW; for x: Array in [[0.0, 1.0], [1.5, 0.5], [2.0, 0.8], [3.0, 0.35], [3.5, 0.6]] + ([[3.25, 0.4], [3.75, 0.75]] if bar % 4 == 3 else []): drum(t + x[0] * SLOW + r(0.0, 0.006), x[1], 47.0 if x[1] > 0.7 else 66.0)
		if bar % 2 == 0: iron(t, 0.3, 200.0)
	return await bake(16.0 * SLOW, {"loop": true, "seam": 0.05, "lp": 4600.0, "hp": 30.0, "drive": 0.8})
func _king_fury(_v: int) -> AudioStreamWAV:                       # his last third: the strings run, iron on every bar
	_strings()
	for i in 128:
		var t := i * SLOW * 0.25; var bar := i / 16; var root: float = [50, 50, 46, 45, 50, 51, 48, 45][bar]; var n: float = root + [0, 0, 12, 0, 1, 0, 12, 0, 0, 7, 12, 0, 8, 7, 12, 11 if bar == 7 else 0][i % 16]
		lay(t + r(0.0, 0.008), raw.gut, note(n) * r(0.997, 1.003) * 256.0 / R, 0.24 * (1.0 if i % 4 == 0 else 0.6), {"a": 0.012, "h": 0.03, "d": 0.24}); if i % 4 == 2: rim(t, 0.13)
	for bar in 8: iron(bar * 4.0 * SLOW + 2.0 * SLOW, 0.34, 330.0); drum(bar * 4.0 * SLOW + 1.0 * SLOW, 0.5, 74.0); drum(bar * 4.0 * SLOW + 2.5 * SLOW, 0.6, 74.0)
	return await bake(32.0 * SLOW, {"loop": true, "seam": 0.05, "lp": 4600.0, "hp": 45.0})

# ------------------------------------------------------------------ once
func _song(l: Array, slow: float, g: float) -> void:
	var t := 0.05
	for x: Array in l: bow(t, x[0], x[1] * slow, g, {"a": 0.14, "off": 0.3}); t += x[1] * slow
func _mourn(_v: int) -> AudioStreamWAV:
	_strings(); _song([[69, 1.5], [70, 0.5], [69, 1.0], [65, 1.4], [64, 0.8], [65, 0.4], [62, 2.6]], 0.78, 0.4); bow(0.0, 50, 3.2, 0.13, {"a": 1.0}); bow(0.0, 38, 3.2, 0.16, {"a": 1.0}); bow(3.4, 46, 0.9, 0.13); bow(3.4, 34, 0.9, 0.16); bow(4.4, 45, 0.8, 0.13); bow(4.4, 33, 0.8, 0.16); bow(5.3, 50, 1.6, 0.13); bow(5.3, 38, 1.6, 0.2)
	var dry := await bake(8.0, {"half": true, "lp": 3200.0}); var wet := await hall(dry, 9.2, 2000.0, 0.9, true); lay(0.0, dry, 1.0, 0.55); lay(0.0, wet, 1.0, 0.45); return await bake(9.4, {"half": true, "peak": 0.85})
func _won(_v: int) -> AudioStreamWAV:                             # the same line, and at last it goes up
	_strings(); _song([[62, 1.0], [64, 0.5], [65, 1.0], [69, 1.5], [70, 0.5], [69, 1.0], [74, 3.2]], 0.72, 0.32)
	for x: Array in [[0.0, 38, 2.4], [2.5, 34, 1.4], [4.0, 41, 1.0], [5.1, 38, 2.6]]: for n: int in ([0, 7, 12, 16] if x[0] > 5.0 else [0, 7, 12]): choir(x[0], x[1] + 12 + n, x[2], 0.2, 0.4)
	bow(5.1, 38, 2.6, 0.2); var dry := await bake(8.6, {"half": true, "lp": 3400.0}); var wet := await hall(dry, 9.8, 2200.0, 0.9, true); lay(0.0, dry, 1.0, 0.6); lay(0.0, wet, 1.0, 0.4); return await bake(10.0, {"half": true, "peak": 0.85})
func _sting(v: int) -> AudioStreamWAV:                            # they have seen you: breath drawn, blow. 1: the King
	_strings(); var low: float = [38.0, 26.0][v]; var at: float = [0.32, 0.6][v]
	for n: float in [low, low + 12.0, low + 13.0, low + 18.0]: bow(0.0, n, at + 0.25, 0.3, {"a": at, "off": 1.2})
	air(0.0, "mid", 700, 0.2, at, 0.3, {"bend": [[0.0, 0.5], [at, 1.5]]}); drum(at, 1.2, 46.0); drum(at + 0.01, 0.7, 70.0); iron(at, 0.4, 210.0); return await bake(2.2, {"lp": 4500.0, "drive": 0.7})
func _last(_v: int) -> AudioStreamWAV:                            # the last blow of a fight; after it, nothing
	drum(0.0, 1.2, 44.0); iron(0.0, 0.3, 165.0); air(0.0, "low", 180, 0.6, 0.004, 0.9); var dry := await bake(1.0, {"drive": 0.8}); var wet := await hall(dry, 3.4, 900.0, 0.9); lay(0.0, dry, 1.0, 0.7); lay(0.0, wet, 1.0, 0.7); return await bake(3.5, {"lp": 3000.0})
