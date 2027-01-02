extends Node
## All noises, made in code while one looks at the title (sound/forge.gd mixes them). Stand-ins of FRAME, but the gun is meant. The SOUND builder keeps:
##   setup(args)   make(usec) -> true when all are there     play(name, place or null, strong 0..1)     loop(name, 0..1 how loud, pitch)     tick(dt, game)     has(name)     NAMES: RECIPES
const Forge := preload("res://sound/forge.gd")
const POOL := 16
## name -> [dB, how much the pitch varies, s before the same may sound again]
const RECIPES := {"boom": [0.0, 0.05, 0.03], "belch": [0.0, 0.07, 0.03], "hit": [-5.0, 0.12, 0.02], "thunk": [-4.0, 0.08, 0.02], "whack": [-2.0, 0.08, 0.03], "bat": [1.0, 0.03, 0.05], "kill": [-2.0, 0.10, 0.03], "bigkill": [1.0, 0.05, 0.08], "take": [-9.0, 0.06, 0.03], "load": [-2.0, 0.04, 0.03], "no": [-10.0, 0.0, 0.1], "clank": [-4.0, 0.06, 0.04], "coal": [-4.0, 0.06, 0.05], "wind": [-9.0, 0.03, 0.1], "swing": [-7.0, 0.08, 0.05], "hiss": [-7.0, 0.05, 0.05], "knock": [-7.0, 0.10, 0.03], "mended": [-5.0, 0.02, 0.05], "ram": [-1.0, 0.06, 0.04], "crash": [2.0, 0.04, 0.08], "crunch": [-5.0, 0.12, 0.04], "splat": [-5.0, 0.10, 0.04], "stab": [-5.0, 0.07, 0.04], "zap": [-6.0, 0.10, 0.05], "burst": [-3.0, 0.08, 0.05], "whoosh": [-7.0, 0.06, 0.08], "bell": [-5.0, 0.01, 0.2], "pop": [-9.0, 0.08, 0.03], "bigboom": [3.0, 0.02, 0.1], "got": [-6.0, 0.0, 0.05], "coin": [-13.0, 0.06, 0.03], "tink": [-6.0, 0.10, 0.03], "ouch": [-2.0, 0.08, 0.1], "fall": [-4.0, 0.03, 0.3], "whistle": [-5.0, 0.01, 0.4], "horn": [-4.0, 0.0, 0.5], "click": [-14.0, 0.02, 0.02], "hook": [-6.0, 0.05, 0.05], "steal": [-6.0, 0.04, 0.1], "down": [-3.0, 0.0, 0.5], "gulp": [2.0, 0.0, 1.0]}
const SAME := {"lift": "clank", "eat": "crunch", "cluck": "pop", "buy": "got", "back": "got"}
const LOOPS := ["chug", "rails", "boil"]
## a phone's speaker plays next to nothing below 350 Hz (tools/ears.py): what must be felt gets a bark up there too. name -> [how much, Hz it begins at, s]
const BARK := {"boom": [1.5, 1150.0, 0.16], "belch": [1.5, 820.0, 0.22], "bigboom": [1.3, 900.0, 0.3], "hit": [1.1, 1300.0, 0.07], "thunk": [0.9, 900.0, 0.09], "kill": [0.9, 1000.0, 0.14], "bigkill": [1.3, 950.0, 0.25], "ram": [1.2, 800.0, 0.16], "crash": [1.2, 800.0, 0.25], "whack": [0.9, 1250.0, 0.09], "bat": [0.6, 1500.0, 0.1], "no": [1.0, 620.0, 0.14], "pop": [0.8, 1100.0, 0.06], "load": [0.5, 900.0, 0.1], "burst": [0.9, 1200.0, 0.14], "gulp": [0.8, 620.0, 0.3], "clank": [0.7, 1100.0, 0.12]}
var waves := {}
var muted := false
var _f: RefCounted
var _pool: Array[AudioStreamPlayer] = []
var _loops := {}
var _last := {}
var _going := false
var _ready := false
var _next := 0
var missing := {}
var _beat := 0.0
func setup(a: Dictionary) -> void:
	muted = (a.has("mute") or a.has("blank")) and not a.has("waves"); for i in POOL: _pool.append(_one())
	for k: String in LOOPS: _loops[k] = [_one(), 0.0]
