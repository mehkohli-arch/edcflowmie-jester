// ============================================================
//  ALLEYQUACK v7 — duck shape built from collapsing rings
//  OpenSCAD 2021.01+  (2024+: Preferences > Advanced > Geometry
//  backend = Manifold — much faster with the mesh holes)
//
//  Body: 10 thin egg-shaped rings (round belly, rounded chest). Each ring's back stays far back while its
//  front pulls in toward the head, so her back sweeps up into a pointed
//  rear and the tail grows straight out of that line.
//  Head: 5 thin round rings with bulged sides and a sphere-shaped crown dome.
//  Bill: wide rubber-duck bill — flat on top, thick at the base, thin
//  rounded front, with a mouth line.
//
//  COLLAPSE: body rings nest into her middle ring, head rings nest into
//  the head's middle ring, head lands on her back -> one flat stack.
//    At 16" long: popped ~14.5" tall, squashed ~5.4".
//
//  AT THE FESTIVAL: twist her (squashed) onto the pole, pull her head
//  straight up -> every ring clicks out. Push down to squash. Twist off.
//
//  PRINTS — 8 prints, ONE-TIME snap-together at home:
//    body_top     middle-ring top half + 5 upper body rings + her back
//                 (deck), printed NESTED (already squashed), deck down
//    body_bottom  middle-ring bottom half + 4 belly rings + floor/pole
//                 socket, printed nested, floor down
//    head_top     head middle-ring top half + 2 crown rings + dome + eyes,
//                 printed nested, right way up, TREE supports (plate only)
//    head_bottom  head middle-ring bottom half + 2 neck rings + snap plug
//    bill_top +   the bill is two halves (upper + lower beak) that print
//    bill_bottom  mouth-side down; each has a tab trapped between the head halves
//    tail         prints flat on its base; 2 little barbed pins (tail_pins)
//                 click it onto her back
//  Snap: body_top onto body_bottom; beak halves into the head slots; head_top
//  onto head_bottom (traps the bill); neck plug into the hole in her back;
//  tail pegs into the back. Done forever.
//  No supports except tree supports under the crown dome. Translucent PETG, bill orange, 0.2 mm layers,
//  3 walls, 15% infill. If rings stick, raise "slide" to 0.35.
// ============================================================

include <totem_params.scad>

/* [Part to render] */
part = "preview_up"; // [preview_up, preview_down, body_top, body_bottom, head_top, head_bottom, bill_top, bill_bottom, tail, tail_pins]

/* [Size] */
duck_length_in = 16;   // tail tip to bill tip, inches. 16" needs a 300 mm+ bed for the body rings

/* [Mesh] */
mesh_on   = true;
open_frac = 0.40;
n_holes   = 200;

/* [Fit] */
wall    = 1.8;
slide   = 0.25;
bushing = 0.8;
lip     = 0.8;
clear   = 0.3;
tab_w   = 8;

G     = duck_length_in*25.4/266;   // everything scales from a 266 mm master
S     = 0.95*G;
sides = 48;
cf    = cos(180/sides);
H     = 16*G;   COL = 3*G;   TZ = 7*G;   LZ = 5*G;   V0M = 6*G;   // ring height scales with her
EXT   = H - 2 - COL;
STEP  = wall + slide + bushing;
TMAX  = H - TZ - LZ;  WT = H - V0M - LZ;

// ---------- her shape: [centre x, front x, rear x, half-width] at height z ----------
// Rubber-duck profile: round belly that tucks in underneath, widest just
// below the middle, chest that rounds back toward the neck, back that
// stays long behind so it sweeps into the tail.
K = S/0.95;
UP_X1 = [[60, 109.25], [84, 107], [102, 101], [120, 93], [138, 82]];    // chest
UP_X0 = [[60, -109.25], [84, -106], [102, -104], [120, -101], [138, -96]]; // back
UP_B  = [[60, 77.9], [84, 75], [102, 70], [120, 62], [138, 50]];        // sides
UP_XC = [[60, 0], [84, 4], [102, 8], [120, 12], [138, 16]];
LO_X  = [[0, 80], [18, 94], [36, 104], [60, 109.25]];                  // belly
LO_B  = [[0, 52], [18, 64], [36, 74], [60, 77.9]];
function body_sec(z) = let(u = z/G) u <= 60
    ? [0, lookup(u, LO_X)*K, -lookup(u, LO_X)*K, lookup(u, LO_B)*K]
    : [lookup(u, UP_XC)*K, lookup(u, UP_X1)*K, lookup(u, UP_X0)*K, lookup(u, UP_B)*K];
