extends RefCounted
## The world = a seed + a list of changes. Every player holds all changes, so every machine can become the host and everybody has a save.
## A change is whole: [number, id, payload, how]; payload [kind no, life, when, d] + [x, z, turn] for made things, null = gone. Applied twice or late it does no harm: the higher number counts. Facts (words of the world: who is who, what the mystery knows) travel the same way, their id is a String.
## Nothing that grows, burns down or rots is sent: kind and time follow from payload and clock on each machine (_settle, tick).
##   reading, everybody:   get_(id)  near(p, r, [filter]) -> Array of Thing  at(p, r, kind)  chunk(c) all things of a chunk  lights() things that shine  fact(key, or)  fuel(t) seconds left  room(p, r) nothing solid there  slide(p, r) pushed out of what is solid
##   writing, HOST ONLY (players ask play/host.gd):   put(kind, p, turn, d)  alter(t, {"kind" "life" "d" "when"}, how)  remove(t, how)  tell(key, value)
##   signals:   changed(thing, kind before ("" it is new), how)  thing.gone: it is no more     learnt(key, value)     said(args): what the host has to send
##   how: {"who": player, "verb": "chop", "dx": , "dz": }, only for the eyes and ears
const Thing := preload("res://core/thing.gd")
const Pack := preload("res://net/pack.gd")
const SIDE := 16                                                # chunks; 0,0 is the middle of the world, x east, z south
const C := 25.0                                                 # metres
const HALF := SIDE * C * 0.5                                    # the world goes from -HALF to HALF
const CELL := 5.0
const MADE := 1 << 24
const VERSION := 1
signal changed(t: Thing, was: String, how: Dictionary)
signal learnt(key: String, value: Variant)
signal said(args: Array)
var id := ""                                                    # of the world, for saves
var name := ""
var seed_ := 1
var clock := 0.0
var n := 0
var serial := 0
var data: RefCounted                                            # core/data.gd
var time: RefCounted                                            # core/clock.gd
var describe := Callable()                                      # func(chunk: int) -> Array of [kind, x, z, turn, size]: country.things_of
var height := Callable()                                        # func(x, z) -> float: country.height_at
var writes := true                                              # only the host may
var log_ := {}                                                  # id -> [number, payload]
var facts := {}                                                 # key -> [number, value]
var sums := {}                                                  # chunk -> checksum of its changes; -1 = the facts
var things := {}                                                # id -> Thing
var _chunks := {}                                               # chunk -> Array of Thing, once described
var _cells := {}                                                # cell -> Array of Thing
var _of := {}                                                   # chunk -> {id of made things}
var _due: Array = []                                            # [clock, id], sorted: what changes by itself next
var _lights := {}

## Two squares of 16 x 16 chunks: the island (0..255), and beside it at x + 400 what lies below ground (256..511)
static func chunk_at(x: float, z: float) -> int:
	var o := 0; if x >= HALF: o = SIDE * SIDE; x -= 2.0 * HALF
	return o + clampi(int((x + HALF) / C), 0, SIDE - 1) + clampi(int((z + HALF) / C), 0, SIDE - 1) * SIDE
static func middle(c: int) -> Vector2: var q := c % (SIDE * SIDE); return Vector2((q % SIDE + 0.5) * C - HALF + (0.0 if c < SIDE * SIDE else 2.0 * HALF), (q / SIDE + 0.5) * C - HALF)
func setup(data_: RefCounted, time_: RefCounted, country: Node) -> void: data = data_; time = time_; describe = country.things_of; height = country.height_at

# ------------------------------------------------------------------ reading
func get_(i: int) -> Thing:
	if i < MADE: chunk(i >> 12)
	return things.get(i)
func chunk(c: int) -> Array:
	if _chunks.has(c): return _chunks[c]
	var o := []; _chunks[c] = o
	if c < 0 or c >= SIDE * SIDE * 2: return o
	var i := c << 12
	for w: Array in describe.call(c):                                # an empty kind keeps its number: nothing stands there, on this machine or on any
		var l: Variant = log_.get(i)
		if w[0] != "" and (l == null or l[1] != null):
			var t := Thing.new(); t.id = i; t.chunk = c; t.turn = w[3]; t.size = w[4]; t.p = Vector3(w[1], height.call(w[1], w[2]), w[2]); t.kind = w[0]
			_settle(t, l[1] if l else null); if t.kind != "": things[i] = t; o.append(t); _enter(t)
		i += 1
	for m: int in _of.get(c, {}): o.append(things[m])
	return o
