extends RefCounted
## What clothes, things in hand, lasting effects and a few skills make of a body, for anybody in game.players (me and friends alike): only numbers out of data/arms.json, nothing is kept here.
##   worn(pl) -> {place: item}    loud(game, pl) 1 = as anybody, less is quieter    fools(game, pl, who) -> text or ""  ("filch" "clinker" "hand" "folk" "bystander")    stops(data, worn)  poise(data, worn)  warm(data, worn) 0..1
##   light(game, pl) -> metres he shines by himself (borrowed light, a blade with ember oil, a hand lamp), 0 = nothing       FLAG  bits of the state that friends and the host need to know
##   LASTS  what can last on a person (me.lasts.<id> = seconds): name, and what it does
const FLAG := {"down": 1, "lies": 2, "sits": 4, "mercy": 8, "soft": 16, "guards": 32, "borrowed": 64, "ember": 128, "kneels": 256, "stands": 512, "lamp": 1024}
const LASTS := {
	"borrowed_light": {"name": "Borrowed Light", "light": 5.0},
	"burning": {"name": "On fire", "harm": 3.0},
	"held": {"name": "Held fast", "speed": 0.0},
	"wet": {"name": "Soaked", "speed": 0.9},
	"last_off": {"name": "Last One Off"},
	"all_hands": {"name": "All Hands"},
	"still": {"name": "Left in peace"}}
static func worn(pl: Dictionary) -> Dictionary: return pl.get("worn", {})
static func loud(game: Node, pl: Dictionary) -> float:
	var n := 1.0; var w := worn(pl)
	for k: String in w: if w[k] is String and w[k] != "": var i: Dictionary = game.data.item(w[k]); n *= float(i.get("loud", 1.0)) * float(i.get("quiet", 1.0))
	if int(pl.get("flags", 0)) & FLAG.soft: n *= float(game.data.skills.get("skills", {}).get("soft_foot", {}).get("does", {}).get("quiet", 0.67))
	if float(pl.get("speed", 0.0)) < 0.3: n *= 0.35            # who stands still is hardly there
	return n
static func fools(game: Node, pl: Dictionary, who: String) -> String:
	var w := worn(pl)
	for k: String in w: if w[k] is String and w[k] != "" and game.data.item(w[k]).get("fools", {}).has(who): return str(game.data.item(w[k]).fools[who])
	return ""
static func stops(data: RefCounted, w: Dictionary) -> float:
	var n := 0.0
	for k: String in ["head", "body", "hands", "feet"]: if w.get(k, "") != "": n += float(data.item(w[k]).get("stops", 0.0))
	return minf(n, float(data.arms.get("fight", {}).get("most_stops", 0.7)))
static func poise(data: RefCounted, w: Dictionary) -> float:
	var n := float(data.arms.get("fight", {}).get("my_poise", 25))
	for k: String in w: if w[k] is String and w[k] != "": n += float(data.item(w[k]).get("poise", 0.0))
	return n
static func warm(data: RefCounted, w: Dictionary) -> float:
	var n := 0.0
	for k: String in w: if w[k] is String and w[k] != "": n += float(data.item(w[k]).get("warm", 0.0))
	return minf(n, 1.0)
static func light(game: Node, pl: Dictionary) -> float:
	if pl.get("dead", false): return 0.0
	var n := 0.0; var f := int(pl.get("flags", 0))
	if f & FLAG.borrowed: n = LASTS.borrowed_light.light
	if f & FLAG.ember: n = maxf(n, 2.5)
	if f & FLAG.lamp: n = maxf(n, float(game.data.item("hand_lamp").get("light", 4.5)))
	return n
