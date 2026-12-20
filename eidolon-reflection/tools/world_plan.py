"""The reflection prototype's world, laid out by hand (metres; x across, y up, the journey toward -z).

Writes three files beside the game:
  world/real_plan.json   what stands above the water (built by eidolon-demo/tools/ivory_level.py, as every level)
  world/other_plan.json  what stands only in the reflection, the real world beyond the glass (the bridge, the
                         temple whole where above the water only stumps stand)
  world/walk.json        where she may walk: floors, flights, the shallows, rocks that stop her, the strait,
                         the bridge that holds her only along the reflected one, the plate, the gate, the end

usage: python3 -I tools/world_plan.py
"""
import json, math, os

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'world')
F = 0.3      # the low floors' height over the water (a step up from the shallows, where she wades ankle-deep)
T = 1.95     # the gate's terrace


def ch_rect(x0, x1, z0, z1, c):      # a rectangle with its corners cut
    return [[x0 + c, z0], [x1 - c, z0], [x1, z0 + c], [x1, z1 - c], [x1 - c, z1], [x0 + c, z1], [x0, z1 - c], [x0, z0 + c]]


floors = {
    'S': {'h': F, 'xz': ch_rect(-3.2, 3.2, -1.8, 3.0, 0.7)},       # where she wakes
    'B': {'h': F, 'xz': ch_rect(-2.6, 2.6, -31.0, -27.2, 0.5)},    # the landing at the strait's near side
    'C': {'h': F, 'xz': ch_rect(-3.4, 3.0, -46.0, -41.0, 0.6)},    # the landing at its far side
    'T': {'h': T, 'xz': ch_rect(-3.4, 3.4, -57.0, -49.4, 0.7)},    # the terrace of the gate
    'E': {'h': F, 'xz': ch_rect(-3.0, 3.0, -68.5, -63.0, 1.0)},    # the islet at the end, in its lagoon
}
flights = [
    [[0.0, F, -46.0], [0.0, T, -49.4], 2.2],       # up from the far landing to the gate's terrace
    [[0.0, T, -57.0], [0.0, F, -63.0], 2.2],       # down from the terrace to the islet at the end
]
gate = [0.0, T, -55.2]
# rock: [x, z, radius, top]; the strait's cliffs, the lagoon's walls, a few in the shallows to wander past
# stones: the sea's own white marble, worn round (the owner, 20/12: "marble stones, not brown rocks"): [x, z, radius, top]
salt = [
    [-4.6, 1.2, 1.4, 0.55], [4.4, -0.6, 1.1, 0.4], [-3.4, -7.8, 0.8, 0.3], [3.2, -18.2, 0.9, 0.35], [-2.6, -23.6, 0.7, 0.25],
    [-3.6, -29.6, 1.0, 0.45], [3.8, -28.6, 1.2, 0.5], [-5.2, -43.2, 1.3, 0.6], [9.6, -44.4, 1.2, 0.45],
    [-5.6, -64.0, 1.6, 0.7], [5.6, -66.5, 1.5, 0.6], [-2.8, -72.0, 1.2, 0.4], [3.0, -72.6, 1.4, 0.5],
    [-18.0, -12.0, 2.6, 1.0], [17.0, -6.0, 2.2, 0.8], [-20.0, -52.0, 3.2, 1.2], [19.0, -48.0, 2.8, 1.0],
]
# the ancient structures, made great (the owner, 20/12: "bigger, more impressive structures and scenery"), their feet lost in
# the water: an avenue of colossal Ionic columns along her way, two colossi at the strait, the portico of the gate, a great
# temple far off, columns ringing the lagoon. [x, foot, z, height, radius, broken, [turn, lean, lean's way]]
ION = {'style': 'ionic', 'lod': True}      # (twelve flutes, no spirals: light enough for a phone, twice drawn)
greek_cols = []; greek_archs = []
for side in (-1, 1):      # the avenue
    for i, z in enumerate((-5.5, -11.0, -16.5, -22.0, -27.5)):
        broken = (i == 2 and side < 0) or (i == 4 and side > 0); h = 6.5 if broken else 12.0
        greek_cols.append([side * 7.6, -1.5, z, h, 0.95, broken, [i * 29.0 + side * 11.0, 2.0 if (i == 3 and side > 0) else 0.0, 200.0], ION])
    greek_archs.append([side * 7.6, 10.5, -8.25, 6.6, 2.0, 1.3, 90.0])
    greek_archs.append([side * 7.6, 10.5, -19.25, 6.6, 2.0, 1.3, 90.0, {'break': 'end' if side < 0 else 'start'}])
for side in (-1, 1):      # the strait's colossi, and the far side's pair
    greek_cols.append([side * 4.6, -2.5, -31.6, 16.5, 1.25, False, [side * 17.0, 0.0, 0.0], ION])
    greek_cols.append([side * 4.8, -2.5, -41.2, 9.0 if side < 0 else 14.0, 1.1, side < 0, [side * 41.0, 0.0, 0.0], ION])
