extends RefCounted
## The active skills (data/skills.json "does"): what my two skill buttons do. Passive ones sit where they work: play/me.gd skill() has(), play/fight.gd, play/host.gd, play/body.gd.
##   use(id)   tick(dt)      found  what Sounding has shown: [[place, kind of it, seconds left], ...]   (face may draw it at the edge of the glass)
## What the host has to do for it is asked with  game.ask(["beast" | "hush" | "turn" | "mark" | "word", ...])  (creatures.heard, play/host.gd).
var fight: RefCounted
var me: RefCounted
var game: Node
var found: Array = []
var _pulse := 0.0
func setup(f: RefCounted) -> void: fight = f; me = f.me; game = f.game
func _q(id: String) -> Dictionary: return game.data.skills.get("skills", {}).get(id, {})
func ready(id: String) -> bool: var d: Dictionary = _q(id).get("does", {}); return not _q(id).is_empty() and fight.every.get(id, 0.0) <= 0.0 and fight.breath >= float(d.get("sta", 0))
func tick(dt: float) -> void:
	_pulse -= dt
	for f: Array in found: f[2] -= dt
	found = found.filter(func(f: Array) -> bool: return f[2] > 0.0)
	if _pulse < 0.0 and found:                                  # one more round of light over what was found, and a stroke on the ground towards what lies out of sight
		_pulse = 1.4
		for f: Array in found:
			var b: Object = game.creatures.all.get(f[3]) if f.size() > 3 else null
			if b: f[0] = b.p
			_show(f)
func use(id: String) -> void:
	var q := _q(id); if q.is_empty(): return
	if not ready(id): game.sound.play("no"); return
	var d: Dictionary = q.does; fight.every[id] = float(d.get("every", 1)); fight.spend(float(d.get("sta", 0))); me.use_stop()
	match id:
		"gap": _gap(d)
		"hare_turn": _hare(d)
		"all_hands": _all_hands(d)
		"sounding": _sounding(d)
		"say_word": _word(d)
		"lay_ring": me.lay_ring()
	game.event("skill", id)
func _gap(d: Dictionary) -> void:                                # shoulder first: everybody before me goes back, I do not
	var fwd := Vector3(sin(me.yaw), 0, cos(me.yaw)); var b0: Object = fight.aim({"reach": float(d.reach)}); if b0: me.face_to(b0.p); fwd = (b0.p - me.p).normalized()
	me.stop(); me.show_act("push|heavy|hit", 0.24, null); me.snd("push|swing", me.p); var any := false
	for b: Object in game.creatures.near(me.p, float(d.reach) + 0.9):
		var e: Vector3 = b.p - me.p; e.y = 0.0; e = e.normalized(); if e.dot(fwd) < 0.35: continue
		any = true; game.creatures.flinch(b.id, e.x, e.z); me.fx.burst(b.p + Vector3.UP * 0.6 - e * 0.3, e, "push", 6); game.ask(["beast", b.id, float(d.harm), e.x, e.z, float(d.shove), 1.0, "fists", "", me.p.x, me.p.z, float(d.push), "gap"]); fight.struck[b.id] = 0.0
	me.fx.ring(me.p + fwd * 0.8, 1.3, "push", 0.25, 0.16); me.fx.dust(me.p + fwd, 4)
	if any: me.snd("hit_heavy|hit", me.p + fwd); game.eye.shake = maxf(game.eye.shake, 0.7); fight._stop(0.07); me.nudge(fwd * 0.16)
