extends RefCounted
## Numbers. Monsters: r radius, h height, hp for one player, speed m/s, sight m, fly m over the floor, tough 0..1 (how little it cares for stuns, frost and pushes),
## look and size when it borrows the picture of another, purse gold, turn rad/s, script game/monsters/<name>.gd (else plain chasing).
## r and h are what is drawn AND what is hit (DESIGN.md has the list). near: how close to its middle a hero comes by walking (else r + 0.84): so far that one still sees whom one fights.
## crowd: it takes turns with the others and waits in front of the hero until it is its turn (host._crowd)
## moves: wind s (told by the body), reach m from its middle, arc degrees to each side, dmg, dur s of the blow, after s, leap m forward during the blow,
##   through: it does not stop in front of a hero but runs over the place where he stands
const MONSTERS := {
	"slime": {"r": 0.75, "h": 1.5, "hp": 165.0, "speed": 2.6, "sight": 7.0, "purse": 4, "crowd": true, "moves": {"hop": {"wind": 0.7, "reach": 2.2, "arc": 65.0, "dmg": 9.5, "dur": 0.22, "after": 0.7, "leap": 1.5}}},
	"bats": {"r": 0.35, "h": 0.9, "hp": 32.0, "speed": 5.4, "sight": 8.0, "fly": 1.25, "purse": 1, "moves": {"dive": {"wind": 0.55, "reach": 0.95, "arc": 180.0, "dmg": 5.7, "dur": 0.5, "after": 0.35, "leap": 5.2, "through": true}}},
	"imp": {"r": 0.4, "h": 1.55, "hp": 115.0, "speed": 4.9, "sight": 9.0, "purse": 6, "moves": {"snatch": {"wind": 0.45, "reach": 1.6, "arc": 70.0, "dmg": 5.0, "dur": 0.2, "after": 0.5, "leap": 1.4}}},
	"hound": {"r": 0.55, "h": 1.2, "hp": 200.0, "speed": 5.0, "sight": 11.0, "purse": 5, "moves": {"charge": {"wind": 0.65, "reach": 1.05, "arc": 180.0, "dmg": 13.9, "dur": 0.6, "after": 0.7, "leap": 8.0, "speed": 13.5, "through": true}, "snap": {"wind": 0.5, "reach": 2.0, "arc": 55.0, "dmg": 9.0, "dur": 0.16, "after": 0.6, "leap": 0.6}}},
	"watcher": {"r": 0.5, "h": 2.4, "hp": 155.0, "speed": 2.4, "sight": 14.0, "fly": 0.15, "purse": 6, "moves": {"eye": {"wind": 1.05, "reach": 0.0, "arc": 0.0, "dmg": 12.3, "dur": 0.2, "after": 1.1, "leap": 0.0, "speed": 13.0}, "sweep": {"wind": 1.3, "reach": 0.0, "arc": 26.0, "dmg": 9.8, "dur": 0.3, "after": 1.5, "leap": 0.0, "speed": 10.0}}},
	"boulder": {"r": 0.85, "h": 2.5, "near": 1.9, "hp": 320.0, "speed": 1.9, "sight": 8.0, "tough": 0.5, "purse": 8, "moves": {"roll": {"wind": 0.95, "reach": 1.3, "arc": 180.0, "dmg": 19.7, "dur": 1.2, "after": 0.5, "leap": 13.0, "speed": 9.5, "through": true}, "drop": {"wind": 0.8, "reach": 2.9, "arc": 180.0, "dmg": 14.8, "dur": 0.2, "after": 0.9, "leap": 0.0}}},
	"clerk": {"r": 0.8, "h": 2.9, "near": 2.05, "hp": 1300.0, "speed": 2.4, "sight": 10.0, "tough": 0.5, "purse": 25, "moves": {"stamp": {"wind": 0.8, "reach": 3.0, "arc": 65.0, "dmg": 20.0, "dur": 0.2, "after": 0.8, "leap": 0.6}, "forms": {"wind": 1.25, "reach": 1.75, "arc": 0.0, "dmg": 13.0, "dur": 0.2, "after": 0.8, "leap": 0.0}, "next": {"wind": 1.3, "reach": 0.0, "arc": 0.0, "dmg": 0.0, "dur": 0.2, "after": 0.6, "leap": 0.0}}},
	"it": {"r": 1.7, "h": 4.2, "near": 2.65, "hp": 6200.0, "speed": 1.9, "sight": 30.0, "tough": 0.85, "turn": 1.5, "purse": 60, "moves": {
		"bite": {"wind": 1.0, "reach": 3.6, "arc": 60.0, "dmg": 24.0, "dur": 0.25, "after": 0.3, "leap": 2.0},
		"stomp": {"wind": 1.05, "reach": 9.5, "arc": 180.0, "dmg": 14.0, "dur": 1.15, "after": 0.3, "leap": 0.0, "speed": 9.0},
		"spit": {"wind": 0.9, "reach": 0.0, "arc": 32.0, "dmg": 5.5, "dur": 0.3, "after": 0.7, "leap": 0.0, "speed": 10.0},
		"leap": {"wind": 1.25, "reach": 3.7, "arc": 180.0, "dmg": 24.0, "dur": 0.35, "after": 0.7, "leap": 9.0, "through": true},
		"swallow": {"wind": 1.1, "reach": 1.2, "arc": 0.0, "dmg": 6.0, "dur": 0.35, "after": 0.9, "leap": 0.0, "far": 10.0}}},
	"slimelet": {"r": 0.36, "h": 0.6, "hp": 32.0, "speed": 3.6, "sight": 7.0, "purse": 1, "crowd": true, "moves": {"hop": {"wind": 0.55, "reach": 1.5, "arc": 65.0, "dmg": 4.9, "dur": 0.2, "after": 0.6, "leap": 1.2}}},
	"grave": {"r": 0.7, "h": 2.0, "hp": 220.0, "speed": 0.0, "sight": 0.0, "tough": 1.0, "purse": 0, "moves": {"feed": {"wind": 1.4, "reach": 0.0, "arc": 0.0, "dmg": 0.0, "dur": 0.2, "after": 0.5, "leap": 0.0}}},
	"hollow": {"r": 0.42, "h": 1.8, "hp": 120.0, "speed": 2.5, "sight": 8.0, "purse": 3, "crowd": true, "moves": {"lunge": {"wind": 0.75, "reach": 1.7, "arc": 26.0, "dmg": 11.0, "dur": 0.2, "after": 0.85, "leap": 2.3}, "chop": {"wind": 0.95, "reach": 2.2, "arc": 40.0, "dmg": 16.0, "dur": 0.16, "after": 1.0, "leap": 0.5}}}}
