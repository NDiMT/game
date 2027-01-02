extends RefCounted
## Makes sound out of nothing: layers of a few raw waves (decaying sines, noises, single turns of a string) are mixed by the engine's own mixer
## (AudioStreamPolyphonic.mix_audio, native and quick), then written as an AudioStreamWAV of 22 kHz, mono, 16 bit. From ../rpg/sound. Recipes: hits.gd, living.gd, tunes.gd.
##   strike(t, hz, ring, g)            a decaying sine; ring = s until it is 60 dB down
##   air(t, "low mid thin high all", hz, g, attack, ring, more)   a breath of noise around hz
##   lay(t, wave, rate, g, more)       any wave; more: {a attack s, h hold s, d ring s, env [[s, g] ..], bend [[s, rate factor] ..], from s, end s}
##   await bake(secs, more)            mixes what lies there and forgets it. more: {peak, drive (warmth), lp hz, hp hz, loop, half (11 kHz; so is everything with lp up to 4600), seam s, raw}
##                            more.fast: written by the engine, no drive or filter (15 ns a sample instead of 250); the peak is then always 1     more.long: the same in pieces, with nobody looking at the peak (music: mind the strengths)
##                            more.wrap s: what rings over the end of a loop is added to its beginning     a layer with `slow` is only shaped every 12 ms (long notes)
##   pluck(hz, secs, ..)       a plucked string, sample by sample
##   sweep(t, from hz, to hz, secs, g)   a falling or rising tone: bodies of drums and blows
##   await throat(..)                  a voice: pulses and breath through a mouth
##   await hall(wave, secs, dark)      what a stone hall gives back of it, without the thing itself
## Long work is cut in pieces: past `budget` microseconds it goes on in the next frame.
const R := 22050.0
const TURN := 32.0                                              # samples of one turn of the raw sines
const Q := [5, 10, 20, 40, 80, 160, 320, 640, 1280]             # turns until they are 60 dB down
const HZ := {"low": 400.0, "mid": 1000.0, "thin": 1000.0, "high": 3000.0, "all": 1000.0}

var budget := 0                                                 # us per frame, 0 = everything at once
var spent := 0                                                  # us in all, for tools
var longest := 0                                               # us, the longest piece of work without a pause
var now := ""                                                   # what is being made, and what the longest piece belonged to
var worst := ""
var pieces: Variant = null                                      # a dictionary: the longest of each, for tools
var rng := RandomNumberGenerator.new()
var raw := {}
var _l := []
var _from := AudioStreamPolyphonic.new()
var _mix: AudioStreamPlaybackPolyphonic
var _rate := 2.0
var _until := 0
var _began := 0
var _frame := -1

func _init() -> void:
	_from.polyphony = 128; _fresh(); _rate = AudioServer.get_mix_rate() / R

func _fresh() -> void: _mix = _from.instantiate_playback(); _mix.start()      # never _mix.stop(): with two voices or more in it, Godot 4.8 takes the lock of the audio thread once for each and gives it back once, and all sound of a native build is dead
func start() -> void:
	_began = Time.get_ticks_usec()
	if _frame != Engine.get_process_frames(): _frame = Engine.get_process_frames(); _until = _began + budget
func stop() -> void:
	var u := Time.get_ticks_usec() - _began; spent += u; if u > longest: longest = u; worst = now
	if pieces != null: pieces[now] = maxi(pieces.get(now, 0), u)
func rest() -> void: await _breathe()
func _breathe() -> void:
	if budget > 0 and Time.get_ticks_usec() > _until: stop(); await Engine.get_main_loop().process_frame; start()

