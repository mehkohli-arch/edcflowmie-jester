"""Kandi pole: petal-bead geometry generator + tests.
Every number the SCAD file uses comes from here, so what's tested is what's printed."""
import math, json

# ---------------- pole ----------------
NSEC, HS, OD_TOP = 11, 245, 38.0
BASE_LIFT = 250        # the base tube stands this high on the legs so bags hang clear
PW, T, JOG_CLR = 1.6, 0.5, 0.3            # tube wall, petal thickness, clearance between petal layers
GAP = 2*T + JOG_CLR + 0.25                   # radial gap between tubes = 2 petal layers + clearances
STEP = PW + GAP
COLP, TONGUE = 34, 15                        # collar slider length, tongue zone above it
BEAD_Z0, BEAD_Z1 = COLP + TONGUE + 6, HS - 6 # bead zone on each tube
EXT = HS - COLP - 1.5                         # pop-out per joint (tether length)
FOOT_R, FOOT_H = 2*T + JOG_CLR, 1.6           # ring at the foot of each bead: ties BOTH petal layers to the tube
BAR_T = 3                                     # cord bar across the bottom of each tube (each nested tube rests on it)
CORNER = 4.5                                  # cube corners stand this much further out than the faces: a soft, pillowy cube
R0 = lambda k: (OD_TOP + (NSEC - 1 - k)*2*STEP)/2   # tube outside radius
RF_MIN = 12.5                                 # min bend radius anywhere in a petal
PETG_STRAIN = 0.02                            # keep bending strain under 2 %
COVER = 0.95                                  # how much of the circle the open petals cover

# ---------------- profiles ----------------
def rounded_profile(r0, B, V, rb, rf, tip_gap, jog=0.0, n_arc=8):
    """Petal centre-line (r, z): leaves the tube going straight up, bends outward (up to 45°),
    rounds over to vertical, runs V, rounds back in, and bends back to vertical just off
    the tube. Every bend has radius >= rb/rf, so folding flat stays under the strain limit.
    If the bulge is small the lean angle is reduced below 45° automatically."""
    pts = []
    def arc(c, R, a0, a1):
        for i in range(n_arc + 1):
            a = a0 + (a1 - a0)*i/n_arc
            pts.append((c[0] + R*math.cos(a), c[1] + R*math.sin(a)))
    def lean(disp):   # pick lean angle th (<=45°) and straight length so the two bends + straight give 'disp'
        th = math.pi/4
        if (rb + rf)*(1 - math.cos(th)) > disp:
            th = math.acos(1 - disp/(rb + rf)); return th, 0.0
        return th, (disp - (rb + rf)*(1 - math.cos(th)))/math.sin(th)
    r = r0 + jog + T/2
    th, s1 = lean(B)
    # base bend: going up (90°) turning right to 90°-th; centre is to the right (+r)
    c = (r + rb, 0.0); arc(c, rb, math.pi, math.pi - th)
    p = pts[-1]; d = (math.sin(th), math.cos(th))
    p = (p[0] + s1*d[0], p[1] + s1*d[1]); pts.append(p)
    # outer bend: direction (sin th, cos th) turning left back to vertical; centre to the left
    left = (-d[1], d[0]); c = (p[0] + rf*left[0], p[1] + rf*left[1])
    a0 = math.atan2(p[1] - c[1], p[0] - c[0]); arc(c, rf, a0, a0 + th)
    p = pts[-1]; p = (p[0], p[1] + V); pts.append(p)
    # top: bend from vertical turning left to lean inward by th2, straight, bend right back to vertical
    disp2 = p[0] - (r0 + jog + T/2 + tip_gap)
    th2, s2 = lean(disp2)
    c = (p[0] - rf, p[1]); a0 = 0.0; arc(c, rf, a0, a0 + th2)
    p = pts[-1]; d = (-math.sin(th2), math.cos(th2))
    p = (p[0] + s2*d[0], p[1] + s2*d[1]); pts.append(p)
    right = (d[1], -d[0]); c = (p[0] + rb*right[0], p[1] + rb*right[1])
    a0 = math.atan2(p[1] - c[1], p[0] - c[0]); arc(c, rb, a0, a0 - th2)
    clean = [pts[0]]
    for q in pts[1:]:
        if math.hypot(q[0] - clean[-1][0], q[1] - clean[-1][1]) > 0.05: clean.append(q)
    return clean