const KINDS := ["slime", "bats", "imp", "hound", "watcher", "boulder", "clerk", "it", "slimelet", "grave", "hollow"]     # their number on the line
## Which of them may appear in a run. Add a name when its picture and its behaviour are there.
const READY := ["slime", "bats", "imp", "hound", "watcher", "boulder", "clerk", "it", "slimelet", "grave", "hollow"]
## The one rule of an elite. armoured: from the front little gets through; splitting: falls into two of its kind; thieving: every hit costs gold and heals it; loud: calls for more until it is hushed
const RULES := ["", "armoured", "splitting", "thieving", "loud"]

## The King Below on each floor (game/monsters/it.gd). {}: as he comes on the first. order: what he does in his three parts, one after the other, what makes no sense from where he stands is left out;
## "stomp+" throws bones with the shock, "bite2" "leap2" fall twice, the second one short after. quick: how much of a wind-up is left. calls: who comes when a part begins
const KING := [{},
	{"quick": 0.95, "order": [["leap", "bite", "stomp+", "spit", "bite2"], ["stomp+", "leap", "bite2", "spit"], ["bite2", "stomp+", "swallow", "leap", "spit"]], "calls": {3: {"hollow": 2}}},
	{"quick": 0.88, "order": [["leap2", "stomp+", "bite2", "spit", "swallow"], ["leap2", "bite2", "stomp+", "spit"], ["stomp+", "bite2", "leap2", "swallow", "spit"]], "calls": {2: {"bats": 3}, 3: {"hollow": 2, "watcher": 1}}}]

