extends RefCounted
## Who is here, who decides, what is true now and what has happened: one message layer over any transport (offline, room, relay, fault).
## Every message is whole: [version, number, clock, term (> 0: I decide), seats, {peer: [last event heard, its clock, held ms]}, events, state, ms I may be silent now (see busy()), what parcel.gd adds or null].
## State is absolute and may be lost. Events are numbered, ride in every message until everybody meant has said so, and arrive once and in order.
##
##   open(transport, code, create)   close()
##   status        "off" "opening" "looking" "in" "failed" (why: "nobody" "full" "taken" "version" "unreachable" "busy" "lost")
##   me, host, seats (ids in the order they came; 4 at most), is_host()
##   state_fn      func(bytes: int) -> Variant, asked before every message
##   tell(kind, args, to)            to: "" everybody and me, HOST whoever decides, or one id. Heard as signal event(from, kind, args), also by myself
##   hand_over()   I am the host and go away for a while (a phone in a pocket)
##   parcel.send(to, name, bytes), signal parcel.got(from, name, bytes)   for what is bigger than a message
##   busy(ms)      says to all: I am about to build something and cannot speak for up to ms. Call it right before; the next ordinary message ends it
##   someone()     while "looking": somebody is behind that door, even if he has not said a word yet
##   around(id)    [older state, newer state, 0..1 (a little more when late)] for what is shown now, or [] ; newest(id)
##   when(id, t)   my clock when something that happens at t on id's clock is shown here ; now() my clock in ms
signal event(from: String, kind: String, args: Array)
signal seated(id: String)
signal left(id: String)
signal decides(id: String)                                     # another host than before (maybe me)
signal changed                                                  # status

const Pack := preload("res://net/pack.gd")
const Parcel := preload("res://net/parcel.gd")
const VERSION := 1
const HOST := "@"
const SEATS := 4
const EVERY := 50                                              # ms between messages
const SOONEST := 34                                            # when something happened
const SILENT := 7000                                           # ms without a word: gone
const LARGE := 1100                                             # bytes of one event; longer ones go in pieces
const LONG := 45000                                            # the longest one waits for somebody who is known to be there but busy (a slow phone building its first room)
const EMPTY := 6000                                            # so long nobody at all behind the door: there is nobody

var status := "off"
var why := ""
var code := ""
var me := "me"
var host := ""
var term := 0
var seats: Array = []
var state_fn := Callable()
var peers := {}
var parcel: RefCounted = Parcel.new()                         # big things, see net/parcel.gd
var bytes_out := 0
var bytes_in := 0
var biggest := 0
var _t: RefCounted
var _create := false
var _away := {}                                                # ids the transport said have left
var _out := []                                                 # [number, to, kind, args]
var _n := 1
var _seq := 0
var _sent := 0
var _soon := false
var _polled := 0
var _waited := 0                                               # ms of looking, only while this machine itself is awake

static var clock := -1                                          # tests (play/tests/bench.gd): the time in ms when several machines live in one process
func now() -> int: return Time.get_ticks_msec() if clock < 0 else clock
func is_host() -> bool: return host == me and status == "in"

func open(transport: RefCounted, code_: String, create: bool) -> void:
	_t = transport; code = code_; _create = create; status = "opening"; why = ""; _waited = 0
	peers.clear(); _away.clear(); seats = []; host = ""; term = 0; _out.clear(); parcel.clear()
	_t.open(code_, create); changed.emit()

func close() -> void:
	if _t: _t.close()
	_t = null; status = "off"; changed.emit()

func _fail(s: String) -> void:
	if status == "in" and s == "lost": alone(); return
	why = s; status = "failed"
	if _t: _t.close()
	changed.emit()

## The line is dead: go on by oneself
func alone() -> void:
	if _t: _t.close()
	_t = load("res://net/offline.gd").new(); _t.open("", true); _t.me = me; why = "lost"
	for id in peers.keys(): _gone(id)
	_take(); changed.emit()

func busy(ms: int) -> void:
	if _t and _t.state == "up" and status in ["looking", "in"]: _send(now(), clampi(ms, 0, LONG)); _t.poll(0.0)
## The phone goes into a pocket: somebody else decides at once, not after SILENT. I stay in the room, last in line
func hand_over() -> void:
	if not is_host() or peers.is_empty() or _t == null: return
	host = ""; _orphan = now(); seats.erase(me); seats.append(me); _send(now()); _t.poll(0.0)
var _orphan := 0
func someone() -> bool:                                         # those who only look themselves (term 0, but talking) do not count
	return peers.values().any(func(p: Dictionary) -> bool: return p.seq < 0 or p.term > 0)

