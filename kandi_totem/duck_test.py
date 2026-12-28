"""Checks the finished duck solids: one piece each, fits the bed, goes together, slides, clicks and stops.
Usage: python3 duck_test.py [folder with duck_*.stl and top_cap.stl] [scale] [bed x] [bed y] [bed z]"""
import math, os, sys
import numpy as np, trimesh, manifold3d as mf
F = sys.argv[1] if len(sys.argv) > 1 else "stl"; S = float(sys.argv[2]) if len(sys.argv) > 2 else 1.05
BED = [float(a) for a in sys.argv[3:6]] or [220, 220, 250]
NAMES = ["body_bowl", "body_top", "back", "head", "bill_top", "bill_bottom", "eye_left", "eye_right", "glint_left", "glint_right"]
bad = 0
def say(ok, text):
    global bad; bad += not ok; print(("PASS  " if ok else "FAIL  ") + text)
def load(n):
    t = trimesh.load(os.path.join(F, n + ".stl")); t.merge_vertices(); M[n] = t
    return mf.Manifold(mf.Mesh(t.vertices.astype(np.float32), t.faces.astype(np.uint32)))
M = {}; p = {n: load("duck_" + n) for n in NAMES}; cap = load("top_cap")
def hit(a, b, x=0, z=0): return (a ^ b.translate((x, 0, z))).volume()
TINY = 1.0                              # mm3: STL rounding where two faces touch

for n in NAMES:
    t = M["duck_" + n]; k = len(p[n].decompose()); v = t.vertices[:, :2]; best = 1e9
    for a in range(0, 90, 3):
        r = math.radians(a); q = v @ np.array([[math.cos(r), -math.sin(r)], [math.sin(r), math.cos(r)]]); best = min(best, max(np.ptp(q[:, 0]) - BED[0], np.ptp(q[:, 1]) - BED[1]))
    say(k == 1 and t.is_watertight and best < 0 and t.extents[2] < BED[2], f"{n}: {k} piece, closed={t.is_watertight}, {np.round(t.extents).astype(int).tolist()} mm, {-best:.0f} mm of bed to spare")
bowl, top, back, head = (p[n] for n in NAMES[:4]); body = bowl + top; bill = p["bill_top"] + p["bill_bottom"]; eyes = p["eye_left"] + p["eye_right"]

# popped up
pairs = dict(bowl_top=hit(bowl, top), body_back=hit(body, back), back_head=hit(back, head), body_head=hit(body, head), head_bill=hit(head, bill), head_eyes=hit(head, eyes), bill=hit(p["bill_top"], p["bill_bottom"]))
say(max(pairs.values()) < TINY, f"popped up, nothing overlaps: {({k: round(v, 1) for k, v in pairs.items()})}")
# the rims stop both sliders from flying out
say(hit(body, back, z=1) > 50 and hit(back, head, z=1) > 50, f"pulled 1 mm too far, the rims stop the back ({hit(body, back, z=1):.0f} mm3) and the head ({hit(back, head, z=1):.0f} mm3)")
# clicks: overlap a little just below the top, then run free
for name, a, b in (("back", body, back), ("head", back, head)):
    c = [hit(a, b, z=-z) for z in np.arange(.5, 13, .5)]; free = 13
    say(2 < max(c) < 40 and c[-1] < TINY and c[0] < TINY, f"{name} clicks up: {max(c):.1f} mm3 to flex past, free after {np.arange(.5, 13, .5)[max(i for i, v in enumerate(c) if v > .05)] + .5:.1f} mm")
def travel(f, hi, lo=13):
    last = lo
    for z in np.arange(lo, hi, 1.0):
        if f(z) > TINY: return last
        last = z
    return last
tb = travel(lambda z: hit(body, back, z=-z), 60); say(tb >= 25, f"back sinks {tb:.0f} mm before it touches the floor")
tb = min(tb, 40)                        # where it sits in the packed pose, with the head past its own clicks

down = body + back.translate((0, 0, -tb)); full = head + eyes
off = travel(lambda z: hit(down, full, z=-z), 140, tb + 12); on = travel(lambda z: hit(down, full + bill, z=-z), 140, tb + 12)
H = lambda drop: max(M["duck_head"].bounds[1][2] - drop, M["duck_back"].bounds[1][2] - tb) - M["duck_body_bowl"].bounds[0][2]
say(on >= 45 and off >= 70, f"height {H(0):.0f} mm popped up, {H(on):.0f} mm packed with the bill on, {H(off):.0f} mm with the bill unclipped (head sinks {on:.0f} / {off:.0f} mm)")
# assembly from below
say(max(hit(back, head, z=-z) for z in range(14, 190, 8)) < TINY, "bare head goes up through the back from below")
say(max(hit(top, back, z=-z) for z in range(14, 120, 6)) < TINY, "back goes up into the body from below")
c = [hit(head, bill, x=x) for x in (0, 1, 2, 3, 4, 6, 9, 12, 16)]; say(c[0] < TINY and 1 < max(c) < 20 and c[-1] < TINY, f"bill clips in: {max(c):.1f} mm3 to flex past")
# the pole
# (top_cap.stl starts 30 mm below its rim, so its twist lock begins at z = 38)
up = lambda dz, a: cap.rotate((0, 0, a)).translate((14*S, 0, -50*S - 38 - dz))
say(max(( bowl ^ up(z, 0)).volume() for z in (0, 5, 10, 20, 30)) < TINY and max((bowl ^ up(0, a)).volume() for a in (15, 30, 45)) < TINY, "twist lock slides in and turns 45 degrees")
say((bowl ^ up(3, 45)).volume() > 50, "twist lock holds the duck down once turned")
g = sum(p[n].volume() for n in NAMES)*1.27e-3
m = sum(p[n].volume()*np.array(M["duck_" + n].center_mass) for n in NAMES)/sum(p[n].volume() for n in NAMES)
print(f"      about {g:.0f} g in solid PETG; balance point {m[0] - 14*S:+.0f} mm in front of the pole")
print("DUCK ALL PASS" if not bad else f"{bad} DUCK CHECKS FAILED"); sys.exit(bool(bad))
