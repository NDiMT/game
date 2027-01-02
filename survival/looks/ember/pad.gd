extends Control
## The controls of the vision, laid lightly over the picture: a stick where the left thumb falls, one big sensible button with the Shears over it, four pockets.
const IV := Color(1.0, 0.95, 0.86)
func _ready() -> void: set_anchors_preset(PRESET_FULL_RECT); size = get_window().size
func glass(p: Vector2, r: float, a := 1.0) -> void:
	draw_circle(p, r, Color(0.20, 0.13, 0.29, 0.26 * a), true, -1, true); draw_arc(p, r, 0, TAU, 96, Color(IV, 0.62 * a), 2.6, true); draw_arc(p, r - 5, PI * 1.05, PI * 1.55, 40, Color(IV, 0.45 * a), 3.0, true)
func _draw() -> void:
	var s := size.y / 780.0; draw_set_transform(Vector2.ZERO, 0, Vector2(s, s)); var w := size.x / s; var l := Vector2(190, 590)
	glass(l, 104, 0.8); glass(l + Vector2(34, -22), 46); draw_circle(l + Vector2(34, -22), 40, Color(IV, 0.20), true, -1, true)
	var b := Vector2(w - 170, 610); glass(b, 84); draw_circle(b, 76, Color(1.0, 0.54, 0.24, 0.30), true, -1, true)
	# needle and thread: what the hand would do now
	draw_line(b + Vector2(-34, 36), b + Vector2(32, -34), IV, 6, true); draw_arc(b + Vector2(35, -37), 8, 0, TAU, 24, IV, 4, true); var q := PackedVector2Array(); for i in 30: var u := i / 29.0; q.append(b + Vector2(35, -37) + Vector2(-10 + 24 * sin(u * 7.0), 86 * u) * Vector2(1, 1)); 
	draw_polyline(q, Color("#FFE3A1"), 3.5, true)
	var c := Vector2(w - 118, 440); glass(c, 56)
	for k: float in [-1.0, 1.0]: draw_line(c + Vector2(k * 13, 16), c + Vector2(-k * 15, -32), IV, 6, true); draw_arc(c + Vector2(k * 16, 25), 10, 0, TAU, 28, IV, 4.5, true)
	for i in 4:
		var p := Vector2(w * 0.5 + (i - 1.5) * 92 - 58, 728); var r := Rect2(p - Vector2(38, 38), Vector2(76, 76)); var st := StyleBoxFlat.new(); st.bg_color = Color(0.20, 0.13, 0.29, 0.30); st.set_corner_radius_all(22); st.set_border_width_all(2); st.border_color = Color(IV, 0.55); st.anti_aliasing = true; draw_style_box(st, r)
		match i:
			0: draw_line(p + Vector2(-14, 18), p + Vector2(12, -16), Color("#C9C2DA"), 7, true); draw_line(p + Vector2(2, -24), p + Vector2(22, -9), Color("#E4DEEE"), 9, true)          # a nail
			1: draw_circle(p + Vector2(-5, 4), 14, Color("#FFC24E"), true, -1, true); draw_circle(p + Vector2(8, 8), 10, Color("#FFD98A"), true, -1, true)                             # lampwax
			2: for j in 5: draw_line(p + Vector2(-3 + j * 1.5, 20), p + Vector2(-20 + j * 10, -20 + absf(j - 2) * 4), Color("#F3BE4A"), 4.5, true)                                          # straw
	# the one big thing on the back
	var g := Vector2(w * 0.5 + 2.86 * 92 - 58, 716); var st2 := StyleBoxFlat.new(); st2.bg_color = Color(0.20, 0.13, 0.29, 0.30); st2.set_corner_radius_all(28); st2.set_border_width_all(2); st2.border_color = Color(IV, 0.55); st2.anti_aliasing = true; draw_style_box(st2, Rect2(g - Vector2(56, 50), Vector2(112, 100)))
	draw_set_transform(g * s, deg_to_rad(-14), Vector2(s, s)); var roll := StyleBoxFlat.new(); roll.bg_color = Color("#3F7FA8"); roll.set_corner_radius_all(17); roll.anti_aliasing = true; draw_style_box(roll, Rect2(-40, -18, 80, 36)); draw_circle(Vector2(25, 0), 15, Color("#7FC0D8"), true, -1, true); draw_arc(Vector2(25, 0), 8, 0, TAU * 0.8, 24, Color("#2F6488"), 3, true)
	for k: float in [-22.0, 2.0]: draw_line(Vector2(k, -19), Vector2(k, 19), Color("#FFC24E"), 5, true)
	draw_set_transform(Vector2.ZERO, 0, Vector2(s, s))
