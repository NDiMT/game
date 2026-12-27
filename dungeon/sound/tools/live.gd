extends "res://main.gd"
## The real game with a bot, heard:   sound/tools/live.sh /x.wav 60 cls=knight seed=5 path=1,1     path= begins in that room, kit= things, mute=Effects|Music   log=/x.txt every voice that starts. The last line tells what the ear cost.
const Sound := preload("res://sound/sound.gd")
var sound: Node
var _of: Node
var _us := 0
var _worst := 0
var _n := 0
func _ready() -> void: sound = Sound.new(); add_child(sound); sound.log_ = []; super(); sound.set_process(false); if args.has("mute"): sound.effects(0.0) if args.mute == "Effects" else sound.music(0.0)
func _process(dt: float) -> void:
	super(dt)
	if play != _of: _of = play; if play: sound.setup(play, look)
	if args.has("path") and play and _t > 0.5:
		var p := []; for x in str(args.path).split(","): p.append(int(x))
		args.erase("path"); play._enter(p, false); play.host.enter()
	if args.has("kit") and play and _t > 0.6:
		for id in str(args.kit).split("+", false): play.me.take(id)
		args.erase("kit")
	var u := Time.get_ticks_usec(); sound._process(dt); u = Time.get_ticks_usec() - u
	if sound._todo.is_empty() and not sound._busy: _us += u; _worst = maxi(_worst, u); _n += 1
	if _t < float(args.get("secs", "20")): return
	print("the ear: %d us a frame, at worst %d; made in %d ms; %d voices began, %d had to go or never came" % [_us / maxi(_n, 1), _worst, sound.forge.spent / 1000, sound.log_.size(), sound.lost])
	if args.has("log"): var f := FileAccess.open(args.log, FileAccess.WRITE); for x: Array in sound.log_: f.store_line("%.2f %s %.0f" % x)
	get_tree().quit()
