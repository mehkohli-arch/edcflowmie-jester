// ============================================================
//  KANDI TOTEM — MECHANISM TEST PIECES (one colour, quick print)
//  Purpose: prove the collapse/click/telescope mechanisms on the
//  real dimensions before printing the whole totem.
//  Uses the REAL radii of the top three pole tubes (k = 8, 9, 10)
//  and the REAL leg stage diameters, but shortened lengths.
//  Print the whole layout (part = "all") in one colour, or print
//  each piece via the selector.
//  Not OpenSCAD-rendered here: render/preview each part before printing.
// ============================================================

part = "all";  // [all, tubes, legs, ground]

// ---- real geometry (copied from kandi_beads_data.scad / kandi_totem.scad) ----
NSEC = 11; OD_TOP = 38.0; PW = 1.6; STEP = 3.150;
COLP = 34; TONGUE = 15; COLLAR_T = 1.200; BUMP = 1.850;
function R0(k) = (OD_TOP + (NSEC - 1 - k)*2*STEP)/2;

leg_od0 = 28; leg_pw = 1.8; leg_col = 30; pin_d = 5.2; LEG_STAGES = 4;
LSTEP = leg_pw + 0.2 + 0.8;
function LEG_OD(i) = leg_od0 - i*2*LSTEP;
STAKE_D = 10; STAKE_HEAD = 34; FOOT_D = 64; FOOT_T = 8; FOOT_RIDGE = 1.2;

// ---- test-only lengths (shortened so the test prints quickly) ----
TH      = 60;    // pole test tube height (must exceed COLP + TONGUE + 6.6 = 55.6)
TL      = 55;    // leg test stage length (must clear the collar features at z ~ 47)
TSTAKE  = 40;    // test stake length

$fn = 64;

// ============================================================
//  POLE TUBE (copy of tube_shell, with test height TH)
// ============================================================
module tube_shell(k) {
    r = R0(k);  ri = r - PW;
    difference() {
        union() {
            cylinder(r = r, h = TH);
            if (k > 0) {
                // sliding collar on the bottom (chamfered both ends)
                rotate_extrude() polygon([[ri, 0], [r + COLLAR_T - 0.5, 0], [r + COLLAR_T, 0.5], [r + COLLAR_T, COLP - 0.5], [r, COLP], [ri, COLP]]);
                // click bumps on 4 tongues
                for (a = [0, 90, 180, 270]) rotate([0, 0, a - 6]) rotate_extrude(angle = 12)
                    polygon([[r - 0.01, COLP + 1.7], [r + BUMP, COLP + 2.3], [r + BUMP, COLP + 3.3], [r - 0.01, COLP + 6.0]]);
            }
        }
        translate([0, 0, -1]) cylinder(r = ri, h = TH + 2);
        translate([0, 0, TH - 1.2]) cylinder(r1 = ri, r2 = ri + 1.0, h = 1.21);   // lead-in
        if (k > 0) for (a = [0, 90, 180, 270]) rotate([0, 0, a]) {                // tongues
            for (s = [-1, 1]) rotate([0, 0, s*8]) translate([ri - 1, -0.6, COLP - 6]) cube([PW + BUMP + 2, 1.2, TONGUE + 6.6]);
            rotate([0, 0, -8]) rotate_extrude(angle = 16) translate([ri - 1, COLP + TONGUE - 0.6]) square([PW + BUMP + 2, 1.2]);
        }
    }
    // tether bar
    difference() {
        translate([-(ri - 0.2), -1.5, 4]) cube([2*(ri - 0.2), 3, 3]);
        translate([0, 0, 3]) cylinder(d = 4, h = 5, $fn = 24);
    }
}

// ============================================================
//  LEG STAGES (copy of leg_tube, test lengths)
// ============================================================
module leg_tube(od, len, collar, lip, next_od) {
    R = od/2; ri = R - leg_pw;
    difference() {
        union() {
            cylinder(r = R, h = len);
            if (collar) {
                cylinder(r = R + 0.8, h = leg_col);
                for (a = [0, 120, 240]) rotate([0, 0, a - 10]) rotate_extrude(angle = 20)
                    polygon([[R - 0.01, leg_col + 3.0], [R + 0.8, leg_col + 3.6], [R + 0.8, leg_col + 4.3], [R - 0.01, leg_col + 6.9]]);
            }
            if (lip) translate([0, 0, len - 1.5]) difference() { cylinder(r = R, h = 1.5); translate([0, 0, -1]) cylinder(r = next_od/2 + 0.2, h = 3); }
        }
        translate([0, 0, -1]) cylinder(r = ri, h = len + (lip ? 0.5 : 2));
        if (lip) translate([0, 0, len - 2]) cylinder(r = next_od/2 + 0.2, h = 3);
        if (collar) for (a = [0, 120, 240]) rotate([0, 0, a]) {
            for (s = [-1, 1]) rotate([0, 0, s*14]) translate([ri - 1, -0.6, leg_col - 8]) cube([leg_pw + 2, 1.2, 24.6]);
            rotate([0, 0, -14]) rotate_extrude(angle = 28) translate([ri - 1, leg_col + 15.4]) square([leg_pw + 2, 1.2]);
        }
    }
}

