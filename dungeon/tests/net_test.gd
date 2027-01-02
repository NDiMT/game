extends SceneTree
## godot --headless --path . -s tests/net_test.gd   the message layer on a bad line inside one process: order, once only, seats, the host leaves
const Link := preload("res://net/link.gd")
const Pack := preload("res://net/pack.gd")
const Fault := preload("res://net/fault.gd")
class Wire extends RefCounted:                                   # everybody in one process
	static var all := {}
	var state := "closed"; var why := ""; var me := ""; var inbox := []; var most := 2900
	func _init(n: String) -> void: me = n
	func open(_c: String, _n: bool) -> void:
		state = "up"
		for k in all: all[k].inbox.append(["in", me]); inbox.append(["in", k])
		all[me] = self
	func poll(_d: float) -> void: pass
	func send(b: PackedByteArray) -> void:
		for k in all:
			if k != me: all[k].inbox.append(["msg", me, b])
	func close() -> void:
		if all.erase(me):
			for k in all: all[k].inbox.append(["out", me])
var bad := 0
func ok(c: bool, s: String) -> void:
	if not c: bad += 1; print("BAD ", s)
func _init() -> void:
	for x in [null, true, 5, -7, 300, -90000, 1.25, -3.5, "abc", "x".repeat(200), [1, [2, "b"]], {"a": 1, "b": [1.5]}]: ok(JSON.stringify(Pack.decode(Pack.encode(x))) == JSON.stringify(x), "pack " + str(x))
	seed(5)
	for i in 3000:                                                 # rubbish must not hurt
		var b := PackedByteArray()
		for k in randi() % 40: b.append([randi() % 128, 0x80 + randi() % 32, 0xc0 + randi() % 12].pick_random())
		Pack.decode(b)
	run.call_deferred()
func run() -> void:
	var L := []; var heard := []
	for i in 3:
		var l := Link.new(); L.append(l); heard.append([])
		l.event.connect(func(f, k, a): heard[i].append([f, k, a[0]]))
		l.state_fn = func(_b): return [i, float(l.now())]
		l.open(Fault.new(Wire.new("abc"[i]), 90, 60, 0.15), "TEST", i == 0)
		await spin(L, 0.4)
	await spin(L, 1.5)
	for l in L: ok(l.status == "in" and l.host == "a" and l.seats == ["a", "b", "c"], "seats %s %s %s" % [l.status, l.host, l.seats])
	for k in 40:
		L[0].tell("all", [k]); L[1].tell("host", [k], Link.HOST); L[2].tell("one", [k], "b")
		await spin(L, 0.04)
	await spin(L, 2.0)
	var want := func(i: int, f: String, k: String) -> Array: return heard[i].filter(func(e): return e[0] == f and e[1] == k).map(func(e): return e[2])
	for i in 3: ok(want.call(i, "a", "all") == range(40), "all heard by %d: %s" % [i, want.call(i, "a", "all")])
	ok(want.call(0, "b", "host") == range(40), "host heard"); ok(want.call(1, "c", "one") == range(40), "one heard"); ok(want.call(0, "c", "one") == [], "not meant for a")
	var s: Array = L[1].around("a"); ok(s.size() == 3 and s[0][0] == 0, "snapshots")
	print("delay ms ", L[1].delay("a"), " rtt ", L[1].peers["a"].rtt, " biggest ", L[0].biggest)
	ok(L[1].peers["a"].rtt > 170 and L[1].peers["a"].rtt < 420, "rtt")
	L[0].close(); L[1].tell("host", [99], Link.HOST); await spin(L, 1.5)
	ok(L[1].is_host() and L[2].host == "b" and L[1].seats == ["b", "c"] and L[2].seats == ["b", "c"], "takeover %s %s %s" % [L[1].host, L[2].host, L[2].seats])
	ok(heard[1][-1] == ["b", "host", 99], "what the old host never answered")
	await doors(); print("NET bad ", bad); quit(1 if bad else 0)
## A slow phone behind the door, or nobody
func doors() -> void:
	Wire.all.clear(); var t := Time.get_ticks_msec(); var secs := func() -> float: return (Time.get_ticks_msec() - t) / 1000.0
	var alone := Link.new(); alone.open(Wire.new("x"), "NONE", false); while alone.status != "failed" and secs.call() < 9.0: await spin([alone], 0.1)
	ok(alone.why == "nobody" and secs.call() > 5.0 and secs.call() < 8.0, "nobody after 6 s: %s %.1f" % [alone.why, secs.call()])
	Wire.all.clear(); var a := Link.new(); a.open(Wire.new("h"), "SLOW", true); a.busy(30000)                  # it opens, says so, and then builds its room for 9 s
	var b := Link.new(); b.open(Wire.new("j"), "SLOW", false); await spin([b], 9.0)
	ok(b.status == "looking" and b.someone(), "waits for somebody who is there but silent: " + b.status)
	await spin([a, b], 1.0); ok(b.status == "in" and a.seats == ["h", "j"], "and comes in when he speaks: %s %s" % [b.status, a.seats])
	b.busy(30000); await spin([a], 9.0); ok(a.seats == ["h", "j"], "a seat is kept for who said he is busy"); await spin([a, b], 1.0); ok(b.is_host() == false and b.status == "in", "and he goes on")
	await spin([a], 8.0); ok(a.seats == ["h"], "silence without a word still ends after 7 s: %s" % [a.seats])
	Wire.all.clear(); t = Time.get_ticks_msec(); var c := Link.new(); var d := Link.new(); c.open(Wire.new("c"), "BOTH", false); d.open(Wire.new("d"), "BOTH", false)
	while (c.status != "failed" or d.status != "failed") and Time.get_ticks_msec() - t < 9000: await spin([c, d], 0.1)
	ok(c.why == "nobody" and d.why == "nobody", "two who only look do not wait for each other")
func spin(L: Array, sec: float) -> void:
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < sec * 1000:
		for l in L: l.poll(0.016)
		await process_frame
		OS.delay_msec(8)