N_UP = 5; N_LO = 4; N_HU = 2; N_HL = 2;
BODY_Z = H + N_LO*(H - 2 - COL);
HEAD_Z = BODY_Z + H + N_UP*(H - 2 - COL) + H + N_HL*(H - 2 - COL);
// big round rubber-duck head (~80% of her body width) that pinches in to a neck
function head_sec(z) = let(dz = z - HEAD_Z, c = (dz > 0 ? 64 : 50)*G, f = sqrt(max(0, 1 - pow(dz/c, 2))))
    [30*S, 30*S + 71*S*f, 30*S - 71*S*f, 64.4*S*f];
function sec(id, z) = id == 0 ? body_sec(z) : head_sec(z);
BODY_MID = [0, 115*S, -115*S, 82*S];
HEAD_MID = [30*S, 101*S, -41*S, 64.4*S];

// ---------- ring sizes: follow the shape, always nest ----------
function cl(v, lo, hi) = min(hi, max(lo, v));
function rings(id, zmid, sg, n, mid, k = 0, prev = [0, 0, 0, 0]) = k > n ? [] :
    let(inn = k == 0 ? mid : [prev[0], prev[1] - STEP, prev[2] + STEP, prev[3] - STEP],
        z = zmid + sg*(H + EXT*k), d = sec(id, z), tm = k == 0 ? WT : TMAX,
        x1 = cl(d[1], inn[1] - tm, inn[1]), x0 = cl(d[2], inn[2], inn[2] + tm), b = cl(d[3], inn[3] - tm, inn[3]),
        xc = cl(cl(d[0], inn[0] - 3, inn[0] + 3), x0 + 0.35*(x1 - x0), x1 - 0.35*(x1 - x0)))
    concat([[inn, [xc, x1, x0, b]]], rings(id, zmid, sg, n, mid, k + 1, [xc, x1, x0, b]));

BU = rings(0, BODY_Z,  1, N_UP, BODY_MID);
BL = rings(0, BODY_Z, -1, N_LO, BODY_MID);
HU = rings(1, HEAD_Z,  1, N_HU, HEAD_MID);   // crown rings + a round dome
HL = rings(1, HEAD_Z, -1, N_HL, HEAD_MID);
NECK = HL[len(HL) - 1][1];
DECK = BU[len(BU) - 1][1];

// ---------- egg polygons ----------
function egg(e) = [for (k = [0:sides-1]) let(t = 180/sides + 360*k/sides, c = cos(t))
    [c >= 0 ? e[0] + (e[1] - e[0])*c : e[0] + (e[0] - e[2])*c, e[3]*sin(t)]];
function eggs(e, f) = [e[0], e[0] + (e[1] - e[0])*f, e[0] - (e[0] - e[2])*f, e[3]*f];   // scaled about its centre
module E2(e, d = 0) offset(delta = -d) polygon(egg(e));
module IN2(R, k, d = 0) { if (k == 0) E2(R[0][0], d); else offset(delta = -(STEP + d)) polygon(egg(R[k-1][1])); }
module OUT2(R, k, d = 0) E2(R[k][1], d);
module sl2(z) translate([0, 0, z]) linear_extrude(0.01) children();
module zone(zlo, zhi) translate([-2000, -2000, zlo]) cube([4000, 4000, zhi - zlo]);
function efacets(e, inset = 0) = [[0, (e[1] - e[0])*cf - inset], [180, (e[0] - e[2])*cf - inset], [90, e[3]*cf - inset], [270, e[3]*cf - inset]];

