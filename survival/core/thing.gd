extends RefCounted
## One thing of the world: a tree, a stone, a fire, an axe on the ground. core/world.gd makes and changes them; everybody else only reads.
var id := 0                                                     # wild: chunk << 12 | number in its chunk (from the seed); made or dropped: World.MADE + number
var kind := ""                                                  # what it is NOW (a bare bush that has grown again is the full one)
var def := {}                                                   # its line of data/things.json (or items.json for what lies about)
var p := Vector3.ZERO
var turn := 0.0
var size := 1.0
var life := 1.0                                                 # blows of strength 1 it still bears
var when := 0.0                                                 # clock of the last change that counts (picked, lit, filled)
var d := {}                                                     # what else it has: "f" fuel seconds at `when`, "bag" stacks, "s" the stack it is when it lies about, "t" words ... numbers, words, lists only
var chunk := 0
var gone := false
var wild: bool: get = _wild
func _wild() -> bool: return id < 16777216
