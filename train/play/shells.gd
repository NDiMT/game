extends Node
## Shots in the air. Whoever fires decides what his shots hit and how hard (trinkets and all), sees it at once and tells the host; on the other phones the same shot flies for the eyes only.
##   mods(ammo, first of its load, heat) -> {boost, echo s or 0, states [], bull}      fire(place, gun kind, ammo, angle, seed, mine, mods, gun number)
##   show_(from, args)  batted(from, args)   the same from the line      bat(throw)  swatted(foe, harm, dir)   killed(args of "kill")     clear()
const Deck := preload("res://core/deck.gd")
const BITS := {"burning": 1, "sticky": 2, "chilled": 4, "frozen": 8}
var game: Node
var data: RefCounted
var S: RefCounted
var all: Array[Dictionary] = []
var _late: Array = []                                           # second shots of the loose spring: [s, args of fire]
var done := {"shots": 0, "hits": 0, "kills": 0}
func setup(g: Node) -> void: game = g; data = g.data; S = g.S
func clear() -> void: all.clear(); _late.clear()
func mods(ammo: int, first: bool, heat: String) -> Dictionary:
	var o := {"boost": 0.0, "echo": 0.0, "states": [], "bull": randf() < S.stat("bullseye")}; var n: int = S.shots + 1
	for d: Array in S.does("shot"):
		var w: Dictionary = d[0]; if w.has("every") and n % maxi(2, int(w.every) - (1 if d[1] > 1.0 else 0)) != 0: continue
		if w.get("if", "") == "first_of_load" and not first or w.get("if", "") == "hot" and heat not in ["hot", "red"]: continue
		match w.do:
			"boost": o.boost += minf(float(w.n) * d[1] * (floorf(S.coins / float(w.per_coins)) if w.has("per_coins") else 1.0), float(w.get("most", 9.0)) * d[1])
			"echo": o.echo = float(w.after)
			"state": o.states.append(w.state)
	if S.boost > 0: for d: Array in S.does("mend"): o.boost += float(d[0].n) * d[1]
	for s: Array in data.ammo(data.id("ammo", ammo)).get("states", []): o.states.append(s[0])
	return o
func fire(at: Vector3, gun: int, ammo: int, angle: float, seed_: int, mine: bool, m: Dictionary, number: int) -> void:
	var g: Dictionary = data.gun(data.id("guns", gun)); var a: Dictionary = data.ammo(data.id("ammo", ammo)); var n := int(g.pellets); var dir := Deck.dir(angle); var muzzle := at + dir * float(g.muzzle[0]) + Vector3(0, float(g.muzzle[1]), 0); done.shots += 1
	var back := 0.5; for f: Object in game.foes.all:               # whoever stands between the gun and its mouth is hit as well
		if f.dead or f.aboard(): continue
		var to: Vector3 = f.at() - at; var along := to.x * dir.x + to.z * dir.z; if along > 0.3 and absf(to.x * dir.z - to.z * dir.x) < f.r() + 0.2: back = maxf(back, float(g.muzzle[0]) - along + f.r() * 0.5)
	for i in n:
		var k := angle + deg_to_rad(float(g.spread)) * ((i + 0.5) / n - 0.5 if n > 1 else 0.0) + (float((seed_ >> i) & 15) / 15.0 - 0.5) * (0.07 if n > 1 else 0.0)
		_fly(muzzle - dir * minf(back, float(g.muzzle[0])), k, float(g.speed) * (1.0 if n == 1 else 0.9 + 0.05 * (i % 4)), float(g.reach), ammo, mine, {"harm": float(a.harm) * float(g.times) * (1.0 + minf(m.get("boost", 0.0), float(data.d.trinkets.boost_most))) * (2.0 if m.get("bull", false) else 1.0), "states": m.get("states", []), "shove": float(g.shove), "flags": (1 if m.get("bull", false) else 0) | (2 if a.has("bolt") else 0) | (4 if a.has("burst") else 0), "size": 1.0 if n == 1 else 0.62})
	game.train.kick(number, 1.0 + float(g.recoil)); game.fx.muzzle(muzzle, dir, a, n > 1); game.sound.play("boom" if n == 1 else "belch", at, 1.0 if mine else 0.7)
	if mine and m.get("echo", 0.0) > 0.0: _late.append([m.echo, [at, gun, ammo, angle, seed_ + 7, true, {"boost": m.boost, "states": m.states, "bull": m.bull}, number]])
