extends "res://tests/gear_test.gd"
## What is broken? Every legend, trait, set and named piece in a fight by itself:   tools/gd.sh 170 -s tools/sim_gear.gd -- only=legends,elements,traits,sets,relics,pairs [cls=knight] [n=4] [floor=0] [live=0]
##   one / three = damage a second at dolls (x = against a plain epic one of the same family)      live: a bot against nine who mean it, begun with 60 percent of life: seconds, life at the end, how often he fell
##   ! more than twice a good epic one, or it does nothing, or he ends with more life than he began in a hard fight
const Bot := preload("res://game/bot.gd")
var o_ := {}
var N := 4
var fl := 0
func arg(k: String, d: String) -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with(k + "="): return a.substr(k.length() + 1)
	return d
func up(fam: String, traits := [], legend := false) -> Dictionary: return Gear.forged(fam, "-", 4 if legend else 3, traits, legend)
func dolls(w: Dictionary, o := {}) -> Array:                     # [against one, against three]; they are nailed down: a push does not spoil the count
	var far := 1.9 if Gear.WAY[w.fam] == "blade" else 5.0; var r := []
	for l in [[[far, 0.0, 9999]], [[far, 0.0, 9999], [far + 0.8, 1.9, 9999], [far + 0.8, -1.9, 9999]]]:
		var home := {}; var q := o.duplicate(); q.secs = 15.0; q.start = func(ms): for m in ms: home[m.id] = m.p
		q.keep = func(m): m.p = home[m.id]; m.v = Vector3.ZERO
		input.move = Vector2.ZERO; input.take_look(); play.others.clear(); r.append(fight(w, l, q).all / 15.0)
	return r
func live(w: Dictionary, o := {}) -> Array:                      # [seconds, life at the end in percent, fallen of N]
	var secs := 0.0; var life := 0.0; var fell := 0
	for i in N:
		fight(w, [], {"secs": 0.05, "hold": false, "worn": o.get("worn", NONE)}); seed(100 + i); var me: Node = play.me
		play.spec.at = 6; play.spec.floor = fl; hero(at); me.life = me.most * 0.6; me.kit.gold = o.get("gold", 0); var bot := Bot.new(play, {"seed": 7 + i, "pick": "random"}); var t := 0.0
		for f in [["hollow", 0, -9], ["hollow", 2, -9], ["hollow", -2, -9], ["slime", 5, -8], ["slime", -5, -8], ["hound", 8, 3], ["bats", -7, 3], ["bats", -7, 4], ["watcher", 0, 9]]:
			var m: Node = play.host._new(f[0], play.solid.resolve(at + Vector3(f[1], 0, f[2]), 0.8), 0.0, "", 1.0); m.enter("idle"); play.host.wake(m)
		while t < 90.0 and me.alive() and play.monsters.values().any(func(m): return m.hp > 0.0):
			World.clock += roundi(DT * 1000)
			match o.get("style", ""):
				"still": _still(me)
				"dodge": bot.drive(input, DT); if fmod(t, 1.0) < DT: input.press("dodge"); input.release("dodge")
				_: bot.drive(input, DT)
			play.tick(DT); t += DT
		secs += t; life += me.life / me.most if me.alive() else 0.0; fell += int(not me.alive()); for n in ["attack", "skill1", "skill2", "dodge"]: input.release(n)
		input.move = Vector2.ZERO; me.skull = false; me.life = me.most; me.hands.visible = true
	return [secs / N, life / N * 100.0, fell]
func _still(me: Node) -> void:                                   # stands there, turns and strikes
	var b: Node = null
	for m in play.monsters.values(): if m.hp > 0.0 and (b == null or m.p.distance_to(me.p) < b.p.distance_to(me.p)): b = m
	input.move = Vector2.ZERO; if b == null: return
	me.yaw = rotate_toward(me.yaw, atan2(me.p.x - b.p.x, me.p.z - b.p.z), 0.2); me.pitch = lerpf(me.pitch, clampf(atan2(b.middle().y - me.eye().y, flat(b.p, me.p)), -1.0, 1.0), 0.3)
	var w: Dictionary = me.kit.weapon; var on: bool = flat(b.p, me.p) < w.get("reach", w.get("beam", 14.0)) + b.k.r
	if on: input.press("attack")
	else: input.release("attack")
func line(name_: String, w: Dictionary, base: Array, o := {}) -> void:
	var d := dolls(w, o); var l := live(w, o) if arg("live", "1") == "1" else [0.0, 0.0, 0]
	var x: float = d[0] / base[0][0]; var y: float = d[1] / base[0][1]; var b: Array = base[1]
	print("%s %-46s one %5.0f x%.2f  three %5.0f x%.2f  live %3.0f s  life %3.0f  fell %d" % ["!" if maxf(x, y) > 2.4 or (l[1] > 62.0 and l[0] > 12.0) or maxf(x, y) > 0 and l[0] > 0.0 and l[0] < b[0] * 0.5 else " ", name_.left(46), d[0], x, d[1], y, l[0], l[1], l[2]])
