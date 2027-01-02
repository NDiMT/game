extends Node
## The beginning of Dead Party, kept for the tools and films of its fights (tools/old.tscn, tools/watch.tscn ...). UNBURIED begins in main.gd.
## The beginning of everything: sound, picture, input, line, menu, run. leave() goes back from a run to the menu. Settings come as name=value from the command line (after --) or from the page's address (#a=1&b=2):
##   look=old (the first look, only in the project folder: the packages leave it out)   tier=high|middle|low (dark look; without it, it finds its own)   info=1 (prints tier, frame time, draws, triangles)
##   open=CODE join=CODE alone=1   via=relay|room   relay=ws://...   lag= jitter= loss= (0..1)   seed=   name=   bot=walk   cls=<class>   life=<hero's life, for tests>   report=<every s, 1 = 0.5> (tests/tools)   shot=<png> at=<s>
const Files := preload("res://core/files.gd")
const Look := preload("res://core/look.gd")
const Input_ := preload("res://core/input.gd")
const Link := preload("res://net/link.gd")
const Play := preload("res://game/play.gd")
const Hud := preload("res://ui/hud.gd")
const Menu := preload("res://ui/menu.gd")
const Bot := preload("res://game/bot.gd")
const RoomLine := preload("res://net/room.gd")
const Sound := preload("res://sound/sound.gd")
const LOOK := "dark"                                           # the look when nobody says which
const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ"

var args := {}
var sound: Node
var look: Node
var input: Node
var link: RefCounted
var play: Node
var menu: Control
var hud: Control
var _want := ""
var _t := 0.0
var _said := 0.0
var _slow := 0.0

func _ready() -> void:
	for s in OS.get_cmdline_user_args(): _arg(s)
	if OS.has_feature("web"):
		var n := JavaScriptBridge.get_interface("Net")
		if n:
			for s in str(n.args).split("&", false): _arg(s)
	Look.dark = args.get("look", LOOK) != "old" or not FileAccess.file_exists("res://core/screen.gdshader"); sound = Sound.new(); add_child(sound)      # first of all: it makes its sounds while one reads the title
	look = Look.make()
	if Look.dark: look.settle(args); load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")      # reads all figures and stones once
	add_child(look); input = Input_.new(); input.look = look; add_child(input)
	link = Link.new(); link.changed.connect(_changed)
	if Look.dark and args.get("cover", "1" if OS.has_feature("web") or OS.has_feature("mobile") else "0") == "1": await _covered(false)
	if args.has("open"): _go("open", args.open)
	elif args.has("join"): _go("join", args.join)
	elif args.has("alone"): _go("alone", "")
	else: _menu("")
	if _cover or _page: await _covered(true)
	if OS.has_feature("web"):                                       # the loading page goes when there is something to see instead of it
		for i in 2: await RenderingServer.frame_post_draw
		var page := JavaScriptBridge.get_interface("Net")
		if page: page.up()

## Before the title can be seen: first (built = false) every program it needs is translated (dark/warm.gd open), then the menu or the run is made and its place built. The page's bar goes on meanwhile, in the app dark/ui/cover.gd stands for it.
var _page: JavaScriptObject
var _cover: Control
func _covered(built: bool) -> void:
	var w: Node = load("res://dark/warm.gd").now; var t := Time.get_ticks_msec(); var n := 0
	if not built:
		if OS.has_feature("web"): _page = JavaScriptBridge.get_interface("Net")
		else: _cover = load("res://dark/ui/cover.gd").new(); _cover.look = look; look.hud.add_child(_cover)
		if w == null: return
		w.covered = true; look.under = true
	while Time.get_ticks_msec() - t < (300000 if not built else 30000):      # whatever goes wrong, one gets in
		if is_instance_valid(w) and not built and w.open or not is_instance_valid(w) and not built: break
		if built:
			var b: Node = load("res://dark/ui/backdrop.gd").one if play == null else null; var there: bool = play.view != null if play else b.up if b else not args.has("alone")
			n = n + 1 if there else 0; if there: look.under = false
			if n > 2: break
		var k: float = 0.94 + 0.05 * minf(1.0, (Time.get_ticks_msec() - t) / 2500.0) if built else 0.94 * w.share(); var s: String = w.words() if is_instance_valid(w) else "Waking the dead"
		if _page: _page.step(k, s)
		elif _cover: _cover.step(k, s); _cover.move_to_front()
		await get_tree().process_frame
	if built: look.under = false
	if built and _cover: _cover.queue_free(); _cover = null

func _arg(s: String) -> void:
	var k := s.split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"

func _menu(note: String, busy := false) -> void:
	if menu: menu.queue_free()
	menu = Menu.new(); look.hud.add_child(menu); menu.setup(look, note); menu.busy = busy; menu.chosen.connect(_go)

