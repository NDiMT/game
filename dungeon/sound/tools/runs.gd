extends "res://tools/sim.gd"
## Whole runs with bots as in tools/sim.gd, each player with an ear, nothing to be heard: does anything break, what is asked for, what is never there?
##   tools/gd.sh 58 -s sound/tools/runs.gd -- cls=knight,mage seed=1 runs=1        settings as in tools/sim.gd
const Sound := preload("res://sound/sound.gd")
var count := {}
func ready_man(m: Dictionary) -> void:
	super(m); m.sound = Sound.new(); m.sound.hurry = true; m.sound.log_ = []; root.add_child(m.sound); m.sound.set_process(false); m.sound.setup(m.play, m.look)
func turn() -> bool:
	var go := super()
	for m: Dictionary in men: if m.has("sound") and m.play and not m.play.room.is_empty(): m.sound._process(DT)
	return go
func remove(m: Dictionary) -> void:
	if m.has("sound"):
		for x: Array in m.sound.log_: count[x[1]] = count.get(x[1], 0) + 1
		m.sound.queue_free()
	super(m)
func _finalize() -> void:
	var l := count.keys(); l.sort_custom(func(a: String, b: String) -> bool: return count[a] > count[b]); print("HEARD ", " ".join(l.map(func(n: String) -> String: return "%s:%d" % [n, count[n]])))
	print("NEVER ", " ".join(Sound.MIX.keys().filter(func(n: String) -> bool: return not count.has(n) and not n.begins_with("tail_"))))