module leg_outer_t() {
    od = LEG_OD(0);
    leg_tube(od, TL, false, true, LEG_OD(1));
    difference() {
        hull() { translate([-od/2, -5.6, -0.01]) cube([od, 11.2, 0.02]); translate([-6, -5.6, -22]) cube([12, 11.2, 0.02]); }
        translate([0, 0, -11]) rotate([90, 0, 0]) cylinder(d = pin_d, h = 20, center = true, $fn = 24);
    }
}
module leg_mid_t(i = 1) leg_tube(LEG_OD(i), TL, true, true, LEG_OD(i + 1));
module leg_inner_t() {
    n = LEG_STAGES - 1;
    leg_tube(LEG_OD(n), TL, true, false, 0);
    translate([0, 0, TL - 0.01]) cylinder(d1 = LEG_OD(n), d2 = 40, h = 8);
}
module leg_pin_t() { cylinder(d = pin_d - 0.3, h = 30, $fn = 24); cylinder(d = 9, h = 2.5, $fn = 24); translate([0, 0, 27]) cylinder(d1 = pin_d - 0.3, d2 = pin_d + 0.8, h = 1.5, $fn = 24); }

// ============================================================
//  GROUND PARTS (copies, test stake length)
// ============================================================
module leg_foot_t() {
    od = LEG_OD(LEG_STAGES - 1);
    difference() {
        union() {
            cylinder(d = FOOT_D, h = FOOT_T);
            for (i = [0:7]) rotate([0, 0, i*45]) translate([FOOT_D/2 - 5, -2.5, -FOOT_RIDGE]) cube([8, 5, FOOT_RIDGE]);
            translate([FOOT_D/2 - 14, -9, 0]) cube([20, 18, FOOT_T]);
            cylinder(d = od + 10, h = 16);
        }
        translate([0, 0, 1.5]) cylinder(d = od + 0.4, h = 20);
        translate([FOOT_D/2 - 4, 0, -1]) cylinder(d = STAKE_D + 0.6, h = FOOT_T + 2, $fn = 32);
    }
}
module tent_stake_t() {
    cylinder(d = STAKE_HEAD, h = 5, $fn = 64);
    cylinder(d = STAKE_D, h = TSTAKE - 15, $fn = 32);
    translate([0, 0, TSTAKE - 15]) cylinder(d1 = STAKE_D, d2 = 2, h = 15, $fn = 32);
}

// ============================================================
//  LAYOUT (all pieces on the bed, one colour)
// ============================================================
// Row 1 (y = 0): two top pole tubes, k = 9 and k = 10 (the nesting pair).
// Row 2 (y = -70): leg stages, pin.
// Row 3 (y = -130): foot and tent stake.
module tubes_row() {
    translate([0,   0, 0]) tube_shell(9);
    translate([60, 0, 0]) tube_shell(10);
}
module legs_row() {
    // outer stage: printed mirrored so its hinge tab is at the top (as in the real print)
    translate([0, -70, TL]) mirror([0, 0, 1]) leg_outer_t();
    translate([45, -70, 0]) leg_mid_t(1);
    translate([90, -70, 0]) leg_mid_t(2);
    translate([135, -70, 0]) leg_inner_t();
    translate([180, -70, 0]) leg_pin_t();
}
module ground_row() {
    translate([0, -130, 0]) leg_foot_t();
    translate([80, -130, 0]) tent_stake_t();
}

if      (part == "all")    { tubes_row(); legs_row(); ground_row(); }
else if (part == "tubes")  tubes_row();
else if (part == "legs")   legs_row();
else if (part == "ground") ground_row();

echo(str("Test set: 2 pole tubes (k=9,10) height ", TH, " mm; leg stages ", TL, " mm; 1 foot; 1 stake ", TSTAKE, " mm."));