# ------------------------------------------------------------------ raw waves
func ready_raw() -> void:
	rng.seed = 7
	for i in Q.size():
		var n := int(Q[i] * TURN); var b := PackedByteArray(); b.resize(n * 2); var c := cos(TAU / TURN); var s := sin(TAU / TURN); var k := pow(0.001, 1.0 / n); var x := 0.0; var y := 32000.0; c *= k; s *= k
		for j in n:
			if j % 3000 == 2999: await _breathe()
			b.encode_s16(j * 2, int(x)); var z := x * c + y * s; y = y * c - x * s; x = z
		raw["sine%d" % i] = wave(b); await _breathe()
	var n := 26000; var all := PackedFloat32Array(); all.resize(n)
	for a in range(0, n, 4000):
		for i in range(a, mini(a + 4000, n)): all[i] = rng.randf() * 2.0 - 1.0
		await _breathe()
	raw.all = await _noise(all, 0.95); await _breathe()
	raw.low = await _noise(await _through(all, 400.0, 0.7, 0), 0.0); await _breathe()
	raw.mid = await _noise(await _through(all, 1000.0, 1.1, 1), 0.0); await _breathe()
	raw.thin = await _noise(await _through(all, 1000.0, 7.0, 1), 0.0); await _breathe()
	raw.high = await _noise(await _through(all, 3000.0, 0.7, 2), 0.0); await _breathe()
	raw.sine = turn([1.0]); raw.reed = turn([1.0, 0.75, 0.55, 0.45, 0.32, 0.24, 0.16, 0.1])

func wave(b: PackedByteArray, loop := false, rate := R) -> AudioStreamWAV:
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = int(rate); w.data = b
	if loop: w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = b.size() / 2
	return w
func turn(tones: Array) -> AudioStreamWAV:                       # one turn of a tone from the strengths of its overtones, 256 samples, for ever
	var v := PackedFloat32Array(); v.resize(256); var top := 0.0
	for k in tones.size():
		if tones[k] == 0.0: continue
		var ph := rng.randf() * TAU if k > 0 else 0.0
		for i in 256: v[i] += sin(TAU * (k + 1) * i / 256.0 + ph) * tones[k]
	for i in 256: top = maxf(top, absf(v[i]))
	var b := PackedByteArray(); b.resize(512)
	for i in 256: b.encode_s16(i * 2, int(v[i] / top * 32000.0))
	return wave(b, true)
func _noise(v: PackedFloat32Array, k: float) -> AudioStreamWAV:
	var n := v.size(); var b := PackedByteArray(); b.resize(n * 2); var top := k
	if k == 0.0:
		var s := 0.0
		for i in range(0, n, 7): s += v[i] * v[i]
		top = 0.27 / sqrt(s * 7.0 / n)                              # all equally loud
	for a in range(0, n, 2500):
		for i in range(a, mini(a + 2500, n)): b.encode_s16(i * 2, int(clampf(v[i] * top, -1.0, 1.0) * 32700.0))
		await _breathe()
	return wave(b, true)
func _through(v: PackedFloat32Array, hz: float, q: float, how: int) -> PackedFloat32Array:      # 0 lets the low through, 1 a band, 2 the high
	var w := TAU * hz / R; var al := sin(w) / (2.0 * q); var c := cos(w); var a0 := 1.0 + al
	var b0: float = [(1.0 - c) * 0.5, al, (1.0 + c) * 0.5][how] / a0; var b1: float = [1.0 - c, 0.0, -1.0 - c][how] / a0; var b2: float = [(1.0 - c) * 0.5, -al, (1.0 + c) * 0.5][how] / a0
	var a1 := 2.0 * c / a0; var a2 := (al - 1.0) / a0; var o := PackedFloat32Array(); o.resize(v.size()); var x1 := 0.0; var x2 := 0.0; var y1 := 0.0; var y2 := 0.0
	for i in v.size():
		if i % 1500 == 0: await _breathe()
		var x := v[i]; var y := b0 * x + b1 * x1 + b2 * x2 + a1 * y1 + a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; o[i] = y
	return o

# ------------------------------------------------------------------ laying
func r(a: float, b: float) -> float: return rng.randf_range(a, b)
func strike(t: float, hz: float, ring: float, g: float, o := {}) -> void:
	var i := clampi(roundi(log(maxf(hz * ring, 1.0) / Q[0]) / log(2.0)), 0, Q.size() - 1); lay(t, raw["sine%d" % i], hz * TURN / R, g, o)
