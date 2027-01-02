extends Node
## The beginning of everything: sound, picture, input, title, world (rpg/world.gd). leave() goes back to the title, wake() gets up again after a death where one knelt last. Settings come as name=value from the command line (after --) or from the page's address (#a=1&b=2):
##   tier=high|middle|low (without it the picture finds its own)   info=1 (prints tier, frame time, draws, triangles)   cover=1 (the loading screen, always on phones and pages)
##   at=place.spot begins a new game there at once   old=1 goes on with the saved one   cls=<class> name= body=   do=effect;effect (story/FORMAT.md) at the beginning   keep=0 nothing is saved
##   night=   life=<for tests>   bot=walk   report=<s>   shot=<png> wait=<s>
const Files := preload("res://core/files.gd")
const Look := preload("res://core/look.gd")
const Input_ := preload("res://core/input.gd")
const Link := preload("res://net/link.gd")
const World := preload("res://rpg/world.gd")
const Hud := preload("res://rpg/ui/hud.gd")
const Front := preload("res://rpg/ui/front.gd")
const Save := preload("res://rpg/save.gd")
const Sound := preload("res://sound/around.gd")

var args := {}
var sound: Node
var look: Node
var input: Node
var link: RefCounted
var play: Node                                                  # rpg/world.gd; the name is that of Dead Party, everything knows it by it
var menu: Control
var hud: Control
const BOOK := "res://rpg/ui/book.gd"
var _made_ := {}                                                # what the book says of him
var _t := 0.0
var _said := 0.0
var _slow := 0.0

func _ready() -> void:
	for s in OS.get_cmdline_user_args(): _arg(s)
	if OS.has_feature("web"):
		var n := JavaScriptBridge.get_interface("Net")
		if n: for s in str(n.args).split("&", false): _arg(s)
	Look.dark = true; Save.on = Save.on and args.get("keep", "1") != "0"; sound = Sound.new(); add_child(sound)      # first of all: it makes its sounds while one reads the title
	look = Look.make(); look.settle(args); load("res://dark/pack.gd").fill(); load("res://dark/rooms/kit.gd").baked("")      # reads all figures and stones once
	add_child(look); input = Input_.new(); input.look = look; add_child(input)
	if args.get("cover", "1" if OS.has_feature("web") or OS.has_feature("mobile") else "0") == "1": await _covered(false)
	if args.has("at"): _go("new")
	elif args.has("old"): _go("old")
	else: _menu("")
	if _cover or _page: await _covered(true)
	if OS.has_feature("web"):                                       # the loading page goes when there is something to see instead of it
		for i in 2: await RenderingServer.frame_post_draw
		var page := JavaScriptBridge.get_interface("Net")
		if page: page.up()

## Before the title can be seen: first (built = false) every program it needs is translated (dark/warm.gd open), then the title or the world is made. The page's bar goes on meanwhile, in the app dark/ui/cover.gd stands for it.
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
			var b: Node = load("res://dark/ui/backdrop.gd").one if play == null else null; var there: bool = play.view != null if play else b.up if b else false
			n = n + 1 if there else 0; if there: look.under = false
			if n > 2: break
		var k: float = 0.94 + 0.05 * minf(1.0, (Time.get_ticks_msec() - t) / 2500.0) if built else 0.94 * w.share(); var s: String = w.words() if is_instance_valid(w) else "Low Vesper. Two hundred souls, and one under review."
		if _page: _page.step(k, s)
		elif _cover: _cover.step(k, s); _cover.move_to_front()
		await get_tree().process_frame
	if built: look.under = false
	if built and _cover: _cover.queue_free(); _cover = null

func _arg(s: String) -> void:
	var k := s.split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"

func _menu(note: String) -> void:
	if menu: menu.queue_free()
	menu = Front.new(); look.hud.add_child(menu); menu.setup(look, note); menu.chosen.connect(_go); _ahead("old" if Save.there() else "new")

## While one reads the title or writes the book the world he will go to is made behind it, a little of each frame: then nothing has to load when he goes.
var _early: Node
var _early_for := ""
func _ahead(what: String) -> void:
	if _early and _early_for == what or args.get("cover", "") == "0" and args.has("shot"): return
	_no_ahead(); var d := Save.read() if what == "old" else {}; _early_for = what; _early = _world(); _early.me.hands.visible = false; input.on = false
	if d: _early.tale.load_(d.get("tale", {})); _early.rules.load_(d.get("rules", {}))
	_early.wanted = str(d.at[0]) if d and d.get("at") is Array else World.start().get_slice(".", 0)
func _no_ahead() -> void:
	if _early: _early.close()
	_early = null; _early_for = ""
func _world() -> Node:
	link = Link.new(); link.open(load("res://net/offline.gd").new(), "", true); var w: Node = World.new(); if args.get("cls", "") in World.Table.CLASSES: w.cls = args.cls
	add_child(w); w.setup(look, input, link); return w

