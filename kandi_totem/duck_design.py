"""ALLEYQUACK v8 - one smooth duck that still collapses.

Sculpted as a single rounded surface, then cut along two hidden sliding seams:
  * the BACK (with the tail) slides down inside the body
  * the HEAD, neck and shoulders are one piece and sink into the back
Everything else is unbroken skin. The surface runs straight across both seams, so
popped up you see two thin lines instead of a stack of rings.

Usage: python3 duck_design.py [out folder] [scale]     scale 1.05 = biggest that fits a 220 mm bed
Needs numpy scikit-image shapely trimesh manifold3d."""
import math, os, sys
import numpy as np, trimesh, manifold3d as mf
from shapely.geometry import Polygon, Point
from shapely import affinity
from shapely.geometry.polygon import orient
from skimage import measure

# ---------------- sizes that do not scale (fits, walls), mm ----------------
WALL, SLIDE = 1.6, 0.3                 # skin; clearance each side of a slider
BORE, LIP = 1.3, 2.2                   # body skin beside the slider; how far the rim reaches in
COLLAR, LIP_H = 8.0, 2.4               # slider collar height; rim thickness
RIDGE, SLIT = 0.75, 10.0               # click ridge height; length of the springy tongues
BAY_D, BAY_H, LUG_W, LUG_H, LUG_DEPTH, LUG_Z, BAY_TURN = 30, 30, 7, 6, 4, 8, 45     # as in totem_params.scad
RES = 0.9                              # sculpting grid

class Duck:
    def __init__(d, s=1.05):
        d.s = s
        d.zs = 40*s                    # height of the back seam above the waterline
        d.floor = -50*s
        d.head = np.array([27, 0, 113])*s; d.hr = np.array([57, 54, 52])*s
        d.pole_x = 14*s                # where the pole twists on
        d.bill_z = 104*s
        d.build_field()

    # ---------- the sculpture: a smooth blend of a body, a tail and a head ----------
    def field(d, x, y, z):
        s = d.s
        def norm(f):                   # turn any smooth field into millimetres from its surface
            g = np.gradient(f, d.h, d.h, d.h); return f/np.maximum(np.sqrt(g[0]**2 + g[1]**2 + g[2]**2), 1e-4)
        def smin(a, b, k):
            h = np.maximum(k - np.abs(a - b), 0)/k; return np.minimum(a, b) - h*h*h*k/6
        a = np.where(x > 0, 117, 118)*s; b = 84*s; c = np.where(z > 0, 70, 64)*s
        body = (((np.abs(x/a)**2.05 + np.abs(y/b)**2.05)**(2.1/2.05) + np.abs(z/c)**2.1 + 1e-9)**(1/2.1) - 1); body = norm(body)
        p, q, r1, r2 = np.array([-46, 0, 36])*s, np.array([-88, 0, 93])*s, 36*s, 7*s
        v = q - p; L = math.sqrt(v @ v); v = v/L; sn = (r1 - r2)/L; cs = math.sqrt(1 - sn*sn)       # a true round-ended cone, so the tip has no knob
        w = (x - p[0])*v[0] + (z - p[2])*v[2]; rad = np.sqrt(np.maximum((x - p[0] - w*v[0])**2 + (z - p[2] - w*v[2])**2, 0) + (y*0.92)**2)
        k = w*cs - rad*sn; tail = np.where(k < 0, np.hypot(rad, w) - r1, np.where(k > L*cs, np.hypot(rad, w - L) - r2, rad*cs + w*sn - r1))
        h = norm(np.sqrt(((x - d.head[0])/d.hr[0])**2 + (y/d.hr[1])**2 + ((z - d.head[2])/d.hr[2])**2 + 1e-9) - 1)
        return smin(smin(body, tail, 34*s), h, 30*s)
    def build_field(d):
        s, h = d.s, RES; d.h = h
        lo, hi = np.array([-126, -88, -70])*s, np.array([126, 88, 168])*s
        ax = [np.arange(l, u, h, dtype=np.float32) for l, u in zip(lo, hi)]; d.lo = lo
        X, Y, Z = np.meshgrid(*ax, indexing="ij"); f = d.field(X, Y, Z)
        g = np.gradient(f, h, h, h); d.f = f/np.maximum(np.sqrt(g[0]**2 + g[1]**2 + g[2]**2), 0.3)
        d.outer, d.inner = d.solid(0), d.solid(-WALL)
    def solid(d, off):
        v, t, _, _ = measure.marching_cubes(d.f, off, spacing=(d.h,)*3)
        m = mf.Manifold(mf.Mesh((v + d.lo).astype(np.float32), t[:, ::-1].astype(np.uint32)))
        if m.volume() < 0 or m.is_empty(): m = mf.Manifold(mf.Mesh((v + d.lo).astype(np.float32), t.astype(np.uint32)))
        return max(m.decompose(), key=lambda k: k.volume()).simplify(0.012)
    def outline(d, z):                 # the duck's cross-section at height z
        polys = [Polygon(p) for p in d.outer.slice(z).to_polygons()]; return max(polys, key=lambda p: p.area).simplify(0.02)