func known(c: int) -> bool: return _chunks.has(c)
func _cell(p: Vector3) -> int: return int((p.x + HALF) / CELL) + int((p.z + HALF) / CELL) * 1000
func _enter(t: Thing) -> void:
	var k := _cell(t.p); if _cells.has(k): _cells[k].append(t)
	else: _cells[k] = [t]
	if t.def.has("light"): _lights[t.id] = t
func _leave(t: Thing) -> void:
	var k := _cell(t.p); if _cells.has(k): _cells[k].erase(t)
	_lights.erase(t.id)
func near(p: Vector3, r: float, filter := Callable()) -> Array:
	var px := p.x + HALF; var pz := p.z + HALF
	var qx := px if p.x < HALF else px - 2.0 * HALF; var side := 0 if p.x < HALF else SIDE * SIDE
	for cz in range(clampi(int((pz - r) / C), 0, SIDE - 1), clampi(int((pz + r) / C), 0, SIDE - 1) + 1): for cx in range(clampi(int((qx - r) / C), 0, SIDE - 1), clampi(int((qx + r) / C), 0, SIDE - 1) + 1): if not _chunks.has(side + cx + cz * SIDE): chunk(side + cx + cz * SIDE)
	var o := []
	for z in range(int(maxf(pz - r, 0.0) / CELL), int(maxf(pz + r, 0.0) / CELL) + 1):
		for x in range(int(maxf(px - r, 0.0) / CELL), int(maxf(px + r, 0.0) / CELL) + 1):
			for t: Thing in _cells.get(x + z * 1000, []):
				var a := t.p.x - p.x; var b := t.p.z - p.z
				if a * a + b * b <= r * r and (not filter.is_valid() or filter.call(t)): o.append(t)
	return o
func at(p: Vector3, r: float, kind: String) -> Thing:
	var best: Thing = null; var far := INF
	for t: Thing in near(p, r): if t.kind == kind or t.def.get("base", "") == kind or t.def.get("opens", "") == kind: var q := t.p.distance_squared_to(p); if q < far: far = q; best = t
	return best
func lights() -> Array: return _lights.values()
func fuel(t: Thing) -> float:                                   # seconds it still burns
	var l: Dictionary = t.def.get("light", {}); return maxf(0.0, float(t.d.get("f", l.start)) - time.burned(t.when, clock)) if l else 0.0
func reach(t: Thing) -> float:                                  # how far its light goes now
	var l: Dictionary = t.def.get("light", {}); return lerpf(l.reach[0], l.reach[1], clampf(fuel(t) / float(l.most), 0.0, 1.0)) if l else 0.0
func fact(key: String, or_: Variant = null) -> Variant: return facts[key][1] if facts.has(key) and facts[key][1] != null else or_
func room(p: Vector3, r: float) -> bool:
	return near(p, r + 2.0).all(func(t: Thing) -> bool: var s := float(t.def.get("solid", 0.0)) * t.size; return s <= 0.0 or Vector2(t.p.x - p.x, t.p.z - p.z).length() >= s + r)
func slide(p: Vector3, r: float) -> Vector3:
	for k in 2: for t: Thing in near(p, r + 2.0):
		var s := float(t.def.get("solid", 0.0)) * t.size; if s <= 0.0: continue
		var d := Vector2(p.x - t.p.x, p.z - t.p.z); var l := d.length(); if l >= s + r: continue
		if l < 0.001: d = Vector2(0.001, 0.0); l = 0.001
		d *= (s + r) / l; p.x = t.p.x + d.x; p.z = t.p.z + d.y
	return p

# ------------------------------------------------------------------ writing (the host)
func put(kind: String, p: Vector3, turn := 0.0, d := {}, how := {}) -> Thing:
	serial += 1; var i := MADE + serial; _write(i, [data.no(kind), float(data.thing(kind).get("life", 1.0)), clock, d, p.x, p.z, turn], how); return things.get(i)
func alter(t: Thing, to: Dictionary, how := {}) -> void:
	if t.gone: return
	var k: String = to.get("kind", t.kind); var life: float = to.get("life", float(data.thing(k).get("life", 1.0)) if k != t.kind else t.life)
	var q := [data.no(k), life, to.get("when", clock if k != t.kind else t.when), to.get("d", t.d if k == t.kind else {})]
	if not t.wild: q.append_array([t.p.x, t.p.z, t.turn])
	_write(t.id, q, how)
