extends RefCounted
## What one can hold or wear, as bodies for everybody (hand, ground, icons): people/gear/<kind>.bin in the layout of core/mesh.gd, drawn with "thing".
##   has(kind) -> bool        item(kind) -> {key mesh coarse size tint lift} like country/looks.gd item(), {} when it is not one of mine      foot at 0, tools point up (+y), edge to +x
##   HOLD[kind] = [where the hand sits on the shaft in m, way of holding, where the other hand sits from there (m, 0 = not on it)]
const M := preload("res://core/mesh.gd")
const HOLD := {"axe": [0.20, "one", 0.0], "pick": [0.26, "one", 0.0], "spade": [0.55, "one", 0.0], "torch": [0.20, "up", 0.0], "spear": [0.78, "staff", 0.34], "boathook": [0.90, "staff", 0.42], "toasting_fork": [0.55, "staff", 0.28], "boarding_axe": [0.20, "one", 0.0],
	"maul": [0.34, "heavy", 0.26], "clapper": [0.34, "heavy", 0.26], "knife": [0.07, "small", 0.0], "fish_knife": [0.07, "small", 0.0], "hatpin": [0.06, "small", 0.0], "sling": [0.05, "sling", 0.0], "soup_tin": [0.10, "tray", 0.0]}
const Parts := preload("res://people/parts.gd")
const WORN := {"thatch_hat": "head", "slate_cap": "head", "landlord_hat": "head", "good_hat": "head", "thatch_coat": "body", "jerkin": "body", "slate_vest": "body", "hide_gloves": "hands", "straw_slippers": "feet", "hide_boots": "feet", "slate_clogs": "feet", "left_shoes": "feet", "basket": "pack", "pack": "pack", "trunk": "pack"}
static var _flat := {}
static func has(k: String) -> bool: return WORN.has(k) or M.has("people/gear/" + k)
static func item(k: String) -> Dictionary:
	if not has(k): return {}
	var l: Array = _lying(k) if WORN.has(k) else [M.get_("people/gear/" + k), M.get_("people/gear/" + k, 1)]; return {"key": "g_" + k, "mesh": l[0], "coarse": l[1], "size": 1.0, "tint": Color.WHITE, "lift": 0.0}
# clothes as they lie or hang there: the worn piece without its bones, its foot at 0
static func _lying(k: String) -> Array:
	if _flat.has(k): return _flat[k]
	var s: String = WORN[k]; var q := "gear/worn/" + k + ("_tuva" if s == "body" else ""); var l := [[q, 0, Transform3D()]]
	if s == "feet": l = [[q, 0, Transform3D(Basis(Vector3.UP, 0.14), Vector3(0.11, 0, 0))], [q, 1, Transform3D(Basis(Vector3.UP, -0.07), Vector3(-0.11, 0, 0.03))]]
	elif s == "hands": l = [[q, 0, Transform3D(Basis(Vector3.UP, 1.57), Vector3(0.09, 0, 0))], [q, 1, Transform3D(Basis(Vector3.UP, -1.57), Vector3(-0.09, 0, 0.05))]]
	elif s == "pack": l = [[q, 0, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.14))]]
	_flat[k] = Parts.together("lies " + k, l, true); return _flat[k]
