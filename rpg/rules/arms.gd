extends RefCounted
## What is held decides everything: skill, stance (game/heroes/<stance>.gd), gauge, the OTHER button, the left hand. Data: rules/arms.json.
const Files := preload("res://core/files.gd")
const Gear := preload("res://game/gear.gd")
const BY_ELEMENT := {"fire": "fire", "frost": "frost"}
const TEMPER := 0.08                                            # so much more for each tempering
static func book() -> Dictionary: return Files.json("rules/arms.json")
static func line(fam: String) -> Dictionary: return book().families.get(fam, book().families.sword)
static func spell(id: String) -> Dictionary: return book().spells.get(id, {})
static func stance(fam: String) -> String: return line(fam).stance
static func other(fam: String) -> String: return book().stances[stance(fam)].other
static func gauge(fam: String) -> String: return book().stances[stance(fam)].gauge
static func fam_of(id: String) -> String: return id.get_slice(":", 1) if id.begins_with("w:") else ""
## What a mage holds teaches its element; everything else teaches its family's skill
static func skill_of(id: String) -> String:
	var l := line(fam_of(id)); return BY_ELEMENT.get(id.get_slice(":", 2), l.skill) if l.stance == "mage" else l.skill
## An entry of the bag {id, t tempered, plus a trait, legend, note} as game/kit.gd wants its weapon
static func weapon(e: Dictionary) -> Dictionary:
	var w: Dictionary = Gear.weapon(e.id); var t: int = e.get("t", 0); w.up *= 1.0 + TEMPER * t; w.t = t
	if e.has("plus") and Gear.TRAITS.has(e.plus) and not w.traits.has(e.plus): w.traits = w.traits + [e.plus]; _fit(w, Gear.TRAITS[e.plus])
	return w
static func _fit(w: Dictionary, l: Dictionary) -> void:         # as Gear._fit, for one trait more
	if l.has("bits"): w.bits = int(w.get("bits", 0)) | int(l.bits)
	if l.has("reach") and w.has("reach"): w.reach += l.reach
	if l.has("arc") and w.has("arc"): w.arc = minf(180.0, w.arc + l.arc)
	if l.has("beam") and w.has("beam"): w.beam *= l.beam
static func fits(id: String, trait_: String) -> bool:           # may this weapon carry it?
	var l: Dictionary = Gear.TRAITS.get(trait_, {}); if l.is_empty() or not id.begins_with("w:"): return false
	var w: Dictionary = Gear.weapon(id); return l.get("way", w.way) == w.way and l.get("not", "") != w.elem and l.get("likes", w.elem) == w.elem and not w.traits.has(trait_)