module cones(c, N) {
    L = 250*S; al = atan(sqrt(open_frac * 4 * PI / N / 2.598));
    translate(c) for (i = [0:N-1]) let(z = 1 - 2*(i + 0.5)/N, phi = i*137.50776)
        rotate([0, 0, phi]) rotate([0, acos(z), 0]) cylinder(h = L, r1 = 0, r2 = L*tan(al), $fn = 6);
}

// curved (bulged) middle of a ring's taper, never steeper than 45°
function bulge(i, o, th) = let(T = abs(i - o), a = min(th, max(0.3*T, T - th))) i + (o > i ? a : -a);
function mid_e(R, k) = let(i = R[k][0], o = R[k][1], v0 = k == 0 ? V0M : TZ, th = (H - LZ - v0)/2)
    [(i[0] + o[0])/2, bulge(i[1], o[1], th), bulge(i[2], o[2], th), bulge(i[3], o[3], th)];

// ---------- one ring (local z: 0 = inner end, H = outer end, outward = +z) ----------
module ring_shell(R, k, g = 0) {   // g > 0 shrinks (cavity), g < 0 grows
    v0 = k == 0 ? V0M : TZ;  tm = (v0 + H - LZ)/2;
    translate([0, 0, -0.01]) linear_extrude(v0 + 0.02) IN2(R, k, g);
    hull() { sl2(v0) IN2(R, k, g); sl2(tm) E2(mid_e(R, k), g); sl2(H - LZ) OUT2(R, k, g); }
    translate([0, 0, H - LZ]) linear_extrude(LZ + 0.01) OUT2(R, k, g);
}
module ring(R, k, child = true) {
    v0 = k == 0 ? V0M : TZ;
    difference() {
        union() {
            ring_shell(R, k);
            if (k > 0) {
                linear_extrude(COL) difference() { IN2(R, k, -bushing); IN2(R, k, wall - 0.01); }
                for (q = efacets(R[k-1][1], STEP)) translate([R[k-1][1][0], 0, 0]) rotate([0, 0, q[0]]) translate([q[1], 0, 0])
                    rotate([90, 0, 0]) linear_extrude(tab_w - 1.5, center = true)
                        polygon([[0, COL + 2.3], [bushing, COL + 2.8], [bushing, COL + 3.3], [0, COL + 3.9]]);
            }
            if (child) difference() {
                translate([0, 0, H - 2.5]) linear_extrude(2.5) difference() { OUT2(R, k, wall - 0.4); OUT2(R, k, wall + lip); }
                hull() { sl2(H - 2.51) OUT2(R, k, wall - 0.4); sl2(H - 1.5) OUT2(R, k, wall + lip); sl2(H + 1) OUT2(R, k, wall + lip); }
            }
        }
        translate([0, 0, -1]) linear_extrude(1.02) IN2(R, k, wall);
        ring_shell(R, k, wall);
        translate([0, 0, H]) linear_extrude(1) OUT2(R, k, wall);
        if (k > 0) for (q = efacets(R[k-1][1], STEP)) translate([R[k-1][1][0], 0, 0]) rotate([0, 0, q[0]]) translate([q[1], 0, 0]) {
            for (s = [-1, 1]) translate([-wall - 1, s*(tab_w/2 + 0.5) - 0.5, -1]) cube([wall + bushing + 2, 1.0, TZ + 1.4]);
            translate([-wall - 1, -tab_w/2, -1]) cube([wall - 1.0 + 1, tab_w, TZ + 1]);
        }
        if (mesh_on) intersection() { cones([R[k][1][0], 0, H/2], n_holes); zone(v0 + 0.5, H - LZ - 0.5); }
    }
}