func _fly(p: Vector3, angle: float, speed: float, reach: float, ammo: int, mine: bool, more: Dictionary) -> void:
	var d := Deck.dir(angle); var q := {"p": p, "d": d, "v": speed, "left": reach, "gone": 0.0, "ammo": ammo, "mine": mine, "y0": p.y, "y1": 1.0, "far": reach, "cut": {}, "colour": Color("#e8d9b0") if ammo < 0 else Color(str(data.ammo(data.id("ammo", ammo)).colour)), "spin": randf() * TAU}; q.merge(more)
	var best := reach; for f: Object in game.foes.all:           # its height follows what it will meet
		if f.dead: continue
		var to: Vector3 = f.at() - p; var along := to.x * d.x + to.z * d.z; var off := absf(to.x * d.z - to.z * d.x); if along > 0.0 and along < best and off < f.r() + 0.6: best = along; q.far = along; q.y1 = f.at().y + (f.size * 0.45 if f.kind != "stilter" else 2.0)
	all.append(q)
func show_(_from: String, a: Array) -> void:
	var i := int(a[0]); if i < 0 or i >= S.guns.size() or S.guns[i][1] < 0: return
	fire(game.gun_p(i), S.guns[i][0], int(a[1]), float(a[2]), int(a[3]), false, {}, i)
func tick(dt: float) -> void:
	for l: Array in _late.duplicate(): l[0] -= dt; if l[0] <= 0.0: _late.erase(l); fire.callv(l[1])
	var hits := []
	for i in range(all.size() - 1, -1, -1):
		var q := all[i]; var h: Object = q.get("home"); if h and not h.dead and not q.cut.has(h.id): var to: Vector3 = h.at() - q.p; to.y = 0.0; q.left = maxf(q.left, 4.0); if to.length() > 0.5: q.d = (q.d as Vector3).slerp(to.normalized(), 1.0 - exp(-dt * 14.0)).normalized()
		var step: float = minf(q.v * dt, q.left); var n := maxi(1, ceili(step / 0.5)); var stop_ := false
		for k in n:
			q.p += q.d * (step / n); q.gone += step / n; var o: float = clampf(q.gone / maxf(q.far, 0.5), 0.0, 1.0); q.p.y = lerpf(q.y0, q.y1, o) + (0.5 if q.size > 0.9 else 0.2) * 4.0 * o * (1.0 - o) * minf(1.0, q.far / 12.0) - maxf(0.0, q.gone - q.far) * 0.12
			for f: Object in game.foes.all:
				if f.dead or q.cut.has(f.id) or (f.aboard() and q.gone < 1.5) or (f.soft >= f.hp and f.soft > 0.0): continue
				var d: Vector3 = f.at() - q.p; if Vector2(d.x, d.z).length() > f.r() + 0.28 * q.size + 0.1: continue
				q.cut[f.id] = true; stop_ = true; _meet(q, f, hits); break
			if stop_: break
		q.left -= step
		if stop_ or q.left <= 0.001:
			all.remove_at(i); if not stop_: game.fx.land(q.p, q.colour)
		elif game.pic: game.fx.shell(q, dt)
	if hits: game.ask("hits", hits)
func _meet(q: Dictionary, f: Object, hits: Array) -> void:
	var d: Vector3 = q.d; var out: Vector3 = game.foes.out(f); var shut: bool = f.shut() and rad_to_deg(d.angle_to(out)) < float(f.def.shield.front_arc) * 0.5; var harm: float = q.harm
	if f.has("frozen"): harm *= float(data.d.arms.states.frozen.boss_hit_times if f.boss else data.d.arms.states.frozen.next_hit_times)
	if f.boss: harm *= float(f.def.soft.times if f.act == "open" else f.def.soft.closed_times)
	if f.has("burning"): for w: Array in S.does("hit"): if w[0].get("if", "") == "burning": harm *= 1.0 + float(w[0].n) * w[1]
	if shut and not q.flags & 8:                                # the gate: bounces off, only what burns, jumps or bursts gets past it
		game.fx.tink(q.p, d); game.sound.play("tink", q.p); f.sqv += 4.0; if not q.mine or not (q.flags & 6 or "burning" in q.states): return
		harm = 1.0
	else: game.foes.hit_look(f, clampf(harm / 12.0, 0.6, 1.6), d); game.fx.hit(q.p, d, q.colour, harm, q.flags & 1 == 1); game.sound.play("hit" if f.size < 1.9 else "thunk", q.p, 1.0 if q.mine else 0.6)
	if not q.mine: return
	done.hits += 1; var bits := 0; for s: String in q.states: bits |= int(BITS.get(s, 0))
	hits.append([f.id, harm, d.x * q.shove, d.z * q.shove, bits, q.flags]); _soft(f, harm, d); game.stop(0.038 if harm < 20.0 else 0.06); game.eye.nudge(d * 0.07); game.eye.shake = maxf(game.eye.shake, 0.22)