func _one() -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.playback_type = AudioServer.PLAYBACK_TYPE_SAMPLE if OS.has_feature("web") else AudioServer.PLAYBACK_TYPE_STREAM; add_child(p); return p
func has(n: String) -> bool: return RECIPES.has(n) or SAME.has(n)
func make(usec: int) -> bool:
	if muted: return true
	if not _going: _going = true; _f = Forge.new(); _f.budget = usec; _all()
	return _ready
func _all() -> void:
	_f.start(); await _f.ready_raw(); for k: String in RECIPES.keys() + LOOPS: waves[k] = await _wave(k); await _f.rest()
	_ready = true
func play(n: String, at: Variant = null, strong := 1.0) -> void:
	n = SAME.get(n, n); if muted: return
	if not RECIPES.has(n): if not missing.has(n): missing[n] = true; print("NO SOUND ", n)
	if not waves.has(n): return
	var r: Array = RECIPES[n]; var now := Time.get_ticks_msec() * 0.001; if now - _last.get(n, -9.0) < r[2]: return
	_last[n] = now; var p: AudioStreamPlayer = _pool[_next]; for i in POOL: if not _pool[(_next + i) % POOL].playing: p = _pool[(_next + i) % POOL]; break
	_next = (_next + 1) % POOL; p.stream = waves[n]; p.volume_db = float(r[0]) - 5.0 + linear_to_db(clampf(strong, 0.05, 1.5)); p.pitch_scale = 1.0 + randf_range(-r[1], r[1]); p.play()
func loop(n: String, loud: float, pitch := 1.0) -> void:
	if muted or not waves.has(n): return
	var q: Array = _loops[n]; var p: AudioStreamPlayer = q[0]; if loud < 0.02: if p.playing: p.stop()
	if loud < 0.02: return
	if not p.playing: p.stream = waves[n]; p.play()
	p.volume_db = linear_to_db(loud) - 8.0; p.pitch_scale = clampf(pitch, 0.5, 2.0)
func tick(dt: float, g: Node) -> void:
	_beat -= dt; if _beat > 0.0: return
	_beat = 0.1; var v: float = g.speed / 14.0; loop("chug", 0.5 * clampf(v, 0.0, 1.0), clampf(0.55 + 0.45 * v, 0.5, 1.6)); loop("rails", 0.32 * clampf(v, 0.0, 1.2), 1.0 + 0.3 * g.land.tunnel); loop("boil", 0.55 if g.S.phase == "fight" and g.S.heat() == "red" else 0.0)
