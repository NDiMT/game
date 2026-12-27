extends RefCounted
## What a player would see of his fights, counted in tools/sim.gd (eyes=1) and added up by tools/tune.mjs (show=eyes). Once a frame, for every hero on his feet in a fight.
## Bodies are measured with the sizes of DESIGN.md, whatever the game itself believes.
const BODY := {"slime": [0.75, 1.5], "slimelet": [0.36, 0.6], "bats": [0.35, 0.9], "imp": [0.4, 1.55], "hound": [0.55, 1.2], "watcher": [0.5, 2.4], "boulder": [0.85, 2.5], "clerk": [0.8, 2.9], "hollow": [0.42, 1.8], "it": [1.7, 4.2], "grave": [0.7, 2.0]}
const WIDE := 51.0                                             # degrees to each side one sees on a phone held sideways
const HALF := 33.0                                             # and up and down
var n := {}                                                    # all counts, see tools/tune.mjs
var _loose := {}                                               # hero -> s since a dodge or a push
var _down := {}
var _blows := {}                                               # blows under way, once each

func add(k: String, x := 1.0) -> void: n[k] = n.get(k, 0.0) + x
static func off(p: Vector3, yaw: float, q: Vector3) -> float: return absf(rad_to_deg(wrapf(atan2(p.x - q.x, p.z - q.z) - yaw, -PI, PI)))

func look(play: Node, who: String, dt: float) -> void:
	var me: Node = play.me
	if not me.alive() or play.phase != "fight": return
	var eye: Vector3 = me.p + Vector3.UP * 1.56; add("frames")
	_loose[who] = 0.0 if me._dodge > 0.0 or me._shove.length() > 1.5 or not me._fly.is_empty() else _loose.get(who, 9.0) + dt
	var deep: bool = me.p.y < -1.5 and play.solid.floor_at(me.p) < -50.0
	if deep and not _down.get(who, false): add("falls_walking" if _loose[who] > 0.7 else "falls_thrown")
	_down[who] = deep
	var best: Node = null; var bd := 4.5; var inside := false; var at_once := 0; var on_me := 0; var near := []
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.doomed or m.state == "rise" or not me.held.is_empty(): continue
		var b: Array = BODY[m.kind]; var d := Vector2(m.p.x - me.p.x, m.p.z - me.p.z).length(); var low: float = m.p.y + m.up
		if d < b[0] + 0.24 and low < me.p.y + 1.5 and low + b[1] > me.p.y + 0.3: inside = true; add("inside_" + m.kind)
		if m.state in ["wind", "strike"] and m.blow.get("what", "") != "feed": at_once += 1; if d < 5.0: on_me += 1
		if m.kind != "grave" and m.aware() and d < 7.0: near.append(m); add("near"); add("around_" + m.kind); add("near_seen", 1.0 if off(me.p, me.yaw, m.p) < WIDE + rad_to_deg(atan2(b[0], maxf(d, 0.5))) else 0.0); if off(me.p, me.yaw, m.p) >= WIDE + rad_to_deg(atan2(b[0], maxf(d, 0.5))): add("unseen_" + m.kind + ("_turn" if m.get("turn") else ""))
		if d < bd and off(me.p, me.yaw, m.p) < 35.0 and play.solid.sees(eye, m.middle()): bd = d; best = m
		if not m.blow.is_empty() and m.state == "wind" and not _blows.has([who, m.id, m.blow.at]) and _meant(m, me):
			_blows[[who, m.id, m.blow.at]] = true; add("blows")
			if off(me.p, me.yaw, m.p) > WIDE + rad_to_deg(atan2(b[0], maxf(d, 0.5))):
				add("blows_behind")
				if "threats" in play and play.threats.any(func(t): return t.id == m.id): add("blows_told")
	if inside: add("inside")
	add("at_once", at_once); n["most_at_once"] = maxf(n.get("most_at_once", 0.0), at_once); if on_me > 3: add("over_three")
	if best:                                                         # does one see the upper half of what one fights?
		add("close"); add("close_" + best.kind); var b: Array = BODY[best.kind]; var front: float = maxf(bd - b[0] * 0.3, 0.05); var low: float = best.p.y + best.up - eye.y; var pitch := rad_to_deg(me.pitch)
		var top := rad_to_deg(atan2(low + b[1] * 0.9, front)) - pitch; var mid := rad_to_deg(atan2(low + b[1] * 0.55, front)) - pitch
		if top < HALF and mid > -HALF and bd > b[0] + 0.45: add("face"); add("face_" + best.kind)
	for i in near.size(): for j in i:                                   # do they stand in each other?
		var r: float = BODY[near[i].kind][0] + BODY[near[j].kind][0]; add("pairs"); if Vector2(near[i].p.x - near[j].p.x, near[i].p.z - near[j].p.z).length() < r * 0.8 and absf(near[i].low() - near[j].low()) < 0.8: add("mixed")

func _meant(m: Node, me: Node) -> bool:                           # would it reach somebody who stands still?
	var a: Dictionary = m.k.moves.get(m.blow.what, {})
	if a.is_empty() or a.get("dmg", 0.0) <= 0.0: return false
	if m.kind == "watcher": return m.blow.x and m.blow.x[0] == me.play.link.me
	var d: Vector3 = m.blow.to - m.blow.from; d.y = 0; var q: Vector3 = me.p - m.blow.from; q.y = 0; var l := d.length()
	var k := clampf(q.dot(d) / (l * l), 0.0, 1.0) if l > 0.05 else 0.0
	return (q - d * k).length() < maxf(a.reach, 0.6) + 0.5