// one-time snap where two middle-ring halves meet (lip on the lower half)
module mid_lip(e, gap_front = 0) {
    difference() {
        linear_extrude(5) difference() { E2(e, wall + clear); E2(e, wall + clear + 1.6); }
        for (q = efacets(e), s = [-1, 1]) translate([e[0], 0, 0]) rotate([0, 0, q[0]])
            translate([q[1] - wall - clear - 2.6, s*(tab_w/2 + 0.5) - 0.5, 0.8]) cube([3.6, 1.0, 5]);
        if (gap_front > 0) translate([e[1] - 20, -gap_front/2, -1]) cube([30, gap_front, 10]);
    }
    for (q = efacets(e)) translate([e[0], 0, 0]) rotate([0, 0, q[0]]) translate([q[1] - wall - clear, 0, 5])
        rotate([90, 0, 0]) linear_extrude(tab_w, center = true) polygon([[0, -3.2], [0.8, -2.2], [0.8, -1.4], [0, -0.4]]);
}
module mid_windows(e) for (q = efacets(e)) translate([e[0], 0, 0]) rotate([0, 0, q[0]])
    translate([q[1] - wall - 1, -(tab_w/2 + 0.5), 1.6]) cube([wall + 2, tab_w + 1, 3.6]);

// ============================================================
//  BODY
// ============================================================
sock_d = bay_d + 0.6;  boss_od = sock_d + 14;
module socket_cut() {
    translate([0, 0, -1]) cylinder(d = sock_d, h = bay_h + 1);
    for (a = [0, 180]) rotate([0, 0, a]) {
        translate([0, -(lug_w + 1)/2, -1]) cube([sock_d/2 + lug_depth + 0.5, lug_w + 1, lug_z + lug_h + 1.5]);
        translate([0, 0, lug_z - 0.5]) rotate_extrude(angle = bay_turn + 8, $fn = 96) square([sock_d/2 + lug_depth + 0.5, lug_h + 1]);
    }
    rotate([0, 0, 90]) translate([sock_d/2 - 2, -3, -1]) cube([5, 6, bay_h + 6]);   // LED wire
    cylinder(d = 8, h = bay_h + 6);
}
module floor_cap() {
    nb = len(BL) - 1;
    difference() {
        union() {
            translate([0, 0, H - 2.5]) linear_extrude(2.5) OUT2(BL, nb, 0.3);
            translate([0, 0, H]) mirror([0, 0, 1]) {
                cylinder(d = boss_od, h = bay_h + 3);
                intersection() {
                    for (a = [45, 135, 225, 315]) rotate([0, 0, a]) translate([0, -1.5, 0]) cube([200, 3, 8]);
                    linear_extrude(8) OUT2(BL, nb, 0.5);
                }
            }
        }
        translate([0, 0, H]) mirror([0, 0, 1]) {
            socket_cut();
            if (mesh_on) intersection() {
                for (x = [-120:13:120], y = [-90:11:90]) translate([x + ((round(y/11) % 2) ? 6.5 : 0), y, -1]) cylinder(d = 8, h = 5, $fn = 6);
                difference() { translate([0, 0, -2]) linear_extrude(8) OUT2(BL, nb, wall + 5); cylinder(r = boss_od/2 + 5, h = 20, center = true);
                    for (a = [45, 135, 225, 315]) rotate([0, 0, a]) translate([0, -4, -5]) cube([200, 8, 20]); }
            }
        }
    }
}
// tail sits on the pointed back of the deck
tail_x0 = DECK[2];                 // rear point of her back
peg_x   = [tail_x0 + 18*S, tail_x0 + 34*S];
module deck_cap() {
    nu = len(BU) - 1;
    difference() {
        translate([0, 0, H - 2.4]) linear_extrude(2.4) OUT2(BU, nu, 0.3);
        translate([0, 0, H - 4]) linear_extrude(6) E2(NECK, -clear);
        for (x = peg_x) translate([x, 0, H - 4]) cylinder(d = 6.4, h = 6, $fn = 24);
        if (mesh_on) intersection() {
            for (x = [-120:12:120], y = [-90:10.4:90]) translate([x + ((round(y/10.4) % 2) ? 6 : 0), y, H - 4]) cylinder(d = 7, h = 6, $fn = 6);
            difference() { translate([0,0,H - 5]) linear_extrude(8) OUT2(BU, nu, wall + 4); translate([0,0,H - 5]) linear_extrude(8) E2(NECK, -5);
                translate([tail_x0 - 10, -30, H - 6]) cube([60*S, 60, 10]); }
        }
    }
}
// separate tail: base follows the deck's pointed rear, sweeps up and back
module tail() {   // printed flat on its base (z = 0 = top of her back); 2 holes for the pins
    th = 34*S;
    difference() {
        hull() {
            linear_extrude(0.01) intersection() { E2(DECK, 0.6); translate([tail_x0 - 5, -60]) square([52*S, 120]); }
            translate([0, 0, th*0.55]) linear_extrude(0.01) intersection() { E2(DECK, 0.6); translate([tail_x0 - 5, -60]) square([21*S, 120]); }
            translate([tail_x0 - 14*S, -3*S, th]) cube([6*S, 6*S, 0.01]);
        }
        for (x = peg_x) translate([x, 0, -1]) cylinder(d = 6.3, h = 9, $fn = 24);
    }
}
module tail_pins() {   // 2 barbed split pins: one end clicks into her back, the other into the tail
    for (i = [0, 1]) translate([i*12, 0, 0]) difference() {
        union() {
            cylinder(d = 6, h = 14, $fn = 24);
            cylinder(d1 = 7.2, d2 = 6, h = 1.6, $fn = 24);
            translate([0, 0, 12.4]) cylinder(d1 = 6, d2 = 7.2, h = 1.6, $fn = 24);
        }
        translate([-0.6, -5, -1]) cube([1.2, 10, 5]);
        translate([-0.6, -5, 10]) cube([1.2, 10, 5]);
    }
}
module body_top() {   // generic: outer ends at +H
    difference() { ring(BU, 0); mid_windows(BODY_MID); }
    for (k = [1:len(BU) - 1]) ring(BU, k, child = k < len(BU) - 1);
    deck_cap();
}
module body_bottom_assembled() {   // mid at z 0
    mirror([0, 0, 1]) {
        ring(BL, 0);
        for (k = [1:len(BL) - 1]) ring(BL, k, child = k < len(BL) - 1);
        floor_cap();
    }
    mid_lip(BODY_MID);
}