func _hare(d: Dictionary) -> void:                               # through him: the next blow comes from behind
	var fwd: Vector3 = game.eye.dir(game.input.move).normalized() if game.input.move.length() > 0.2 else Vector3(sin(me.yaw), 0, cos(me.yaw)); var from: Vector3 = me.p; var b: Object = fight.aim({"reach": 4.0})
	var far := float(d.metres); if b: var l: float = b.p.distance_to(me.p); far = clampf(l + 0.5 + fight._size(b), 1.6, far); fwd = Vector3(b.p.x - me.p.x, 0, b.p.z - me.p.z).normalized()
	fight.go(fwd, far, 0.3, float(d.safe)); fight.behind = float(d.behind_for); me.snd("hare|swing", me.p); me.fx.line(from + Vector3.UP * 0.5, from + Vector3.UP * 0.5 + fwd * far, "leaf", 0.3, 0.16); me.fx.line(from + Vector3.UP * 1.1, from + Vector3.UP * 1.1 + fwd * far, "leaf", 0.3, 0.1)
	if b: var id: int = b.id; game.later(0.3, func() -> void: var q: Object = game.creatures.all.get(id); if q and not me.dead: me.face_to(q.p))
func _all_hands(d: Dictionary) -> void:                          # one shout
	me.show_act("cheer", 0.8, null); me.snd("all_hands|shout", me.p); me.fx.ring(me.p, float(d.within) * 0.5, "sound", 0.5, 0.2); me.fx.ring(me.p, 2.0, "push", 0.3, 0.2); game.eye.shake = maxf(game.eye.shake, 0.4)
	me.lasts.all_hands = float(d.turns); game.link.tell("breath", [float(d.friends_sta), me.p.x, me.p.z, float(d.within)]); game.ask(["turn", float(d.within), float(d.turns)])
	if game.players.size() < 2: fight.breath = minf(fight.most_breath(), fight.breath + float(d.alone.own_sta)); game.ask(["hush", me.p.x, me.p.z, float(d.within), float(d.alone.pause), 0.0])
func _sounding(d: Dictionary) -> void:                           # the lead goes down, and for a while one knows what is there
	me.show_act("kneel|open", 0.7, null); me.snd("lead|bell", me.p); me.fx.ring(me.p, 3.0, "sound", 0.7, 0.14); game.later(0.15, func() -> void: me.fx.ring(me.p, 7.0, "sound", 0.9, 0.12)); found.clear(); var r := float(d.within); var best := INF; var near_: Object = null
	for b: Object in game.creatures.near(me.p, r):
		found.append([b.p, "sound", float(d.secs), b.id]); var l: float = b.p.distance_to(me.p); if l < best and data_role(b) != "uncanny": best = l; near_ = b
	for t: Object in game.world.near(me.p, r):
		var k: String = t.def.get("base", t.kind)
		if k in ["hopkin_hole", "stair", "filch_hoard", "larder"]: found.append([t.p, "buried", float(d.secs)])
		elif k in ["plank_set", "snare_set"]: found.append([t.p, "trap", float(d.secs)])
		elif t.d.has("under"): found.append([t.p, "buried", float(d.secs)])
	if near_: game.ask(["mark", near_.id]); me.fx.ring(near_.p, 1.0, "trap", 0.6, 0.2)
	_pulse = 0.35
func data_role(b: Object) -> String: return game.data.beast(b.kind).get("role", "")
func _show(f: Array) -> void:
	var l: float = f[0].distance_to(me.p); me.fx.beam(f[0], f[1], 1.2, 2.2)
	if l > 7.0: var d: Vector3 = (f[0] - me.p); d.y = 0.0; d = d.normalized(); var a: Vector3 = me.p + Vector3.UP * 0.15 + d * 1.6; me.fx.line(a, a + d * lerpf(2.2, 0.7, clampf(l / 30.0, 0.0, 1.0)), f[1], 1.1, 0.16)      # the nearer, the longer
func _word(d: Dictionary) -> void:                               # my rings that wait go off (ruin and rites: FOLK)
	me.show_act("cheer", 0.6, null); me.snd("say_word|shout", me.p); me.fx.ring(me.p, 2.6, "yawn", 0.5, 0.16); game.ask(["word", me.p.x, me.p.z, float(d.within)])