func air(t: float, kind: String, hz: float, g: float, attack: float, ring: float, o := {}) -> void:
	var d := {"a": attack, "d": ring, "from": rng.randf()}; d.merge(o, true); lay(t, raw[kind], hz / HZ[kind], g * 2.2, d)
func sweep(t: float, a: float, b: float, secs: float, g: float, w: AudioStreamWAV = null) -> void: lay(t, w if w else raw.sine, a * 256.0 / R, g, {"env": [[0.0, g], [secs * 0.25, g * 0.8], [secs, 0.0]], "bend": [[0.0, 1.0], [secs * 0.12, lerpf(1.0, b / a, 0.42)], [secs * 0.3, lerpf(1.0, b / a, 0.75)], [secs, b / a]]})
func pluck(hz: float, secs: float, soft: float, keep: float, nail := 1.0) -> AudioStreamWAV:      # soft 0..1 how dull the string, keep .9..1 how long it rings; a skin under the bridge gives the banjo its bark. It sounds at R / (int(R / hz) + .5)
	var n := int(secs * R); var m := int(R / hz); var l := PackedFloat32Array(); l.resize(m); var b := PackedByteArray(); b.resize(n * 2); var x := 0.0; var y1 := 0.0; var y2 := 0.0; var was := 0.0
	for i in m: x = lerpf(rng.randf() * 2.0 - 1.0, x, soft); l[i] = x if i > m / 7 else x + nail * 0.5
	var c := 2.0 * 0.962 * cos(TAU * 820.0 / R); var j := 0
	for i in n:
		if i % 1000 == 0: await _breathe()
		var k := j + 1; if k >= m: k = 0
		var v := l[j]; var w := keep * (v + l[k]) * 0.5; l[j] = w; j = k
		var d := v - was; was = v; var y := d * 0.5 + c * y1 - 0.925 * y2; y2 = y1; y1 = y; b.encode_s16(i * 2, int(clampf(v * 0.45 + y * 0.28, -1.0, 1.0) * 30000.0))
	return wave(b)
func lay(t: float, w: AudioStreamWAV, rate: float, g: float, o := {}) -> void:
	if g <= 0.0 or w == null: return
	var d := {"t": maxf(t, 0.0), "w": w, "rate": rate, "g": g, "from": 0.0, "id": -1, "still": not (o.has("a") or o.has("d") or o.has("env") or o.has("bend") or o.has("end"))}; d.merge(o, true)
	if d.has("env") and not d.has("end"): d.end = d.env[-1][0]
	elif d.has("d") and not d.has("end"): d.end = float(d.get("a", 0.0)) + float(d.get("h", 0.0)) + d.d
	_l.append(d)

static func _at(l: Array, t: float) -> float:
	if t <= l[0][0]: return l[0][1]
	for i in range(1, l.size()):
		if t < l[i][0]: return lerpf(l[i - 1][1], l[i][1], (t - l[i - 1][0]) / maxf(l[i][0] - l[i - 1][0], 0.0001))
	return l[-1][1]
static func _on(d: Dictionary, what: String, hint: String, t: float) -> float:       # the same, for one who only goes forward
	var l: Array = d[what]; var i: int = d.get(hint, 1); var n := l.size()
	while i < n and t >= l[i][0]: i += 1
	d[hint] = i
	if i >= n: return l[-1][1]
	var a: Array = l[i - 1]; var b: Array = l[i]; return lerpf(a[1], b[1], clampf((t - a[0]) / maxf(b[0] - a[0], 0.0001), 0.0, 1.0))
static func _loud(d: Dictionary, t: float) -> float:              # of a layer, t s after it began
	if d.has("env"): return d.g * _on(d, "env", "ei", t)
	var a: float = d.get("a", 0.0)
	if t < a: return d.g * t / a
	t -= a + float(d.get("h", 0.0))
	return d.g if t <= 0.0 or not d.has("d") else d.g * exp(-6.9 * t / d.d)

