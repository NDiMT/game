extends RefCounted
## Who did what in this run, for the last page: every page counts for itself what it sees everybody do (an act that begins: data/ids.json acts), so nothing more travels on the line.
##   watch(game) each frame      clear()      honours(game) -> [[player, crew member, deed, how often], ...] everybody another deed, the one he is best at
const WORTH := {"fire": 60.0, "load": 24.0, "mend": 7.0, "coal": 4.0, "swing": 26.0, "fall_off": 1.6}      # what a middling pair of hands does in a run
var of := {}                                                     # player -> {deed: n}
var _was := {}                                                   # player -> [actn, act, when]
var _who := {}
func clear() -> void: of.clear(); _was.clear(); _who.clear()
func watch(g: Node) -> void:
	for id: String in g.players:
		var q: Dictionary = g.players[id]; var w: Array = _was.get(id, [-1, "", 0.0]); _who[id] = q.who; if w[0] == q.actn and w[1] == q.act: continue
		var n := {"act": q.act}; _was[id] = [q.actn, q.act, g.time]; if not WORTH.has(n.act) or (n.act == "mend" and w[1] == "mend" and g.time - w[2] < 0.9): continue
		if not of.has(id): of[id] = {}
		of[id][n.act] = of[id].get(n.act, 0) + 1
func honours(g: Node) -> Array:
	var o := []; var left: Array = g.players.keys(); var gone := {}
	while left:
		var best := [-1.0, "", ""]
		for id: String in left:
			for d: String in WORTH:
				var s: float = of.get(id, {}).get(d, 0) / WORTH[d]; if not gone.has(d) and s > best[0]: best = [s, id, d]
		if best[1] == "": best[1] = left[0]
		left.erase(best[1]); var n: int = of.get(best[1], {}).get(best[2], 0); if n == 0: best[2] = "idle"
		else: gone[best[2]] = true
		o.append([best[1], g.players[best[1]].who, best[2], n])
	return o
