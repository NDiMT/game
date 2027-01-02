extends "res://tests/fights_test.gd"
## When the King is dead one can leave: tools/gd.sh 58 -s tests/king_test.gd     his seat is solid and once stood before the only door, so nobody ever saw the second floor
const Bot := preload("res://game/bot.gd")
func _bodies() -> void:
	for sd in [1, 2, 3, 4, 5, 6]:
		for floor_ in ([0, 1] if sd < 3 else [0]):
			play.begin(sd); var path := []; for i in 9 + 9 * floor_: path.append(1)
			play._enter(path, false); play.host.enter(); var step: int = play.step(); play.cards = {}; play.due.clear(); play.me.life = 9999.0; play.me.most = 9999.0; run_(0.5)
			for m in play.monsters.values(): m.struck(999999.0, Vector3.ZERO, "p0")
			run_(3.0); for m in play.monsters.values(): m.struck(999999.0, Vector3.ZERO, "p0")
			var d: Dictionary = play.Room.door(play.room, 1); var way: bool = play.nav.reach(play.me.p, play.Room.from_door(d, Vector3(0, 0, -1.3))); var bot := Bot.new(play, {"seed": sd}); var t := 0.0
			while t < 60.0 and play.step() == step: bot.drive(input, DT); run_(DT); t += DT
			ok("seed %d, King %d: the way out is free and one walks through it" % [sd, floor_ + 1], way and play.step() == step + 1, "%s, step %d after %.0f s, %s" % [play.phase, play.step(), t, play.me.p])
func _edges() -> void: pass
func _crowd() -> void: pass
func _behind() -> void: pass
func _hollow() -> void: pass
func _ends() -> void: pass
func _floors() -> void: pass