greek_archs.append([0.0, 14.0, -31.6, 11.6, 2.4, 1.6, 0.0, {'break': 'end'}])
for x in (-4.6, -2.3, 2.3, 4.6):      # the portico of the gate, on its terrace
    greek_cols.append([x, T, -55.6, 8.6, 0.7, False, [x * 7.0, 0.0, 0.0], ION])
greek_archs.append([0.0, T + 8.6, -55.6, 11.2, 1.7, 1.15, 0.0])
for i, z in enumerate((-14.0, -20.5, -27.0, -33.5, -40.0, -46.5)):      # the great temple far off at the right
    greek_cols.append([40.0, -2.5, z, 19.0, 1.5, i == 4, [i * 23.0, 0.0, 0.0], ION])
greek_archs.append([40.0, 16.5, -20.5, 21.0, 3.2, 2.2, 90.0, {'break': 'end'}])
import math as _m
for a in range(7):      # columns about the lagoon, some fallen short
    ang = _m.radians(200.0 + a * 23.0); greek_cols.append([round(_m.cos(ang) * 9.0, 2), -1.2, round(-67.0 + _m.sin(ang) * 7.0, 2), 7.5 if a % 3 else 3.8, 0.55, a % 3 == 0, [a * 31.0, 0.0, 0.0], ION])

# ruins in the shallows: above the water only stumps; in the reflection the colonnade stands whole
colonnade = [[x, -14.0 + dz] for x, dz in ((-4.6, 0.0), (-4.6, -3.0), (-4.6, -6.0), (4.6, 0.0), (4.6, -3.0), (4.6, -6.0))]
stump_h = [1.1, 0.6, 1.5, 0.8, 1.3, 0.5]

real = {
    'scene': 'reflection', 'sea_y': 0.0, 'heights': {'F': F, 'T': T}, 'floors': floors, 'flights': [list(f) for f in flights],
    'nodes': {}, 'edges': [], 'rocks': [], 'salt_rocks': salt,
    'sea_columns': [[c[0], -0.4, c[1], h, 0.34, True] for c, h in zip(colonnade, stump_h)],
    'drums': [[-2.2, -0.35, -19.5, 1.3, 0.32, 30.0], [2.8, -0.35, -10.8, 1.1, 0.3, -55.0]],
    'smooth_normals': ['rock', 'marble'], 'shore': False,
}
other = {
    'scene': 'reflection_other', 'sea_y': 0.0, 'heights': {'F': F}, 'floors': {}, 'flights': [], 'nodes': {}, 'edges': [],
    'sea_columns': [[c[0], -0.4, c[1], 4.2, 0.34, False] for c in colonnade] + [[x, -0.4, z, 0.95, 0.3, False] for z in (-32.6, -35.0, -37.4, -39.8) for x in (-0.75, 0.75)],
    'architraves': [[-4.6, 3.8, -17.0, 7.2, 0.8, 0.55, 90.0], [4.6, 3.8, -17.0, 7.2, 0.8, 0.55, 90.0]],
    'bridges': [[-1.05, 1.05, -40.8, -31.2, 0.95]],      # (its piers below, columns standing in the strait)
    'smooth_normals': ['marble'], 'shore': False,
}
greek = {      # (built apart, so the game can lose their feet in the water without the floors she walks on)
    'scene': 'reflection_greek', 'sea_y': 0.0, 'heights': {'F': F}, 'floors': {}, 'flights': [], 'nodes': {}, 'edges': [],
    'sea_columns': greek_cols, 'architraves': greek_archs, 'smooth_normals': ['marble'], 'shore': False,
}
# where she may walk (the game's ground); the shallows' outline, then holes in it the deep water keeps
walk = {
    'F': F, 'T': T, 'floors': floors, 'flights': flights, 'gate': gate,
    'shallows': [[-17.0, 6.0], [17.0, 6.0], [18.0, -12.0], [17.0, -29.0], [-17.0, -29.0], [-18.0, -12.0]],
    'cove': [[3.0, -41.5], [8.0, -41.5], [8.5, -46.5], [3.0, -47.0]],      # shallows by the far landing, where the plate lies in the water
    'lagoon': [[-4.0, -62.5], [4.0, -62.5], [4.5, -70.0], [-4.5, -70.0]],
    'rocks': [[r[0], r[1], r[2] * 1.05, r[3]] for r in salt] + [[c[0], c[2], c[4] + 0.35, c[3]] for c in greek_cols if abs(c[0]) < 12.0 and c[2] > -75.0],
    'bridge': [-1.05, 1.05, -31.0, -41.0],      # the walk over the strait: only along the reflected bridge
    'plate': [5.6, -44.2, 0.62],
    'start': [0.3, F, -1.4, 180.0], 'end': [0.0, F, -68.1],
    'colonnade': colonnade,
}
os.makedirs(OUT, exist_ok=True)
for n, d in (('real_plan', real), ('other_plan', other), ('greek_plan', greek), ('walk', walk)):
    json.dump(d, open(os.path.join(OUT, n + '.json'), 'w'), indent=1)
print('wrote', OUT)
