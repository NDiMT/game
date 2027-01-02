extends RefCounted
## What bangs, clanks, splashes and hisses. wave(forge, name, which) -> AudioStreamWAV; which = 0.. of its brothers (sound.gd RECIPES says how many). Words of the forge: strike a ringing tone, air a breath, sweep a falling tone.
## A phone plays next to nothing below 350 Hz: every heavy thing has a BARK (a fall from 1000-1500 Hz to 400) and a growl (drive) up there, and the real low thing below it for headphones.
var f: RefCounted
func _bark(hz: float, secs: float, g: float) -> void: f.sweep(0.0, hz, hz * 0.3, secs, g); f.air(0.0, "mid", hz * 0.85, g, 0.001, secs * 0.6)
func _bits(n: int, t: float, step: float, lo: float, hi: float, ring: float, g: float) -> void:      # pieces that fall
	for i in n: f.strike(t + i * step + f.r(0.0, step * 0.8), f.r(lo, hi), ring * f.r(0.7, 1.2), g * f.r(0.6, 1.0) * (1.0 - 0.5 * i / n))
func _tone(t: float, hz: float, hold: float, g: float, off := 0.08, more := {}) -> void: var d := {"a": 0.008, "h": hold, "d": off}; d.merge(more); f.lay(t, f.raw.sine, hz * 256.0 / 22050.0, g, d)
func wave(k: String, v := 0) -> AudioStreamWAV:
	var F := f; var u: float = 1.0 + [0.0, 0.07, -0.06][v % 3]
	match k:
		# ---------------------------------------------- the guns
		"boom":                                                  # Long Nose: a crack, a brass pipe that says BONG for a moment, the blow, and the fields give it back twice
			F.air(0.0, "all", 2600.0, 1.0, 0.0005, 0.022); _bark(1500.0 * u, 0.15, 1.25); F.sweep(0.0, 640.0 * u, 190.0, 0.36, 1.1); F.sweep(0.0, 190.0 * u, 44.0, 0.50, 1.0)
			F.strike(0.002, 392.0 * u, 0.55, 0.40); F.strike(0.002, 668.0 * u, 0.40, 0.26); F.strike(0.002, 1107.0 * u, 0.2, 0.13)
			F.air(0.012, "mid", 640.0, 0.62, 0.004, 1.05, {"bend": [[0.0, 1.3], [0.15, 1.0], [0.8, 0.6]]}); F.air(0.01, "low", 440.0, 0.6, 0.003, 0.8)
			for i in 3: F.air([0.14, 0.27, 0.43][i], "mid", [760.0, 620.0, 480.0][i], [0.42, 0.28, 0.17][i], 0.012, 0.42); F.sweep([0.14, 0.27, 0.43][i], [620.0, 520.0, 430.0][i], 260.0, 0.11, [0.42, 0.26, 0.14][i])
			return await F.bake(0.92, {"drive": 2.6, "peak": 0.97})
		"belch":                                                 # Wide Mouth: no crack but a throat, rude, and scrap iron flying
			F.air(0.0, "all", 1700.0, 0.8, 0.0008, 0.03); _bark(1020.0 * u, 0.2, 1.15); F.sweep(0.0, 470.0 * u, 120.0, 0.42, 1.2); F.sweep(0.0, 150.0, 40.0, 0.5, 1.1)
			for i in 9: F.air(0.05 + i * 0.033, "mid", 760.0 - 45.0 * i, 0.5 * (1.0 - i * 0.08), 0.004, 0.032)      # it flutters like lips
			_bits(6, 0.015, 0.022, 1500.0, 3600.0, 0.12, 0.10); F.air(0.02, "low", 400.0, 0.9, 0.004, 0.6); F.air(0.03, "mid", 560.0, 0.6, 0.01, 0.95, {"bend": [[0.0, 1.3], [0.2, 1.0], [0.8, 0.6]]}); F.sweep(0.2, 480.0, 240.0, 0.13, 0.36); F.air(0.2, "mid", 560.0, 0.34, 0.015, 0.45)
			return await F.bake(0.88, {"drive": 2.8, "peak": 0.97})
		"pop": F.sweep(0.0, 760.0, 260.0, 0.07, 0.9); F.air(0.0, "mid", 1900.0, 0.6, 0.001, 0.04); return await F.bake(0.12, {"fast": 1})
		"bigboom":
			F.air(0.0, "all", 2000.0, 1.0, 0.0006, 0.05); _bark(1250.0, 0.32, 1.2); F.sweep(0.0, 420.0, 90.0, 0.7, 1.1); F.sweep(0.0, 120.0, 27.0, 1.1, 1.0); F.air(0.01, "low", 400.0, 1.1, 0.003, 1.1); F.air(0.02, "mid", 600.0, 0.7, 0.01, 1.7, {"bend": [[0.0, 1.3], [0.3, 1.0], [1.4, 0.6]]})
			_bits(14, 0.18, 0.07, 380.0, 1900.0, 0.13, 0.20); F.air(0.22, "mid", 480.0, 0.4, 0.03, 0.4); return await F.bake(1.55, {"drive": 2.6, "peak": 0.98})
		# ---------------------------------------------- hands on the gun
		"load":                                                  # the shell slides down the pipe (rising), seats with a CLUNK, the lid snaps behind it
			F.air(0.0, "thin", 900.0, 0.5, 0.01, 0.07, {"bend": [[0.0, 0.7], [0.07, 1.6]]}); var t := 0.062; F.sweep(t, 900.0, 240.0, 0.10, 1.0); F.sweep(t, 210.0, 75.0, 0.16, 0.9); F.air(t, "mid", 800.0, 0.8, 0.001, 0.05)
			F.strike(t, 523.0 * u, 0.26, 0.42); F.strike(t, 1244.0 * u, 0.16, 0.24); F.strike(t + 0.105, 1760.0, 0.10, 0.34); F.strike(t + 0.105, 2637.0, 0.16, 0.22); F.air(t + 0.105, "high", 3200.0, 0.4, 0.0008, 0.018); return await F.bake(0.42, {"drive": 1.0, "peak": 0.9})
		"take": F.air(0.0, "mid", 1300.0, 0.35, 0.004, 0.035); F.sweep(0.006, 420.0, 840.0, 0.075, 0.8); F.strike(0.035, 1568.0, 0.11, 0.26); F.strike(0.0, 640.0, 0.05, 0.3); return await F.bake(0.15, {"fast": 1})
		"cock": F.strike(0.0, 1480.0, 0.05, 0.5); F.air(0.0, "high", 3000.0, 0.3, 0.0008, 0.012); F.strike(0.055, 2093.0, 0.09, 0.5); F.air(0.055, "high", 3600.0, 0.3, 0.0008, 0.014); return await F.bake(0.16, {"fast": 1})
		"no": F.strike(0.0, 640.0, 0.06, 0.4); _tone(0.0, 311.0, 0.05, 0.5, 0.05); _tone(0.0, 622.0, 0.05, 0.35, 0.05); _tone(0.1, 262.0, 0.07, 0.55, 0.06); _tone(0.1, 524.0, 0.07, 0.4, 0.06); return await F.bake(0.26, {"fast": 1})
		"clank": F.strike(0.0, 466.0, 0.34, 0.5); F.strike(0.0, 1130.0, 0.24, 0.4); F.strike(0.0, 1790.0, 0.16, 0.25); F.sweep(0.0, 700.0, 180.0, 0.12, 0.9); F.sweep(0.0, 170.0, 70.0, 0.16, 0.8); F.air(0.0, "mid", 1000.0, 0.6, 0.001, 0.05); F.strike(0.11, 1560.0, 0.1, 0.2); return await F.bake(0.42, {"drive": 1.0, "peak": 0.9})
		"lift": F.air(0.0, "thin", 620.0, 0.5, 0.03, 0.12, {"bend": [[0.0, 0.8], [0.14, 1.5]]}); F.strike(0.0, 880.0, 0.08, 0.35); F.strike(0.07, 1244.0, 0.12, 0.3); _tone(0.02, 196.0, 0.08, 0.3, 0.1); return await F.bake(0.28, {"fast": 1})
		"wind":                                                  # a ratchet, each tooth a little higher
			for i in 8: F.strike(i * 0.052, 1180.0 * pow(1.06, i), 0.035, 0.6); F.air(i * 0.052, "high", 3000.0, 0.16, 0.0008, 0.012); F.strike(i * 0.052 + 0.014, 760.0 * pow(1.06, i), 0.03, 0.3)
			F.strike(0.44, 2093.0, 0.22, 0.45); return await F.bake(0.62, {"fast": 1})
		"step": F.sweep(0.0, [460.0, 540.0, 410.0][v], 190.0, 0.035, 0.8); F.air(0.0, "mid", [800.0, 960.0, 700.0][v], 0.5, 0.001, 0.022); F.strike(0.0, [310.0, 350.0, 280.0][v], 0.05, 0.3); return await F.bake(0.07, {"fast": 1, "half": 1})
		"coal":                                                  # scrape, rattle, and the fire says thank you
			F.air(0.0, "high", 2400.0, 0.5, 0.025, 0.10); _bits(8, 0.11, 0.018, 420.0, 1500.0, 0.045, 0.42); F.sweep(0.13, 520.0, 190.0, 0.1, 0.7); F.air(0.2, "mid", 560.0, 0.9, 0.05, 0.34, {"bend": [[0.0, 0.7], [0.12, 1.5], [0.4, 0.8]]}); F.air(0.2, "low", 380.0, 0.9, 0.05, 0.45); return await F.bake(0.66, {"fast": 1})
		"knock": F.strike(0.0, 720.0 * u, 0.07, 0.7); F.strike(0.0, 1180.0 * u, 0.04, 0.4); F.sweep(0.0, 560.0, 210.0, 0.05, 0.8); F.air(0.0, "mid", 1400.0, 0.3, 0.0008, 0.02); return await F.bake(0.13, {"fast": 1})
		"mended": F.strike(0.0, 720.0, 0.06, 0.7); F.strike(0.085, 720.0, 0.06, 0.7); F.air(0.0, "mid", 1400.0, 0.3, 0.0008, 0.02); F.air(0.085, "mid", 1400.0, 0.3, 0.0008, 0.02); F.strike(0.17, 1046.5, 0.3, 0.5); F.strike(0.17, 1568.0, 0.26, 0.35); F.strike(0.17, 2093.0, 0.2, 0.2); return await F.bake(0.42, {"fast": 1})
		"hook": F.air(0.0, "thin", 1500.0, 0.6, 0.02, 0.09, {"bend": [[0.0, 0.8], [0.1, 1.9]]}); F.strike(0.1, 740.0, 0.16, 0.6); F.strike(0.1, 1865.0, 0.12, 0.35); F.sweep(0.1, 600.0, 200.0, 0.06, 0.6); return await F.bake(0.28, {"fast": 1})
		# ---------------------------------------------- shovel and bat
		"swing": F.air(0.0, "mid", 950.0 * u, 0.9, 0.055, 0.11, {"bend": [[0.0, 0.6], [0.085, 1.9], [0.2, 0.7]]}); F.air(0.03, "thin", 1500.0, 0.3, 0.04, 0.07, {"bend": [[0.0, 0.7], [0.06, 1.7], [0.12, 1.0]]}); return await F.bake(0.22, {"fast": 1})
		"whack":                                                 # the flat of the shovel: a dull blow with a pan around it
			F.air(0.0, "all", 2200.0, 0.7, 0.0006, 0.03); _bark(1300.0 * u, 0.09, 0.9); F.sweep(0.0, 380.0, 100.0, 0.15, 1.0); F.strike(0.0, 784.0 * u, 0.24, 0.42); F.strike(0.0, 1290.0 * u, 0.18, 0.28); F.strike(0.0, 2140.0 * u, 0.10, 0.12); return await F.bake(0.32, {"drive": 2.3, "peak": 0.96})
		"bat":                                                   # the best noise a pan can make: one knows at once that this went home
			F.air(0.0, "all", 3000.0, 0.9, 0.0005, 0.02); F.sweep(0.0, 1500.0, 420.0, 0.09, 0.9); F.sweep(0.0, 300.0, 90.0, 0.16, 0.9)
			for q: Array in [[587.0, 0.7, 0.5], [1174.0, 0.55, 0.45], [1763.0, 0.42, 0.3], [2960.0, 0.25, 0.16]]: F.strike(0.0, q[0], q[1], q[2]); F.strike(0.0, q[0] * 1.006, q[1], q[2] * 0.6)
			F.air(0.02, "thin", 1400.0, 0.25, 0.02, 0.3, {"bend": [[0.0, 0.8], [0.3, 2.4]]}); return await F.bake(0.62, {"drive": 2.6, "peak": 0.98})
		# ---------------------------------------------- hits and bursts
		"hit": F.air(0.0, "mid", 1700.0 * u, 0.9, 0.0008, 0.045); F.sweep(0.0, 1350.0 * u, 380.0, 0.06, 1.0); F.sweep(0.0, 330.0, 120.0, 0.10, 0.8); F.air(0.02, "thin", 900.0, 0.5, 0.004, 0.05, {"bend": [[0.0, 1.6], [0.06, 0.6]]}); return await F.bake(0.16, {"drive": 1.2, "peak": 0.92})
		"thunk": F.sweep(0.0, 980.0 * u, 300.0, 0.10, 1.0); F.sweep(0.0, 240.0, 84.0, 0.2, 1.0); F.air(0.0, "mid", 760.0, 0.9, 0.001, 0.07); F.strike(0.0, 466.0 * u, 0.2, 0.36); F.strike(0.0, 733.0 * u, 0.14, 0.2); return await F.bake(0.28, {"drive": 1.5, "peak": 0.93})
		"kill":                                                  # it swells for a blink (up), bursts (down), and bits of it land
			F.sweep(0.0, 520.0 * u, 1250.0 * u, 0.045, 0.6); F.air(0.035, "all", 1900.0, 0.9, 0.0008, 0.05); F.sweep(0.035, 1100.0 * u, 260.0, 0.15, 1.1); F.sweep(0.035, 260.0, 62.0, 0.26, 1.0); F.air(0.05, "thin", 1000.0 * u, 0.7, 0.01, 0.12, {"bend": [[0.0, 1.7], [0.12, 0.6]]})
			_bits(6, 0.13, 0.042, 460.0, 1500.0, 0.06, 0.32); F.strike(0.30 + v * 0.03, 880.0 * u, 0.09, 0.22); return await F.bake(0.50, {"drive": 1.5, "peak": 0.95})
		"bigkill":
			F.sweep(0.0, 300.0, 900.0, 0.07, 0.6); F.air(0.06, "all", 1700.0, 1.0, 0.0008, 0.09); F.sweep(0.06, 980.0, 200.0, 0.3, 1.1); F.sweep(0.06, 180.0, 36.0, 0.75, 1.0); F.air(0.06, "low", 420.0, 1.0, 0.002, 0.55); F.air(0.07, "mid", 700.0, 0.6, 0.004, 0.9)
			_bits(13, 0.18, 0.05, 340.0, 1500.0, 0.10, 0.34); F.strike(0.82, 587.0, 0.22, 0.3); F.strike(0.82, 1480.0, 0.14, 0.2); return await F.bake(1.05, {"drive": 1.9, "peak": 0.97})
		"burst": F.air(0.0, "all", 2400.0, 1.0, 0.0006, 0.07); F.sweep(0.0, 1250.0, 300.0, 0.15, 1.0); F.sweep(0.0, 260.0, 70.0, 0.24, 0.9); _bits(10, 0.03, 0.02, 2200.0, 4600.0, 0.06, 0.2); return await F.bake(0.42, {"drive": 1.5, "peak": 0.94})
		"ram":                                                   # a pumpkin against planks
			_bark(980.0 * u, 0.17, 1.1); F.sweep(0.0, 190.0, 50.0, 0.34, 1.0); F.air(0.0, "low", 520.0, 0.9, 0.001, 0.2); F.strike(0.0, 415.0 * u, 0.16, 0.4); F.strike(0.012, 587.0 * u, 0.12, 0.3); _bits(6, 0.05, 0.03, 380.0, 950.0, 0.07, 0.34); return await F.bake(0.5, {"drive": 1.8, "peak": 0.96})
		"crash":
			F.air(0.0, "all", 1900.0, 1.0, 0.0008, 0.11); _bark(1060.0, 0.26, 1.2); F.sweep(0.0, 140.0, 34.0, 0.6, 1.0); F.air(0.0, "low", 430.0, 1.0, 0.001, 0.5); F.air(0.0, "mid", 680.0, 0.55, 0.001, 0.95); _bits(16, 0.03, 0.045, 330.0, 2100.0, 0.13, 0.3); F.strike(0.0, 494.0, 0.5, 0.25); F.strike(0.0, 1210.0, 0.34, 0.2); return await F.bake(1.0, {"drive": 1.9, "peak": 0.97})
		"crunch":
			for i in 4: F.air(i * 0.046, "thin", F.r(800, 1700), 0.9, 0.001, 0.035); F.sweep(i * 0.046, F.r(700, 950), 300.0, 0.04, 0.6)
			return await F.bake(0.25, {"drive": 1.1, "peak": 0.9})
		"splat": F.air(0.0, "thin", 900.0, 1.0, 0.002, 0.13, {"bend": [[0.0, 2.1], [0.1, 0.55]]}); F.sweep(0.0, 820.0, 220.0, 0.1, 0.9); F.air(0.05, "mid", 560.0, 0.5, 0.01, 0.12); F.strike(0.1, 1244.0, 0.04, 0.2); F.strike(0.15, 932.0, 0.04, 0.2); return await F.bake(0.26, {"fast": 1})
		"stab": F.sweep(0.0, 900.0, 240.0, 0.07, 0.9); F.air(0.0, "mid", 1400.0, 0.7, 0.001, 0.04); F.strike(0.0, 330.0, 0.14, 0.5)
		"zap":
			for i in 8: F.air(i * 0.02, "high", F.r(2300, 5200), 0.8, 0.001, 0.018); F.sweep(i * 0.02, F.r(900, 2400), F.r(500, 900), 0.02, 0.5)
			F.sweep(0.0, 1900.0, 360.0, 0.2, 0.4); return await F.bake(0.3, {"drive": 1.4, "peak": 0.9})
		"whoosh": F.air(0.0, "mid", 480.0, 1.0, 0.06, 0.4, {"bend": [[0.0, 0.7], [0.1, 1.7], [0.5, 0.8]]}); F.air(0.0, "low", 400.0, 0.9, 0.07, 0.4); _bits(4, 0.14, 0.07, 1400.0, 2800.0, 0.03, 0.18); return await F.bake(0.55, {"fast": 1})
		"hiss": F.air(0.0, "high", 3800.0, 0.9, 0.008, 0.5); F.air(0.0, "mid", 1500.0, 0.5, 0.01, 0.22, {"bend": [[0.0, 1.4], [0.25, 0.7]]}); return await F.bake(0.55, {"fast": 1})
		"steam": F.air(0.0, "high", 3000.0, 0.8, 0.02, 0.9); F.air(0.0, "mid", 1300.0, 0.7, 0.03, 0.7); F.air(0.0, "mid", 620.0, 0.5, 0.03, 0.4); return await F.bake(0.95, {"fast": 1})
		"tink": F.strike(0.0, 1660.0, 0.28, 0.6); F.strike(0.0, 2740.0, 0.18, 0.35); F.strike(0.0, 830.0, 0.12, 0.35); F.air(0.0, "high", 3500.0, 0.3, 0.0008, 0.012); F.sweep(0.01, 2400.0, 1100.0, 0.16, 0.12); return await F.bake(0.32, {"fast": 1})
		"fork": for i in 2: _tone(0.0, [1865.0, 2793.0][i], 0.7, [0.5, 0.16][i], 0.1, {"bend": [[0.0, 1.0], [0.25, 0.94], [0.8, 0.52]]})
		"egg": _tone(0.0, 1396.0, 0.55, 0.5, 0.08, {"bend": [[0.0, 1.0], [0.62, 0.42]]}); _tone(0.0, 2792.0, 0.5, 0.1, 0.08, {"bend": [[0.0, 1.0], [0.62, 0.42]]}); return await F.bake(0.66, {"fast": 1})
		# ---------------------------------------------- money, paper, wood
		"coin": F.strike(0.0, 1568.0, 0.07, 0.5); F.strike(0.0, 3340.0, 0.05, 0.2); F.strike(0.045, 2093.0, 0.22, 0.5); F.strike(0.045, 4180.0, 0.1, 0.14); return await F.bake(0.26, {"fast": 1})
		"got":
			for i in 4: var h: float = [523.25, 659.25, 784.0, 1046.5][i]; F.strike(i * 0.066, h, 0.5 if i == 3 else 0.16, 0.5); F.strike(i * 0.066, h * 3.0, 0.1, 0.12); F.strike(i * 0.066, h * 2.0, 0.2, 0.2)
			return await F.bake(0.6, {"fast": 1})
		"click": F.strike(0.0, 1244.0, 0.035, 0.6); F.air(0.0, "high", 3000.0, 0.3, 0.0006, 0.008); F.strike(0.016, 830.0, 0.03, 0.3); return await F.bake(0.06, {"fast": 1})
		"steal":                                                 # three coins that go away
			for i in 3: F.strike(i * 0.075, [2093.0, 1865.0, 1568.0][i], 0.09, 0.5)
			F.sweep(0.2, 1300.0, 520.0, 0.16, 0.5); return await F.bake(0.38, {"fast": 1})
		"bell": for q: Array in [[587.0, 1.3, 0.5], [1409.0, 0.9, 0.4], [1985.0, 0.6, 0.25], [3170.0, 0.35, 0.16]]: F.strike(0.0, q[0], q[1], q[2])
		"gulp":                                                  # something very large swallows: a mouth opens, shuts, a long way down, and a small burp
			F.air(0.0, "low", 420.0, 0.7, 0.3, 0.12, {"bend": [[0.0, 0.5], [0.34, 1.7]]}); F.air(0.0, "thin", 600.0, 0.6, 0.3, 0.1, {"bend": [[0.0, 0.6], [0.34, 1.6]]}); F.air(0.36, "all", 1100.0, 0.9, 0.0008, 0.05); F.sweep(0.36, 900.0, 260.0, 0.16, 1.2); F.sweep(0.36, 240.0, 38.0, 0.7, 1.1)
			for i in 4: F.sweep(0.52 + i * 0.1, 520.0 - i * 70.0, 300.0 - i * 40.0, 0.09, 0.6 - i * 0.08)
			for i in 9: F.air(1.24 + i * 0.03, "thin", 520.0 - 18.0 * i, 0.7 * (1.0 - i * 0.07), 0.003, 0.03); F.sweep(1.24 + i * 0.03, 420.0, 300.0, 0.025, 0.5)
			return await F.bake(1.6, {"drive": 1.7, "peak": 0.97})
		# ---------------------------------------------- what the train says
		"whistle":                                               # three pipes that never agreed, spit first, then steam
			for q: Array in [[0.0, 0.17], [0.27, 0.62]]:
				F.air(q[0], "high", 2600.0, 0.5, 0.004, 0.06); F.air(q[0], "thin", 1400.0, 0.3, 0.03, q[1] + 0.2)
				for h: float in [587.0, 740.0, 893.0]: for o: Array in [[1.0, 0.42], [2.0, 0.16], [3.0, 0.07]]: _tone(q[0], h * o[0], q[1], o[1], 0.16, {"bend": [[0.0, 0.90], [0.06, 1.0], [q[1], 1.0], [q[1] + 0.16, 0.93]]})
			return await F.bake(1.12, {"drive": 0.9, "peak": 0.9})
		"horn":                                                  # danger on the line: two short ones, low and rough
			for t: float in [0.0, 0.3]: for h: float in [311.0, 392.0, 466.0]: for o: Array in [[1.0, 0.4], [2.0, 0.3], [3.0, 0.2], [4.0, 0.1]]: _tone(t, h * o[0], 0.17 if t == 0.0 else 0.34, o[1], 0.07, {"bend": [[0.0, 0.94], [0.04, 1.0], [0.3, 0.995]]})
			return await F.bake(0.78, {"drive": 1.6, "peak": 0.92})
		# ---------------------------------------------- what goes on for as long as it lasts
		"chug":                                                  # four strokes of two cylinders that are not quite the same
			for i in 4: var g: float = [1.0, 0.62, 0.85, 0.56][i]; F.air(i * 0.18, "mid", [620.0, 700.0, 580.0, 720.0][i], 0.85 * g, 0.012, 0.13, {"bend": [[0.0, 1.5], [0.05, 1.0], [0.14, 0.7]]}); F.air(i * 0.18, "low", 380.0, 0.9 * g, 0.012, 0.15); F.air(i * 0.18, "high", 2600.0, 0.14 * g, 0.008, 0.05); F.strike(i * 0.18 + 0.09, 1250.0, 0.03, 0.10)
			return await F.bake(0.72, {"loop": 1, "fast": 1, "half": 1})
		"rails":                                                 # wheels: an even hum, and every rail's end: ta-tam, ta-tam
			F.lay(0.0, F.raw.mid, 0.42, 0.10, {"env": [[0.0, 0.10], [2.4, 0.10]]}); F.lay(0.0, F.raw.low, 0.9, 0.16, {"env": [[0.0, 0.16], [2.4, 0.16]]})
			for i in 3: for j in 4: var t: float = 0.06 + i * 0.64 + [0.0, 0.085, 0.30, 0.385][j]; F.sweep(t, [820.0, 690.0, 780.0, 640.0][j] * (1.0 + 0.03 * i), 300.0, 0.035, [0.5, 0.62, 0.3, 0.38][j]); F.air(t, "mid", 1100.0, [0.16, 0.2, 0.1, 0.12][j], 0.001, 0.025); F.strike(t, 1480.0 + 60.0 * i, 0.06, 0.06)
			return await F.bake(1.92, {"loop": 1, "seam": 0.25, "fast": 1, "half": 1})
		"roll":                                                  # the runaway bale: it thuds round and round
			F.lay(0.0, F.raw.low, 1.0, 0.3, {"env": [[0.0, 0.3], [1.2, 0.3]]}); for i in 3: F.sweep(0.04 + i * 0.3, 640.0 - 60.0 * i, 220.0, 0.14, 0.9); F.sweep(0.04 + i * 0.3, 170.0, 70.0, 0.2, 0.9); F.air(0.04 + i * 0.3, "mid", 800.0, 0.5, 0.01, 0.12)
			return await F.bake(0.9, {"loop": 1, "seam": 0.12, "fast": 1, "half": 1})
		"thresher":                                              # Aunt Thresher's motor: rattling, coughing once in a while
			for i in 24: var g: float = 0.35 if i in [13, 14] else 1.0 if i % 4 == 0 else 0.7; F.sweep(i * 0.05, F.r(430, 560), 210.0, 0.045, 0.8 * g); F.air(i * 0.05, "mid", F.r(700, 1100), 0.45 * g, 0.002, 0.035); if i % 3 == 0: F.strike(i * 0.05 + 0.02, F.r(1700, 2600), 0.04, 0.16)
			return await F.bake(1.2, {"loop": 1, "fast": 1, "half": 1})
		"fire":
			F.lay(0.0, F.raw.mid, 0.5, 0.22, {"env": [[0.0, 0.2], [0.5, 0.3], [0.9, 0.18], [1.7, 0.2]]}); for i in 16: F.strike(F.r(0.02, 1.25), F.r(900, 3200), 0.02, F.r(0.15, 0.5))
			return await F.bake(1.3, {"loop": 1, "seam": 0.25, "fast": 1, "half": 1})
		"boil":
			F.lay(0.0, F.raw.high, 0.8, 0.3, {"env": [[0.0, 0.3], [1.5, 0.3]]}); _tone(0.0, 1244.0, 1.5, 0.1, 0.1); _tone(0.0, 1260.0, 1.5, 0.1, 0.1); for i in 12: F.strike(F.r(0.05, 1.1), F.r(600, 1300), 0.05, 0.35)
			return await F.bake(1.2, {"loop": 1, "seam": 0.2, "fast": 1})
	return await F.bake({"fork": 0.82, "bell": 1.2, "stab": 0.2}.get(k, 0.5), {"fast": 1})