// ============================================================
//  HEAD
// ============================================================
// crown dome: follows a sphere, so the head is round on top (not pointy).
// The last few mm are steeper than 45° — print head_top with TREE supports
// "touching build plate only"; they grow up inside the crown ring and snap out the bottom.
dome_z = [0, 4, 8, 12, 16, 19, 22, 24, 25.5];
dome_f = [1, 0.938, 0.864, 0.775, 0.667, 0.565, 0.432, 0.308, 0.155];
module crown_dome() {
    e = HU[len(HU) - 1][1];
    translate([0, 0, H]) difference() {
        hull() for (i = [0:len(dome_z) - 1]) sl2(dome_z[i]*G) E2(eggs(e, dome_f[i]));
        hull() for (i = [0:len(dome_z) - 2]) sl2(dome_z[i]*G - (i == 0 ? 1 : 0)) E2(eggs(e, dome_f[i]), wall);
        translate([0, 0, -1.01]) linear_extrude(1.02) E2(e, wall);
        if (mesh_on) intersection() { cones([e[0], 0, -10], 160); zone(2, dome_z[4]*G); }
    }
}
eye_x = HEAD_MID[0] + 35*S; eye_z = 8*G;
module eyes() {
    for (s = [-1, 1]) intersection() {
        translate([eye_x, 0, eye_z]) rotate([90, 0, 0]) cylinder(r = 9*G, h = 600, center = true);
        difference() { ring_shell(HU, 0, -1.2); ring_shell(HU, 0); }
        translate([-500, s > 0 ? 0 : -1000, -500]) cube(1000);
    }
    for (s = [-1, 1]) intersection() {
        translate([eye_x + 1.5*G, 0, eye_z + 1*G]) rotate([90, 0, 0]) cylinder(r = 4.2*G, h = 600, center = true);
        difference() { ring_shell(HU, 0, -2.4); ring_shell(HU, 0); }
        translate([-500, s > 0 ? 0 : -1000, -500]) cube(1000);
    }
}
module neck_plug() {
    nl = len(HL) - 1;
    difference() {
        union() {
            translate([0, 0, H - 0.01]) linear_extrude(8) difference() { OUT2(HL, nl); OUT2(HL, nl, wall); }
            for (q = efacets(NECK)) translate([NECK[0], 0, H]) rotate([0, 0, q[0]]) translate([q[1], 0, 0])
                rotate([90, 0, 0]) linear_extrude(tab_w - 1.5, center = true) polygon([[0, 2.6], [0.8, 3.6], [0.8, 4.4], [0, 6.4]]);
        }
        for (q = efacets(NECK)) translate([NECK[0], 0, H]) rotate([0, 0, q[0]]) translate([q[1], 0, 0]) {
            for (s = [-1, 1]) translate([-wall - 1, s*(tab_w/2 + 0.5) - 0.5, 0.5]) cube([wall + 2, 1.0, 9]);
            translate([-wall - 1, -tab_w/2, 0.5]) cube([wall - 1.0 + 1, tab_w, 9]);
        }
    }
}
// bill: top flush with the head's middle line, hangs below it
SB = S*1.1;   // bill scales with the bigger head
bill_t = 15*SB; tongue_w = 40*S; T_w = 54*S; T_t = 1.5; tongue_t = 3;
x_front_h = HEAD_MID[1]*cf + HEAD_MID[0]*(1 - cf);
module bill_slot() translate([x_front_h - 6, -(tongue_w/2 + 0.3), -tongue_t - 0.2]) cube([12, tongue_w + 0.6, 2*tongue_t + 0.4]);
module head_top() {
    difference() { union() { ring(HU, 0); eyes(); } mid_windows(HEAD_MID); bill_slot();
        translate([eye_x, 0, eye_z]) rotate([90, 0, 0]) cylinder(r = 10*G, h = 600, center = true); }   // eyes stay solid
    for (k = [1:len(HU) - 1]) ring(HU, k, child = k < len(HU) - 1);
    crown_dome();
}
module head_bottom_assembled() {   // head mid at z 0
    difference() {
        union() {
            mirror([0, 0, 1]) { for (k = [0:len(HL) - 1]) ring(HL, k, child = k < len(HL) - 1); neck_plug(); }
            mid_lip(HEAD_MID, gap_front = T_w + 2);
        }
        bill_slot();
    }
}
// ---- rubber-duck beak: short, chunky and round — about as wide as it is
// long, with a big rounded "bumper" front, a thick puffy upper bill that
// sits proud of the lower one, and a little upward smile at the tip.
// Built as a loft of rounded cross-sections; halves meet at the mouth line.
BILL_L = 34*SB;                                   // how far it sticks out of the face
function bill_w(x, L) = let(wb = 30*SB, wf = 32*SB, xr = 0.42*L)
    x <= 0 ? wb : x <= xr ? wb + (wf - wb)*x/xr : wf*sqrt(max(0.004, 1 - pow((x - xr)/(L - xr), 2)));