func remove(t: Thing, how := {}) -> void: if not t.gone: _write(t.id, null, how)
func tell(key: String, value: Variant) -> void: if not facts.has(key) or facts[key][1] != value: _write(key, value, {})
func _write(i: Variant, payload: Variant, how: Dictionary) -> void:
	if not writes: push_error("only the host writes the world: " + str(i)); return
	var a := [n + 1, i, Pack.decode(Pack.encode(payload)), how]; apply(a[0], a[1], a[2], how); said.emit(a)      # once through the line's own form, so that everybody has the same to the last bit

# ------------------------------------------------------------------ applying (everybody)
func apply(no: int, i: Variant, payload: Variant, how := {}, force := false) -> void:
	n = maxi(n, no)
	if i is String:
		if facts.has(i) and facts[i][0] >= no and not force: return
		if facts.has(i): sums[-1] = sums.get(-1, 0) ^ hash(Pack.encode([i, facts[i][1]]))
		facts[i] = [no, payload]; sums[-1] = sums.get(-1, 0) ^ hash(Pack.encode([i, payload])); learnt.emit(i, payload); return
	if not i is int or i < 0 or (payload != null and not _sane(i, payload)): return
	var was: Variant = log_.get(i)
	if was != null and was[0] >= no and not force: return
	log_[i] = [no, payload]; var c: int = i >> 12
	if i >= MADE:
		serial = maxi(serial, i - MADE); var q: Variant = payload if payload != null else was[1] if was else null
		if q == null: return
		c = chunk_at(q[4], q[5])
	if was: _sum(c, i, was[1])
	_sum(c, i, payload)
	var t: Thing = things.get(i); var old := t.kind if t else ""
	if payload == null:
		if t: _end(t, old, how)
		return
	if t == null:
		if i < MADE and not _chunks.has(c): return                      # chunk() settles it when somebody comes there
		t = _again(c, i) if i < MADE else Thing.new()
		if t == null: return
		if i < MADE: _settle(t, payload); things[i] = t; _enter(t); _chunks[c].append(t); changed.emit(t, "", how); return
		t.id = i; t.chunk = c; t.turn = payload[6]; t.p = Vector3(payload[4], 0.0, payload[5]); if height.is_valid(): t.p.y = height.call(payload[4], payload[5])
		_settle(t, payload); if t.kind == "": return
		things[i] = t; _enter(t); if not _of.has(c): _of[c] = {}
		_of[c][i] = true; if _chunks.has(c): _chunks[c].append(t)
	else: _lights.erase(i); _settle(t, payload); if t.def.has("light"): _lights[i] = t
	if t.kind == "": _end(t, old, how)
	else: changed.emit(t, old, how)
func _end(t: Thing, old: String, how: Dictionary) -> void:
	t.gone = true; _leave(t); things.erase(t.id); if _chunks.has(t.chunk): _chunks[t.chunk].erase(t)
	if _of.has(t.chunk): _of[t.chunk].erase(t.id)
	changed.emit(t, old, how)
func _again(c: int, i: int) -> Thing:                            # a wild thing that was gone for good here and is not elsewhere (healing): from the seed once more
	var l: Array = describe.call(c); var k := i & 0xfff; if k >= l.size() or l[k][0] == "": return null
	var w: Array = l[k]; var t := Thing.new(); t.id = i; t.chunk = c; t.turn = w[3]; t.size = w[4]; t.p = Vector3(w[1], height.call(w[1], w[2]), w[2]); t.kind = w[0]; return t
func _sane(i: int, q: Variant) -> bool:
	if not q is Array or q.size() < (7 if i >= MADE else 4) or not q[0] is int or not q[3] is Dictionary: return false
	return [1, 2].all(func(k: int) -> bool: return q[k] is int or q[k] is float) and (i < MADE or [4, 5, 6].all(func(k: int) -> bool: return q[k] is int or q[k] is float))
func _sum(c: int, i: int, payload: Variant) -> void: if payload != null or i < MADE: sums[c] = sums.get(c, 0) ^ hash(Pack.encode([i, payload]))
## What it is now: from what was written down and the time that has gone by since
func _settle(t: Thing, q: Variant) -> void:
	if q != null: t.kind = data.kind(q[0]); t.life = q[1]; t.when = q[2]; t.d = q[3]
	t.def = data.thing(t.kind); if q == null: t.life = float(t.def.get("life", 1.0))
	for guard in 12:
		var nx := _next(t); if nx[0] > clock:
			if nx[0] < INF: _sleep(nx[0], t.id)
			return
		var keep := t.d.has("end") and not t.def.has("grows") and not t.def.has("light"); t.when = nx[0]; t.kind = nx[1]; t.def = data.thing(t.kind); t.life = float(t.def.get("life", 1.0)); t.d = t.d.duplicate() if keep else {}; t.d.erase("end"); t.d.erase("b")
