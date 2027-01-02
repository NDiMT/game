extends RefCounted
## Everything with a mouth. Syllables of the crew (sound.gd strings them into sentences that mean nothing, like people in the next room), and the foes' signs: one hears WHO is about to do something before one has looked.
##   wave(forge, name) -> AudioStreamWAV      names: say_<who><0..5>  ouch_<who>  yay_<who>  aaah_<who>     sign_<foe>  die_<foe>
## A sign is as long as the foe's warning (data/foes.json) and climbs to its end: the blow falls when it is over.
var f: RefCounted
## who -> [Hz of the voice, width of the mouth (moves the hollows), breath, rough, sub, drive, s of a syllable]
const WHO := {"gaskell": [118.0, 0.92, 0.10, 0.34, 0.34, 2.6, 0.19], "oona": [342.0, 1.12, 0.05, 0.10, 0.45, 2.2, 0.15], "pim": [498.0, 1.34, 0.20, 0.10, 0.0, 1.6, 0.13], "tipple": [205.0, 1.0, 0.16, 0.03, 0.0, 1.8, 0.16]}
## vowels: three hollows [Hz, how narrow Hz, strength]
const VOWEL := {"a": [[760, 80, 0.9], [1180, 90, 1.2], [2500, 150, 0.8]], "o": [[480, 70, 1.0], [880, 80, 1.1], [2400, 150, 0.4]], "u": [[360, 60, 1.0], [780, 80, 0.9], [2200, 150, 0.35]], "e": [[520, 60, 0.8], [1800, 100, 1.5], [2500, 150, 1.0]], "i": [[340, 55, 0.6], [2200, 110, 1.6], [2950, 160, 1.1]], "r": [[460, 70, 0.9], [1150, 90, 1.3], [1650, 110, 1.0]], "n": [[310, 60, 1.0], [1050, 160, 0.35], [2200, 200, 0.2]]}
## what each of them can say: [how it begins, from vowel, to vowel, how long]
const TALK := {"gaskell": ["bo", "gra", "mur", "ho", "dun", "rau"], "oona": ["kae", "hon", "tei", "kia", "na", "hek"], "pim": ["mi", "pui", "lei", "wu", "nii", "pa"], "tipple": ["tu", "mo", "pei", "tio", "hun", "ku"]}
func _hz(a: Array, k: float) -> Array: return a.map(func(q: Array) -> Array: return [q[0], q[1] * k])
func _form(a: String, b: String, w: float, at := 0.5) -> Array:
	var o := []; for i in 3: var x: Array = VOWEL[a][i]; var y: Array = VOWEL[b][i]; o.append([[[0.0, x[0] * w], [at, lerpf(x[0], y[0], 0.7) * w], [1.0, y[0] * w]], lerpf(x[1], y[1], 0.5) * 1.3, lerpf(x[2], y[2], 0.5)])
	return o