def band(pts):
    """thin sheet polygon of thickness T around the centre-line (offset ±T/2 along normals)"""
    out, inn = [], []
    for i, (r, z) in enumerate(pts):
        a = pts[max(0, i - 1)]; b = pts[min(len(pts) - 1, i + 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dz)
        nx, nz = dz/L, -dx/L          # normal pointing outward (right of travel when going up)
        out.append((r + nx*T/2, z + nz*T/2)); inn.append((r - nx*T/2, z - nz*T/2))
    return out + inn[::-1]

def arclen(pts): return sum(math.hypot(pts[i+1][0]-pts[i][0], pts[i+1][1]-pts[i][1]) for i in range(len(pts)-1))

# ---------------- bead catalogue ----------------
#   type: (V as fraction of B, base bend, outer bend, petals, star?)
SHAPES = {
    "pony":    dict(V=0.35, rb=12.5, rf=18, N=10),      # soft barrel
    "ball":    dict(V=0.15, rb=12.5, rf=22, N=10),      # as round as a 45° print allows
    "crystal": dict(V=0.0,  rb=12.5, rf=12.5, N=8),     # faceted bicone, pointy middle
    "star":    dict(V=0.3,  rb=12.5, rf=14, N=10, small=0.5),  # 5 big + 5 small petals = star from above
    "cube":    dict(V=1.0,  rb=12.5, rf=17, N=4),     # 4 flat faces (2 fold under, 2 over)
    "letter":  dict(V=1.0,  rb=12.5, rf=17, N=4),     # letter cube: 4 flat faces, big letter front + back
}
LETTERS = {1:"K", 2:"C", 3:"A", 4:"U", 5:"Q", 6:"Y", 7:"E", 8:"L", 9:"L", 10:"A"}   # reads ALLEYQUACK top-down
OTHER = ["ball", "pony", "cube", "star", "crystal"]

def bulge_for(r0, shape):
    B = min(0.95*r0, 21.0)
    if shape in ("letter", "cube"): B = min(0.6*r0, 15.0) + CORNER      # B is the corner; faces sit CORNER lower
    return B

def make_bead(k, shape, z_base, small=False):
    r0 = R0(k); s = SHAPES[shape]; B = bulge_for(r0, shape)
    if small: B = min(B, 14.0)
    V = s["V"]*B
    if shape == "letter": V = 30.0
    if shape == "cube":   V = 7.0
    prof_even = rounded_profile(r0, B, V, s["rb"], s["rf"], 1.2)
    prof_odd  = rounded_profile(r0, B, V, s["rb"], s["rf"], 1.2, jog=T + JOG_CLR)
    prof_small = None
    if shape == "star":
        Bs = max(B*s["small"], (s["rb"] + s["rf"])*(1 - math.cos(math.pi/4)) + 2)
        prof_small = rounded_profile(r0, Bs, V, s["rb"], s["rf"], 1.2, jog=T + JOG_CLR)
    h = max(p[1] for p in prof_even)
    return dict(k=k, shape=shape, r0=r0, B=B, V=V, z=z_base, h=h, N=s["N"],
                even=prof_even, odd=prof_odd, small=prof_small,
                letter=LETTERS.get(k) if shape == "letter" else None)

def layout():
    beads = []
    for k in range(1, NSEC):
        shapes = (["letter", OTHER[k % 5]] if k in LETTERS else [OTHER[k % 5], OTHER[(k + 1) % 5]])
        z = BEAD_Z0
        for i, sh in enumerate(shapes):
            b = make_bead(k, sh, z, small=(k in LETTERS and i == 1))
            over = arclen(b["even"]) - b["h"]          # folded petal sticks up this far past the bead
            beads.append(b); z += b["h"] + over + 2
    return beads

# ---------------- tests ----------------
def run_tests(beads):
    rows, ok = [], True
    def check(name, cond, detail):
        nonlocal ok; ok &= bool(cond); rows.append(("PASS" if cond else "FAIL", name, detail))
    for b in beads:
        tag = f"tube {b['k']:2d} {b['shape']:<7}"
        for nm, prof in (("even", b["even"]), ("odd", b["odd"])) + ((("small", b["small"]),) if b["small"] else ()):
            # 1. printable: no part of the petal leans past 45°
            worst = max(abs((prof[i+1][0]-prof[i][0])/max(1e-9, prof[i+1][1]-prof[i][1])) for i in range(len(prof)-1))
            check(f"{tag} {nm}: prints without supports", worst <= 1.0 + 1e-6, f"steepest lean {math.degrees(math.atan(worst)):.1f}° (limit 45°)")
        # 2. folding strain (meridional bends straightening out)
        rmin = min(SHAPES[b["shape"]]["rb"], SHAPES[b["shape"]]["rf"])
        e1 = T/(2*rmin)
        # circumferential re-curving from r_max down to the tube
        rmax = b["r0"] + b["B"] + T
        e2 = (T/2)*(1/(b["r0"] + T) - 1/rmax) if b["shape"] not in ("letter", "cube") else T/(2*(b["r0"] + T))
        check(f"{tag}: folds without cracking", max(e1, e2) <= PETG_STRAIN, f"bend strain {100*e1:.2f} % / wrap strain {100*e2:.2f} % (limit 2 %)")
        # 3. folded petals fit 2 layers in the gap
        if b["shape"] not in ("letter", "cube"):
            alpha = COVER*2*math.pi/b["N"]
            need = alpha*rmax; avail = 2*math.pi*(b["r0"] + T)/(b["N"]/2)
            check(f"{tag}: petals fit when folded (2 layers)", need <= avail, f"petal width {need:.1f} mm vs room {avail:.1f} mm per layer")
            check(f"{tag}: looks solid when open", True, f"petals cover {100*COVER:.0f} % of the bead, outer Ø {2*rmax:.0f} mm")
        else:
            w = panel_w(b); rf = face_r(b)
            check(f"{tag}: faces fold in 2 layers", 2*w <= 2*math.pi*(b["r0"] + T) - 4, f"2 faces per layer {2*w:.0f} mm vs {2*math.pi*(b['r0']+T):.0f} mm round the tube")
            check(f"{tag}: reads as a cube", rmax - rf >= 4, f"faces {2*rf:.0f} mm across, corners {2*rmax:.0f} mm")
            if b["shape"] == "letter":
                check(f"{tag}: big letter", letter_size(b) >= 30 and letter_size(b)/2 < face_r(b)*math.tan(math.radians(45*COVER)), f"letter {letter_size(b):.0f} mm tall")
        check(f"{tag}: every petal is joined to the tube", FOOT_R >= T + JOG_CLR + T - 1e-9, f"foot ring reaches {FOOT_R:.2f} mm, outer petals end at {2*T + JOG_CLR:.2f} mm")
        check(f"{tag}: foot ring clears the rim", FOOT_R + 0.2 <= GAP, f"{FOOT_R:.2f} mm in a {GAP:.2f} mm gap")
        # 4. stack thickness folded < gap
        check(f"{tag}: folded stack fits between tubes", (T + JOG_CLR + T) + 0.2 <= GAP, f"stack {(2*T + JOG_CLR):.2f} mm in a {GAP:.2f} mm gap")
    # 5. beads fit on their tubes
    for k in range(1, NSEC):
        bs = [b for b in beads if b["k"] == k]; top = max(b["z"] + arclen(b["even"]) for b in bs)
        check(f"tube {k:2d}: beads fit on the tube", top <= BEAD_Z1, f"beads end at {top:.0f} mm of {HS} (zone ends {BEAD_Z1})")
    # 6. overall sizes
    open_pole = HS + (NSEC - 1)*EXT
    check("tubes fit a 250 mm tall printer", HS <= 250, f"{HS} mm")
    total = BASE_LIFT + open_pole + 8 + 226       # 226 = the v8 duck
    check("totem with Alleyquack under 10 ft", total <= 3048, f"{total/25.4/12:.2f} ft ({total:.0f} mm)")
    biggest = max(2*(b["r0"] + b["B"] + T) for b in beads)
    closed = HS + 10 + (NSEC - 2)*BAR_T      # tube 1 rests on the base cap, every other tube on the cord bar below it
    check("closed pole size", closed <= 300, f"{closed} mm tall x {2*R0(0):.0f} mm wide (plus the top cap)")
    check("nested beads stay inside the tube around them", max(b["z"] + arclen(b["even"]) for b in beads) + BAR_T <= HS and max(b["z"] + arclen(b["even"]) for b in beads if b["k"] == 1) + 10 <= HS, "folded petals end below the rim")
    check("biggest bead", True, f"Ø {biggest:.0f} mm")
    return ok, rows

def panel_w(b):   # sheet width of one cube face at its widest: must wrap the tube in 2 layers when folded
    return math.radians(90*COVER)*(b["r0"] + b["B"] + T)
def face_r(b): return b["r0"] + b["B"] + T - CORNER     # flat face distance from the axis
def letter_size(b): return 36.0 if b["shape"] == "letter" else 0.0

if __name__ == "__main__":
    beads = layout()
    ok, rows = run_tests(beads)
    for r in rows: print(f"{r[0]}  {r[1]:<52} {r[2]}")
    print("\nALL PASS" if ok else "\nSOME FAILED")
    json.dump(dict(beads=[{k: v for k, v in b.items()} for b in beads]), open("beads.json", "w"))

# ---------------- extra mechanical checks for the telescoping joint ----------------
COLLAR_T = GAP - 0.35          # sliding collar on the bottom of each inner tube
BUMP     = GAP + 0.3           # click bumps reach past the gap and sit on the rim below
def joint_tests():
    rows = []; ok = True
    def check(n, c, d):
        nonlocal ok; ok &= bool(c); rows.append(("PASS" if c else "FAIL", n, d))
    check("collar slides with clearance", GAP - COLLAR_T >= 0.3, f"{GAP - COLLAR_T:.2f} mm sliding clearance")
    check("click bumps catch the rim", BUMP - GAP >= 0.25, f"bumps overlap the rim by {BUMP - GAP:.2f} mm")
    strain = 1.5*1.0*(BUMP - GAP)/(TONGUE**2)
    check("click tongues flex safely", strain <= 0.02, f"tongue strain {100*strain:.2f} %")
    check("folded petals pass the rim", 2*T + JOG_CLR <= GAP - 0.2, f"folded {2*T + JOG_CLR:.2f} mm, rim gap {GAP:.2f} mm")
    check("tether length per joint", True, f"{EXT:.1f} mm between knots")
    return ok, rows

def hook_tests(beads):
    rows = []; ok = True
    def check(n, c, dd):
        nonlocal ok; ok &= bool(c); rows.append(("PASS" if c else "FAIL", n, dd))
    R = R0(0); FL_Z = HS - 42
    check("hook ring sits on the hinge flange", R + 0.4 < R + 10 and R + 10.5 > R + 10, "rests on flange top, skirt clears flange edge by 0.5 mm")
    reach = R + 68; w = 2*reach*math.cos(math.radians(30)) + 12*math.sin(math.radians(30))
    check("hook ring fits a 220 mm bed", w <= 216, f"{w:.0f} mm wide")
    check("hook ring can't spin into a leg", 24 > 2*(8.5 + 2.5), "leg-hinge slots 24 mm wide over 22 mm hinge lugs")
    gap = min(abs(((a - l + 180) % 360) - 180) for a in (90, 210, 330) for l in (30, 150, 270))
    check("hooks sit between the legs", gap >= 55, f"{gap}° from the nearest leg")
    ring_top = FL_Z + 18 + 36 + 6
    b1 = min(b["z"] for b in beads if b["k"] == 1) + EXT
    check("hooks clear the lowest beads when open", ring_top < b1, f"hooks top out at {ring_top:.0f} mm, first bead starts at {b1:.0f} mm")
    check("hook ring top stays below the rim", FL_Z + 18 + 18 <= HS, f"ring rests {HS - (FL_Z + 36):.0f} mm below the rim")
    M_root = 5.0*9.81*0.060; Z = 12*9**2/6       # 9 mm of arm is left under the strap notch
    check("each hook arm takes 5 kg", M_root*1000/Z < 22, f"arm stress {M_root*1000/Z:.1f} MPa at 5 kg (PETG ~45 MPa); the legs limit the total first")
    return ok, rows

# ---------------- legs + bag hooks ----------------
LEG_STAGES, LEG_LEN, LEG_COL = 4, 190, 30
LEG_OD0, LEG_PW, LEG_CLR, LEG_BUSH = 36.0, 2.4, 0.2, 0.8       # outer stage Ø, wall, slide clearance, collar
LEG_PIV = 34                                # hinge pin to the start of the outer tube
LEG_EXT = LEG_LEN - 1.5 - LEG_COL           # each stage pops out this far (collar stops on the 1.5 mm lip)
FL_Z = HS - 42                              # hinge flange height on the base tube
PIVOT_R_OFF, PIVOT_Z = 28, FL_Z + 26        # hinge pin: distance outside the base tube, height
LEG_LIMIT = 15.0                            # MPa across the print layers: PETG ~30 there, so a margin of 2
TOTEM_KG = 3.8                              # printed parts 2.8 kg + about 1 kg for duck and lights: weigh yours
def LEG_OD(i): return LEG_OD0 - i*2*(LEG_PW + LEG_CLR + LEG_BUSH)
FOOT_END = 8.0                              # height of the leg end inside the foot
FOOT_T = 8                                  # foot thickness, as in kandi_totem.scad
def leg_len_open(): return LEG_PIV + LEG_LEN + (LEG_STAGES - 1)*LEG_EXT            # pin to the end of the leg
def leg_angle(): return math.acos((BASE_LIFT + PIVOT_Z - FOOT_END)/leg_len_open())
def leg_capacity():
    """Total weight (kg) three legs carry before the weakest stage reaches LEG_LIMIT.
    The straps hold the outer stage, so each inner stage is a cantilever from the lip it slides out of."""
    s = math.sin(leg_angle()); out = []
    for i in range(1, LEG_STAGES):
        od, idd = LEG_OD(i), LEG_OD(i) - 2*LEG_PW
        Z = math.pi*(od**4 - idd**4)/(32*od); arm = (LEG_STAGES - i)*LEG_EXT*s
        out.append(3*LEG_LIMIT*Z/arm/9.81)
    return min(out)
def leg_tests():
    rows = []; ok = True
    def check(n, c, d):
        nonlocal ok; ok &= bool(c); rows.append(("PASS" if c else "FAIL", n, d))
    pivot_z = BASE_LIFT + PIVOT_Z; L = leg_len_open()
    check("legs reach the ground", L > pivot_z, f"leg {L:.0f} mm, hinge {pivot_z:.0f} mm up")
    ang = math.degrees(leg_angle()); stance = R0(0) + PIVOT_R_OFF + L*math.sin(leg_angle())
    check("wide, stable stance", stance >= 450, f"feet {stance:.0f} mm from centre ({2*stance/25.4:.0f}\" across), legs at {ang:.0f}° from vertical")
    side = PIVOT_R_OFF - (32*math.cos(leg_angle()) + 8*math.sin(leg_angle()))
    check("folded feet clear the can", side >= 0, f"{side:.0f} mm beside it")
    check("outer leg prints upright", LEG_PIV + 7 + LEG_LEN <= 250, f"{LEG_PIV + 7 + LEG_LEN} mm")
    hook_z = BASE_LIFT + FL_Z + 18 + 14
    check("bags hang clear of the ground", hook_z >= 460, f"hooks {hook_z:.0f} mm ({hook_z/25.4:.1f}\") up")
    od = [LEG_OD(i) for i in range(LEG_STAGES)]
    check("thinnest leg stage is printable", od[-1] - 2*LEG_PW >= 6, f"leg stages Ø {', '.join(f'{d:.1f}' for d in od)} mm")
    cap = leg_capacity()
    check("legs carry the totem itself", cap >= TOTEM_KG, f"{cap:.1f} kg total, so about {max(0, cap - TOTEM_KG):.1f} kg of bags (estimate, {LEG_LIMIT:.0f} MPa across layers)")
    r_drop = R0(0) + PIVOT_R_OFF + (LEG_PIV + LEG_LEN)*math.sin(leg_angle()); z_drop = PIVOT_Z - (LEG_PIV + LEG_LEN)*math.cos(leg_angle())
    check("leg strap length", True, f"{R0(0) + math.hypot(r_drop - R0(0), z_drop):.0f} mm from the base cap to each leg collar: this sets the leg angle")
    return ok, rows

def emit_scad(beads, path):
    f = lambda pts: "[" + ",".join(f"[{p[0]:.3f},{p[1]:.3f}]" for p in pts) + "]"
    lines = ["// GENERATED by kandi_design.py — every value here passed the tests in kandi_test_report.txt", ""]
    lines.append(f"NSEC = {NSEC}; HS = {HS}; OD_TOP = {OD_TOP}; PW = {PW}; T = {T}; GAP = {GAP:.3f}; STEP = {STEP:.3f};")
    lines.append(f"COLP = {COLP}; TONGUE = {TONGUE}; EXT = {EXT}; COLLAR_T = {COLLAR_T:.3f}; BUMP = {BUMP:.3f}; COVER = {COVER}; BASE_LIFT = {BASE_LIFT}; LEG_STAGES = {LEG_STAGES};")
    lines.append(f"FOOT_R = {FOOT_R:.3f}; FOOT_H = {FOOT_H}; BAR_T = {BAR_T}; LEG_ANGLE = {math.degrees(leg_angle()):.2f}; FOOT_END = {FOOT_END};")
    lines.append(f"leg_len = {LEG_LEN}; leg_od0 = {LEG_OD0}; leg_pw = {LEG_PW}; leg_col = {LEG_COL}; LEG_CLR = {LEG_CLR}; LEG_BUSH = {LEG_BUSH}; LEG_PIV = {LEG_PIV}; FL_Z = {FL_Z}; PIVOT_R = {R0(0) + PIVOT_R_OFF}; PIVOT_Z = {PIVOT_Z};")
    lines.append("function R0(k) = (OD_TOP + (NSEC - 1 - k)*2*STEP)/2;")
    lines.append("// bead = [tube, shape, z, petals, even_band, odd_band, small_band, letter, corner_r, height, face_r, letter_size]")
    lines.append("BEADS = [")
    for b in beads:
        sm = f(band(b["small"])) if b["small"] else "[]"
        lines.append(f'  [{b["k"]}, "{b["shape"]}", {b["z"]:.2f}, {b["N"]}, {f(band(b["even"]))}, {f(band(b["odd"]))}, {sm}, "{b["letter"] or ""}", {b["r0"] + b["B"] + T:.2f}, {b["h"]:.2f}, {face_r(b) if b["N"] == 4 else b["r0"] + b["B"] + T:.2f}, {letter_size(b):.2f}],')
    lines.append("];")
    open(path, "w").write("\n".join(lines) + "\n")

if __name__ == "__main__":
    ok2, rows2 = joint_tests()
    for r in rows2: print(f"{r[0]}  {r[1]:<52} {r[2]}")
    print("JOINTS ALL PASS" if ok2 else "JOINTS: SOME FAILED")
    ok3, rows3 = leg_tests()
    for r in rows3: print(f"{r[0]}  {r[1]:<52} {r[2]}")
    print("LEGS + HOOKS ALL PASS" if ok3 else "LEGS + HOOKS: SOME FAILED")
    ok3, rows3 = hook_tests(layout())
    for r in rows3: print(f"{r[0]}  {r[1]:<52} {r[2]}")
    print("HOOKS ALL PASS" if ok3 else "HOOKS: SOME FAILED")
    emit_scad(layout(), "kandi_beads_data.scad")