BT_UP = [[-1, 16], [0, 16], [0.55, 12.5], [0.8, 13], [1, 9]];    // upper bill: puffy, slight smile
BT_LO = [[-1, 10], [0, 10], [0.7, 6.5], [1, 4]];                 // lower bill: smaller, tucked under
BILL_X = [0, 0.15, 0.3, 0.42, 0.55, 0.68, 0.8, 0.9, 0.96, 0.99];
module bill_sec(x, w, t) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.01)
    polygon(concat([for (i = [0:20]) let(y = w - 2*w*i/20, u = abs(y)/w) [y, t*pow(max(0, 1 - pow(u, 2.2)), 1/2.2)]], [[-w, 0], [w, 0]]));
module beak_half(T, Lf, wf) {
    L = BILL_L*Lf;
    xs = concat([-6], [for (f = BILL_X) f*L]);
    for (i = [0:len(xs) - 2]) hull() {
        bill_sec(xs[i],     bill_w(xs[i], L)*wf,     lookup(xs[i]/L, T)*SB);
        bill_sec(xs[i + 1], bill_w(xs[i + 1], L)*wf, lookup(xs[i + 1]/L, T)*SB);
    }
}
module bill_anchor() {   // tongue + T that get trapped between the head halves
    tl = wall + 0.3;
    translate([-tl - 0.01, -tongue_w/2, 0]) cube([tl + 2, tongue_w, tongue_t]);
    translate([-tl - T_t, -T_w/2, 0]) cube([T_t, T_w, tongue_t]);
}
// both halves print mouth-side down, no supports
module bill_top()    { beak_half(BT_UP, 1.0, 1.0);   bill_anchor(); }
module bill_bottom() { beak_half(BT_LO, 0.85, 0.86); bill_anchor(); }