func _say(who: String, word: String, pitch: Array, secs: float, loud := []) -> AudioStreamWAV:
	var w: Array = WHO[who]; var v := []; var first := word[0]; for c: String in word: if VOWEL.has(c): v.append(c)
	if v.is_empty(): v = ["a"]
	var a: String = v[0]; var b: String = v[-1]; var hard := first in ["k", "t", "p", "d", "b", "g"]; var soft := first in ["m", "n", "w", "l"]
	var l: Array = loud if loud else [[0.0, 0.0], [0.03, 1.0], [0.55, 0.95], [1.0, 0.0]] if hard else [[0.0, 0.25], [0.14, 0.4], [0.24, 1.0], [0.6, 0.9], [1.0, 0.0]] if soft else [[0.0, 0.1], [0.16, 0.9], [0.6, 0.95], [1.0, 0.0]]
	var form := _form("n" if soft else a, b, w[1], 0.3 if soft else 0.5); var br: Variant = w[2] if not first in ["h", "t", "k", "p"] else [[0.0, 0.95], [0.12, 0.7], [0.24, w[2]], [1.0, w[2]]]
	var x: AudioStreamWAV = await f.throat(secs, _hz(pitch, w[0]), l, br, form, {"rough": w[3], "sub": w[4], "drive": w[5], "flap": [15.0, 0.55] if who == "tipple" else [0.0, 0.0]})
	f.lay(0.018 if hard else 0.0, x, 1.0, 1.0); var size: float = x.get_meta("top", 1.0)
	match first:                                                   # lips, teeth, palate: a small bang before the vowel
		"b", "p": f.sweep(0.0, 900.0 * w[1], 380.0, 0.022, 0.55 * size); f.air(0.0, "mid", 1000.0 * w[1], 0.4 * size, 0.0006, 0.02)
		"t", "d": f.air(0.0, "high", 3400.0, 0.5 * size, 0.0006, 0.022)
		"k", "g": f.air(0.0, "thin", 1900.0 * w[1], 0.8 * size, 0.0006, 0.028)
		"h": f.air(0.0, "mid", 1500.0 * w[1], 0.35 * size, 0.01, 0.07)
	if who == "tipple":                                            # the lid hums and the spout whistles along
		var h: float = 1650.0 * float(pitch[0][1]); f.lay(0.0, f.raw.sine, h * 256.0 / 22050.0, 0.16, {"env": [[0.0, 0.0], [secs * 0.3, 0.16 * size], [secs * 0.8, 0.22 * size], [secs, 0.0]], "bend": [[0.0, 0.8], [secs, float(pitch[-1][1]) / float(pitch[0][1]) * 1.06]]}); f.strike(0.0, 1244.0, 0.07, 0.2 * size)
	elif who == "oona": f.air(0.0, "thin", 1500.0, 0.12 * size, 0.004, secs * 0.7)            # a beak
	return await f.bake(secs + (0.018 if hard else 0.0), {"fast": 1})
