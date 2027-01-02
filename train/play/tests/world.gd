extends RefCounted
## One machine of a player without a picture, for tests: the real rules, foes, hands and line, all else stubs.
const St := preload("res://play/tests/stubs.gd")
var game: Node
var bot: RefCounted
var heard := []                                                 # [time, word, arg] of what is worth it
var count := {}
var top := {}
func _init(root: Node, data: RefCounted, i: int, a: Dictionary) -> void:
	game = load("res://core/game.gd").new(); game.data = data; game.args = a; game.keep = St.Keep.new() if a.has("before") else load("res://save/keep.gd").new(true); root.add_child(game); game.picture = load("res://picture/none.gd").new()
	if a.get("unlock", "") == "all": game.keep.unlocks = data.ids.unlocks.duplicate()
	elif a.has("unlock"): game.keep.unlocks = Array(str(a.unlock).split(",", false))
	game.keep.best.runs = int(a.get("before", "9")); if a.has("before"): game.keep.save_()
	game.shells = load("res://play/shells.gd").new(); game.foes = load("res://foes/foes.gd").new(); game.input = load("res://core/input.gd").new(); game.crew = St.Crew.new(); game.train = St.Train.new(); game.land = St.Land.new(); game.fx = St.Fx.new(); game.sound = St.Sound.new(); game.face = St.Face.new()
	for n: String in ["shells", "foes", "input", "crew", "train", "land", "fx", "sound", "face"]: root.add_child(game.get(n))
	game.setup(); game.shells.setup(game); game.foes.setup(game); game.foes.looks = St.Looks.new(); game.train.setup(game); game.input.on = true
	if not a.has("nobot"): bot = load("res://core/bot.gd").new(); bot.setup(game, {"botseed": str(int(a.get("seed", "1")) * 10 + i), "skill": a.get("skill", "0.5")}); game.input.bot = bot
	game.happened.connect(_heard)
func go(i: int, n: int, a: Dictionary) -> void:
	var who: String = ["gaskell", "oona", "pim", "tipple"][(i + int(a.get("seed", "1"))) % 4] if not a.has("who") else a.who
	if n == 1: game.alone(who)
	else: game._new(who); game.link.open(St.Wire.new("p%d" % i), "TEST", i == 0); if i: game.state = "wait"
func _heard(w: String, x: Variant) -> void:
	count[w] = count.get(w, 0) + 1
	if w in ["hurt", "did"]: count[w + " " + str(x)] = count.get(w + " " + str(x), 0) + 1
	if w in ["phase", "won", "hurt", "off", "did", "had", "broken", "dropped", "end", "boiler"]: heard.append([snappedf(game.time, 0.01), w, x])
func free_() -> void:
	game.link.close(); for n: String in ["shells", "foes", "input", "crew", "train", "land", "fx", "sound", "face"]: game.get(n).free()
	game.free()
