extends RefCounted
## Over each door hangs a window with a light behind it: who waits there (painted from the real figure: portraits.gd, signs.py) and, in a medal under it, what it pays. Rubies count the danger.
## make(offer, door id) -> Node3D facing +z, 1.68 x 2.31 m, standing around the place the old board had. offer {kind, lead, pay, risk}
const Look := preload("res://dark/look.gd")
const FACES := ["slime", "slimelet", "bats", "imp", "hound", "watcher", "boulder", "clerk", "hollow", "it", "shrine", "merchant", "treasure", "unknown", "-", "-", "-", "encounter", "forge"]      # the number is the tile: 14 to 16 are the frames
const PAYS := ["skill", "item", "weapon", "gold", "life", "?"]
const GLOW := {"forge": Color(1.0, 0.50, 0.14), "slime": Color(0.45, 0.8, 0.4), "slimelet": Color(0.45, 0.8, 0.4), "bats": Color(0.5, 0.35, 1.0), "imp": Color(1.0, 0.6, 0.15), "hound": Color(1.0, 0.18, 0.12), "watcher": Color(0.3, 0.5, 1.0), "boulder": Color(0.9, 0.6, 0.3), "clerk": Color(1.0, 0.12, 0.12), "hollow": Color(0.45, 0.7, 0.9), "it": Color(1.0, 0.2, 0.06), "shrine": Color(0.25, 0.6, 1.0), "merchant": Color(1.0, 0.62, 0.2), "treasure": Color(1.0, 0.7, 0.2), "encounter": Color(1.0, 0.55, 0.45), "unknown": Color(0.45, 0.3, 0.9)}
static var _pic: Texture2D
static func make(offer: Dictionary, id: int) -> Node3D:
	if _pic == null: _pic = ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/things/tex/signs.png.bin"))
	var kind := str(offer.get("kind", "fight")); var lead := str(offer.get("lead", "")); var face := "it" if kind == "boss" else kind if kind in ["shrine", "merchant", "treasure", "encounter", "unknown", "forge"] else lead if lead in FACES else "unknown"
	var n: Node3D = preload("res://dark/things/sign.gd").new(); var q := QuadMesh.new(); q.size = Vector2(1.68, 1.68 * 88.0 / 64.0); q.center_offset.y = 0.78; var m := Look.shader("things/sign"); var v := MeshInstance3D.new(); v.mesh = q; v.material_override = m; n.add_child(v)
	m.set_shader_parameter("pic", _pic); m.set_shader_parameter("face", float(FACES.find(face))); m.set_shader_parameter("frame", 1.0 if kind == "elite" else 2.0 if kind == "boss" else 0.0); m.set_shader_parameter("seed", fmod(id * 0.37, 1.0))
	m.set_shader_parameter("pay", float(PAYS.find(str(offer.get("pay", ""))))); m.set_shader_parameter("risk", float(clampi(int(offer.get("risk", 0)), 0, 2)) if face != "unknown" else 0.0); n.mat = m; n.colour = GLOW[face]; return n