func tell(kind: String, args: Array = [], to := "") -> void:
	if to == HOST and host != "": to = host
	if to != me and not (to == "" and peers.is_empty()):
		var b := Pack.encode(args); _soon = true
		if b.size() <= LARGE: _out.append([_n, to, kind, args]); _n += 1
		else:                                                      # too long for one message (a full pack, a player's whole record): in pieces, put together again by _heard
			var all := ceili(b.size() / float(LARGE)); largest = maxi(largest, b.size()); for i in all: _out.append([_n, to, "~", [kind, i, all, b.slice(i * LARGE, mini((i + 1) * LARGE, b.size()))]]); _n += 1
	if to == "" or to == me: event.emit(me, kind, args)
var _pieces := {}                                              # from -> [kind, bytes so far, next piece]
var largest := 0                                               # the longest event so far, for the tests
func _heard(from: String, kind: String, a: Array) -> void:
	if kind != "~": event.emit(from, kind, a); return
	if a.size() != 4 or not a[3] is PackedByteArray or not a[1] is int: return
	if a[1] == 0: _pieces[from] = [Pack.text(a[0]), PackedByteArray(), 0]
	var q: Array = _pieces.get(from, []); if q.is_empty() or q[2] != a[1] or q[1].size() > 200000: return
	q[1].append_array(a[3]); q[2] += 1; if q[2] < Pack.whole(a[2]): return
	_pieces.erase(from); var x: Variant = Pack.decode(q[1]); if x is Array: event.emit(from, q[0], x)

func poll(dt: float) -> void:
	if _t == null: return
	_t.poll(dt)
	if _t == null: return
	match _t.state:
		"failed": _fail(_t.why); return
		"up":
			if status == "opening":
				me = _t.me; status = "looking"; _waited = 0
				if _create: _take()
				else: changed.emit()
	for m in _t.inbox.duplicate():
		match m[0]:
			"in": _away.erase(m[1]); _meet(m[1])
			"out": _away[m[1]] = true; _gone(m[1])                      # a slow message of his may still come: it must not seat him again
			"msg" when not _away.has(m[1]): bytes_in += m[2].size(); _read(m[1], m[2])
	if _t == null: return
	_t.inbox.clear()
	var t := now()
	if status == "looking":
		_waited += clampi(t - _polled, 0, 250)                             # by our own frames: a machine that stood still itself has not waited
		_polled = t
		if _waited > (LONG if someone() else EMPTY): _fail("nobody"); return
	for id in peers.keys():
		if t - peers[id].last > maxi(LONG if status == "looking" and peers[id].seq < 0 else SILENT, peers[id].busy): _gone(id)
	if status == "in" and host == "":
		if _orphan == 0: _orphan = t
		elif t - _orphan > 2500: _orphan = 0; seats = seats.filter(func(s: String) -> bool: return s == me or peers.has(s)); _heir()
	else: _orphan = 0
	if status in ["looking", "in"] and _t.state == "up" and t - _sent >= (SOONEST if _soon else EVERY): _send(t)

# ------------------------------------------------------------------ people
func _meet(id: String) -> Dictionary:
	if not peers.has(id):
		peers[id] = {"seq": -1, "got": -1, "acked": _n - 1, "last": now(), "heard": 0, "clock": 0, "off": 0.0, "near": INF, "near2": INF, "turn": 0, "delay": 110.0, "rtt": 0.0, "snaps": [], "term": 0, "busy": 0}
	return peers[id]

func _gone(id: String) -> void:
	if not peers.has(id): return
	peers.erase(id); parcel.gone(id); _pieces.erase(id)
	var sat := seats.has(id)
	seats.erase(id)
	if id == host:                                                 # the next one in line decides now
		host = ""
		_heir()
	if sat: left.emit(id)

func _heir() -> void:
	if status != "in": return
	for s in seats:
		if s == me: _take(); return
		if peers.has(s): return                                       # that one will say so
	_take()

func _take() -> void:
	term += 1; host = me; status = "in"
	if not seats.has(me): seats.append(me)
	seats = seats.filter(func(s): return s == me or peers.has(s))
	for e in _out:
		if e[1] != "" and e[1] != me and not peers.has(e[1]): e[1] = me; _heard(me, e[2], e[3])   # what the old one never answered
	decides.emit(me); changed.emit()

# ------------------------------------------------------------------ messages
func _send(t: int, quiet := 0) -> void:
	var ack := {}; var low := 1 << 60
	for id in peers:
		var p: Dictionary = peers[id]
		if p.heard: ack[id] = [p.got, p.clock, t - p.heard]
		low = mini(low, p.acked)
	while not _out.is_empty() and _out[0][0] <= low: _out.pop_front()
	_seq += 1; _soon = false; _sent = t
	var count := mini(_out.size(), 24); var b: PackedByteArray
	while true:
		var m := [VERSION, _seq, t, term if host == me else 0, seats if host == me else [], ack, _out.slice(0, count), null, quiet, null]
		var head := Pack.encode(m).size()
		if head > _t.most * 0.7 and count > 1: count = count / 2; continue
		if state_fn.is_valid(): m[7] = state_fn.call(_t.most - head - 8)
		b = Pack.encode(m)
		if b.size() <= _t.most or count == 0:
			m[9] = parcel.fill(_t.most - b.size() - 40)
			if m[9] != null: b = Pack.encode(m)
			break
		count = count / 2
	if b.size() > _t.most: push_error("message of %d bytes" % b.size()); return
	biggest = maxi(biggest, b.size()); bytes_out += b.size(); _t.send(b)