func base_(fam: String, o := {}) -> Array:
	var w := up(fam); var b := [dolls(w), live(w, o) if arg("live", "1") == "1" else [0.0, 0.0, 0]]; print("  %-46s one %5.0f        three %5.0f        live %3.0f s  life %3.0f  fell %d" % ["-- epic " + fam, b[0][0], b[0][1], b[1][0], b[1][1], b[1][2]]); return b
func wants_(c: String) -> bool: return arg("cls", "") in ["", c]
func _bodies() -> void:
	N = int(arg("n", "4")); fl = int(arg("floor", "0"))
	if wants("legends"): for c in Table.CLASSES: if wants_(c): for f in Items.families(c): line(Gear.LEGEND[f].name, up(f, [], true), base_(f))
	if wants("traits"):
		var F := {"knight": ["sword", "greatsword"], "ranger": ["knives", "crossbow"], "mage": ["wand", "lantern"], "cleric": ["censer", "icon"]}
		for c in Table.CLASSES: if wants_(c): for f in F[c]:
			var b := base_(f)
			for k in Gear.TRAITS: if Gear.TRAITS[k].get("way", Gear.WAY[f]) == Gear.WAY[f] and arg("k", k) == k: line("%s %s" % [f, k], up(f, [k]), b)
	if wants("elements"): for c in Table.CLASSES: if wants_(c): for f in Items.families(c):
		var b := base_(f); for e in Gear.ELEM: line("%s %s" % [f, e], Gear.forged(f, e, 3), b)
	if wants("sets"):
		for c in Table.CLASSES: if wants_(c):
			var f: String = Items.FIRST[c]; var b := base_(f); arena(c)
			for s in Gear.sets_for(c):
				for style in ["", "still", "dodge"] if s in ["moss", "siege", "oath"] or arg("styles", "0") == "1" else [""]: line("%s 4 %s %s" % [f, s, style], up(f), b, {"worn": full(s, 4, 3), "gold": 80, "style": style})
	if wants("relics"):
		for c in Table.CLASSES: if wants_(c):
			var f: String = Items.FIRST[c]; var b := base_(f)
			for slot in Gear.PARTS: for i in 2:
				var sd := 1 + 2 * i; var x: Dictionary = Gear.RELIC[slot][i]
				while Gear.piece("a:%s:rag:4:%d" % [slot, sd]).legend != x.key: sd += 1
				var o := NONE.duplicate(); o[slot] = "a:%s:rag:4:%d" % [slot, sd]; line("%s %s %s" % [f, x.key, "dodge" if slot == "feet" else ""], up(f), b, {"worn": o, "style": "dodge" if slot == "feet" else ""})
	if wants("pairs"):                                               # the strongest one can put together, by somebody who looks for it; against: four epic pieces and a good epic weapon
		var P := {"knight": [["sword", ["frantic", "hungry", "double"], "oath", ""], ["greatsword", ["heavy", "hungry", "bursting"], "siege", "still"], ["flail", ["hungry", "crowded", "sweeping"], "drown", "still"], ["axe", ["hungry", "thirsty", "desperate"], "rag", ""], ["sword", ["merciless", "loud", "frantic"], "gold", ""]],
			"ranger": [["longbow", ["patient", "quiet", "rude"], "moss", "still"], ["knives", ["bursting", "bouncing", "clever"], "crow", ""], ["repeater", ["frantic", "hungry", "splintered"], "crow", ""], ["crossbow", ["double", "twin", "bursting"], "king", ""], ["bow", ["patient", "clever", "sticky"], "moss", ""], ["chakram", ["hungry", "sticky", "frantic"], "drown", ""]],
			"mage": [["orb", ["clever", "hungry", "bursting"], "star", ""], ["lantern", ["hungry", "sticky", "clever"], "star", ""], ["lantern", ["hungry", "loud", "heartless"], "drown", "still"], ["wand", ["double", "twin", "spiteful"], "ash", ""], ["skulls", ["hungry", "clever", "queue"], "star", ""]],
			"cleric": [["candlestick", ["hungry", "spiteful", "thirsty"], "candle", ""], ["censer", ["hungry", "spiteful", "bursting"], "candle", ""], ["icon", ["hungry", "clever", "loud"], "candle", ""], ["bell", ["thundering", "hungry", "loud"], "bone", ""], ["mace2", ["messy", "thirsty", "bursting"], "bone", ""], ["icon", ["hungry", "sticky", "spiteful"], "bone", "still"]]}
		for c in Table.CLASSES: if wants_(c):
			for p in P[c]:
				var good := {"helm": "a:helm:rag:3:3", "chest": "a:chest:king:3:4", "hands": "a:hands:gold:3:5", "feet": "a:feet:drown:3:6"}; var f: String = p[0]; var g := up(f, ["keen", "double", "hungry"]); var b := [dolls(g, {"worn": good}), live(g, {"worn": good})]
				print("  -- good epic %-33s one %5.0f        three %5.0f        live %3.0f s  life %3.0f  fell %d" % [f, b[0][0], b[0][1], b[1][0], b[1][1], b[1][2]]); line("%s %s %s %s" % [f, "+".join(p[1]), p[2], p[3]], up(f, p[1], true), b, {"worn": full(p[2], 4, 4), "gold": 120, "style": p[3]})
	print("done")
