"""Check every petal cross-section polygon is a clean (non self-intersecting) shape — bad polygons break OpenSCAD."""
from kandi_design import layout, band
def segs_cross(a, b, c, d):
    def o(p, q, r): return (q[0]-p[0])*(r[1]-p[1]) - (q[1]-p[1])*(r[0]-p[0])
    d1, d2, d3, d4 = o(c, d, a), o(c, d, b), o(a, b, c), o(a, b, d)
    return (d1*d2 < 0) and (d3*d4 < 0)
bad = 0; n = 0
for b in layout():
    for nm in ("even", "odd", "small"):
        if not b[nm]: continue
        P = band(b[nm]); m = len(P); n += 1
        for i in range(m):
            for j in range(i + 2, m):
                if i == 0 and j == m - 1: continue
                if segs_cross(P[i], P[(i+1) % m], P[j], P[(j+1) % m]):
                    bad += 1; print("self-intersect", b["k"], b["shape"], nm, i, j); break
print(f"{n} petal polygons checked, {bad} bad")
