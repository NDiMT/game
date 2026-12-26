# what stands round the great woman (read by rocks.py): one drowned round temple, and she in the middle of it. It is broken away in one sweep: tall behind her, lower and lower round her right side, till before her only
# its round stepped floor is left, and one shaft fallen on it. Few pieces, no two alike, wide open water between: a ring of equal posts was a cage. What keeps her free (measured, not guessed):
#  - her arms never come lower than -2.13, at any height of the sea: all that is new ends under -2.6, so it can neither touch them nor stand before her hands, her stair, her balcony or Ione, from anywhere
#  - the piece at 186 has only the foot of its upper column: higher, it stood before Ione's feet as she steps onto the hand, seen from behind her
#  - the picture is 5.2 m wide to each side of the middle: nothing goes past 5.12 (the round floor, the same at every turn; the capitals at 270 reach 5.04)
RO, LOW, UP, FL = 4.34, 1.62, 8.3, -7.6
def beam(b, a0, a1, top, n=0.4): slab(spot(b, (a0 + a1) / 2, RO), top, 0.42, abs(a1 - a0) / 2, 0.36, -math.radians(b), num=n, paint=0.25)
def low(b, a, top=None, broken=None, n=0.2, crown=0.0): column(spot(b, a, RO), LOW - 0.42 if top is None else top, 0.37, foot=FL, num=n, broken=broken, drum=2.0, slim=0.012, n=16, at=(-4.75,), base=False, crown=crown)
def high(b, a, top=None, broken=None, n=0.5): column(spot(b, a, RO), UP - 0.42 if top is None else top, 0.31, foot=LOW - 0.02, num=n, broken=broken, drum=2.1, slim=0.010, n=16)
low(270, -0.72, n=0.2); low(270, 0.72, n=0.6); beam(270, -1.20, 1.20, LOW); high(270, -0.72, 6.0, (-0.16, 0.14), n=0.3); high(270, 0.72, 3.5, (0.16, -0.14), n=0.7)
low(186, 0.66, n=0.9); beam(186, 0.10, 1.22, LOW, n=0.1); high(186, 0.66, 2.2, (-0.10, 0.14), n=0.2)
# the floor: a round of three steps, paved (shaders/rock.gdshader), her hem on it (open in the middle, it was a swimming ring)
step(FL, 4.76, 2.2, FL - 0.4); step(FL - 0.34, 4.94, 4.6, FL - 0.8); step(FL - 0.68, 5.12, 4.8, FL - 1.3)
# no stumps on its round (three were tried: at 297.5 and 302 before a window of hers, at 333.5 and 345 before her door)
# and a shaft fallen from its place: it lies over what is left of its neighbour, broken off aslant under it
def fallen(a, b, top, past, foot=FL, r=0.37, **k):                            # from the floor at a over the stump at b (each a bearing, how far out), its top there, and so far past it
    p, q = spot(a[0], 0, a[1]), spot(b[0], 0, b[1]); h = q - p; w = np.hypot(*h); t = 0.0
    for _ in range(20): on = top + r / math.cos(t) + r * (math.tan(t) - 0.5); t = math.atan2(on - foot, w)      # (so high that it lies on the stump's edge)
    d = np.array([h[0] / w * math.cos(t), math.sin(t), h[1] / w * math.cos(t)]); L = w / math.cos(t) + past; low(b[0], 0, top, h / w * 0.5, n=0.8, crown=2.5); e = np.array([p[0], foot, p[1]]) + d * L; print('fallen: %.0f degrees, %.1f m, its end at' % (math.degrees(t), L), np.round(e, 2), 'out %.2f' % np.hypot(e[0], e[2]))
    with lay(over(math.degrees(math.atan2(h[0], h[1])), 90 - math.degrees(t)), e, 2.5): column((0, 0), 0.0, r, foot=-L, slim=0.012, n=16, base=False, **k)
fallen((50, 4.30), (99.5, RO), -5.1, 0.45, num=0.35, broken=(0.25, -0.1), drum=1.9)