func wave(k: String) -> AudioStreamWAV:
	var F := f; var what := k.get_slice("_", 0); var who := k.trim_prefix(what + "_")
	match what:
		"say":
			var n := int(who.right(1)); who = who.left(-1); var w: Array = WHO[who]; var up := [[0.0, 1.0], [0.4, 1.12], [1.0, 0.96]] if n % 3 == 0 else [[0.0, 0.94], [1.0, 1.14]] if n % 3 == 1 else [[0.0, 1.14], [1.0, 0.86]]
			return await _say(who, TALK[who][n], up, w[6] * (1.25 if n in [2, 5] else 1.0))
		"ouch": return await _say(who, {"gaskell": "ao", "oona": "kae", "pim": "iu", "tipple": "ou"}[who], [[0.0, 1.5], [0.15, 1.9], [1.0, 0.9]], 0.27, [[0.0, 0.0], [0.05, 1.0], [0.5, 0.8], [1.0, 0.0]])
		"yay": return await _say(who, {"gaskell": "hoa", "oona": "keia", "pim": "wii", "tipple": "uei"}[who], [[0.0, 1.0], [0.25, 1.15], [0.35, 1.5], [0.8, 1.75], [1.0, 1.55]], 0.46, [[0.0, 0.0], [0.08, 0.9], [0.28, 0.5], [0.36, 1.0], [0.8, 0.9], [1.0, 0.0]])
		"aaah": return await _say(who, {"gaskell": "oa", "oona": "ae", "pim": "ii", "tipple": "ui"}[who], [[0.0, 1.5], [0.15, 2.0], [1.0, 0.6]], 1.0, [[0.0, 0.0], [0.05, 1.0], [0.5, 0.7], [1.0, 0.0]])
	match k:
		"sign_bumpkin":                                           # a small bull full of pips: hrm! hrm-HRRM! and it scrapes its foot
			for i in 3: var x: AudioStreamWAV = await F.throat([0.17, 0.17, 0.34][i], [[0.0, 150.0 + 20.0 * i], [0.5, 190.0 + 35.0 * i], [1.0, 160.0 + 60.0 * i]], [[0.0, 0.0], [0.1, 1.0], [0.7, 1.0], [1.0, 0.0]], 0.24, _form("o", "r", 1.1), {"rough": 0.5, "sub": 0.5, "drive": 3.0}); F.lay([0.0, 0.28, 0.58][i], x, 1.0, [0.7, 0.8, 1.0][i])
			F.air(0.16, "mid", 1000.0, 0.5, 0.03, 0.08); F.air(0.45, "mid", 1150.0, 0.6, 0.03, 0.09); return await F.bake(0.95, {"fast": 1})
		"sign_burr":                                              # teeth: a rattle that goes faster and higher
			var t := 0.0; var i := 0
			while t < 0.82: var h := 1100.0 + 1100.0 * t; F.strike(t, h, 0.022, 0.6 * (0.6 + 0.5 * t)); F.air(t, "high", 2800.0, 0.3, 0.0006, 0.01); i += 1; t += lerpf(0.085, 0.024, minf(t / 0.7, 1.0))
			_hum(0.3, 620.0, 1050.0, 0.52, 0.25, 31.0); return await F.bake(0.88, {"fast": 1})
		"sign_stilter":                                           # dry wood bends, and bends, and ...
			var t := 0.0
			while t < 1.02: var h := 520.0 + 900.0 * t * t; F.strike(t, h, 0.03, 0.5); F.strike(t, h * 2.37, 0.018, 0.34); t += lerpf(0.046, 0.0085, minf(t / 0.9, 1.0))
			F.strike(1.03, 1318.0, 0.05, 0.7); return await F.bake(1.08, {"fast": 1})
		"sign_pufferhen":                                         # bok, bok, bo-GAAAWK, and the skin stretches
			for i in 4: var l: float = [0.09, 0.09, 0.08, 0.46][i]; var x: AudioStreamWAV = await F.throat(l, [[0.0, 420.0], [0.5, 560.0], [1.0, 400.0]] if i < 3 else [[0.0, 480.0], [0.25, 860.0], [0.75, 760.0], [1.0, 620.0]], [[0.0, 0.0], [0.08, 1.0], [0.7, 0.9], [1.0, 0.0]], 0.08, _form("o", "a", 1.25) if i < 3 else _form("a", "e", 1.3), {"rough": 0.12, "sub": 0.3, "drive": 2.4}); F.lay([0.0, 0.22, 0.43, 0.54][i], x, 1.0, 1.0 if i < 3 else 0.42)
			F.lay(0.1, F.raw.sine, 700.0 * 256.0 / 22050.0, 0.10, {"env": [[0.0, 0.0], [0.5, 0.14], [0.95, 0.0]], "bend": [[0.0, 1.0], [0.95, 2.2]]}); return await F.bake(1.05, {"fast": 1})
		"sign_lightfinger":                                       # tiptoe on a mandolin, and a giggle
			for i in 5: var h: float = [587.3, 622.3, 659.3, 698.5, 740.0][i]; var t := i * 0.2; F.strike(t, h, 0.1, 0.6); F.strike(t, h * 2.0, 0.06, 0.35); F.strike(t, h * 3.0, 0.035, 0.2); F.air(t, "high", 2600.0, 0.16, 0.0006, 0.008)
			for i in 4: var x: AudioStreamWAV = await F.throat(0.075, [[0.0, 760.0 - 30.0 * i], [1.0, 620.0 - 30.0 * i]], [[0.0, 0.0], [0.2, 1.0], [1.0, 0.0]], 0.4, _form("e", "i", 1.3), {"drive": 1.5}); F.lay(1.02 + i * 0.1, x, 1.0, 0.55)
			return await F.bake(1.45, {"fast": 1})
		"sign_gatecrasher":                                       # bolt, chain, and a hinge nobody has oiled since the war
			F.strike(0.0, 494.0, 0.2, 0.6); F.strike(0.0, 1190.0, 0.14, 0.4); F.sweep(0.0, 700.0, 240.0, 0.08, 0.7)
			for i in 7: F.strike(0.12 + i * 0.045 + F.r(0.0, 0.01), F.r(1500.0, 2500.0), 0.05, 0.22)
			_hum(0.42, 430.0, 980.0, 0.86, 0.34, 23.0); _hum(0.42, 871.0, 1990.0, 0.86, 0.2, 23.0); F.strike(1.28, 415.0, 0.16, 0.7); F.sweep(1.28, 800.0, 220.0, 0.09, 0.8); return await F.bake(1.4, {"fast": 1})
		"sign_bellwether":                                        # clonk, clonk-clonk, and an opinion
			for t: float in [0.0, 0.3, 0.52, 0.68, 0.8]: F.strike(t, 698.0, 0.13, 0.5); F.strike(t, 1038.0, 0.09, 0.4); F.strike(t, 1730.0, 0.05, 0.2); F.sweep(t, 1100.0, 500.0, 0.03, 0.4)
			var x: AudioStreamWAV = await F.throat(0.78, [[0.0, 300.0], [0.15, 350.0], [0.7, 330.0], [1.0, 280.0]], [[0.0, 0.0], [0.08, 1.0], [0.8, 0.9], [1.0, 0.0]], 0.08, _form("n", "a", 1.15, 0.16), {"rough": 0.1, "sub": 0.2, "drive": 2.2, "flap": [8.5, 0.75]}); F.lay(0.4, x, 1.0, 0.85); return await F.bake(1.2, {"fast": 1})
		"sign_wirewalker":                                        # the wire begins to sing
			_hum(0.0, 590.0, 1180.0, 1.2, 0.34, 9.0); _hum(0.0, 596.0, 1210.0, 1.2, 0.3, 13.0); _hum(0.3, 1770.0, 3540.0, 0.9, 0.12, 17.0); for i in 6: F.air(0.5 + 0.12 * i, "high", 4200.0, 0.14 + 0.05 * i, 0.0006, 0.02)
			return await F.bake(1.25, {"fast": 1})
		"sign_reel":                                              # the reel lifts, turns, turns faster, howls
			var t := 0.0
			while t < 1.42: var g := 0.45 + 0.4 * t; F.sweep(t, 620.0 + 420.0 * t, 260.0, 0.035, g); F.strike(t, 1500.0 + 500.0 * t, 0.025, 0.22 * g); t += lerpf(0.13, 0.034, minf(t / 1.2, 1.0))
			_hum(0.1, 300.0, 880.0, 1.36, 0.3, 27.0); _hum(0.1, 602.0, 1766.0, 1.36, 0.22, 27.0); return await F.bake(1.5, {"fast": 1})
		"sign_straw":                                             # the chimney coughs: kh, kh, KHUH
			for i in 3: var x: AudioStreamWAV = await F.throat([0.13, 0.13, 0.3][i], [[0.0, 170.0], [1.0, 120.0]], [[0.0, 0.0], [0.05, 1.0], [0.4, 0.7], [1.0, 0.0]], 0.55, _form("a", "o", 0.95), {"rough": 0.6, "sub": 0.4, "drive": 3.2}); F.lay([0.0, 0.28, 0.66][i], x, 1.0, [0.7, 0.8, 1.0][i])
			F.air(0.66, "mid", 900.0, 0.6, 0.01, 0.4); return await F.bake(1.15, {"fast": 1})
		"sign_spill":                                             # a lid hops, and somebody under it
			for i in 12: var t := i * 0.088; F.strike(t, 520.0 + 90.0 * (i % 3), 0.07, 0.5); F.strike(t, 1390.0 + 120.0 * (i % 2), 0.05, 0.3); F.air(t, "mid", 1300.0, 0.3, 0.0006, 0.015)
			return await F.bake(1.15, {"fast": 1})
		"die_bumpkin": F.air(0.0, "thin", 760.0, 0.9, 0.006, 0.16, {"bend": [[0.0, 0.7], [0.06, 1.7], [0.16, 0.6]]}); _speck(7, 1200.0, 2400.0)
		"die_burr": F.strike(0.0, 1900.0, 0.03, 0.6); F.sweep(0.02, 1800.0, 700.0, 0.12, 0.7); _speck(5, 1800.0, 3200.0)
		"die_stilter": F.sweep(0.0, 1500.0, 500.0, 0.03, 0.9); F.strike(0.0, 830.0, 0.08, 0.6); F.sweep(0.14, 1300.0, 420.0, 0.03, 0.7); F.strike(0.14, 620.0, 0.1, 0.6); F.strike(0.34, 466.0, 0.12, 0.6)
		"die_pufferhen":                                          # a balloon with its knot undone
			for i in 9: var t := i * 0.055; F.lay(t, F.raw.sine, (900.0 + 260.0 * (i % 3) - 30.0 * i) * 256.0 / 22050.0, 0.5, {"env": [[0.0, 0.0], [0.012, 0.5], [0.05, 0.0]], "bend": [[0.0, 1.0], [0.05, 0.72]]}); F.air(t, "high", 2600.0, 0.28, 0.004, 0.045)
			return await F.bake(0.56, {"fast": 1})
		"die_lightfinger": for i in 5: F.strike(i * 0.055, [2093.0, 1760.0, 2349.0, 1568.0, 2637.0][i], 0.12, 0.5)
		"die_gatecrasher": F.strike(0.0, 440.0, 0.5, 0.6); F.strike(0.0, 1130.0, 0.3, 0.4); F.strike(0.16, 590.0, 0.3, 0.4); F.strike(0.25, 830.0, 0.2, 0.3); F.strike(0.31, 830.0, 0.15, 0.22)
		"die_bale": F.air(0.0, "mid", 1300.0, 0.9, 0.01, 0.34); F.sweep(0.0, 700.0, 240.0, 0.2, 0.7); _speck(8, 900.0, 1700.0)
		"die_bellwether": F.strike(0.0, 698.0, 0.3, 0.5); F.strike(0.0, 1038.0, 0.2, 0.4); F.strike(0.2, 660.0, 0.14, 0.4); F.strike(0.32, 660.0, 0.1, 0.3); F.sweep(0.0, 700.0, 380.0, 0.3, 0.4)
		"die_wirewalker": F.sweep(0.0, 2600.0, 420.0, 0.34, 0.6, F.raw.sine); F.strike(0.0, 1180.0, 0.5, 0.3); F.strike(0.0, 2370.0, 0.3, 0.2)
	return await F.bake(0.45, {"fast": 1})
func _speck(n: int, lo: float, hi: float) -> void: for i in n: f.strike(0.06 + i * 0.035, f.r(lo, hi), 0.03, 0.34 * (1.0 - 0.6 * i / n))
func _hum(t: float, a: float, b: float, secs: float, g: float, shake: float) -> void:      # a tone that climbs and trembles
	var bend := [[0.0, 1.0]]; var env := [[0.0, 0.0]]; var n := int(secs * shake * 2.0); for i in range(1, n): var x := float(i) / n; bend.append([x * secs, lerpf(1.0, b / a, x * x) * (1.012 if i % 2 else 0.988)]); env.append([x * secs, g * minf(x * 5.0, 1.0) * (1.0 if i % 2 else 0.6)])
	bend.append([secs, b / a]); env.append([secs, 0.0]); f.lay(t, f.raw.reed, a * 256.0 / 22050.0, g, {"env": env, "bend": bend})
