extends SceneTree
## tools/gd.sh 50 -s tests/warm_test.gd   invented times for the scales of dark/look.gd (does a freeze lead to a lower tier?), and the order of dark/warm.gd
var bad := 0
class Help:                                                      # the page's helper (window.__glsl), as far as dark/warm.gd asks it
	var parallel := true; var off := ""; var of := ""
	func ready(_k: String) -> bool: return of == ""
	func left() -> int: return 3
func no(t: String) -> void: bad += 1; print("NO: ", t)
func _init() -> void: _all.call_deferred()
func feed(l: Node, s: float, dt: float, hitch := 0.0, every := 0) -> void:
	var t := 0.0; var i := 0
	while t < s:
		i += 1; var d := hitch if every > 0 and i % every == 0 else dt; l._weigh(d); t += d
func _all() -> void:
	load("res://core/look.gd").dark = true; var Warm: GDScript = load("res://dark/warm.gd"); var L: GDScript = load("res://dark/look.gd")
	var l: Node = L.new(); l.cold = true; root.add_child(l); l.own = true
	Warm.busy = true; l.set_tier(1)
	feed(l, 200.0, 0.016, 0.7, 2); if l.tier != 1: no("freezes of 0.7 s while warming led to tier %d" % l.tier)
	feed(l, 60.0, 0.15); if l.tier != 1: no("a row of 150 ms while warming led to tier %d" % l.tier)
	feed(l, 6.0, 0.034); if l.tier != 1: no("34 ms while warming led to tier %d" % l.tier)
	Warm.busy = false
	feed(l, 1.4, 0.034); if l.tier != 1: no("what was weighed before counted after")
	feed(l, 6.0, 0.012); if l.tier != 1: no("rose or fell too soon")
	feed(l, 5.0, 0.040); if l.tier != 2: no("a slow machine stayed on tier %d" % l.tier)
	l.set_tier(2); Warm.busy = true; l._weigh(0.016); Warm.busy = false; l._before = 0.0
	feed(l, 9.0, 0.012); if l.tier != 1: no("a quick one that fell while warming did not come back: %d" % l.tier)
	l.queue_free()
	var w: Node = Warm.new(); w.list(); var last := -1
	for j: Array in w._jobs: if j[2] < last: no("order") ; last = j[2]
	for f: String in Warm.shaders(): var k := f.trim_prefix("res://dark/").trim_suffix(".gdshader"); if not Warm.DRAWN.has(k) and not k in Warm.NEVER: no("dark/warm.gd DRAWN does not know " + k)
	for k: String in Warm.DRAWN: if not FileAccess.file_exists("res://dark/%s.gdshader" % k): no("DRAWN has %s, which is no file" % k)
	if not w.stuck(0): no("the first door does not wait")
	w._jobs = w._jobs.filter(func(j: Array) -> bool: return j[2] == 2); w._cost.assign([10, 20, 30]); if w.stuck(1): no("a quick machine waits at the second door")
	w._cost.assign([400, 500]); if not w.stuck(1): no("late shaders without a helper: the door does not wait")
	w._doors = 0; if w.stuck(1): no("one door does more than its share")
	if not w.stuck(2): no("the next door does nothing")
	w._jobs = [["a", null, 1, "beasts/beast", 1], ["b", null, 1, "magic/arc", 2]]; w.open = true; w._doors = 0; w._cost.assign([400, 500])      # a slow machine behind the title
	if w._next() != -1: no("without a helper a dear shader is drawn where one sees it")
	var h := Help.new(); Warm._asked = true; Warm._js = h; if w._next() != 0: no("with the page's helper a ready shader is not drawn: %d" % w._next())
	h.of = "x"; if w._next() != -1: no("a shader that is not ready is drawn")
	Warm._js = null
	w.free(); print("WARM TEST bad ", bad); quit(mini(bad, 1))