# ---------------- small solid helpers ----------------
def prism(p, z0, z1): return mf.Manifold.extrude(mf.CrossSection([np.array(orient(p).exterior.coords)[:-1]]), z1 - z0).translate((0, 0, z0))
def ring(o, i, z0, z1): return prism(o, z0, z1) - prism(i, z0 - 1, z1 + 1)
def slope(p, d0, d1, z0, z1, n=8):     # prism whose outline grows from offset d0 to d1
    return mf.Manifold.batch_boolean([prism(p.buffer(d0 + (d1 - d0)*(i + .5)/n), z0 + (z1 - z0)*i/n, z0 + (z1 - z0)*(i + 1)/n + .001) for i in range(n)], mf.OpType.Add)
def cyl(r, z0, z1, x=0, y=0, r2=None, n=96): return mf.Manifold.cylinder(z1 - z0, r, r if r2 is None else r2, n).translate((x, y, z0))
def box(x0, x1, y0, y1, z0, z1): return mf.Manifold.cube((x1 - x0, y1 - y0, z1 - z0)).translate((x0, y0, z0))
BIG = 1000
def above(z): return box(-BIG, BIG, -BIG, BIG, z, BIG)
def below(z): return box(-BIG, BIG, -BIG, BIG, -BIG, z)
def compass(p):                        # where the outline crosses its own x and y axes: (point, angle)
    c = p.centroid; out = []
    for a in (0, 90, 180, 270):
        u = np.array([math.cos(math.radians(a)), math.sin(math.radians(a))]); t = np.array(p.exterior.coords) - [c.x, c.y]
        k = np.argmax(t @ u - 1e3*np.abs(t @ [-u[1], u[0]])/100); out.append((np.array([c.x, c.y]) + u*(t[k] @ u), a))
    return out

def slider_cuts(p, z):                 # slits that turn four pieces of collar into springy tongues
    return mf.Manifold.batch_boolean([box(-6, 4, y - .5, y + .5, z - 1, z + SLIT).rotate((0, 0, a)).translate((*q, 0)) for q, a in compass(p) for y in (-8, 8)], mf.OpType.Add)
def ridges(p, z, out=1.0):                      # rounded ridges under the raised collar: the click that holds it up
    r = slope(p, out, -RIDGE, z - out - 1, z, 12); w = p.buffer(out)
    band = (prism(w, z - out - 1, z) - r) + (prism(w, z, z + 1.2) - slope(p, -RIDGE, .01, z, z + 1.2, 4))
    return band ^ mf.Manifold.batch_boolean([box(-6, 14, -5, 5, z - 14, z + 2).rotate((0, 0, a)).translate((*q, 0)) for q, a in compass(p)], mf.OpType.Add)

