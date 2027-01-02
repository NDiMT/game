extends SceneTree
## What the parts of a frame cost: godot --headless --path . -s play/tests/cost.gd -- n=2 secs=60 (of the game) fight=market_day
const World := preload("res://play/tests/world.gd")
const St := preload("res://play/tests/stubs.gd")
const Link := preload("res://net/link.gd")
const Pack := preload("res://net/pack.gd")
func _initialize() -> void:
	var a := {"god": "1"}; for x: String in OS.get_cmdline_user_args(): a[x.get_slice("=", 0)] = x.substr(x.find("=") + 1) if x.contains("=") else "1"
	var n := int(a.get("n", "2")); var data: RefCounted = load("res://core/data.gd").new(); Link.clock = 1000; var b := a.duplicate(); b.mates = str(n); b.seed = "1"; var w: Array = []
	for i in n: w.append(World.new(root, data, i, b))
	for i in n: w[i].go(i, n, b)
	var h: Node = w[0].game; h.host.rng.seed = 5; h.host.god = true; h.host.start(); h.S.run[1] = 1; var l := data.d.fights.fights.keys() as Array; var k := 0; h.host.begin(a.get("fight", l[0]))
	var t := []; for i in n: t.append([])
	var sum := []; for i in n: sum.append({})
	var steps := int(float(a.get("secs", "60")) * 30.0)
	for s in steps:
		Link.clock = 1000 + s * 33; if h.S.phase != "fight": k += 1; h.host.begin(a.get("fight", l[k % 9]))
		for i in n:
			var t0 := Time.get_ticks_usec(); w[i].game.tick(1.0 / 30.0); t[i].append(Time.get_ticks_usec() - t0)
			for q: String in w[i].game.heavy: sum[i][q] = sum[i].get(q, 0.0) + w[i].game.heavy[q]; if s > 60: w[i].top = w[i].top if w[i].top.get(q, 0.0) > w[i].game.heavy[q] else _with(w[i].top, q, w[i].game.heavy[q])
			w[i].game.heavy.clear()
	for i in n: var z: Array = t[i].duplicate(); z.sort(); print("player %d: mean %.2f ms, 99%% %.2f, worst %.2f; means %s; worst %s; biggest message %d" % [i, z.reduce(func(x: float, y: float) -> float: return x + y, 0.0) / z.size() / 1000.0, z[int(z.size() * 0.99)] / 1000.0, z[-1] / 1000.0, _r(sum[i], steps), _r(w[i].top, 1), w[i].game.link.biggest])
	var s1: Array = h.S.pack(); var f1: Array = h.foes.pack(); var t1 := Time.get_ticks_usec()
	for i in 100: Pack.encode(s1)
	var t2 := Time.get_ticks_usec()
	for i in 100: Pack.encode(f1)
	var t3 := Time.get_ticks_usec(); var bs := Pack.encode(s1)
	for i in 100: Pack.decode(bs)
	var t4 := Time.get_ticks_usec(); print("S: encode %.3f ms %d bytes, decode %.3f; foes %d: encode %.3f, %d bytes" % [(t2 - t1) / 100000.0, bs.size(), (t4 - t3) / 100000.0, f1.size(), (t3 - t2) / 100000.0, Pack.encode(f1).size()])
	quit()
func _with(d: Dictionary, k: String, v: float) -> Dictionary: d[k] = v; return d
func _r(d: Dictionary, n: float) -> String: return ", ".join(d.keys().map(func(k: String) -> String: return "%s %.2f" % [k, d[k] / n]))
