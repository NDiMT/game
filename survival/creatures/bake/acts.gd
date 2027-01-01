extends "res://creatures/bake/duel.gd"
## The small things between people and animals, one after another in the real game: creatures/bake/acts.sh   prints ACTS ok / BAD
var _step_ := 0
var _till := 0.0
var _b: Object
var _bad := 0
func _say(ok: bool, what: String) -> void: print("DUEL ", "ok  " if ok else "BAD ", what); _bad += 0 if ok else 1
func _lies(k: String, p: Vector3) -> int:
	var n := 0
	for t: Object in game.world.near(p, 6.0, func(t: Object) -> bool: return t.def.get("lies", false)): if t.kind == k or str(t.d.get("s", [""])[0]) == k: n += 1
	return n
func drive(inp: Node, _dt: float) -> void:
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me; me.dark = -5.0; me.meters.health = 70.0; _t2 += _dt; if _t2 < _till: return
	var c: Node = game.creatures; var w: RefCounted = game.world; var p: Vector3 = me.p; _step_ += 1
	match _step_:
		1: c.all.clear(); _b = c.spawn("thatcher", game.on_land(p.x + 1.8, p.z)); c.mind.act(_b, "sleep"); _b.sleep = 20.0; _till = _t2 + 0.5
		2: var o: Dictionary = c.offers("me", p); _say(o.get("verb", "") == "pluck", "a sleeping Thatcher offers its roof %s" % o.get("word", "")); _n0 = _has("thatch"); game.ask(["with", _b.id, "pluck"]); _till = _t2 + 0.6
		3: _say(_has("thatch") > _n0 or _lies("thatch", p) > 0, "thatch in the hand %d, on the ground %d" % [_has("thatch") - _n0, _lies("thatch", p)]); _say(c.offers("me", p).get("verb", "") != "pluck", "not twice from the same one"); _b = c.spawn("hopkin", game.on_land(p.x - 1.0, p.z)); c.all.erase(c.all.keys()[0]); c.mind.act(_b, "hide"); _b.wait = 20.0; _till = _t2 + 0.4
		4: var o: Dictionary = c.offers("me", p); _say(o.get("verb", "") == "pull", "a hidden Hopkin looks like a root"); game.ask(["with", _b.id, "pull"]); _till = _t2 + 0.5
		5: _say(_b.act != "hide" or not c.all.has(_b.id), "and is none: it %s" % _b.act); _till = _t2 + 0.2
		6: c.all.clear(); var s: Object = w.put("snare_set", game.on_land(p.x + 3.0, p.z + 3.0), 0.0); _id = s.id; _tries = 0; _till = _t2 + 0.1
		7:
			if w.get_(_id) and w.get_(_id).kind == "snare_set" and _tries < 40: _tries += 1; _step_ = 6; var h: Object = c.spawn("hopkin", w.get_(_id).p + Vector3(0.3, 0, 0)); h.home = h.p; _till = _t2 + 0.4; return
			_say(w.get_(_id) != null and w.get_(_id).kind.ends_with("caught"), "a snare catches one after %d that walked into it" % _tries); c.all.clear()
		8: _b = c.spawn("filch", game.on_land(p.x + 9.0, p.z)); c.spawn("clinker", game.on_land(p.x - 9.0, p.z)); _b.life = 11.0; var d: Variant = c.save(); var n: int = c.all.size() + c.mind.far.size(); c.all.clear(); c.mind.far.clear(); c.load_(d); _till = _t2 + 1.5; _n0 = n; _say(d != null, "saved in %d bytes" % var_to_bytes(d).size())
		9: _say(c.all.size() + c.mind.far.size() >= _n0, "after loading %d of %d" % [c.all.size() + c.mind.far.size(), _n0]); _say((c.all.values() + c.mind.far).any(func(b: Object) -> bool: return b.kind == "filch" and b.life < 14.0), "with its wounds"); c.all.clear(); c.mind.far.clear(); w.put("meat", game.on_land(p.x + 2.0, p.z), 0.0) if false else null; game.host.lay(game.pockets_rule.fresh("flint", 1, w.clock), game.on_land(p.x + 6.0, p.z)); _b = c.spawn("filch", game.on_land(p.x + 9.0, p.z)); _till = _t2 + 25.0
		10: _say(_b.item != "" or _lies("flint", p) == 0, "a Filch near something that lies about: carries '%s', acts %s" % [_b.item, _b.act]); c.hush(6.0, p + Vector3(3, 0, 0)); _b = c.spawn("skulk", game.on_land(p.x + 3.0, p.z + 3.0)); _till = _t2 + 3.0
		11: _say(not _b.act in ["wind", "bite"], "while all are hushed nobody bites"); _say(me.meters.health >= 69.0, "and nobody is hurt"); print("DUEL acts bad %d" % _bad); get_tree().quit()
var _t2 := 0.0
var _n0 := 0
var _id := 0
var _tries := 0
func _has(k: String) -> int:
	var n := 0
	for s: Variant in game.me.pockets.slots: if s and s[0] == k: n += int(s[1])
	return n
