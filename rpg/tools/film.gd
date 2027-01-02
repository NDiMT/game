extends "res://tools/old.gd"
## The game itself, and a picture every so often:   tools/shot.sh tools/film.tscn 844x390 alone=1 bot=walk cls=mage seed=5 film=/tmp/x from=10 every=0.5 n=12     then one sheet /tmp/x.png, 3 wide
##   path=1,1,1,1,1,1,1,1,1 begins in that room (nine of them: IT)   kit=blink+w:staff:fire:2+...
var _next := -1.0
var _got: Array[Image] = []
func _process(dt: float) -> void:
	super(dt)
	if args.has("path") and play and _t > 1.0:                      # straight into a room: path=1,1,2 = the doors on the way
		var p := []; for x in str(args.path).split(","): p.append(int(x))
		args.erase("path"); play._enter(p, false); play.host.enter()
		for id in str(args.get("kit", "")).split("+", false): play.me.take(id)
	if _next < 0.0: _next = float(args.get("from", "8"))
	if _t < _next: return
	_next += float(args.get("every", "0.5")); _got.append(look.picture()); var i: Image = _got[-1]; i.convert(Image.FORMAT_RGB8)
	if _got.size() < int(args.get("n", "12")): return
	var w := i.get_width() + 4; var h := i.get_height() + 4; var o := Image.create(w * 3, h * ceili(_got.size() / 3.0), false, Image.FORMAT_RGB8)
	for k in _got.size(): o.blit_rect(_got[k], Rect2i(0, 0, w, h), Vector2i(k % 3 * w, k / 3 * h))
	o.save_png(args.film + ".png"); get_tree().quit()
