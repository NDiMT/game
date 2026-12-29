extends Node3D
## Everything that flies, on every machine. A shot of one's own hero is judged here and claimed; those of friends are only shown; a monster's shot asks the hero of this machine.
##   fire({kind, from, dir, speed, life or range, dmg, bits, src, pierce, r, home rad/s, bounce, back, both, less (what is left of dmg on its way home), stay, drop, foe, who, show, end: func(p, monster or null), hit: func(monster, p, dir)})
const Spells := preload("res://art/spells.gd")
const T := preload("res://game/table.gd")
const Room := preload("res://world/room.gd")
var play: Node
var list := []

func fire(d: Dictionary) -> Dictionary:
	var s := {"kind": "arrow", "speed": 30.0, "life": 1.6, "dmg": 0.0, "bits": 0, "src": "attack", "pierce": 0, "r": 0.22, "home": 0.0, "bounce": 0, "back": false, "both": false, "stay": 0.0, "drop": 0.0, "foe": false, "who": 0, "show": false, "seen": {}, "t": 0.0, "homeward": false, "wait": 0.0, "tick": 0.0, "gone": false, "on": null}
	s.merge(d, true); s.p = s.from; s.v = s.dir.normalized() * s.speed
	if s.has("range"): s.life = s.range / s.speed
	s.node = play.bare.figure() if play.bare else Spells.shot(s.kind)
	if s.node.has_method("dress") and not s.foe: s.node.dress(s.get("arm", "" if s.show or s.src != "attack" else str(play.me.kit.weapon.get("id", ""))), s.bits)      # a picture knows what it was shot from
	add_child(s.node); _put(s); list.append(s)
	return s
func clear() -> void:
	for s in list: if is_instance_valid(s.node): s.node.queue_free()
	list.clear()

func tick(dt: float) -> void:
	for s in list.duplicate():
		if s.gone: continue
		s.t += dt
		if s.wait > 0.0: _grind(s, dt); continue
		if s.homeward:
			var to: Vector3 = play.me.p + Vector3.UP * 1.2 - s.p
			if to.length() < 1.0 or s.t > 4.0 or not play.me.alive(): _end(s, null, true); continue
			s.v = to.normalized() * maxf(s.speed, 24.0); _fly(s, dt, false); continue
		if s.get("hung", false): _hangs(s, dt); continue
		if s.t > s.life: _finish(s, null); continue
		if s.home > 0.0 and not s.show: _seek(s, dt)
		s.v.y -= s.drop * dt; _fly(s, dt, true)
	list = list.filter(func(s): return not s.gone)

func _fly(s: Dictionary, dt: float, walls: bool) -> void:
	var a: Vector3 = s.p; var b: Vector3 = a + s.v * dt; var k: float = play.solid.ray(a, b) if walls else 1.0; var hit := false
	if k < 1.0: hit = true; b = a.lerp(b, k)
	if s.foe:
		var me: Node = play.me
		if me.alive() and _near(a, b, me.p, me.p.y, 1.7) < s.r + 0.3:
			if me.hurt(s.dmg, a, false, play.monsters.get(s.who), s): _finish(s, null)
			return
		for o in play.others.values():
			if o.alive() and _near(a, b, o.p, o.p.y, 1.7) < s.r + 0.25: _finish(s, null); return
	else:
		var best: Node = null; var bd := INF
		for m in play.monsters.values():
			if m.hp <= 0.0 or m.doomed or s.seen.has(m.id) or m.state == "rise": continue
			if _near(a, b, m.p, m.low(), m.k.h) < s.r + m.k.r:
				var d: float = a.distance_squared_to(m.p)
				if d < bd: bd = d; best = m
		if best:
			if s.show: _finish(s, best); return
			s.p = _beside(a, b, best.p); _put(s); _meets(s, best); return
	s.p = b; _put(s)
	if hit: _wall(s)

func _wall(s: Dictionary) -> void:
	if not s.foe and not s.show and s.src == "attack" and s.kind != "ember" and play.me.hook("lure"): for m: Node in play.monsters.values(): if m.hp > 0.0 and m.p.distance_to(s.p) < 10.0: m.go_and_look(s.p)
	if not s.foe and not s.show:
		var id: int = play.solid.thing_near(s.p, 0.5)
		if id >= 0 and Room.THINGS[play.room.things[id].kind].has("hp"): play.link.tell("smash", [id])
	_finish(s, null)

