extends "res://sound/odd.gd"
## The music: a squeezebox with a slow leak, one gut string, a row of woods, a bowl, somebody humming. All in d without a flat, five beats to the bar, because there are five seats. In every piece the four notes of the mystery are hidden, and every piece stops before the fifth.
func _init() -> void: super(); ALL.merge({"music_day": 2, "music_dusk": 1, "music_night": 1, "music_danger": 1, "music_deep": 1, "score_end": 1, "score_title": 1})
## "62 . 69 . 65" one place per half beat; . goes on, a+b together
func play_(t: float, beat: float, s: String, f: Callable) -> void:
	var i := 0
	for q: String in s.split(" ", false):
		if i % 10 == 0: await rest()
		if q != "." and q != "|": for n: String in q.split("+"): f.call(t + i * beat * 0.5 + r(0.0, 0.012), float(n))
		if q != "|": i += 1
func _music_day(v: int) -> AudioStreamWAV:                        # 5/4, 126 a minute, 12 bars: a walk with one short leg
	var b := 60.0 / 126.0; var bar_ := b * 5.0; var bass := [50, 48, 46, 45, 50, 53, 43, 45, 50, 48, 46, 45] if v == 0 else [53, 52, 50, 45, 46, 48, 50, 50, 53, 52, 46, 45]; var ch := [[62, 65, 69], [60, 64, 67], [58, 62, 65], [57, 61, 64], [62, 65, 69], [60, 65, 69], [58, 62, 67], [57, 61, 64], [62, 65, 69], [60, 64, 67], [58, 62, 65], [57, 61, 64]] if v == 0 else [[60, 65, 69], [60, 64, 67], [57, 62, 65], [57, 61, 64], [58, 62, 65], [60, 64, 67], [57, 62, 65], [57, 62, 65], [60, 65, 69], [60, 64, 67], [58, 62, 65], [57, 61, 64]]
	for k in 12:
		await rest(); var t := k * bar_; string(t, bass[k], 0.55, 1.9); string(t + b * 3.0, bass[k] + 7, 0.30, 1.2)
		for q: Array in [[1.0, 0], [1.5, 1], [2.0, 2], [3.5, 1], [4.0, 2], [4.5, 1]]: string(t + b * q[0] + r(0.0, 0.01), ch[k][q[1]], 0.20 + 0.04 * float(q[0] == 1.0), 0.9)
		wood(t + b * 1.0, 720, 0.07, 0.04); wood(t + b * 2.0, 610, 0.05, 0.04); wood(t + b * 4.0, 720, 0.07, 0.04)
	var tune := "81 . . 77 . . 79 . 76 . | . . . . 69 . 72 . 74 . | 77 . . 74 . . 70 . 69 . | . . . . . . . . . . | 81 . . 77 . . 79 . 76 . | . . 77 . 79 . 81 . 84 . | 82 . 79 . 74 . . . 70 . | 73 . . . 76 . . . . . | 81 . . 77 . . 79 . 76 . | . . 72 . 76 . 79 . . . | 77 . 74 . 70 . 74 . 77 . | 76 . . . . . . . . ." if v == 0 else "72 . 77 . . . 76 . 77 . | 79 . . . 76 . 72 . . . | 74 . 77 . 81 . 79 . 77 . | 76 . . . 73 . . . . . | 74 . 77 . 82 . 81 . 77 . | 79 . . 76 . . 72 . . . | 81 . . 77 . . 79 . 76 . | . . . . . . . . . . | 72 . 77 . . . 76 . 77 . | 79 . 81 . 84 . 79 . . . | 77 . 74 . 70 . 74 . 77 . | 76 . . . . . . . . ."
	await play_(bar_ * 0.0, b, tune, _lead_day.bind(bar_, b))
	return await bake(bar_ * 12.0 + 1.6, {"half": true, "lp": 4300.0})
func _lead_day(t: float, n: float, bar_: float, b: float) -> void:
	if t > bar_ * 4.0 and t < bar_ * 8.0: reed(t, hz_(n - 12), b * 0.9, 0.17)
	else: bar(t, n - 12, 0.34)
func _music_dusk(_v: int) -> AudioStreamWAV:                      # the light goes: squeezebox alone, the string answers
	var b := 60.0 / 84.0; var bar_ := b * 5.0
	for k in 6:
		await rest()
		var c: Array = [[50, 57, 65], [48, 55, 64], [46, 53, 62], [45, 52, 61], [46, 53, 65], [45, 52, 64]][k]
		for n: int in c: reed(k * bar_, hz_(n), bar_ * 0.86, 0.13 if n > 50 else 0.2, 1.0)
	await play_(0.0, b, "69 . . . 65 . . 67 64 . | . . . . . . 60 . 64 . | 65 . . . 62 . . 58 57 . | . . . . . . . . . . | 69 . . . 65 . . 67 64 . | . . . . . . . . . .", func(t: float, n: float) -> void: string(t, n + 12, 0.34, 2.0); bar(t + 0.01, n, 0.16))
	return await bake(bar_ * 6.0 + 1.8, {"half": true, "lp": 4000.0})
