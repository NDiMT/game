extends RefCounted
## Life, stamina, magic: how they are spent and come back. One rule joins them with the gauge of the weapon: THE GAUGE PAYS FIRST.
##   notches: a stopped blow takes one; none left, stamina takes it; no stamina, the guard breaks          heat, embers: filled by hits, pay for the next spell of their kind, magic pays the rest
##   string: how far it is pulled; a full pull costs stamina, a tap nothing
## A plain blow is always free. Stamina may go below nothing once: who has any may do anything, then waits a little longer. So nobody ever presses a button for nothing by one point.
const Arms := preload("res://rules/arms.gd")
const Skills := preload("res://rules/skills.gd")
var most := {"life": 100.0, "stamina": 100.0, "magic": 80.0}
var now := {"life": 100.0, "stamina": 100.0, "magic": 80.0}
var gauge := 0.0                                               # heat or embers, 0..1. Notches live in game/heroes/knight.gd, the string in ranger.gd
var wait := {}                                                  # spell -> s left; also "word"
var whole := {}                                                 # spell -> s in all, for the ring round the button
var tireless := 0.0                                             # s of a Green Flask
var _tired := 0.0
var _spent := 0.0
var _hurt := 0.0
var _idle := 0.0

func fit(m: Dictionary) -> void:                               # after a level, a star, a change of clothes: what is new is full
	for k in most: var was: float = most[k]; most[k] = maxf(1.0, float(m[k])); now[k] = clampf(now[k] + maxf(0.0, most[k] - was), -most[k], most[k])
func full() -> void: for k in most: now[k] = most[k]
func can(act: String) -> bool: return tireless > 0.0 or now.stamina > 0.0 or not Arms.book().acts.get(act, {}).has("stamina")
func pay(act: String, n := 1.0) -> bool:                       # "dodge", "sprint" (n = seconds), "blow" (n = its damage). False: do it weaker, or not at all
	var a: Dictionary = Arms.book().acts.get(act, {}); var x: float = a.get("stamina", 0.0)
	return strong(x + a.more * n if a.has("more") else x * n)
func strong(x: float) -> bool:                                 # a strong blow or a full pull (rules.strong()): false = there is no strength in it, it counts as a plain one
	if x <= 0.0 or tireless > 0.0: return true
	if now.stamina <= 0.0: return false
	now.stamina -= x; _tired = Arms.book().bars.stamina.after; return true
## A stopped blow with no notch left. False: the guard breaks
func stopped(dmg: float, shield: int) -> bool: return pay("blow", dmg * Skills.stops(shield))

## A spell. held: the family in the hand (its gauge pays only for spells of its own stance). Returns {} = not now, else {harder: what the gauge adds, 0..}
func cast(id: String, held: String, cost := 1.0) -> Dictionary:
	if not ready(id, held, cost): return {}
	var s := Arms.spell(id); var x := price(id, held, cost); var g := 0.0
	if _pays(s, held): g = gauge; gauge = 0.0
	if s.bar == "stamina": strong(x)
	elif s.bar == "magic": now.magic -= x; _spent = Arms.book().bars.magic.after
	whole[id] = maxf(s.wait, 0.01); wait[id] = s.wait
	return {"harder": g * Arms.book().gauge.harder.get(id, 0.0), "gauge": g}
func price(id: String, held: String, cost := 1.0) -> float:    # what the bar must give after the gauge has paid: shown on the button
	var s := Arms.spell(id); return float(s.get("cost", 0)) * cost * (1.0 - (gauge if _pays(s, held) else 0.0))
func ready(id: String, held: String, cost := 1.0) -> bool:     # stamina like every act: any is enough. Magic must be there
	var s := Arms.spell(id); if s.is_empty() or wait.get(id, 0.0) > 0.0: return false
	return true if s.bar == "" else can("dodge") if s.bar == "stamina" else now.magic + 0.01 >= price(id, held, cost)
func _pays(s: Dictionary, held: String) -> bool: return s.paid != "" and Arms.gauge(held) == s.paid
## A plain hit has landed (once a blow, like powers.landed): the slower the weapon, the more. About 5.5 s of hitting fill it, whatever one holds
func warm(fam: String, every: float) -> void:
	_idle = 0.0; if not Arms.gauge(fam) in ["heat", "embers"]: return
	var g: Dictionary = Arms.book().gauge; gauge = minf(1.0, gauge + clampf(every / g.full, g.least, g.most))
func hurt() -> void: _hurt = 0.0
func tick(dt: float, o := {}) -> void:                         # o: fight (somebody is awake near), up (the shield is raised)
	var b: Dictionary = Arms.book().bars; tireless = maxf(0.0, tireless - dt); _tired -= dt; _spent -= dt; _hurt += dt; _idle += dt
	for k in wait: wait[k] = maxf(0.0, wait[k] - dt)
	if _tired <= 0.0: now.stamina = minf(most.stamina, now.stamina + b.stamina.back * dt * (b.stamina.up if o.get("up", false) else 1.0))
	if _spent <= 0.0: now.magic = minf(most.magic, now.magic + (b.magic.back if o.get("fight", false) else b.magic.calm) * dt)
	if not o.get("fight", false) and _hurt > b.life.after and now.life > 0.0 and now.life < most.life * b.life.upto: now.life = minf(most.life * b.life.upto, now.life + b.life.back * dt)      # never stuck, never whole for nothing
	var g: Dictionary = Arms.book().gauge; if _idle > g.waits: gauge = maxf(0.0, gauge - g.cools * dt)
func shout(k := 1.0) -> bool:                                  # the WORD
	if wait.get("word", 0.0) > 0.0: return false
	whole.word = Arms.book().acts.word.wait * k; wait.word = whole.word; return true
func left(id: String) -> float: return clampf(wait.get(id, 0.0) / maxf(whole.get(id, 1.0), 0.01), 0.0, 1.0)      # for the ring round the button