def build(d):
    s, zs = d.s, d.zs; out = {}
    P = d.outline(zs); Q = affinity.scale(Point(d.head[0], 0).buffer(1, 64), d.hr[0] + 1.3, d.hr[1] + 1.3)
    # --- bowl: floor, belly and the twist-lock socket ---
    low = (d.outer ^ below(0) ^ above(d.floor)) - (d.inner ^ above(d.floor + 3))
    W = d.outline(-.5).buffer(-WALL)
    bx = d.pole_x; sock = BAY_D/2 + .3; f = d.floor
    boss = cyl(sock + 7, f, f + BAY_H + 3, bx)
    cut = cyl(sock, f - 1, f + BAY_H, bx) + cyl(4, f - 1, f + BAY_H + 9, bx)
    for a in (0, 180):
        cut += box(0, sock + LUG_DEPTH + .5, -(LUG_W + 1)/2, (LUG_W + 1)/2, f - 1, f + LUG_Z + LUG_H + .5).rotate((0, 0, a)).translate((bx, 0, 0))
        n = 24; arc = [(0, 0)] + [((sock + LUG_DEPTH + .5)*math.cos(math.radians(t)), (sock + LUG_DEPTH + .5)*math.sin(math.radians(t))) for t in np.linspace(a, a + BAY_TURN + 14, n)]
        cut += prism(Polygon(arc), f + LUG_Z - .5, f + LUG_Z + LUG_H + .5).translate((bx, 0, 0))
    out["body_bowl"] = low + boss - cut
    # --- body top: skin from the waterline to the back seam, with the rim that stops the back ---
    lipz = zs - LIP_H
    bore = P.buffer(-BORE); top = (d.outer ^ above(0)) - ((d.inner ^ below(lipz)) + prism(bore, -1, lipz)) - prism(P.buffer(-LIP), 0, BIG)   # the rim keeps following the duck's curve, right up to the slider
    top += (ring(W.buffer(-.15), W.buffer(-1.75), -6, .8) ^ d.solid(-WALL - .15)) + (ring(W.buffer(.6), W.buffer(-1.75), 0, 1.2) ^ d.outer)       # tongue that glues into the bowl
    zb = lipz - .2 - COLLAR            # bottom of the back's collar when popped up
    top += ridges(bore, zb - 1.4, 11.0) ^ d.outer
    out["body_top"] = top
    # --- how a slider is made: skin of the duck inside outline p, plus a collar below ---
    def slider(p, wide, z0, collar_top):
        o = p.buffer(-SLIDE); i = o.buffer(-WALL)
        m = (d.outer ^ prism(o, z0, BIG)) - (d.inner ^ prism(i, z0 - 1, BIG))
        m += ring(wide.buffer(-SLIDE), i, z0 + .8, collar_top) + (slope(wide, -SLIDE - .8, -SLIDE, z0, z0 + .8, 4) - prism(i, z0 - 1, z0 + 2))
        return m - slider_cuts(wide, z0)
    back = slider(P.buffer(-LIP), bore, zb, zb + COLLAR)
    # --- the hole the head sinks through, with its own rim ---
    ring_pts = np.array(Q.exterior.coords)[::4]
    rayz = [d.outline_top(x, y) for x, y in ring_pts]; hl = min(rayz) - LIP_H - .4       # underside of the head rim
    hb = hl - .2 - COLLAR; Qb = Q.buffer(1.2)
    sleeve = prism(Qb.buffer(WALL), hb - 5, BIG) ^ d.outer
    back = (back + sleeve) - prism(Q, hb - 9, BIG) - prism(Qb, hb - 9, hl)
    back = back - slope(Qb, 1.2, 0, hb - 5.01, hb - 2.5, 5) + ridges(Qb, hb - 1.4)
    out["back"] = back
    head = slider(Q, Qb, hb, hb + COLLAR)
    # --- bill: two halves printed flat and glued to each other; the pair clicks into a slot in the face ---
    fx = d.head[0]; bz = d.bill_z; slot = 13*s
    face = max(q[0] for q in np.array(d.outline(bz).exterior.coords) if abs(q[1]) < 3*s and q[0] > 0)
    slot_x = min(q[0] for q in np.array(d.outline(bz).exterior.coords) if abs(q[1]) < slot and q[0] > 0) - WALL       # inside of the face at the slot's ends
    head -= box(slot_x - 12, face + 5, -slot - .2, slot + .2, bz - 3.2, bz + 3.2)
    out["head"] = head
    def bill(length, width, thick, tip):
        n, m = 56, 40; rows = []
        for u in 1 - (1 - np.linspace(0, 1, m))**1.6:             # rows get closer near the rounded tip
            x = face - 9*s + (length + 9*s)*u
            w = width*(.84 + .16*math.sin(math.pi*min(1, u/.75)*.5))*max(1e-2, 1 - max(0, (u - .5)/.5)**2.3)**.5
            h = thick*(1 - tip*u)*max(1e-2, 1 - max(0, (u - .6)/.4)**2.3)**.5
            rows.append([(x, w*math.cos(a), h*max(0, math.sin(a))**.9) for a in np.linspace(0, math.pi, n)])
        return mf.Manifold.batch_boolean([mf.Manifold.hull_points(np.array(rows[i] + rows[i + 1])) for i in range(m - 1)], mf.OpType.Add)
    x0 = slot_x - 8                    # the tongue: a stiff middle and a springy arm with a bump at each side
    arms = box(x0, face + 6, -slot, slot, 0, 3)
    for y in (-1, 1):
        g = box(x0 - 1, slot_x + 4, -1, 1, -1, 4).translate((0, y*(slot - 3.2), 0)); arms -= g
        arms += prism(Polygon([(slot_x - 3.4, 0), (slot_x - 2.4, .6), (slot_x - 1.4, .6), (slot_x - .3, 0), (slot_x - .3, -1), (slot_x - 3.4, -1)] if y > 0 else
                              [(slot_x - 3.4, 0), (slot_x - 2.4, -.6), (slot_x - 1.4, -.6), (slot_x - .3, 0), (slot_x - .3, 1), (slot_x - 3.4, 1)]), 0, 3).translate((0, y*slot, 0))
    skin = d.solid(.12)
    up = bill(32*s, 27*s, 17*s, .42).translate((0, 0, bz)); lo = bill(26*s, 23.5*s, 11*s, .3).mirror((0, 0, 1)).translate((0, 0, bz))
    out["bill_top"] = (up - skin) + arms.translate((0, 0, bz)); out["bill_bottom"] = (lo - skin) + arms.mirror((0, 0, 1)).translate((0, 0, bz))
    # --- eyes: shallow domes that glue on, with a peg ---
    for side, n in ((1, "eye_left"), (-1, "eye_right")):
        az, el = math.radians(47*side), math.radians(17); u = np.array([math.cos(az)*math.cos(el), math.sin(az)*math.cos(el), math.sin(el)])
        t = 1/np.sqrt(np.sum((u/d.hr)**2)); c = d.head + u*t
        def along(m): return m.rotate((0, 90 - math.degrees(el), 0)).rotate((0, 0, math.degrees(az))).translate(tuple(c))
        disc = along(mf.Manifold.sphere(1, 64).scale((7.6*s, 8.6*s, 1.0)))
        hole = along(cyl(2.2, -8, 4)); out["head"] -= hole
        out[n] = (disc - d.solid(.05)) + (along(cyl(2.0, -3.5, .6)))
        g = along(mf.Manifold.sphere(1, 32).scale((2.3*s, 2.3*s, .7)).translate((-3.0*s, 2.4*s*side, .95)))
        out[n.replace("eye", "glint")] = g - out[n]
    d.info = dict(P=P, Q=Q, zb=zb, hb=hb, hl=hl, face=face, back_travel=zb - .3)
    return out