func _go(what: String) -> void:                                 # "new" "old"
	var d := Save.read() if what == "old" else {}
	if what == "old" and d.is_empty(): _menu("There is no game to go on with"); return
	if menu: menu.queue_free(); menu = null
	if what == "new" and not args.has("at") and _made_.is_empty() and ResourceLoader.exists(BOOK):      # first the book is written: setup(look), signal done(made: Dictionary), signal closed
		menu = load(BOOK).new(); look.hud.add_child(menu); menu.done.connect(func(made: Dictionary) -> void: _made_ = made; _go("new")); menu.closed.connect(func() -> void: _menu("")); menu.setup(look); _ahead("new"); return
	if _early and _early_for != what: _no_ahead()
	play = _early if _early else _world(); _early = null; Look.play = play; input.on = true; play.me.hands.visible = true; hud = Hud.new(); look.hud.add_child(hud); hud.setup(play); sound.setup(play, look)
	if d: play.old_game(d)
	else: play.new_game(_made_ if _made_ else {"name": str(args.get("name", "Nobody")).left(14), "body": args.get("body", "man"), "class": play.cls, "origin": args.get("origin", "")}, str(args.get("at", "")))
	_made_ = {}
	if args.has("life"): play.me.most = float(args.life); play.me.life = play.me.most
	if args.has("do"): play.tale.run(Array(str(args.do).split(";", false)))
	if args.has("bot"): input.bot = load("res://game/bot.gd").new(play)
	look.fade = 1.0

func _stop() -> void:                                           # nothing of the world stays
	var p := play; play = null; Look.play = null; hold(false); sound.leave(); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	input.clear(); input.taken = []; input.loose = false; input.calls = false; input.bot = null
	look.pain = 0.0; look.fade = 0.0; look.flash = 0.0; look.gain = 1.0; hud.queue_free(); hud = null; p.close()
func leave() -> void: if play: _stop(); _menu("")
func wake() -> void: if play: play.rise()                         # after a death: where he knelt last, SYSTEMS.md 7
func hold(still: bool) -> void: set_process(not still); sound.still = still       # pause

func _notification(what: int) -> void:                          # the back button of a phone: like Escape; at the title it closes the game. Away from the screen: write it down
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and play and play.phase == "calm" and not play.quiet(): play.save_now()
	if what != NOTIFICATION_WM_GO_BACK_REQUEST or look == null: return
	if play == null and menu and menu.at_door(): get_tree().quit(); return
	for down: bool in [true, false]: var e := InputEventKey.new(); e.keycode = KEY_ESCAPE; e.physical_keycode = KEY_ESCAPE; e.pressed = down; Input.parse_input_event(e)

func _process(dt: float) -> void:
	_t += dt; dt = minf(dt, 0.1)
	if args.has("shot") and _t > float(args.get("wait", "8")): look.picture().save_png(args.shot); args.erase("shot"); get_tree().quit()
	if _early and not look.under: _early.make_ahead()
	if play == null: return
	play.tick(dt)
	if _t > 4.0: _slow = maxf(_slow, dt)
	if args.has("report") and _t - _said > maxf(0.5, float(args.report)): _said = _t; _report()

func _where_to() -> Array:                                       # for tools/touchrun.mjs: how far to turn (radians, + to the left), metres, "foe" "goal" or ""
	var p := Vector3.INF; var far := 9.0; var what := "goal"; var me: Node = play.me
	if play.phase == "fight": for m: Node in play.monsters.values(): if m.hp > 0.0 and m.aware() and m.p.distance_to(me.p) < far: far = m.p.distance_to(me.p); p = m.p; what = "foe"
	if not p.is_finite() and play.marks: p = play.marks[0].p; far = Vector2(p.x - me.p.x, p.z - me.p.z).length()
	if not p.is_finite(): return [0, 0, ""]
	var w: Vector3 = p if what == "foe" or far < 2.0 else play.nav.toward(me.p, p - Vector3.UP * 0.6, 0.4); if Vector2(w.x - me.p.x, w.z - me.p.z).length() < 0.05: w = p
	var sill: int = play.Room.passage_at(play.room, me.p.x, me.p.z)
	if sill >= 0 and far > 3.0: w = play.Room.from_door(play.Room.door(play.room, sill), Vector3(0, 0, -1.6))      # the paths begin behind the sill
	return [snappedf(wrapf(atan2(me.p.x - w.x, me.p.z - w.z) - me.yaw, -PI, PI), 0.01), snappedf(far, 0.1), what]
func _report() -> void:                                         # one line of what this machine believes, for tests of the page
	if play.room.is_empty(): return
	print("BELIEF ", JSON.stringify({"t": roundi(_t * 1000), "place": play.here, "p": [snappedf(play.me.p.x, 0.01), snappedf(play.me.p.y, 0.01), snappedf(play.me.p.z, 0.01)], "yaw": snappedf(play.me.yaw, 0.01), "life": roundi(play.me.life), "phase": play.phase, "near": play.near.get("id", ""), "talk": play.talk.line if play.talk else "", "touch": input.touch, "to": _where_to(), "hand": str(play.scene.hand.get("how", "")) if play.scene and play.scene.hand else "", "scene": play.scene.id if play.scene else "", "reading": play.reading,
		"quests": play.tale.quests, "monsters": play.monsters.size(), "ready": play._have_.keys(), "slow": roundi(_slow * 1000), "prep": snappedf(play.worst, 0.1), "saves": Save.where()}))
	var h: Array = World.Heavy.heavy; if h: print("HEAVY ", JSON.stringify(h)); h.clear()      # what took longer than 4 ms in one piece
	_slow = 0.0
