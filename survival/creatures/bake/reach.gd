extends "res://creatures/bake/duel.gd"
## Is there a safe spot? Somebody stands still in many random places, two beasts start 14 m away: how long until each place is bitten. creatures/bake/reach.sh foes=skulk n=24
var _n := 0
var _w := 0.0
var _bad: Array = []
var _all: Array = []
var _hp := 100.0
func drive(inp: Node, dt: float) -> void:
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me; me.dark = -5.0; me.mercy = 0.0; _w += dt; var out: bool = _w > 25.0; var bit: bool = _n > 0 and me.meters.health < _hp - 2.0
	if _n == 0 or out or bit:
		if _n > 0: _all.append(_w)
		if _n > 0 and out: _bad.append([me.p.round(), game.creatures.near(me.p, 40.0).filter(func(b: Object) -> bool: return b.herd == 9000).map(func(b: Object) -> String: return "%.0fm %s stuck %.1f" % [b.p.distance_to(me.p), b.act, b.stuck])])
		for id: int in game.creatures.all.keys(): game.creatures.mind.gone(game.creatures.all[id]) if game.creatures.all[id].herd == 9000 else null; game.creatures.all.erase(id)
		if _n >= int(args.get("n", "24")): _all.sort(); print("DUEL reach %s: %d places, bitten after %.1f s (middle), %.1f (slowest), never in 25 s: %s" % [args.get("foes", "skulk"), _n, _all[_all.size() / 2], _all[-1], _bad]); get_tree().quit(); return
		_n += 1; _w = 0.0; me.meters.health = 60.0; seed(_n * 77); var r: float = game.country.size() * 0.42 if game.country.has_method("size") else 90.0
		for k in 60:
			me.p = game.on_land(randf_range(-r, r), randf_range(-r, r))
			if game.country.walk_at(me.p.x, me.p.z): break
		game.creatures.mind.herds[9000] = {"kind": args.get("foes", "skulk"), "at": me.p, "cross": game.link.me, "angry": 60.0, "woke": 0.0, "turn": [], "n": 1}
		for k in 2:
			var q: Vector3 = me.p
			for tr in 40:
				q = game.on_land(me.p.x + cos(tr * 2.4 + k) * 13.0, me.p.z + sin(tr * 2.4 + k) * 13.0)
				if game.country.walk_at(q.x, q.z): break
			var b: Object = game.creatures.spawn(args.get("foes", "skulk"), q); b.herd = 9000; b.mem.i = k; b.nest = 0; b.home = me.p; b.cross = game.link.me
	_hp = me.meters.health
