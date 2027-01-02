extends "res://tools/old.gd"
## a real run with a bot, for --write-movie; path= room, kit= things, secs= length
func _process(dt: float) -> void:
	super(dt)
	if args.has("path") and play and _t > 0.5:
		var p := []; for x in str(args.path).split(","): p.append(int(x))
		args.erase("path"); play._enter(p, false); play.host.enter()
	if args.has("kit") and play and _t > 0.6:
		for id in str(args.kit).split("+", false): play.me.take(id)
		args.erase("kit")
	if _t > float(args.get("secs", "20")): get_tree().quit()
