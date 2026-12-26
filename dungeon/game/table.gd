extends RefCounted
## Numbers. Monsters: r radius, h height, hp for one player, speed m/s, sight m, fly m over the floor, tough 0..1 (how little it cares for stuns, frost and pushes),
## look and size when it borrows the picture of another, purse gold, turn rad/s, script game/monsters/<name>.gd (else plain chasing).
## moves: wind s (told by the body), reach m from its middle, arc degrees to each side, dmg, dur s of the blow, after s, leap m forward during the blow
const MONSTERS := {
	"slime": {"r": 0.6, "h": 1.4, "hp": 165.0, "speed": 2.7, "sight": 7.0, "purse": 4, "moves": {"hop": {"wind": 0.7, "reach": 2.0, "arc": 65.0, "dmg": 11.5, "dur": 0.22, "after": 0.7, "leap": 1.5}}},
	"bats": {"r": 0.35, "h": 0.9, "hp": 32.0, "speed": 5.4, "sight": 8.0, "fly": 1.25, "purse": 1, "moves": {"dive": {"wind": 0.55, "reach": 0.95, "arc": 180.0, "dmg": 5.7, "dur": 0.5, "after": 0.35, "leap": 5.2}}},
	"imp": {"r": 0.4, "h": 1.1, "hp": 115.0, "speed": 4.9, "sight": 9.0, "purse": 6, "moves": {"snatch": {"wind": 0.45, "reach": 1.5, "arc": 70.0, "dmg": 5.0, "dur": 0.2, "after": 0.5, "leap": 1.4}}},
	"hound": {"r": 0.55, "h": 1.2, "hp": 200.0, "speed": 5.0, "sight": 11.0, "purse": 5, "moves": {"charge": {"wind": 0.65, "reach": 1.05, "arc": 180.0, "dmg": 13.9, "dur": 0.6, "after": 0.7, "leap": 8.0, "speed": 13.5}, "snap": {"wind": 0.5, "reach": 1.9, "arc": 55.0, "dmg": 9.0, "dur": 0.16, "after": 0.6, "leap": 0.6}}},
	"watcher": {"r": 0.55, "h": 1.5, "hp": 155.0, "speed": 2.4, "sight": 14.0, "fly": 0.35, "purse": 6, "moves": {"eye": {"wind": 1.05, "reach": 0.0, "arc": 0.0, "dmg": 12.3, "dur": 0.2, "after": 1.1, "leap": 0.0, "speed": 13.0}, "sweep": {"wind": 1.3, "reach": 0.0, "arc": 26.0, "dmg": 9.8, "dur": 0.3, "after": 1.5, "leap": 0.0, "speed": 10.0}}},
	"boulder": {"r": 0.8, "h": 1.6, "hp": 320.0, "speed": 1.9, "sight": 8.0, "tough": 0.5, "purse": 8, "moves": {"roll": {"wind": 0.95, "reach": 1.25, "arc": 180.0, "dmg": 19.7, "dur": 1.2, "after": 0.5, "leap": 13.0, "speed": 9.5}, "drop": {"wind": 0.8, "reach": 2.6, "arc": 180.0, "dmg": 14.8, "dur": 0.2, "after": 0.9, "leap": 0.0}}},
	"clerk": {"r": 0.6, "h": 1.9, "hp": 1300.0, "speed": 2.4, "sight": 10.0, "tough": 0.5, "purse": 25, "moves": {"stamp": {"wind": 0.8, "reach": 2.7, "arc": 65.0, "dmg": 20.0, "dur": 0.2, "after": 0.8, "leap": 0.6}, "forms": {"wind": 1.25, "reach": 1.75, "arc": 0.0, "dmg": 17.0, "dur": 0.2, "after": 0.8, "leap": 0.0}, "next": {"wind": 1.3, "reach": 0.0, "arc": 0.0, "dmg": 0.0, "dur": 0.2, "after": 0.6, "leap": 0.0}}},
	"it": {"r": 1.6, "h": 3.0, "hp": 5600.0, "speed": 1.9, "sight": 30.0, "tough": 0.85, "turn": 1.5, "purse": 60, "moves": {
		"bite": {"wind": 1.0, "reach": 3.3, "arc": 60.0, "dmg": 24.0, "dur": 0.25, "after": 0.3, "leap": 2.4},
		"stomp": {"wind": 1.05, "reach": 9.5, "arc": 180.0, "dmg": 14.0, "dur": 1.15, "after": 0.3, "leap": 0.0, "speed": 9.0},
		"spit": {"wind": 0.9, "reach": 0.0, "arc": 32.0, "dmg": 9.0, "dur": 0.3, "after": 0.7, "leap": 0.0, "speed": 10.0},
		"leap": {"wind": 1.25, "reach": 3.4, "arc": 180.0, "dmg": 24.0, "dur": 0.35, "after": 0.7, "leap": 9.0},
		"swallow": {"wind": 1.1, "reach": 1.1, "arc": 0.0, "dmg": 6.0, "dur": 0.35, "after": 0.9, "leap": 0.0, "far": 10.0}}},
	"slimelet": {"r": 0.36, "h": 0.8, "hp": 32.0, "speed": 3.6, "sight": 7.0, "look": "slime", "size": 0.55, "purse": 1, "moves": {"hop": {"wind": 0.55, "reach": 1.4, "arc": 65.0, "dmg": 4.9, "dur": 0.2, "after": 0.6, "leap": 1.2}}},
	"grave": {"r": 0.7, "h": 2.0, "hp": 220.0, "speed": 0.0, "sight": 0.0, "tough": 1.0, "look": "boulder", "size": 0.8, "purse": 0, "moves": {"feed": {"wind": 1.4, "reach": 0.0, "arc": 0.0, "dmg": 0.0, "dur": 0.2, "after": 0.5, "leap": 0.0}}}}