func _db(g: float) -> float: return linear_to_db(maxf(g, 0.00002))
func bake(secs: float, o := {}) -> AudioStreamWAV:
	var half: bool = o.get("half", o.has("lp") and o.lp <= 4600.0); var sr := R * (0.5 if half else 1.0); var up := _rate * (2.0 if half else 1.0); var n := int(secs * sr); var seam := int(float(o.get("seam", 0.0)) * sr); n += seam; var buf := PackedVector2Array()
	var order := []; for i in _l.size(): order.append([_l[i].t, i])
	order.sort(); var todo := []; for x: Array in order: todo.append(_l[x[1]])      # the engine sorts, not a function of ours
	_l = []; await _breathe(); var next := 0; var on := []; var at := 0
	var long_: bool = o.has("long"); var fast: bool = o.has("fast") or long_; var wrap := int(float(o.get("wrap", 0.0)) * sr); n += wrap; var head := PackedVector2Array(); var out := PackedByteArray()
	while at < n:
		var t := at / sr
		while next < todo.size() and int(todo[next].t * sr) <= at:
			var d: Dictionary = todo[next]; next += 1
			var k: float = _at(d.bend, 0.0) if d.has("bend") else 1.0
			d.id = _mix.play_stream(d.w, d.from, _db(d.g if d.still else _loud(d, 0.0)), d.rate * k * up, AudioServer.PLAYBACK_TYPE_STREAM)
			if d.id >= 0 and not d.still: on.append(d)
		var m := n - at
		if next < todo.size(): m = mini(m, maxi(int(todo[next].t * sr) - at, 1))
		if not on.is_empty():
			var q := 24 if on.any(func(d): return t - d.t < 0.02 and not d.has("slow")) else 256; m = mini(m, q); var t2 := (at + m) / sr
			for i in range(on.size() - 1, -1, -1):
				var d: Dictionary = on[i]; var s: float = t2 - d.t
				if d.has("end") and s > float(d.end) + 0.012: _mix.stop_stream(d.id); on.remove_at(i); continue
				_mix.set_stream_volume(d.id, _db(_loud(d, s) if not d.has("end") or s <= d.end else 0.0))
				if d.has("bend"): _mix.set_stream_pitch_scale(d.id, d.rate * up * _on(d, "bend", "bi", s))
		else: m = mini(m, 4096)
		buf.append_array(_mix.mix_audio(1.0, m)); at += m; await _breathe()
		if long_ and buf.size() >= 11100 and at < n - wrap:      # long ones go to the engine in pieces; the first of them waits for what comes round the corner
			if wrap > 0 and head.is_empty(): head = buf
			else: out.append_array(_native(buf, sr, {}).data); await _breathe()
			buf = PackedVector2Array()
	for d in on: _mix.stop_stream(d.id)
	_fresh()
	if seam > 0:                                                     # what runs over the end of a loop goes under its beginning
		n -= seam; for i in seam: var k := float(i) / seam; buf[i] = buf[i] * sqrt(k) + buf[n + i] * sqrt(1.0 - k)
		buf.resize(n)
	if long_:
		if wrap > 0:
			var tail := buf.slice(buf.size() - wrap); buf.resize(buf.size() - wrap)
			if head.is_empty(): head = buf; buf = PackedVector2Array()
			for a in range(0, wrap, 1000):
				for i in range(a, mini(a + 1000, wrap)): head[i] += tail[i]
				await _breathe()
			out = _native(head, sr, {}).data + out
		if buf.size(): out.append_array(_native(buf, sr, {}).data); await _breathe()
		if not o.get("loop", false): _ends(out, out.size() / 2, sr)
		return wave(out, o.get("loop", false), sr)
	if fast:
		var b := _native(buf, sr, {"edit/normalize": true}).data; await _breathe(); if not o.get("loop", false): _ends(b, n, sr)
		return wave(b, o.get("loop", false), sr)
	return await _write(buf, sr, o)