def outline_top(d, x, y):              # height of the duck's surface under the point x, y (body only, below the neck)
    i, j = (np.array([x, y]) - d.lo[:2])/d.h; col = d.f[int(round(i)), int(round(j))]; z = d.lo[2] + d.h*np.arange(len(col))
    k = np.where((col[:-1] < 0) & (col[1:] >= 0))[0]; k = k[0]; return z[k] + d.h*col[k]/(col[k] - col[k + 1])
Duck.outline_top = outline_top
def to_mesh(m): g = m.simplify(0.01).to_mesh(); return trimesh.Trimesh(g.vert_properties[:, :3], g.tri_verts, process=False)

if __name__ == "__main__":
    folder = sys.argv[1] if len(sys.argv) > 1 else "stl"; os.makedirs(folder, exist_ok=True)
    d = Duck(float(sys.argv[2]) if len(sys.argv) > 2 else 1.05); parts = build(d)
    for n, m in parts.items():
        m = mf.Manifold.batch_boolean([k for k in m.decompose() if k.volume() > .5], mf.OpType.Add)      # drop cutting dust
        t = to_mesh(m); pc = [k.volume() for k in m.decompose()]; print(f"{n:12s} {m.volume()*1.27e-3:6.1f} g  pieces {len(pc)} {[round(v) for v in pc][:5]}  {np.round(t.bounds, 1).tolist()} {len(t.faces)}"); t.export(os.path.join(folder, f"duck_{n}.stl"))

