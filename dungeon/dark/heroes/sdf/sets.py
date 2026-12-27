"""python3 dark/heroes/sdf/sets.py   writes a_<set>_<slot>.json for dark/hands/bake/bake.mjs: the pieces of a set, right side only, on the bones of the heroes."""
import json, os
H = os.path.dirname(os.path.abspath(__file__)); bones = json.load(open(H + "/knight.json"))["bones"]
R = ["hips", "chest", "head", "jaw", "armr", "forer", "handr", "arml", "forel", "handl", "legr", "shinr", "footr", "legl", "shinl", "footl"]      # the first sixteen are the same in all four
# how far the helmet reaches: [half width, top, back, front], and triangles; how far the shoulder reaches out and up
WIDE = {"oath": [.17, 1.99, -.18, .21, 1500], "siege": [.30, 1.93, -.19, .23, 1600], "moss": [.32, 2.09, -.27, .21, 1750], "crow": [.17, 1.95, -.34, .37, 1600], "ash": [.20, 2.08, -.28, .22, 1600], "star": [.21, 2.10, -.25, .22, 1600],
	"candle": [.18, 1.99, -.19, .21, 1750], "bone": [.32, 2.00, -.19, .21, 1750], "rag": [.18, 1.84, -.32, .19, 1600], "king": [.20, 2.00, -.20, .21, 1550], "drown": [.27, 1.94, -.27, .27, 1600], "gold": [.26, 2.12, -.27, .27, 1600]}
def part(fn, bone, box, tris, **k): return {"fn": fn, "bones": [bone], "box": box, "tris": tris, **k}
for n, (w, top, back, front, t) in WIDE.items():
	low = ["../../hands/sdf/forms.glsl", "bones.glsl", "cloth.glsl", "armour.glsl", "set_%s.glsl" % n, "set_all.glsl"]
	p = {"helm": part("helm", "head", [-w, 1.40, back, w, top, front], t, cell=.0046), "chest": part("chest", "chest", [-.27, 1.0, -.21, .27, 1.56, .24], 960), "uparm": part("armr_", "armr", [-.44, 1.02, -.19, -.07, 1.66, .17], 430),
		"fore": part("forer_", "forer", [-.37, .85, -.15, -.15, 1.2, .13], 250), "hand": part("handr_", "handr", [-.31, .72, -.08, -.12, .93, .18], 280, cell=.0044), "shin": part("shinr_", "shinr", [-.22, .05, -.13, -.0, .62, .16], 250), "foot": part("footr_", "footr", [-.20, -.005, -.12, -.02, .19, .21], 170)}
	for slot, w_ in (("helm", ["helm"]), ("chest", ["chest", "uparm"]), ("hands", ["fore", "hand"]), ("feet", ["shin", "foot"])): json.dump({"src": low, "all": {"cell": .0056, "ao": "body_", "aoh": .03, "edge": .0095, "crease": .86, "soft": 0, "share": [.34, .12], "away": [6, 13]}, "bones": {b: bones[b] for b in R}, "parts": {k: p[k] for k in w_}}, open(H + "/a_%s_%s.json" % (n, slot), "w"), indent=1)
