"""Render the real parts with OpenSCAD and check the solids themselves: one piece each, on the bed,
inside the printer, and able to nest, assemble and swing. Needs openscad, trimesh, manifold3d, numpy.
Usage: python3 kandi_meshtest.py [stl folder]      (renders whatever is missing there)"""
import math, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np, trimesh
from trimesh.transformations import rotation_matrix as rot
import kandi_design as D

HERE = os.path.dirname(os.path.abspath(__file__)); OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "stl")
BED = (220, 220, 250)
PARTS = ["top_cap", "base_cap", "leg_outer", "leg_lip", "leg_mid", "leg_mid2", "leg_inner", "leg_pin", "pack_ring", "leg_foot", "tent_stake", "s_hook"]
os.makedirs(OUT, exist_ok=True); ok = True
def check(name, cond, detail=""):
    global ok; ok &= bool(cond); print("PASS" if cond else "FAIL", f" {name:<52} {detail}", flush=True)
def render(job):
    name, args = job; path = os.path.join(OUT, name + ".stl")
    if not os.path.exists(path):
        r = subprocess.run([os.environ.get("OPENSCAD", "openscad"), "-o", path, *args, os.path.join(HERE, "kandi_totem.scad")], capture_output=True, text=True)
        if r.returncode or "WARNING" in r.stderr: sys.exit(f"{name}: OpenSCAD said\n{r.stderr}")
jobs = [(f"pole_tube_{k}", ["-D", 'part="tube"', "-D", f"tube={k}"]) for k in range(D.NSEC)] + [(p, ["-D", f'part="{p}"']) for p in PARTS]
with ThreadPoolExecutor(os.cpu_count()) as ex: list(ex.map(render, jobs))
M = {n: trimesh.load(os.path.join(OUT, n + ".stl")) for n, _ in jobs}
def hit(a, b): return trimesh.boolean.intersection([a, b], engine="manifold").volume
def at(m, z=0, *mats):
    m = m.copy(); m.apply_translation([0, 0, z])
    for t in mats: m.apply_transform(t)
    return m

for n, m in M.items():
    s = m.extents; pieces = len(m.split(only_watertight=False))
    check(f"{n}: one solid piece that fits the printer", pieces == 1 and m.is_watertight and all(s <= BED) and abs(m.bounds[0][2]) < 0.01,
          f"{pieces} piece, {s[0]:.0f} x {s[1]:.0f} x {s[2]:.0f} mm, {m.volume*1.27e-3:.0f} g if solid")
# joints open and closed: bare shells (petals and clicks flex, so anything past the foot rings is cut away)
def shell(k):
    r = D.R0(k); keep = trimesh.creation.cylinder(radius=r + D.FOOT_R + 0.02, height=600, sections=192)
    return trimesh.boolean.intersection([M[f"pole_tube_{k}"], keep], engine="manifold")
S = [M["pole_tube_0"]] + [shell(k) for k in range(1, D.NSEC)]
for k in range(1, D.NSEC):
    lift = 10 if k == 1 else D.BAR_T
    v = hit(S[k - 1], at(S[k], lift + 0.05))
    check(f"tube {k} nests into tube {k - 1} (feet of beads included)", v < 1, f"{v:.1f} mm3, clicks left out")
    v = hit(S[k - 1], at(S[k], D.EXT)); check(f"tube {k} stands open on tube {k - 1}", v < 5, f"{v:.1f} mm3")
# legs: mirror leg_outer back so the hinge is at -LEG_PIV and the open end is up
flip = np.diag([1, 1, -1, 1]).astype(float); L = D.LEG_LEN
outer = M["leg_outer"].copy(); outer.apply_transform(flip); outer.apply_translation([0, 0, L - 1.5]); outer.invert() if outer.volume < 0 else None
lip = M["leg_lip"].copy(); lip.apply_transform(flip); lip.apply_translation([0, 0, L]); lip.invert() if lip.volume < 0 else None
m1, m2, m3, foot = M["leg_mid"], M["leg_mid2"], M["leg_inner"], M["leg_foot"].copy()
for z in (0.05, 60, 150, 250): check(f"stage 2 drops into the outer leg, {z:.0f} mm up", hit(outer, at(m1, z)) < 1)
A = D.leg_angle()      # undo the lean: foot in the axes of the leg, its end at the origin, foot outward along +z
foot.apply_translation([0, 0, -D.FOOT_END]); foot.apply_transform(rot(A, [0, 1, 0])); foot.apply_transform(rot(math.pi, [0, 1, 0]))
stake = M["tent_stake"].copy(); stake.apply_transform(rot(math.pi, [1, 0, 0])); stake.apply_translation([31, 0, D.FOOT_T + 5.05])
check("stake sits flat on the foot", hit(M["leg_foot"], stake) < 1)
cap = at(M["base_cap"], -3)
check("base cap pushes in and turns", all(hit(M["pole_tube_0"], at(M["base_cap"], z, rot(math.radians(t), [0, 0, 1]))) < 1 for z, t in ((-10, 0), (-3.02, 0), (-3.02, 12), (-3.02, 24))))
check("lip collar goes over the leg end", hit(outer, lip) < 1)
check("leg end fits the foot", hit(m3, at(foot, L + 0.02)) < 1)
for a, b, n in ((lip, m1, "stage 2"), (m1, m2, "stage 3"), (m2, m3, "stage 4")): check(f"{n} stands open", hit(a, at(b, D.LEG_EXT)) < 1)
folded_foot = at(foot, L + 24)
base = trimesh.util.concatenate([M["pole_tube_0"]])
def pose(m, ang): return at(m, D.LEG_PIV, rot(math.pi, [0, 1, 0]), rot(-math.radians(ang), [0, 1, 0]), trimesh.transformations.translation_matrix([D.R0(0) + D.PIVOT_R_OFF, 0, D.PIVOT_Z]), rot(math.radians(30), [0, 0, 1]))
ring = M["pack_ring"].copy(); ring.apply_transform(rot(math.pi, [1, 0, 0])); ring.apply_transform(rot(math.pi, [0, 0, 1])); ring.apply_translation([0, 0, D.FL_Z + 18 + 18])
check("hook ring drops over the hinges", hit(base, ring) < 1 and hit(base, at(ring, 5)) < 1)
for a in (0, 10, 20, 30, 40, math.degrees(D.leg_angle())):
    v = sum(hit(x, pose(y, a)) for x in (base, cap, ring) for y in (outer, lip) + ((folded_foot,) if a == 0 else ()))
    check(f"leg swings clear at {a:.0f} degrees", v < 1, f"{v:.1f} mm3")
f = pose(at(foot, L + 3*D.LEG_EXT), math.degrees(A)); low = f.triangles[(f.face_normals[:, 2] < -0.9999)]
check("open foot sits flat on the ground", abs(f.bounds[0][2] + D.BASE_LIFT) < 0.1 and f.area_faces[f.face_normals[:, 2] < -0.9999].sum() > 1500, f"{f.area_faces[f.face_normals[:, 2] < -0.9999].sum():.0f} mm2 of sole, {-f.bounds[0][2]:.1f} mm below the can")
print("\nMESHES ALL PASS" if ok else "\nMESHES: SOME FAILED"); sys.exit(not ok)