## Back to the door. Nothing of the run stays: tests/rounds_test.gd counts.
func leave() -> void:
	if play == null: return
	var p := play; play = null; Look.play = null; hold(false); sound.leave(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	input.clear(); input.taken = []; input.loose = false; input.calls = false; input.bot = null
	look.pain = 0.0; look.fade = 0.0; look.flash = 0.0; look.gain = 1.0; hud.queue_free(); hud = null; p.close(); _menu("")
func hold(still: bool) -> void: set_process(not still); sound.still = still       # pause, alone

## "" when there is a way to other people, else why not, in plain words. The web page brings its own way; the app needs the address of a server/relay.js: relay= or dungeon/relay in project.godot (tools/android.sh RELAY=wss://...)
func alone_because() -> String:
	if RoomLine.here() or relay() != "" or args.has("via"): return ""
	return "This page has no way to other people. Alone it works" if OS.has_feature("web") else "Friends need a server, and this copy knows none. Alone it works"
func relay() -> String: return str(args.get("relay", ProjectSettings.get_setting("dungeon/relay", "")))

func _notification(what: int) -> void:                          # the back button of a phone: like Escape; at the very door it closes the game
	if what != NOTIFICATION_WM_GO_BACK_REQUEST or look == null: return
	if play == null and menu and menu.at_door(): get_tree().quit(); return
	for down: bool in [true, false]: var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = down; Input.parse_input_event(e)

func _line() -> RefCounted:                                     # the way to the others: the page's own room when there is one, else the relay
	var via: String = args.get("via", "room" if RoomLine.here() else "relay"); var t: RefCounted
	if via == "room": t = RoomLine.new()
	else:
		t = load("res://net/relay.gd").new(); t.url = relay() if relay() != "" else "ws://127.0.0.1:7777"
	if args.has("lag") or args.has("loss") or args.has("jitter"): t = load("res://net/fault.gd").new(t, float(args.get("lag", "0")), float(args.get("jitter", "0")), float(args.get("loss", "0")))
	return t

func _go(what: String, code: String) -> void:
	if code.length() != 4:
		code = ""
		for i in 4: code += LETTERS[randi() % LETTERS.length()]
	_want = what; _menu("Opening the door" if what == "open" else "Looking for " + code, true)
	if what == "alone": link.open(load("res://net/offline.gd").new(), "", true)
	elif alone_because() != "": _menu(alone_because())
	else: link.open(_line(), code.to_upper(), what == "open")

const WHY := {"nobody": "Nobody is behind that door", "full": "Four are already in there", "taken": "That door is taken, try again", "version": "The others play another version", "unreachable": "No way through. The server does not answer", "busy": "Too many doors are open", "lost": "The line is dead"}
func _changed() -> void:
	match link.status:
		"in":
			if play:
				if link.why == "lost": play.said.emit("The others are gone. You go on alone")
				return
			link.busy(30000)                                            # the next lines take a slow phone seconds: tell the others not to give up on me
			menu.queue_free(); menu = null; look.theme(0)
			play = Play.new(); Look.play = play; add_child(play); play.called = str(args.get("name", "")).left(12); play.cls = args.cls if args.get("cls", "") in Play.Table.CLASSES else play.cls; play.setup(look, input, link); hud = Hud.new(); look.hud.add_child(hud); hud.setup(play); sound.setup(play, look)
			for s in link.seats: play._seated(s)
			if args.has("life"): play.me.most = float(args.life); play.me.life = play.me.most
			if args.has("bot"): input.bot = Bot.new(play)
			if link.is_host(): play.begin(int(args.get("seed", str(randi() % 1000000))))
		"failed": _menu(WHY.get(link.why, link.why))

func _process(dt: float) -> void:
	_t += dt; dt = minf(dt, 0.1)
	if not Look.dark: Files.warm(3000)
	if play == null:
		link.poll(dt)
		if link.status == "looking" and menu and menu.busy and link.someone(): menu.say("Somebody is down there. Knocking")
		return
	play.tick(dt)
	if play and play.phase in ["over", "won"] and play.since > 3.0 and (input.pressed("attack") or args.has("bot")): play.again()
	if _t > 4.0: _slow = maxf(_slow, dt)
	if args.has("report") and _t - _said > (0.5 if args.report == "1" else float(args.report)): _said = _t; _report()
	if args.has("shot") and _t > float(args.get("at", "8")): look.picture().save_png(args.shot); args.erase("shot"); get_tree().quit()

func _report() -> void:                                         # one line of what this machine believes, for tools/coop.mjs
	if play.room.is_empty(): return
	var h := {}; h[link.me] = [snappedf(play.me.p.x, 0.01), snappedf(play.me.p.y, 0.01), snappedf(play.me.p.z, 0.01), 1 if play.me.skull else 2 if play.me.waiting else 0, roundi(play.me.life), play.step()]
	for o in play.others.values(): h[o.id] = [snappedf(o.p.x, 0.01), snappedf(o.p.y, 0.01), snappedf(o.p.z, 0.01), o.mode, o.life, o.where]
	var m := {}
	for x in play.monsters.values(): if x.hp > 0.0: m[str(x.id)] = [snappedf(x.p.x, 0.01), snappedf(x.p.z, 0.01), ceili(x.hp), x.state]
	print("BELIEF ", JSON.stringify({"t": roundi(_t * 1000), "clock": Time.get_unix_time_from_system(), "me": link.me, "yaw": snappedf(play.me.yaw, 0.01), "pitch": snappedf(play.me.pitch, 0.01), "deed": play.me.deed, "touch": input.touch, "code": link.code, "host": link.host, "seats": link.seats, "seed": play.seed_, "path": play.path, "phase": play.phase, "door": play.door, "heroes": h, "monsters": m, "carried": play.carried,
		"delay": roundi(link.delay(link.host)), "biggest": link.biggest, "out": link.bytes_out, "slow": roundi(_slow * 1000), "prep": play.worst}))
	_slow = 0.0