const KINDS := ["slime", "bats", "imp", "hound", "watcher", "boulder", "clerk", "it", "slimelet", "grave"]     # their number on the line
## Which of them may appear in a run. Add a name when its picture and its behaviour are there.
const READY := ["slime", "bats", "imp", "hound", "watcher", "boulder", "clerk", "it", "slimelet", "grave"]
## The one rule of an elite. armoured: from the front little gets through; splitting: falls into two of its kind; thieving: every hit costs gold and heals it; loud: calls for more until it is hushed
const RULES := ["", "armoured", "splitting", "thieving", "loud"]

const HERO := {"life": 100.0, "speed": 5.2, "r": 0.34, "eye": 1.56, "skull_eye": 0.2, "dodge": 0.26, "dodge_speed": 12.5, "dodge_wait": 0.95}
const CLASSES := ["knight", "ranger", "mage", "cleric"]
const LIFE := {"knight": 150.0, "ranger": 118.0, "mage": 118.0, "cleric": 100.0}
const SWORD := {"every": 0.44, "at": 0.13, "reach": 2.5, "arc": 42.0, "dmg": 22.0}
const UNAWARE := 2.5                                            # how much more a blow hurts who has not seen you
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
const LONG := 1024                                              # stuns longer
const ELEMENTS := {"fire": FIRE, "frost": FROST, "spark": SPARK, "rot": ROT}
## What one sees on a monster
const ON := {"burns": 1, "slow": 2, "ice": 4, "rot": 8, "held": 16, "sees": 32, "bag": 64}

## How much harder it gets: with the friends, along a floor, with the floors
static func tougher(players: int, at: int, floor_: int) -> float: return (1.0 + 0.95 * (players - 1) + 0.08 * (players - 1) * (players - 2)) * (1.0 + 0.07 * (at - 1)) * (1.0 + 0.8 * floor_)
static func harder(at: int, floor_: int, players := 1) -> float: return (1.0 + 0.28 * (players - 1) + 0.05 * (players - 1) * (players - 2)) * 0.86 * (1.0 + 0.025 * (at - 1)) * (1.0 + 0.35 * floor_)
