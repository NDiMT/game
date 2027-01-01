extends RefCounted
## For pictures only: tools/shot.sh ... myst=full,anchor@20    full the Signal is whole    anchor@s count@s sink@s small@s beam@s this scene, s seconds in    up    went    drag@x/z    dawn@s    lie@1..5    draw@signal
static func run(m: Node, spec: String) -> void:
	var w: RefCounted = m.world; var g: Node = m.game
	for q: String in spec.split(","):
		var k := q.get_slice("@", 0); var v := float(q.get_slice("@", 1)) if q.contains("@") else 0.0; var d: int = maxi(m.day(), 1)
		match k:
			"full": m.tell("sig", [1, 1, 1, 2, 3])
			"part": m.tell("sig", [1, 0, 1, 1, 2])
			"anchor":
				if m.part() != "night": w.clock = g.time.at(maxi(3, d), "night") + 20.0
				m.tell("sig", [1, 1, 1, 2, 3]); m.night.light(m.places.sig.t); var a: Array = m.fact("anchor").duplicate(); a[0] = w.clock - v; m.tell("anchor", a)
			"count": w.clock = g.time.at(d, "night") + 45.0 + v
			"sink": w.clock = g.time.at(maxi(2, d), "night") + 18.0; m.night._slow = 0.0; m.night.think(0.1); w.clock = g.time.at(maxi(2, d), "night") + 35.0 + v
			"small": w.clock = g.time.at(maxi(3, d), "night") + 18.0; m.tell("sink", [1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]); m.tell("case", "gone_shut"); m.night._slow = 0.0; m.night.think(0.1); w.clock = g.time.at(maxi(3, d), "night") + 36.0 + v
			"up": m.tell("up", true); m.tell("anchorid", w.put("anchor", m.land(g.me.p.x + 3.0, g.me.p.z - 9.0), 0.5).id); m.tell("anchor", [w.clock - 700.0, g.me.p.x + 3.0, g.me.p.z - 9.0, g.me.p.x, g.me.p.z])
			"drag": m.tell("drag", [g.me.p.x + 3.0, g.me.p.z])
			"dawn": w.clock = g.time.at(d + 1, "dawn") + v; m.odd.part(d + 1, "dawn")
			"beam": m.tell("anchor", [1.0, 30.0, -30.0, 30.0, 0.0]); m.tell("up", true); m.tell("beam", w.clock - v)
			"lie": m.places._lie(m.places.cots[int(v) - 1][2])
			"draw": m.glass.draw_(q.get_slice("@", 1))
			"fire": w.put("campfire", m.land(g.me.p.x + 2.0, g.me.p.z - 1.0), 0.0, {"f": 160.0}); w.put("stool", m.land(g.me.p.x + 0.6, g.me.p.z - 2.8), 0.0)
			"mind": g.me.meters.mind = v
			"case": m.tell("case", "shut"); w.put("suitcase", m.land(g.me.p.x + 1.4, g.me.p.z - 1.0), 0.5)
