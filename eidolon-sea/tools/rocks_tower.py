# what stands round the drowned house (read by rocks.py):  python3 tools/rocks.py models tools/rocks_tower.py tower ; then tools/shore.py for the house, then --import.
# Run it again when the house (models/tower.glb, .json) changes. The sea goes there from -2 to 30.
# The house is nearly as broad as the picture, so nothing tall stands free beside it: only what belongs to its own foot, low, seen at the beginning and sinking as the sea first rises.
R0 = 0.37
# at the house's foot: what is left of a landing on each side of its quay, and one behind
column(spot(8, 0.0, 4.42), 0.85, R0, turn=-math.radians(8), num=0.1, drum=2.0, slim=0.012, n=16)
column(spot(97, 0.15, 4.42), 0.5, R0, num=0.7, broken=(0.16, 0.18), drum=2.0, slim=0.012, n=16)
column(spot(226, 0.0, 4.42), 1.2, R0, num=0.4, broken=(-0.16, 0.16), drum=2.0, slim=0.012, n=16)
