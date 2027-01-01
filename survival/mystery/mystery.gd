extends Node
## STAND-IN of FRAME, for MYSTERY to fill. What is told by the world: hooks that the game calls; nothing shows by itself. data/mystery.json has the whole truth.
##   setup(game)    tick(dt)  everybody, for what is seen and heard
##   host:  think(dt)    did(who, verb, thing) -> bool   somebody did something the game has no rule for (look, knock, lie, fit, light, sit ...): true = it is dealt with    may(who, verb, thing) -> String  "" or what it says instead
##   part_(day, part)  a new part of the day has begun (host)    What must be remembered: game.world.tell("m:<word>", value) (facts are in every save and on every machine); game.world.signal learnt(key, value) tells everybody
##   seen(event, args)  everybody: game.link event "m" arrives here    tell_all: game.link.tell("m", [what, ...])
##   glimpse(thing) -> String  a line for a thing looked at, or ""
var game: Node
func setup(g: Node) -> void: game = g
func tick(_dt: float) -> void: pass
func think(_dt: float) -> void: pass
func part_(day: int, part: String) -> void:
	if part == "night": game.link.tell("m", ["count", mini(day, 4)])
func did(who: String, verb: String, t: Object) -> bool:
	if verb == "knock": game.link.tell("m", ["knock", t.p.x, t.p.z, game.players.size() + 1]); return true
	return who == "nobody"
func may(_who: String, _verb: String, _t: Object) -> String: return ""
func seen(what: String, args: Array) -> void:
	match what:
		"knock": game.sound.play("knock", Vector3(args[0], 0, args[1])); game.later(0.9, func() -> void: for i in int(args[2]): game.later(i * 0.4, func() -> void: game.sound.play("knock_back", Vector3(args[0], 0, args[1]))))
		"count": for i in int(args[0]): game.later(6.0 + i * 1.1, func() -> void: game.sound.play("bell", null))
func glimpse(_t: Object) -> String: return ""