func _native(v: PackedVector2Array, sr: float, more: Dictionary) -> AudioStreamWAV:      # the engine reads a sound file of floats faster than we could walk over it
	var d := v.to_byte_array(); var h := PackedByteArray(); h.resize(44); var at := 0
	for x: int in [0x46464952, 36 + d.size(), 0x45564157, 0x20746d66, 16, 3 | 2 << 16, int(sr), int(sr) * 8, 8 | 32 << 16, 0x61746164, d.size()]: h.encode_u32(at, x); at += 4
	h.append_array(d); var q := {"force/mono": true, "compress/mode": 0, "edit/trim": false, "edit/normalize": false, "edit/loop_mode": 1}; q.merge(more, true); return AudioStreamWAV.load_from_buffer(h, q)
func _ends(b: PackedByteArray, n: int, sr: float) -> void:       # nothing begins or stops with a jump
	var fade := mini(n / 4, int(sr * 0.006)); for i in fade: b.encode_s16((n - 1 - i) * 2, int(b.decode_s16((n - 1 - i) * 2) * float(i) / fade))
	for i in mini(n, int(sr * 0.0012)): b.encode_s16(i * 2, int(b.decode_s16(i * 2) * i / (sr * 0.0012)))

func _write(v: PackedVector2Array, sr: float, o: Dictionary) -> AudioStreamWAV:       # this loop is what everything costs: once over every sample, no more. The peak is guessed from a few of them; sound/measured.gd knows the rest
	var n := v.size(); var b := PackedByteArray(); b.resize(n * 2); var top := 0.0
	for a in range(0, n, 4000):
		for i in range(a, mini(a + 4000, n), 5 if n > 16000 else 1): top = maxf(top, absf(v[i].x))
		await _breathe()
	var peak: float = o.get("peak", 0.84); var hp: float = o.get("hp", 0.0); var kh := exp(-TAU * hp / sr); var lp: float = o.get("lp", 0.0); var kl := 1.0 - exp(-TAU * lp / sr) if lp > 0.0 else 1.0; var drive: float = o.get("drive", 0.0)
	var x1 := 0.0; var y := 0.0; var l := 0.0; var l2 := 0.0; var g: float = (peak / maxf(top, 0.0001) if not o.has("raw") else float(o.raw)) * 32767.0; var dg := (1.0 + drive) / maxf(top, 0.0001); var back := peak * 32767.0 * (1.0 + 1.0 / (1.0 + drive))
	for a in range(0, n, 900):
		var z := mini(a + 900, n)
		if hp > 0.0: for i in range(a, z): var x := v[i].x; y = kh * (y + x - x1); x1 = x; v[i].x = y
		if drive > 0.0: for i in range(a, z): l += (v[i].x - l) * kl; l2 += (l - l2) * kl; var x := l2 * dg; b.encode_s16(i * 2, int(x / (1.0 + absf(x)) * back))
		elif lp > 0.0: for i in range(a, z): l += (v[i].x - l) * kl; l2 += (l - l2) * kl; b.encode_s16(i * 2, int(clampf(l2 * g, -32700.0, 32700.0)))
		else: for i in range(a, z): b.encode_s16(i * 2, int(clampf(v[i].x * g, -32700.0, 32700.0)))
		await _breathe()
	if not o.get("loop", false): _ends(b, n, sr)
	return wave(b, o.get("loop", false), sr)