const HERO := {"life": 100.0, "speed": 5.2, "r": 0.34, "eye": 1.56, "skull_eye": 0.2, "dodge": 0.26, "dodge_speed": 12.5, "dodge_wait": 0.95}
## Heroes and monsters are solid. touch: closer their middles never stay; near: closer nobody walks
static func touch(k: Dictionary) -> float: return k.r + HERO.r
static func near(k: Dictionary) -> float: return k.get("near", k.r + HERO.r + 0.5)
const CLASSES := ["knight", "ranger", "mage", "cleric"]
## Blows that push a raised shield aside unless it came up in time ("heavy": true in the line of a move says the same)
const HARD := {"boulder": ["roll", "drop"], "clerk": ["stamp"], "it": ["bite", "stomp", "leap", "swallow"]}
static func hard(m: Node) -> bool: var w: String = m.blow.get("what", ""); return w in HARD.get(m.kind, []) or m.k.moves.get(w, {}).get("heavy", false)
const LIFE := {"knight": 145.0, "ranger": 128.0, "mage": 120.0, "cleric": 54.0}
const SWORD := {"every": 0.44, "at": 0.13, "reach": 2.5, "arc": 42.0, "dmg": 22.0}
const UNAWARE := 2.5                                            # how much more a blow hurts who has not seen you
const TOO_LONG := 90.0                                         # s of a fight after which what has not come yet stays away and every blow against them counts for more (play.late): nobody hacks at slimes for five minutes
const TURNS := 2                                                # so many strike at one hero at the same time
const AT_ONCE := 5                                              # so many monsters stand in a room at the same time, and two more for every hero; the others come later
## Large places (game/packs.gd): awake at one hero, 3 more for each friend; how far a call of who is awake carries; how well one hears; how far one sees while busy with its habit; s after which they stop waiting to be found
const AWAKE := 7
const ROAM := 1.55                                              # so much more life who lives in a large place has: they come a few at a time
const CALLS := {"hound": 15.0, "watcher": 14.0, "clerk": 18.0, "hollow": 11.0, "boulder": 10.0, "imp": 9.0, "bats": 9.0, "slime": 6.0, "slimelet": 6.0}
const EARS := {"hound": 1.4, "bats": 1.15, "watcher": 0.9, "slime": 0.7, "slimelet": 0.8, "boulder": 0.6}
const EYES := {"sleep": 0.4, "feed": 0.9, "pray": 0.75, "guard": 1.5, "hang": 0.6, "patrol": 1.3}
const HUNT := 280.0
const RUN := 1.45                                               # so much faster one runs after 1.5 s without a fight (play._hurry)
const UP_AGAIN := 2.3                                           # s a dead soldier lies before he gets up
const CROWD := 1.95                                             # so many times what game/run.gd writes comes when one plays alone
const CARRY := 3.0                                              # s in a friend's arm until the body is back
const DROWN := 12.0                                             # life a fall into a pit costs
const SPIKES := {"every": 3.2, "warn": 0.55, "up": 0.7, "dmg": 12.0}
const MERCY := 0.3                                              # s after a blow in which the next one counts half

## What a blow carries, one bit each; they travel
const FIRE := 1                                                 # burns, and jumps to the next one when it dies
const FROST := 2                                                # slows; five of them freeze
const SPARK := 4                                                # jumps to two others
const ROT := 8                                                  # hits less, takes more
const STUN := 16
const HEAVY := 32                                               # pushes, breaks armour
const HOLD := 64                                                # cannot walk
const CRIT := 128
const FREEZE := 256
const PULL := 512                                               # the push goes the other way
const REEL := 2048                                              # parried: whoever it is reels, however tough or tired, and lies wide open (monster.gd wide)
const LONG := 1024                                              # stuns longer
const ELEMENTS := {"fire": FIRE, "frost": FROST, "spark": SPARK, "rot": ROT}
## What one sees on a monster
const ON := {"burns": 1, "slow": 2, "ice": 4, "rot": 8, "held": 16, "sees": 32, "bag": 64, "key": 512}                 # 128 and 256 belong to monster.gd

## How much harder it gets: with the friends, along a floor, with the floors. Whoever comes down carries what a whole floor gave him, about twice as strong as he began
const DEEP_LIFE := [1.0, 2.2, 3.4]
const DEEP_BLOWS := [1.0, 1.75, 3.3]
const DEEP_PARTY := [1.0, 1.1, 1.15, 1.25]                     # below the first floor friends help each other more than they did above
const DEEP_HEAL := [1.0, 0.55, 0.35]                              # circles and holy smoke are far from home down there: else nobody who has them ever falls
static func tougher(players: int, at: int, floor_: int) -> float: return (FIRST_LIFE.get(at, 1.0) if floor_ == 0 else 1.0) * 1.75 * (1.0 + 0.85 * (players - 1) + 0.06 * (players - 1) * (players - 2)) * (1.0 + 0.07 * (at - 1)) * DEEP_LIFE[clampi(floor_, 0, 2)]
const BLOWS := [1.0, 1.36, 1.71, 1.82]                          # for one to four
## Somebody who heals and somebody who stands in front carry a party, those who only shoot have nobody: blows count for that. Alone: 1.
## Mage and cleric as a pair freeze and stun a whole room in turns: they won 95 of 100 at 1.25
static func company(who: Array) -> float:
	var heals := who.has("cleric"); var front := who.has("knight"); var two := who.size() == 2
	if who.size() < 2: return 1.0
	return (1.1 if two else 1.15) if heals and front else ((1.45 if who.has("mage") else 1.2) if two else 1.05) if heals else (1.0 if two else 0.92) if front else 0.89
## Somebody who holds the phone for the first time learns to walk, look and strike in the first two rooms: there they hit softly and fall soon
const FIRST_BLOWS := {1: 0.36, 2: 0.55, 3: 0.75}
const FIRST_LIFE := {1: 0.75, 2: 0.85}
static func harder(at: int, floor_: int, players := 1) -> float: return (FIRST_BLOWS.get(at, 1.0) if floor_ == 0 else 1.0) * BLOWS[clampi(players, 1, 4) - 1] * 0.85 * (1.0 + 0.04 * (at - 1)) * DEEP_BLOWS[clampi(floor_, 0, 2)] * (DEEP_PARTY[clampi(players, 1, 4) - 1] if floor_ > 0 else 1.0)