func _meets(s: Dictionary, m: Node) -> void:
	var dir := Vector3(s.v.x, 0, s.v.z).normalized(); s.seen[m.id] = true
	if s.dmg > 0.0: play.me.strike(m, s.dmg, dir, s.bits, s.src)
	if s.has("hit"): s.hit.call(m, s.p, dir)
	if s.stay > 0.0: s.wait = s.stay; s.on = m; s.tick = 0.0; return
	_go_on(s, m)
func _go_on(s: Dictionary, m: Node) -> void:                    # to the next one, through, or the end
	if s.bounce > 0:
		var q: Node = nearest(s.p, 9.0, s.seen)
		if q: s.bounce -= 1; s.v = (q.middle() - s.p).normalized() * s.speed; s.t = minf(s.t, s.life - 0.8); return
	if s.pierce > 0: s.pierce -= 1; return
	_finish(s, m)
func _grind(s: Dictionary, dt: float) -> void:
	s.wait -= dt; s.tick -= dt; var m: Variant = s.on
	if m != null and is_instance_valid(m) and m.hp > 0.0 and not m.doomed:
		s.p = m.middle() + (play.me.p - m.p).normalized() * m.k.r * 0.8
		if s.tick <= 0.0: s.tick = 0.2; play.me.strike(m, s.dmg * 0.28, Vector3.ZERO, s.bits & ~T.STUN, s.src)
	else: s.wait = 0.0
	_put(s)
	if s.wait <= 0.0: s.on = null; _go_on(s, null)

func _hangs(s: Dictionary, dt: float) -> void:                  # hang: s it stays in the air where it got to; beat, shoots: func(place) so often
	s.hang -= dt; s.tick -= dt
	if s.tick <= 0.0 and not s.show: s.tick = s.beat; s.shoots.call(s.p)
	if s.hang <= 0.0: _end(s, null, false)
func _finish(s: Dictionary, m: Node) -> void:                    # its way out is over; some come back
	if s.has("hang"): s.hung = true; s.p -= s.v.normalized() * (0.7 if m else 0.25); s.v = Vector3.ZERO; s.tick = 0.1; _put(s); return
	if s.back and not s.homeward:
		s.homeward = true; s.t = 0.0; s.dmg *= s.get("less", 1.0)
		if s.both: s.seen = {}; s.pierce = maxi(s.pierce, int(s.get("again", 0)))
		return
	_end(s, m, false)
func _end(s: Dictionary, m: Node, home: bool) -> void:
	s.gone = true
	if is_instance_valid(s.node): s.node.gone(m != null)
	if s.has("end") and (not home or s.back): s.end.call(s.p, m)

func _seek(s: Dictionary, dt: float) -> void:
	var q: Node = null; var bd := INF; var f: Vector3 = s.v.normalized()
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.doomed or s.seen.has(m.id) or m.state == "rise": continue
		var d: Vector3 = m.middle() - s.p; var l := d.length()
		if l > 11.0 or d.dot(f) < l * 0.2: continue
		if l * (1.6 - d.dot(f) / l) < bd: bd = l * (1.6 - d.dot(f) / l); q = m
	if q: s.v = f.slerp((q.middle() - s.p).normalized(), minf(1.0, s.home * dt)).normalized() * s.speed

func nearest(p: Vector3, reach: float, but := {}) -> Node:
	var best: Node = null; var bd := reach
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.doomed or but.has(m.id) or m.state == "rise": continue
		var d: float = m.middle().distance_to(p)
		if d < bd and play.solid.sees(p, m.middle()): bd = d; best = m
	return best

func _put(s: Dictionary) -> void:
	s.node.position = s.p
	if s.v.length() > 0.1 and absf(s.v.normalized().y) < 0.99 and not play.bare: s.node.basis = Basis.looking_at(s.v)

static func _near(a: Vector3, b: Vector3, p: Vector3, low: float, h: float) -> float:   # how close a way passes by a standing body
	var d := Vector2(b.x - a.x, b.z - a.z); var l := d.length_squared()
	var k := clampf(((p.x - a.x) * d.x + (p.z - a.z) * d.y) / l, 0.0, 1.0) if l > 0.0 else 0.0
	var y := lerpf(a.y, b.y, k)
	return INF if y < low - 0.3 or y > low + h + 0.35 else Vector2(a.x + d.x * k - p.x, a.z + d.y * k - p.z).length()
static func _beside(a: Vector3, b: Vector3, p: Vector3) -> Vector3:
	var d := b - a; var l := d.length_squared()
	return a + d * (clampf((p - a).dot(d) / l, 0.0, 1.0) if l > 0.0 else 0.0)