func _next(t: Thing) -> Array:                                  # [clock, kind]: what it turns into by itself
	var g: Dictionary = t.def.get("grows", {}); var l: Dictionary = t.def.get("light", {})
	if t.d.has("end"): return [float(t.d.end[0]), str(t.d.end[1])]      # written by the host: it burns, it ripens, it is done then; [clock, kind]
	if g: return [t.when + snappedf(float(g.secs) * (1.0 + float(g.jitter) * (float(hash(t.id) & 255) / 127.5 - 1.0)), 0.01), g.to]
	if l: return [time.burn_end(t.when, float(t.d.get("f", l.start))), l.out]
	return [INF, ""]
func _sleep(at_: float, i: int) -> void:
	var a := 0; var b := _due.size()
	while a < b: var m := (a + b) >> 1; if _due[m][0] < at_: a = m + 1
	else: b = m
	_due.insert(a, [at_, i])
func tick(dt: float) -> void:
	clock += dt
	for guard in 8:                                                # the others next time
		if _due.is_empty() or _due[0][0] > clock: break
		var t: Thing = things.get(_due.pop_front()[1]); if t == null or t.gone: continue
		var was := t.kind; if _next(t)[0] > clock: continue
		_lights.erase(t.id); _settle(t, null if not log_.has(t.id) else log_[t.id][1]); if t.def.has("light"): _lights[t.id] = t
		if t.kind == "": _end(t, was, {"verb": "grow"})
		elif t.kind != was: changed.emit(t, was, {"verb": "grow"})

# ------------------------------------------------------------------ whole: saves, parcels
func pack() -> PackedByteArray:                                 # everything; what was made and is gone again is left out
	var l := []; var f := []
	for i: int in log_: if log_[i][1] != null or i < MADE: l.append([i, log_[i][1]])
	for k: String in facts: f.append([k, facts[k][1]])
	var b := Pack.encode([VERSION, id, name, seed_, clock, n, serial, l, f]); var o := PackedByteArray([0, 0, 0, 0]); o.encode_u32(0, b.size()); o.append_array(b.compress(FileAccess.COMPRESSION_DEFLATE)); return o
static func open(b: PackedByteArray) -> Array:                  # -> what pack() wrote, or []
	if b.size() < 8 or b.decode_u32(0) > 4000000: return []
	var q := Pack.list(Pack.decode(b.slice(4).decompress(b.decode_u32(0), FileAccess.COMPRESSION_DEFLATE)), 9)
	return q if q and q[0] == VERSION and q[1] is String and q[3] is int else []
func load_(q: Array) -> void:                                   # into a new world, or into one that knows less
	id = q[1]; name = Pack.text(q[2], 40); seed_ = q[3]; clock = maxf(clock, Pack.num(q[4])); var no := Pack.whole(q[5]); serial = maxi(serial, Pack.whole(q[6]))
	for e: Variant in Pack.list(q[7]): if e is Array and e.size() == 2: apply(no, e[0], e[1])
	for e: Variant in Pack.list(q[8]): if e is Array and e.size() == 2: apply(no, e[0], e[1])
func part(c: int) -> PackedByteArray:                            # all changes of one chunk, for somebody who has other ones; -1 the facts
	var l := []
	if c < 0: for k: String in facts: l.append([k, facts[k][1]])
	else: for i: int in log_: var q: Variant = log_[i][1]; if (i >> 12 == c) if i < MADE else (q != null and chunk_at(q[4], q[5]) == c): l.append([i, q])
	return Pack.encode([c, n, l])
func heal(b: PackedByteArray) -> void:                          # what part() wrote replaces what is here
	var q := Pack.list(Pack.decode(b), 3); if q.is_empty(): return
	var c := Pack.whole(q[0], -2); var no := Pack.whole(q[1]); var there := {}
	for e: Variant in Pack.list(q[2]):
		if not e is Array or e.size() != 2: continue
		there[e[0]] = true; var w: Variant = (facts if e[0] is String else log_).get(e[0]); if w == null or w[1] != e[1]: apply(no, e[0], e[1], {}, true)
	if c < 0: return
	for i: int in log_.keys(): if log_[i][1] != null and not there.has(i) and ((i >> 12 == c) if i < MADE else chunk_at(log_[i][1][4], log_[i][1][5]) == c):
		if i >= MADE: apply(no, i, null, {}, true)
		else: push_warning("a change of a wild thing the host does not know: %d" % i)
