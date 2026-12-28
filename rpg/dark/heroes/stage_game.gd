extends "res://tools/old.gd"
## Armour in the running game: STEP=30 TIME=170 tools/shot.sh dark/heroes/stage_game.tscn 844x390 out=/x.png [cls=knight] [lie=<id>,<id>,..] [hands=<id>,..] [page=<id>,..]      first what lies on the floor before him, then the gloves on his own hands, one picture each
class Clock extends "res://net/link.gd":
	var ms := 1000.0
	func now() -> int: return int(ms)
const DT := 1.0 / 30.0
var _pics: Array[Image] = []; var _hand := false
func _ready() -> void: super(); args.merge({"shot": "", "at": "1e9", "dpr": "1"}); link = Clock.new(); link.changed.connect(_changed); _hand = true; _run.call_deferred()
func _process(dt: float) -> void: if not _hand: super(dt)
func go_(s: float) -> void: for i in roundi(s / DT): link.ms += DT * 1000.0; super._process(DT); if i % 6 == 0: await get_tree().process_frame
func snap() -> void: await get_tree().process_frame; await RenderingServer.frame_post_draw; var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); _pics.append(i); print("PIC ", _pics.size())
func _run() -> void:
	const Set := preload("res://dark/ui/set.gd"); Set.on = false; Set._read = true; Set.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry", "take"]
	seed(3); args.merge({"alone": "1", "cls": args.get("cls", "knight"), "seed": args.get("seed", "5")}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = true; var me: Node = play.me; await go_(0.5); play.fallen.leave(); var pl: Array = play.host.places(); if not pl.is_empty(): me.place(pl[0], 0.0)
	await go_(0.2); var l: PackedStringArray = str(args.get("lie", "a:helm:oath:1:4,a:chest:king:4:9,a:hands:bone:2:3,a:feet:gold:3:7,a:helm:moss:2:5,a:chest:star:3:8,a:helm:drown:0:2")).split(",", false)
	for i in l.size(): play.fallen.put(l[i], play.fallen.spot(me.p + me.forward() * (2.3 + 0.55 * (i % 2)) + Vector3(cos(me.yaw), 0, -sin(me.yaw)) * ((i - (l.size() - 1) * 0.5) * 0.62)))
	if "pitch" in me: me.pitch = -0.32
	await go_(2.2); await snap(); play.fallen.leave(); if "pitch" in me: me.pitch = 0.0
	for id in str(args.get("hands", "a:hands:oath:2:3,a:hands:king:4:5,a:hands:bone:1:8")).split(",", false): me.kit.wear(id); await go_(0.7); await snap()
	for id in str(args.get("page", "")).split(",", false): me.kit.wear(id)      # and himself on the page of the hero
	if args.has("page"): hud._d.over.show_page("pause"); await go_(1.0); await snap()
	var s := _pics[0].get_size(); var o := Image.create_empty(s.x * 2, s.y * ceili(_pics.size() / 2.0), false, Image.FORMAT_RGB8)
	for i in _pics.size(): o.blit_rect(_pics[i], Rect2i(Vector2i.ZERO, s), Vector2i(i % 2 * s.x, i / 2 * s.y))
	o.save_png(args.out); get_tree().quit()
