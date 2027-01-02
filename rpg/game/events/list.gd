extends RefCounted
## Encounters: rooms where nobody has to die. Which there are, in which small shapes they fit, and which one a door leads to (game/run.gd asks).
const ALL := ["chains", "giant", "well"]
const SHAPES := {"chains": ["cross", "steps", "nave", "vault"], "giant": ["gallery", "vault", "nave"], "well": ["hook", "crypts", "gallery", "cross"]}
const MOOD := {"chains": "hole", "giant": "candle", "well": "moon"}
const PAY := {"chains": "item", "giant": "item", "well": "gold"}     # if it comes to blows after all

## One that this run has not had and that no other door of this step has; "" when there is none left
static func pick(rng: RandomNumberGenerator, past: Array, beside: Array) -> String:
	var l := left(past).filter(func(e): return not beside.has(e)); return l[rng.randi() % l.size()] if l else ""
static func left(past: Array) -> Array: return ALL.filter(func(e): return not past.any(func(p): return p.get("event", "") == e))