// ============================================================
//  assembled preview (her bottom at z = 0)
// ============================================================
module assembled(f = 1) {
    zm = H + EXT*(len(BL) - 1)*f;
    deck = zm + H + EXT*(len(BU) - 1)*f;
    hm = deck + H + EXT*(len(HL) - 1)*f;
    translate([0, 0, zm]) {
        color("gold", 0.9) difference() { ring(BU, 0); mid_windows(BODY_MID); }
        for (k = [1:len(BU) - 1]) color("gold", 0.9) translate([0, 0, EXT*k*f]) ring(BU, k, child = k < len(BU) - 1);
        color("gold", 0.9) translate([0, 0, EXT*(len(BU) - 1)*f]) deck_cap();
        color("gold", 0.9) mirror([0, 0, 1]) ring(BL, 0);
        for (k = [1:len(BL) - 1]) color("gold", 0.9) mirror([0, 0, 1]) translate([0, 0, EXT*k*f]) ring(BL, k, child = k < len(BL) - 1);
        color("ivory") mirror([0, 0, 1]) translate([0, 0, EXT*(len(BL) - 1)*f]) floor_cap();
        color("gold", 0.9) mid_lip(BODY_MID);
    }
    color("gold", 0.9) translate([0, 0, deck]) tail();
    translate([0, 0, hm]) {
        color("yellow", 0.9) difference() { union() { ring(HU, 0); eyes(); } mid_windows(HEAD_MID); bill_slot(); }
        for (k = [1:len(HU) - 1]) color("yellow", 0.9) translate([0, 0, EXT*k*f]) ring(HU, k, child = k < len(HU) - 1);
        color("yellow", 0.9) translate([0, 0, EXT*(len(HU) - 1)*f]) crown_dome();
        color("yellow", 0.9) difference() { union() { mirror([0, 0, 1]) ring(HL, 0); mid_lip(HEAD_MID, gap_front = T_w + 2); } bill_slot(); }
        for (k = [1:len(HL) - 1]) color("yellow", 0.9) mirror([0, 0, 1]) translate([0, 0, EXT*k*f]) ring(HL, k, child = k < len(HL) - 1);
        color("yellow", 0.9) mirror([0, 0, 1]) translate([0, 0, EXT*(len(HL) - 1)*f]) neck_plug();
        color("darkorange") translate([x_front_h, 0, 0]) { bill_top(); mirror([0, 0, 1]) bill_bottom(); }
    }
}

if      (part == "preview_up")   assembled(1);
else if (part == "preview_down") assembled(0);
else if (part == "body_top")     rotate([0, 0, 45]) translate([0, 0, H]) mirror([0, 0, 1]) body_top();
else if (part == "body_bottom")  rotate([0, 0, 45]) translate([0, 0, H]) body_bottom_assembled();
else if (part == "head_top")     translate([-HEAD_MID[0], 0, 0]) head_top();
else if (part == "head_bottom")  translate([-HEAD_MID[0], 0, H + 8]) head_bottom_assembled();
else if (part == "bill_top")     bill_top();
else if (part == "bill_bottom")  bill_bottom();
else if (part == "tail")         tail();
else if (part == "tail_pins")    tail_pins();

echo(str("Alleyquack: ", round(HEAD_Z + H + N_HU*EXT + 25.5*G), " mm popped, ", round(4*H + 25.5*G), " mm squashed, body rings ", round(2*BODY_MID[1]), " x ", round(2*BODY_MID[3]), " mm (print bed must fit this, diagonally is OK)"));