func _music_night(_v: int) -> AudioStreamWAV:                     # hardly there: a bowl, a string, somebody hums two bars and thinks better of it
	var b := 60.0 / 66.0; var bar_ := b * 5.0
	for k in 7:
		await rest()
		string(k * bar_, [38, 38, 45, 43, 41, 45, 38][k] + 12, 0.34, 2.8); bowl(k * bar_ + b * 2.0, [69, 77, 76, 74, 72, 73, 69][k], 0.16, 3.0)
		if k % 2: bowl(k * bar_ + b * 3.5, [0, 81, 0, 79, 0, 76, 0][k], 0.10, 2.6)
	for i in 4: hum(bar_ * 2.0 + b * [0.0, 2.0, 3.0, 4.0][i], TUNE[i] - 12.0, b * [1.7, 0.8, 0.8, 2.2][i], 0.20, 0.2, 2)
	return await bake(bar_ * 7.0 + 2.4, {"half": true, "lp": 3600.0})
func _music_danger(_v: int) -> AudioStreamWAV:                    # a loop of 4 bars of 5, 138 a minute: woods, a low string, something breathes on the off beat
	var b := 60.0 / 138.0; var bar_ := b * 5.0; var T := bar_ * 4.0
	for k in 4:
		await rest()
		var t := k * bar_
		for q: float in [0.0, 1.5, 3.0]: thump(t + b * q, 58, 0.22, 0.8, 1.9); wood(t + b * q, 150, 0.45, 0.08)
		for i in 10: wood(t + b * 0.5 * i, [330, 262, 294, 262, 349, 262, 294, 330, 262, 247][i], 0.16 if i % 3 else 0.26, 0.05)
		await play_(t, b, ["38 . . 38 . . 41 . 40 .", "38 . . 38 . . 43 . 44 .", "38 . . 38 . . 41 . 40 .", "46 . . 45 . . 44 . 43 ."][k], func(u: float, n: float) -> void: string(u, n + 12, 0.45, 0.7))
		reed(t + b * 3.0, hz_([50, 51, 50, 56][k]), b * 1.5, 0.16, 1.0); reed(t + b * 3.0, hz_([57, 57, 56, 62][k]), b * 1.5, 0.12, 1.0); air(t + b * 2.5, "mid", 700, 0.12, 0.15, 0.2)
	return await bake(T, {"half": true, "loop": true, "seam": 0.25, "lp": 4200.0})
func _music_deep(_v: int) -> AudioStreamWAV:                      # the tune as it is below: very slow, from a very large mouth; for deep nights and for who loses his mind
	for i in 4: hum(1.0 + i * 3.4, TUNE[i] - 24.0, 2.6, 0.55, 0.9, 4); bowl(1.2 + i * 3.4, TUNE[i], 0.12, 3.0)
	hum(0.0, 26.0 + 12.0, 15.0, 0.22, 3.0, 2); return await _far(19.0, 1200.0, 0.5, 0.6, 16.5)
func _score_end(_v: int) -> AudioStreamWAV:                       # lies under the last scene, 62 s; the silences are the best of it
	hum(0.0, 38, 9.0, 0.34, 4.0, 3); await rest(); hum(5.4, 50, 6.0, 0.30, 1.2, 4); await rest(); hum(5.6, 57, 6.0, 0.24, 1.4, 3); await rest(); hum(6.2, 64, 5.4, 0.20, 1.6, 3); await rest(); hum(6.8, 69, 4.6, 0.14, 1.8, 3)       # it finds the ceiling
	for i in 4: bowl(12.5 + i * 1.9, TUNE[i], 0.30, 3.6); await rest(); hum(12.5 + i * 1.9, TUNE[i] - 24.0, 1.6, 0.34, 0.4, 3)
	for k in 8:
		await rest(); thump(20.5 + k * 2.1, 44, 0.8, 0.5 + 0.06 * k, 1.3)
	hum(20.0, 38, 16.6, 0.5, 10.0, 4); await rest(); hum(24.0, 45, 12.6, 0.34, 8.0, 3); await rest(); hum(28.0, 51, 8.8, 0.30, 7.0, 3); await rest(); hum(31.0, 56, 5.8, 0.26, 5.0, 3); reed(30.0, hz_(38), 6.8, 0.22, 1.0)      # something comes; at 37.4 it all stops
	hum(43.0, 62, 4.0, 0.07, 2.0, 2); bowl(54.6, TUNE[0], 0.10, 3.0); bowl(58.5, TUNE[1], 0.14, 3.2); bowl(59.6, TUNE[2], 0.14, 3.2); bowl(60.7, TUNE[3], 0.16, 3.4); return await bake(63.5, {"half": true, "lp": 3600.0})
func _score_title(_v: int) -> AudioStreamWAV:                     # all five, at last
	var b := 0.62
	for i in 5: var t: float = [0.0, 2.0, 3.0, 4.0, 6.0][i] * b; var n: float = TUNE[i]; string(t, n, 0.5, 2.4); bar(t, n + 12, 0.24); await rest(); reed(t, hz_(n), b * [1.8, 0.9, 0.9, 1.8, 7.0][i], 0.20, 1.0); await rest(); hum(t, n - 12, b * [1.8, 0.9, 0.9, 1.8, 7.0][i], 0.34, 0.15, 4)
	for c: Array in [[0.0, [50, 57, 65], 3.6], [4.0, [45, 52, 61], 1.8], [6.0, [38, 50, 57, 62, 66], 7.5]]:
		for n: int in c[1]: reed(c[0] * b, hz_(n), c[2] * b, 0.10, 1.0); await rest(); hum(c[0] * b, n, c[2] * b, 0.12, 0.4, 2)
	for i in 5: bowl(6.0 * b + 0.9 + i * 0.32, [74.0, 78.0, 81.0, 86.0, 90.0][i], 0.16, 3.2)
	string(6.0 * b, 38, 0.6, 3.0); return await bake(10.5, {"half": true, "lp": 4600.0})
