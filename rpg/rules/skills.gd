extends RefCounted
## Eight skills that rise by use. Curves and what a foe is worth. No state here: rules/rules.gd keeps it.
## THE ONE GUARD against every trick: a foe has only so much to teach. Each has four small pools (POOL), counted in shares of its worth; when they are empty it teaches nothing more,
## however often one hits it, heals it, blocks it or lets it live. So only who fights new and dangerous foes learns. A wall, an urn, a friend is no foe and teaches nothing at all.
const T := preload("res://game/table.gd")
const IDS := ["blade", "shield", "bow", "fire", "frost", "light", "shadow", "craft"]
const NAME := {"blade": "Blade", "shield": "Shield", "bow": "Bow", "fire": "Fire", "frost": "Frost", "light": "Light", "shadow": "Shadow", "craft": "Craft"}
const LIKE := {"speech": "craft", "trade": "craft", "smith": "craft", "sneak": "shadow", "sword": "blade", "holy": "light", "ice": "frost"}      # other words people may use for them
const MOST := 50                                                # nobody gets further; chapter one ends for most at about 30
## life: what one takes of its life (all skills together)   guard: its blows on the shield   wound: healing what it did   trick: unseen, past it or from behind
const POOL := {"life": 1.0, "guard": 0.6, "wound": 0.5, "trick": 0.8}
const WORTH := {"slime": 8.0, "slimelet": 2.0, "bats": 2.5, "imp": 7.0, "hound": 10.0, "watcher": 9.0, "boulder": 14.0, "clerk": 22.0, "it": 45.0, "grave": 5.0, "hollow": 8.0, "straw": 14.0}
const NEW := 2.5                                               # the first of a kind one ever meets: that is where one learns most
const ELITE := 1.8
const HARMLESS := 0.25                                          # who cannot hurt anybody
const AGAIN := 0.3                                              # who got up again, or came back to a road: so much of the time before
const STRAW := 16                                               # further than this nobody learns from straw
const PARRY := 0.30                                             # share of the worth for a parry, a plain stopped blow gets BLOCK
const BLOCK := 0.12
const TRICK := 0.5                                              # first blow at one who had not noticed
const PASSED := 0.55                                            # slipped by, and it never knew
const PILFER := 0.25

static func known(id: String) -> String: return id if id in IDS else LIKE.get(id, "")
static func need(n: int) -> float: return 2.0 + 0.054 * n * n        # use that leads from n to n + 1
## The level: a rise counts for what it cost. So it is all the same for the level whether one learns one thing or five: nobody gets there faster by easy first steps
static func need_level(l: int) -> float: return 13.0 + 30.0 * (l - 1)

static func worth(foe: Dictionary, level: int) -> float:        # {kind, level, elite, again}
	var w: float = WORTH.get(foe.get("kind", ""), 6.0)
	if foe.get("kind", "") == "straw": return w
	if harmless(foe): w *= HARMLESS
	if foe.get("elite", false): w *= ELITE
	var l: int = int(foe.get("level", 1)); w *= 1.0 + 0.08 * (l - 1)
	w *= clampf(1.0 - 0.14 * maxi(0, level - l - 2), 0.05, 1.0)      # far below one's level: next to nothing
	return w * pow(AGAIN, int(foe.get("again", 0)))
static func harmless(foe: Dictionary) -> bool:
	if foe.get("harmless", false): return true
	var k: Dictionary = T.MONSTERS.get(foe.get("kind", ""), {})
	return not k.is_empty() and not k.moves.values().any(func(m): return m.dmg > 0.0)

# ------------------------------------------------------------------ what a skill does by itself, small and always
static func power(n: int) -> float: return 1.0 + 0.012 * (n - 5)                 # on what it strikes or heals
static func stops(n: int) -> float: return clampf(1.0 - 0.012 * (n - 5), 0.4, 1.0)      # stamina for a stopped blow (shield), sight of the dead (shadow)
