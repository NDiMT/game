extends RefCounted
## How strong somebody is at his level. Takes the place of Table.tougher() and Table.harder(), which count rooms and floors.
const Files := preload("res://core/files.gd")
const T := preload("res://game/table.gd")
const LIFE := 0.90
const HARM := 0.42
const GROWS := 0.17                                             # for each level; a hero who keeps up grows as much (skill, better things, stars)
const ELITE := [2.2, 1.25]                                      # life, harm
const PURSE := 0.7
static func book() -> Dictionary: return Files.json("rules/foes.json")
static func place(id: String) -> Dictionary: return book().places.get(id, {"level": 1, "luck": 0.0})
static func level(place_: String, pack := "") -> int: return int(book().packs.get(place_ + "/" + pack, place(place_).level))
static func grown(level: int) -> float: return 1.0 + GROWS * (level - 1)
static func life(kind: String, level: int, elite := false) -> float: return T.MONSTERS[kind].hp * LIFE * grown(level) * (ELITE[0] if elite else 1.0)
static func harm(kind: String, move: String, level: int, elite := false) -> float: return T.MONSTERS[kind].moves[move].dmg * HARM * grown(level) * (ELITE[1] if elite else 1.0)
static func purse(kind: String, level: int, elite := false) -> int: return ceili(T.MONSTERS.get(kind, {}).get("purse", 0) * PURSE * (1.0 + 0.10 * (level - 1)) * (2.0 if elite else 1.0))
