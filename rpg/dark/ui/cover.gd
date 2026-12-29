extends Control
## The loading screen of the app, where there is no page that could show one: the name, a line of text and a bar, over everything until the first pictures can be shown (main.gd). The web page has its own (web/index.html).
const Kit := preload("res://dark/ui/kit.gd")
var look: Node
var k := 0.0
var words := ""
func _ready() -> void: Kit.begin(); Kit.measure(look); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); z_index = 100; mouse_filter = Control.MOUSE_FILTER_STOP
func step(share: float, text: String) -> void: k = maxf(k, share); words = text; queue_redraw()
func _draw() -> void:
	var a := Kit.art(look); var m := roundf(a.x * 0.5); var w := roundf(minf(a.x * 0.6, 240.0)); var y := roundf(a.y * 0.80)
	Kit.fill(self, Rect2(Vector2.ZERO, a), Color(0.02, 0.016, 0.024)); Kit.pic(self, "title", Vector2(roundf(m - Kit.size("title").x * 0.5), roundf(a.y * 0.30)))
	Kit.text(self, words, Vector2(m, y - 8), Kit.BONE, "aside", 1)
	Kit.hair(self, m - w * 0.5, y + 4, w, Color(Kit.GOLD, 0.35), false); Kit.hair(self, m - w * 0.5, y + 4, roundf(w * k), Kit.GOLD, false); Kit.glow(self, Vector2(m - w * 0.5 + w * k, y + 4), 14, Color(Kit.EMBER, 0.5)); Kit.stud(self, Vector2(m - w * 0.5 + w * k, y + 4.5), 4.0, Color("ffd277"))