func _soft(f: Object, harm: float, d: Vector3) -> void:          # on a guest's phone the foe falls apart now, not when the host has said so
	if game.is_host(): return
	f.soft += harm; f.soft_t = 0.0; if f.soft >= f.hp and not f.shown: f.shown = true; _pieces(f, f.at(), d, 0)
func swatted(f: Object, harm: float, d: Vector3) -> void: game.foes.hit_look(f, 1.3, d); game.fx.hit(f.at() + Vector3(0, f.size * 0.4, 0), d, Color("#fff0c0"), 14.0, false); game.sound.play("whack", f.p); _soft(f, harm, d)
func _meant(t: Dictionary) -> Object:                            # who threw it, or whoever is nearest
	var f: Object = game.foes.get_(t.foe); if f and not f.dead and not (f.soft >= f.hp and f.soft > 0.0): return f
	f = null; for x: Object in game.foes.all: if not x.dead and not x.aboard() and x.kind != "signal" and (f == null or x.p.distance_to(t.b) < f.p.distance_to(t.b)): f = x
	return f
func bat(t: Dictionary) -> void:
	var f := _meant(t); var to: Vector3 = f.at() - t.b if f else t.a - t.b; var a := atan2(to.z, to.x); var racket: bool = S.has("tennis_racket"); _back(t, a, true, float(data.d.rules.shovel.bat_harm) * (1.0 + S.stat("bat_times")), 9 if racket else 8, f); game.say("bat", [t.id, a]); game.fx.batted(t.b + Vector3(0, 1.0, 0), to.normalized()); game.sound.play("bat", t.b)
func _back(t: Dictionary, a: float, mine: bool, harm: float, flags: int, to: Object) -> void:      # it finds the one it is meant for
	game.foes.throws.erase(t); _fly(t.b + Vector3(0, 1.0, 0), a, 27.0, 26.0, -1, mine, {"harm": harm, "states": [], "shove": 1.5, "flags": flags, "size": 1.0, "how": t.how, "home": to})
func batted(_from: String, a: Array) -> void: var t: Dictionary = game.foes.thrown(int(a[0])); if t: _back(t, float(a[1]), false, 0.0, 8, _meant(t)); game.fx.batted(t.b + Vector3(0, 1.0, 0), Deck.dir(float(a[1]))); game.sound.play("bat", t.b, 0.7)
func killed(a: Array) -> void:
	var f: Object = game.foes.get_(int(a[0])); var p := Vector3(a[1], a[2], a[3]); done.kills += 1
	if f == null or not f.shown: _pieces(f, p, Vector3(signf(p.x) * 0.2, 0, signf(p.z)), int(a[7]), str(a[4]))
	if f: f.dead = true; f.shown = true; f.how = str(a[4]); f.dir = Vector3(signf(p.x) * 0.2, 0, signf(p.z)) if f.dir == Vector3.ZERO else f.dir
	if a[5]: game.fx.coins(int(a[5]), p)
func _pieces(f: Object, p: Vector3, d: Vector3, no: int, how := "shot") -> void: game.fx.kill(p, d, f.no if f else no, f.size if f else 1.2, how); game.stop(0.05 if f == null or f.size < 1.9 else 0.09) if how in ["shot", "bat", "swat"] else null; game.sound.play("kill" if f == null or f.size < 1.9 else "bigkill", p); game.eye.shake = maxf(game.eye.shake, 0.42 if f == null or f.size < 1.9 else 0.7)