func _read(id: String, b: PackedByteArray) -> void:
	var m: Variant = Pack.decode(b)
	if not m is Array or m.size() < 8 or not m[1] is int or not m[2] is int: return
	if m[0] != VERSION:
		if status == "looking" and Pack.whole(m[3]) > 0: _fail("version")
		return
	var p := _meet(id); var t := now()
	p.last = t; p.busy = clampi(Pack.whole(m[8]), 0, LONG) if m.size() > 8 else 0
	if m[1] <= p.seq: return                                        # late: a newer one has been here
	p.seq = m[1]; p.heard = t; p.clock = m[2]
	# clocks: the quickest message of the last seconds says how far apart they are, the slow ones how long to wait
	var late := float(t - m[2])
	if t - p.turn > 4000: p.near2 = p.near; p.near = INF; p.turn = t
	p.near = minf(p.near, late); p.off = minf(p.near, p.near2)
	var need := clampf(late - p.off + EVERY * 1.6, 80.0, 400.0)
	p.delay = lerpf(p.delay, need, 0.25 if need > p.delay else 0.012)
	var a := Pack.list(Pack.dict(m[5]).get(me), 3)
	if a:
		p.acked = maxi(p.acked, mini(Pack.whole(a[0]), _n - 1)); p.rtt = lerpf(p.rtt, clampf(t - Pack.whole(a[1]) - Pack.whole(a[2]), 0, 3000), 0.1 if p.rtt > 0 else 1.0)
	# who decides
	p.term = Pack.whole(m[3])
	if id == host and p.term == 0 and status == "in": seats.erase(id); seats.append(id); host = ""; _heir()      # he handed over
	if p.term > term or (p.term == term and p.term > 0 and (host == "" or (host == me and id < me))):
		var old := host; term = p.term; host = id
		for e in _out:
			if e[1] == old and old != "" and old != id: e[1] = id
		if old != id and status == "in": decides.emit(id)
	if id == host and p.term > 0:
		var s := Pack.list(m[4]).filter(func(x): return x is String and x.length() < 40).slice(0, SEATS)
		var before := seats; seats = s
		if status == "looking":
			if s.has(me): status = "in"; before = []; decides.emit(id); changed.emit()
			elif s.size() >= SEATS: _fail("full"); return
		if status == "in":
			for x in s:
				if not before.has(x): seated.emit(x)
			for x in before:
				if not s.has(x) and x != me: left.emit(x)
	elif is_host() and not seats.has(id) and seats.size() < SEATS: seats.append(id); seated.emit(id)
	if m[7] != null:
		p.snaps.append([m[2], m[7]])
		while p.snaps.size() > 2 and p.snaps[1][0] < m[2] - 900: p.snaps.pop_front()
	if m.size() > 9 and m[9] != null: parcel.read(id, me, m[9])
	if not peers.has(id): return
	for e in Pack.list(m[6]):
		if not e is Array or e.size() < 4 or not e[0] is int or not e[2] is String or not e[3] is Array: continue
		if p.got >= 0 and e[0] <= p.got: continue
		p.got = e[0]                                                   # the list has no holes: a jump only means that I was away
		if (e[1] == "" or e[1] == me) and status == "in": _heard(id, e[2], e[3])
		if not peers.has(id): return

func shown(id: String) -> float: return now() - peers[id].off - peers[id].delay if peers.has(id) else float(now())
func when(id: String, t: float) -> float: return t + peers[id].off + peers[id].delay if peers.has(id) else t
func delay(id: String) -> float: return peers[id].delay if peers.has(id) else 0.0
func newest(id: String) -> Variant: return peers[id].snaps[-1][1] if peers.has(id) and peers[id].snaps else null
func age() -> int: return roundi(now() - peers[host].off - peers[host].snaps[-1][0]) if peers.has(host) and peers[host].snaps else 0      # ms since the host was as I know him now: what I believe is what he believed then, never anything else
func around(id: String) -> Array:
	if not peers.has(id) or peers[id].snaps.is_empty(): return []
	var s: Array = peers[id].snaps; var t := shown(id)
	for i in range(s.size() - 1, 0, -1):
		if s[i - 1][0] <= t: return [s[i - 1][1], s[i][1], clampf((t - s[i - 1][0]) / maxf(s[i][0] - s[i - 1][0], 1.0), 0.0, 1.0 + 120.0 / maxf(s[i][0] - s[i - 1][0], 1.0))]
	return [s[0][1], s[0][1], 0.0]
