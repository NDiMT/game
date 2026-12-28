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
	Kit.fill(self, Rect2(Vector2.ZERO, a), Color(0.02, 0.016, 0.024)); Kit.pic(self, "title", Vector2(roundf(m - Kit.size("title").x * 0.5), roundf(a.y * 0.24)))
	Kit.text(self, "%s  %d%%" % [words, floori(k * 100.0)], Vector2(m, y - 8), Kit.BONE, "serif", 1)
	var r := Rect2(m - w * 0.5, y, w, 7); Kit.fill(self, r.grow(1), Color(0.54, 0.42, 0.20)); Kit.fill(self, r, Color(0.04, 0.035, 0.03)); Kit.fill(self, Rect2(r.position + Vector2.ONE, Vector2(roundf((w - 2) * k), 5)), Color(0.89, 0.41, 0.12))