# ------------------------------------------------------------------ the mouth
## Pulses from a throat and breath, through three hollows. Points in time are 0..1 of secs.
##   hz [[t, hz]..] the pitch, loud [[t, g]..], breath 0..1 or points, form [[hz, narrow, g] or [[[t, hz]..], narrow, g]..], rough 0..1 (uneven pulses), sub 0..1 (every second one weaker), flap [hz, depth]
const H := R * 0.5                                              # a throat has nothing to say above 5 kHz
func throat(secs: float, hz: Array, loud: Array, breath: Variant, form: Array, o := {}) -> AudioStreamWAV:
	var n := int(secs * H); var b := PackedByteArray(); b.resize(n * 2); var ph := 0.0; var amp := 1.0; var odd := false; var rough: float = o.get("rough", 0.1); var sub: float = o.get("sub", 0.0); var flap: Array = o.get("flap", [0.0, 0.0]); var drive: float = o.get("drive", 1.0)
	var y1 := [0.0, 0.0, 0.0]; var y2 := [0.0, 0.0, 0.0]; var a1 := [0.0, 0.0, 0.0]; var a2 := [0.0, 0.0, 0.0]; var g := [0.0, 0.0, 0.0]; var inc := 0.0; var push := 0.0; var wob := 1.0; var vol := 0.0; var br := 0.0; var fp := 0.0; var pulse := 0.0; var last := 0.0
	var c0 := 0.0; var c1 := 0.0; var c2 := 0.0; var d0 := 0.0; var d1 := 0.0; var d2 := 0.0; var g0 := 0.0; var g1 := 0.0; var g2 := 0.0; var p0 := 0.0; var p1 := 0.0; var p2 := 0.0; var q0 := 0.0; var q1 := 0.0; var q2 := 0.0
	for i in range(0, n, 64):
		var t := float(i) / n; inc = _at(hz, t) / H; push = 0.14 / inc; vol = _at(loud, t); br = _at(breath, t) if breath is Array else breath
		for f in 3:
			var h: float = (_at(form[f][0], t) if form[f][0] is Array else form[f][0]) if f < form.size() else 1000.0; var k := exp(-PI * h / (form[f][1] if f < form.size() else 1.0) / H)
			a1[f] = 2.0 * k * cos(TAU * h / H); a2[f] = -k * k; g[f] = (form[f][2] if f < form.size() else 0.0) * (1.0 - k) * 2.0
		c0 = a1[0]; c1 = a1[1]; c2 = a1[2]; d0 = a2[0]; d1 = a2[1]; d2 = a2[2]; g0 = g[0]; g1 = g[1]; g2 = g[2]
		fp += flap[0] * 64.0 / H; vol *= 1.0 - flap[1] * (0.5 + 0.5 * sin(TAU * fp))
		for j in range(i, mini(i + 64, n)):
			ph += inc * wob
			if ph >= 1.0: ph -= 1.0; odd = not odd; wob = 1.0 + (rng.randf() - 0.5) * rough; amp = (1.0 - (sub if odd else 0.0)) * (1.0 - rng.randf() * rough)
			pulse = ph * ph * ph * (1.0 - ph) * 9.5 * amp; var x := (pulse - last) * push * (1.0 - br) + (rng.randf() - 0.5) * br * (0.3 + pulse); last = pulse
			var z0 := g0 * x + c0 * p0 + d0 * q0; q0 = p0; p0 = z0
			var z1 := g1 * x + c1 * p1 + d1 * q1; q1 = p1; p1 = z1
			var z2 := g2 * x + c2 * p2 + d2 * q2; q2 = p2; p2 = z2
			var s := (z0 + z1 + z2 + x * 0.06) * drive * 0.8; b.encode_s16(j * 2, int(s / (1.0 + absf(s)) * vol * 32000.0))
		if i % 512 == 0: await _breathe()
	var top := 0; for i in range(0, n, 2): top = maxi(top, absi(b.decode_s16(i * 2)))
	var out := wave(b, false, H); out.set_meta("top", top / 32767.0); return out

func hall(w: AudioStreamWAV, secs: float, dark := 2600.0, peak := 0.7, half := false) -> AudioStreamWAV:       # three times scattered: near walls, the vault, the far end
	var len_ := w.data.size() / 2.0 / w.mix_rate
	for i in 11: lay(0.004 + 0.05 * pow(rng.randf(), 0.8), w, 1.0, r(0.12, 0.3))
	var a := await bake(len_ + 0.06, {"lp": dark * 1.5, "half": half})
	for i in 12: var t := 0.02 + 0.16 * i / 12.0 + r(0.0, 0.013); lay(t, a, 1.0, r(0.12, 0.26))
	var c := await bake(len_ + 0.26, {"lp": dark, "half": half})
	for i in 15: var t := (secs - 0.3) * pow(float(i) / 15.0, 1.15) + r(0.0, 0.03); lay(t, c, r(0.996, 1.004), 0.3 * exp(-5.2 * t / secs))
	return await bake(secs, {"peak": peak, "lp": dark * 1.6, "hp": 60.0, "half": half})