# ------------------------------------------------------------------ recipes: strike (a ringing tone), air (a breath), see forge.gd
func _wave(k: String) -> AudioStreamWAV:
	var f := _f; var sweep := func(t: float, a: float, b: float, secs: float, g: float) -> void: f.lay(t, f.raw.sine, a * 256.0 / 22050.0, g, {"env": [[0.0, g], [secs * 0.25, g * 0.8], [secs, 0.0]], "bend": [[0.0, 1.0], [secs * 0.3, lerpf(1.0, b / a, 0.75)], [secs, b / a]]})
	if BARK.has(k): var b: Array = BARK[k]; sweep.call(0.0, b[1], b[1] * 0.36, b[2], 0.75 * b[0]); f.air(0.0, "mid", b[1] * 0.85, 0.9 * b[0], 0.001, b[2] * 0.7)
	match k:
		"boom": sweep.call(0.0, 210.0, 42.0, 0.42, 1.0); sweep.call(0.0, 120.0, 58.0, 0.22, 0.6); f.air(0.0, "all", 1600.0, 0.55, 0.001, 0.09); f.air(0.005, "low", 420.0, 0.9, 0.002, 0.34); f.strike(0.0, 610.0, 0.16, 0.20); f.strike(0.0, 927.0, 0.11, 0.12); f.strike(0.30, 2400.0, 0.20, 0.05); f.strike(0.36, 3100.0, 0.14, 0.03); return await f.bake(0.72, {"drive": 1.6, "peak": 0.92})
		"belch":
			sweep.call(0.0, 150.0, 46.0, 0.5, 1.0)
			f.air(0.0, "mid", 700.0, 0.7, 0.002, 0.20)
			f.air(0.01, "low", 300.0, 1.0, 0.004, 0.4)
			for i in 6: f.strike(0.02 + i * 0.022, f.r(1500, 3600), 0.13, 0.07)
			return await f.bake(0.75, {"drive": 1.8, "peak": 0.92})
		"hit": sweep.call(0.0, 340.0, 120.0, 0.09, 0.8); f.air(0.0, "mid", 1500.0, 0.8, 0.001, 0.07); f.air(0.01, "high", 3600.0, 0.25, 0.001, 0.05); return await f.bake(0.16, {"drive": 1.0})
		"thunk": sweep.call(0.0, 190.0, 80.0, 0.16, 1.0); f.air(0.0, "low", 600.0, 0.7, 0.001, 0.10); f.strike(0.0, 410.0, 0.12, 0.2); return await f.bake(0.25, {"drive": 1.0})
		"whack": f.strike(0.0, 760.0, 0.20, 0.5); f.strike(0.0, 1190.0, 0.14, 0.3); sweep.call(0.0, 300.0, 90.0, 0.12, 0.9); f.air(0.0, "all", 2200.0, 0.5, 0.001, 0.05); return await f.bake(0.3, {"drive": 1.2})
		"bat": f.strike(0.0, 620.0, 0.5, 0.6); f.strike(0.0, 1240.0, 0.34, 0.4); f.strike(0.0, 1875.0, 0.22, 0.25); sweep.call(0.0, 420.0, 110.0, 0.14, 1.0); f.air(0.0, "all", 2600.0, 0.6, 0.001, 0.06); return await f.bake(0.6, {"drive": 1.0, "peak": 0.95})
		"kill":
			sweep.call(0.0, 420.0, 900.0, 0.07, 0.5)
			sweep.call(0.05, 260.0, 60.0, 0.24, 1.0)
			f.air(0.04, "mid", 1100.0, 0.9, 0.002, 0.16)
			for i in 6: f.strike(0.09 + i * 0.035 + f.r(0, 0.02), f.r(500, 1500), 0.07, 0.16)
			return await f.bake(0.5, {"drive": 1.1})
		"bigkill":
			sweep.call(0.0, 180.0, 34.0, 0.7, 1.0)
			f.air(0.0, "low", 380.0, 1.0, 0.002, 0.55)
			f.air(0.0, "mid", 1300.0, 0.6, 0.001, 0.2)
			for i in 11: f.strike(0.1 + i * 0.05 + f.r(0, 0.04), f.r(300, 1300), 0.10, 0.18)
			return await f.bake(1.0, {"drive": 1.5, "peak": 0.95})
		"take": sweep.call(0.0, 420.0, 760.0, 0.07, 0.7); f.strike(0.02, 1900.0, 0.08, 0.2); return await f.bake(0.14)
		"load": f.strike(0.0, 330.0, 0.16, 0.5); f.air(0.0, "mid", 900.0, 0.5, 0.001, 0.05); f.strike(0.085, 520.0, 0.3, 0.6); f.strike(0.085, 1370.0, 0.2, 0.35); f.strike(0.085, 2210.0, 0.14, 0.2); sweep.call(0.085, 220.0, 90.0, 0.1, 0.8); return await f.bake(0.42, {"drive": 0.8})
		"no": sweep.call(0.0, 190.0, 150.0, 0.1, 0.8); sweep.call(0.12, 150.0, 115.0, 0.14, 0.8); return await f.bake(0.3)
		"clank": f.strike(0.0, 430.0, 0.3, 0.5); f.strike(0.0, 1130.0, 0.22, 0.35); f.strike(0.0, 1790.0, 0.16, 0.2); sweep.call(0.0, 160.0, 70.0, 0.14, 0.9); return await f.bake(0.42, {"drive": 0.8})
		"coal":
			f.air(0.0, "high", 2600.0, 0.5, 0.03, 0.13)
			for i in 7: f.strike(0.16 + f.r(0, 0.12), f.r(280, 800), 0.05, 0.25)
			f.air(0.2, "low", 300.0, 1.0, 0.05, 0.45)
			return await f.bake(0.75)
		"wind":
			for i in 7: f.strike(i * 0.055, 1500.0 + 60.0 * i, 0.04, 0.5)
			return await f.bake(0.5)
		"swing": f.air(0.0, "mid", 900.0, 0.9, 0.06, 0.12, {"bend": [[0.0, 0.7], [0.09, 1.7], [0.22, 0.8]]}); return await f.bake(0.26)
		"hiss": f.air(0.0, "high", 3800.0, 0.9, 0.01, 0.5); f.air(0.0, "mid", 1400.0, 0.3, 0.01, 0.2); return await f.bake(0.6)
		"knock": f.strike(0.0, 640.0, 0.08, 0.7); f.strike(0.0, 1020.0, 0.05, 0.4); sweep.call(0.0, 240.0, 130.0, 0.05, 0.7); return await f.bake(0.14)
		"mended": f.strike(0.0, 660.0, 0.09, 0.6); f.strike(0.09, 880.0, 0.10, 0.6); f.strike(0.18, 1320.0, 0.3, 0.6); return await f.bake(0.5)
		"ram":
			sweep.call(0.0, 150.0, 45.0, 0.3, 1.0)
			f.air(0.0, "low", 500.0, 0.9, 0.001, 0.18)
			for i in 5: f.strike(0.02 + i * 0.03, f.r(260, 700), 0.07, 0.3)
			return await f.bake(0.5, {"drive": 1.4, "peak": 0.95})
		"crash":
			sweep.call(0.0, 120.0, 32.0, 0.6, 1.0)
			f.air(0.0, "low", 400.0, 1.0, 0.001, 0.5)
			f.air(0.0, "all", 1800.0, 0.5, 0.001, 0.15)
			for i in 14: f.strike(0.02 + i * 0.045, f.r(220, 1700), 0.12, 0.22)
			return await f.bake(1.0, {"drive": 1.7, "peak": 0.95})
		"crunch":
			for i in 4: f.air(i * 0.05, "mid", f.r(900, 1700), 0.8, 0.001, 0.035)
			f.strike(0.0, 300.0, 0.06, 0.4)
			return await f.bake(0.26, {"drive": 0.8})
		"splat": f.air(0.0, "mid", 700.0, 1.0, 0.002, 0.12, {"bend": [[0.0, 1.8], [0.1, 0.6]]}); sweep.call(0.0, 260.0, 90.0, 0.1, 0.7); return await f.bake(0.24)
		"stab": f.strike(0.0, 250.0, 0.12, 0.7); f.strike(0.0, 890.0, 0.3, 0.3); f.strike(0.01, 905.0, 0.3, 0.3); f.air(0.0, "mid", 1400.0, 0.6, 0.001, 0.05); return await f.bake(0.4)
		"zap":
			for i in 7: f.air(i * 0.022, "high", f.r(2500, 5200), 0.7, 0.001, 0.02)
			sweep.call(0.0, 1400.0, 300.0, 0.16, 0.35)
			return await f.bake(0.3, {"drive": 1.0})
		"burst":
			sweep.call(0.0, 260.0, 70.0, 0.22, 1.0)
			f.air(0.0, "all", 2000.0, 0.8, 0.001, 0.13)
			for i in 9: f.strike(0.03 + i * 0.02, f.r(2400, 4800), 0.05, 0.12)
			return await f.bake(0.42, {"drive": 1.2})
		"whoosh": f.air(0.0, "low", 380.0, 1.0, 0.07, 0.4); f.air(0.0, "mid", 900.0, 0.4, 0.05, 0.3); return await f.bake(0.6)
		"bell": f.strike(0.0, 440.0, 1.6, 0.5); f.strike(0.0, 1049.0, 1.0, 0.35); f.strike(0.0, 1478.0, 0.7, 0.25); f.strike(0.0, 2390.0, 0.4, 0.15); return await f.bake(1.5)
		"pop": sweep.call(0.0, 300.0, 120.0, 0.07, 0.8); f.air(0.0, "mid", 1900.0, 0.5, 0.001, 0.04); return await f.bake(0.12)
		"bigboom":
			sweep.call(0.0, 130.0, 26.0, 1.1, 1.0)
			f.air(0.0, "low", 300.0, 1.1, 0.002, 1.0)
			f.air(0.0, "all", 1500.0, 0.5, 0.001, 0.25)
			for i in 12: f.strike(0.15 + i * 0.06, f.r(200, 900), 0.12, 0.15)
			return await f.bake(1.6, {"drive": 2.0, "peak": 0.97})
		"got":
			for i in 4: f.strike(i * 0.06, [523.0, 659.0, 784.0, 1047.0][i], 0.35 if i == 3 else 0.14, 0.5)
			return await f.bake(0.65)
		"coin": f.strike(0.0, 1568.0, 0.08, 0.5); f.strike(0.04, 2093.0, 0.2, 0.5); return await f.bake(0.28)
		"tink": f.strike(0.0, 1660.0, 0.28, 0.6); f.strike(0.0, 2740.0, 0.18, 0.35); f.strike(0.0, 620.0, 0.08, 0.3); return await f.bake(0.34)
		"ouch": sweep.call(0.0, 520.0, 250.0, 0.2, 0.9); sweep.call(0.0, 1040.0, 480.0, 0.16, 0.3); f.air(0.0, "low", 500.0, 0.7, 0.001, 0.08); return await f.bake(0.28, {"drive": 1.0})
		"fall": sweep.call(0.0, 1500.0, 330.0, 0.9, 0.7); return await f.bake(0.95)
		"whistle":
			for q: Array in [[0.0, 0.22], [0.3, 0.6]]: for h: float in [622.0, 784.0, 932.0]: f.lay(q[0], f.raw.sine, h * 256.0 / 22050.0, 0.4, {"a": 0.03, "h": q[1], "d": 0.25}); f.air(q[0], "high", 3000.0, 0.14, 0.03, q[1] + 0.2)
			return await f.bake(1.2, {"drive": 0.6})
		"horn":
			for h: float in [233.0, 294.0, 349.0]: f.lay(0.0, f.raw.sine, h * 256.0 / 22050.0, 0.5, {"a": 0.03, "h": 0.55, "d": 0.3}); f.lay(0.0, f.raw.sine, h * 2.0 * 256.0 / 22050.0, 0.2, {"a": 0.03, "h": 0.55, "d": 0.3})
			return await f.bake(1.0, {"drive": 1.6})
		"click": f.strike(0.0, 1100.0, 0.04, 0.6); return await f.bake(0.06)
		"hook": f.air(0.0, "mid", 1500.0, 0.6, 0.02, 0.08); f.strike(0.09, 700.0, 0.14, 0.6); f.strike(0.09, 1700.0, 0.1, 0.3); return await f.bake(0.3)
		"steal": sweep.call(0.0, 900.0, 420.0, 0.14, 0.6); sweep.call(0.13, 700.0, 300.0, 0.18, 0.6); return await f.bake(0.36)
		"down":
			for i in 4: sweep.call(i * 0.2, 330.0 - i * 45.0, 300.0 - i * 50.0, 0.26, 0.8)
			return await f.bake(1.2, {"drive": 1.0})
		"gulp": sweep.call(0.0, 90.0, 220.0, 0.35, 1.0); sweep.call(0.34, 260.0, 40.0, 0.6, 1.0); f.air(0.3, "low", 260.0, 1.0, 0.05, 0.6); return await f.bake(1.2, {"drive": 1.6, "peak": 0.95})
		"chug":
			for i in 4: f.air(i * 0.17, "low", 330.0, 0.9 if i == 0 else 0.55, 0.012, 0.13); f.air(i * 0.17, "mid", 1000.0, 0.22 if i == 0 else 0.12, 0.008, 0.08)
			return await f.bake(0.68, {"loop": true, "peak": 0.6})
		"rails":
			for i in 8: f.strike(0.1 + (i / 2) * 0.48 + (i % 2) * 0.11, f.r(300, 360), 0.05, 0.2)
			f.lay(0.0, f.raw.low, 0.7, 0.16, {"env": [[0.0, 0.16], [2.2, 0.16]]}); return await f.bake(1.92, {"loop": true, "seam": 0.2, "peak": 0.5})
	f.lay(0.0, f.raw.mid, 0.9, 0.5, {"env": [[0.0, 0.5], [1.4, 0.5]]}); for i in 9: f.strike(f.r(0.05, 1.1), f.r(900, 1900), 0.05, 0.3)
	return await f.bake(1.2, {"loop": true, "seam": 0.15, "peak": 0.5})
