// ============================================================
//  KANDI TOTEM v4 — hollow telescoping pole with chunky petal beads
//  OpenSCAD 2021.01+   (bead shapes come from kandi_beads_data.scad,
//  generated + tested by design.py — see kandi_test_report.txt)
//
//  11 hollow tubes nest like Alleyquack's rings. Tubes 1–10 carry two
//  chunky beads each (ball, pony, cube, crystal, star + a white ALLEYQUACK
//  letter cube with big cut-through letters front and back). Every bead is a ring of thin springy petals fused to its tube:
//  open they puff out round; as a tube slides into the one below, its
//  petals fold flat in two layers in the gap, and pop back out when you
//  pull it open. Letters are cut through so the lights shine out.
//
//    OPEN:  pull the top straight up — each tube clicks onto the rim of
//           the one below; a cord inside stops each at full length.
//    CLOSE: push down firmly — clicks give, tubes nest, petals fold.
//           Whole pole = one 10" x 4.2" can (the bottom tube has no beads).
//    LEGS:  four-stage legs fold flat against the can; swing out and pull to
//           telescope. Open, they hold the base 10" off the ground so bags
//           hang from the hook ring (~19" up) instead of sitting in the dirt.
//    DUCK:  twist Alleyquack on/off the top cap.
//
//  PRINT: each tube upright, no supports, ≤ 245 mm tall. Petals are one
//  0.5 mm line wide: 0.4 nozzle, 0.5 mm line width, 2 walls for the tube
//  (1.6 mm), PETG, slow outer walls. Print a test tube pair first.
//  FUN COLOURS (no multi-colour printer needed):
//    - Silk dual/tri-colour PETG (two or three colours twisted in one spool):
//      every petal comes out striped — the easiest "wow".
//    - Neon / UV-reactive PETG: pops under blacklights at night.
//    - Glow-in-the-dark PETG on a couple of beads: they keep glowing after
//      the LEDs go off.
//    - Rainbow / gradient silk: the colour shifts bead to bead up the pole.
//    - Glitter PETG for crystals, translucent for balls so they glow.
//    - Letter cubes: white with the letters lit from inside (or swap to a
//      neon colour at the letter height with a pause-at-height).
//    - Tube: clear/natural so the fairy lights inside shine through.
// ============================================================

include <totem_params.scad>
include <kandi_beads_data.scad>

/* [Part to render] */
part = "tube";   // [tube, top_cap, base_cap, leg_outer, leg_mid, leg_mid2, leg_inner, leg_pin, pack_ring, leg_foot, tent_stake, s_hook, preview]
tube = 6;        // 0 = bottom ... 11 = top

/* [Legs] */
leg_len = 190;  leg_od0 = 28;  leg_pw = 1.8;  leg_col = 30;  pin_d = 5.2;   // 4 stages (LEG_STAGES)

$fn = 96;

// ============================================================
//  TUBE
// ============================================================
function tube_beads(k) = [for (b = BEADS) if (b[0] == k) b];

module tube_shell(k) {
    r = R0(k);  ri = r - PW;
    difference() {
        union() {
            cylinder(r = r, h = HS);
            if (k > 0) {
                // sliding collar on the bottom (chamfered both ends)
                rotate_extrude() polygon([[ri, 0], [r + COLLAR_T - 0.5, 0], [r + COLLAR_T, 0.5], [r + COLLAR_T, COLP - 0.5], [r, COLP], [ri, COLP]]);
                // click bumps on 4 tongues: they spring out over the rim of the tube below
                for (a = [0, 90, 180, 270]) rotate([0, 0, a - 6]) rotate_extrude(angle = 12)
                    polygon([[r - 0.01, COLP + 1.7], [r + BUMP, COLP + 2.3], [r + BUMP, COLP + 3.3], [r - 0.01, COLP + 6.0]]);
            }
        }
        translate([0, 0, -1]) cylinder(r = ri, h = HS + 2);
        translate([0, 0, HS - 1.2]) cylinder(r1 = ri, r2 = ri + 1.0, h = 1.21);         // lead-in so petals + bumps slide in
        if (k > 0) for (a = [0, 90, 180, 270]) rotate([0, 0, a]) {                        // tongues: anchored low, free at the top
            for (s = [-1, 1]) rotate([0, 0, s*8]) translate([ri - 1, -0.6, COLP - 6]) cube([PW + BUMP + 2, 1.2, TONGUE + 6.6]);
            rotate([0, 0, -8]) rotate_extrude(angle = 16) translate([ri - 1, COLP + TONGUE - 0.6]) square([PW + BUMP + 2, 1.2]);
        }
    }
    // tether bar: the stop cord ties through the hole
    difference() {
        translate([-(ri - 0.2), -1.5, (k == 0 ? 20 : 4)]) cube([2*(ri - 0.2), 3, 3]);
        translate([0, 0, (k == 0 ? 19 : 3)]) cylinder(d = 4, h = 5, $fn = 24);
    }
}

// ---- petal beads ----
module petal(bandpoly, a, ang) rotate([0, 0, a]) rotate_extrude(angle = ang) polygon(bandpoly);

// flat cube face (cube + letter beads). band = which petal layer it folds into.
module cube_face(b, a, bandpoly, with_letter) {
    w = b[8]; zc = b[9]/2; rf = b[10]; ls = b[11];
    rotate([0, 0, a]) difference() {
        union() {
            rotate([90, 0, 0]) linear_extrude(w, center = true) polygon(bandpoly);
            intersection() {   // foot that ties the flat face onto the round tube
                translate([0, -w/2, 0]) cube([R0(b[0]) + 4, w, 3]);
                difference() { cylinder(r = R0(b[0]) + 4, h = 3); translate([0, 0, -1]) cylinder(r = R0(b[0]) - 0.6, h = 5); }
            }
        }
        if (with_letter)   // big stencil letter, cut through so it glows
            translate([rf - 4, 0, zc]) rotate([90, 0, 90]) linear_extrude(8)
                text(b[7], size = ls/0.72, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");   // cap height ≈ ls
    }
    if (with_letter) rotate([0, 0, a]) intersection() {   // stencil bridge (keeps the middle of A / Q)
        rotate([90, 0, 0]) linear_extrude(w, center = true) polygon(bandpoly);
        translate([0, -w/2, zc - 0.7]) cube([rf + 2, w, 1.4]);
    }
}

module bead(b) {
    N = b[3]; step = 360/N; ang = COVER*step;
    translate([0, 0, b[2]]) {
        if (b[1] == "letter" || b[1] == "cube") {
            for (a = [0, 180]) cube_face(b, a, b[4], b[1] == "letter");   // front + back: inner layer, letters
            for (a = [90, 270]) cube_face(b, a, b[5], false);             // sides: outer layer
        } else {
            for (j = [0:N - 1])
                petal(j % 2 == 0 ? b[4] : (b[1] == "star" ? b[6] : b[5]), j*step, ang);
        }
    }
}

module pole_tube(k) {
    tube_shell(k);
    for (b = tube_beads(k)) bead(b);
    if (k == 0) base_extras();
}

// ============================================================
//  BASE (tube 0): leg hinges, hook shelf, twist-on floor
// ============================================================
FL_Z = HS - 42;
module base_extras() {
    R = R0(0);
    rotate_extrude() polygon([[R - 0.5, FL_Z - 12], [R + 10, FL_Z - 1.5], [R + 10, FL_Z + 18], [R - 0.5, FL_Z + 18]]);
    for (a = [30, 150, 270]) rotate([0, 0, a]) for (s = [-1, 1]) difference() {
        hull() { translate([R + 6, s*8.5 - 2.5, FL_Z - 1.5]) cube([22, 5, 19.5]); translate([R - 1, s*8.5 - 2.5, FL_Z - 14]) cube([1, 5, 1]); }
        translate([R + 20, 0, FL_Z + 9]) rotate([90, 0, 0]) cylinder(d = pin_d, h = 40, center = true, $fn = 24);
    }
}
module base_cap_cut() {
    ri = R0(0) - PW;
    for (a = [0, 120, 240]) rotate([0, 0, a]) {
        translate([ri - 1, -4, -1]) cube([2.2, 8, 9]);
        rotate_extrude(angle = 30) translate([ri - 1, 5]) square([2.2, 3.5]);
    }
}
module base_cap() {   // the fairy-light battery box sits on this
    ri = R0(0) - PW;
    difference() {
        union() {
            cylinder(r = R0(0), h = 3);
            translate([0, 0, 3]) cylinder(r = ri - 0.3, h = 10);
            for (a = [0, 120, 240]) rotate([0, 0, a]) translate([ri - 1, -3.5, 8.2]) cube([1.9, 7, 3]);
        }
        translate([0, 0, 5]) cylinder(r = ri - 2.5, h = 20);
    }
}
module top_cap() {   // glued into the top tube; Alleyquack twists onto the bayonet
    ri = R0(NSEC - 1) - PW;
    translate([0, 0, -30]) cylinder(r1 = ri - 0.8, r2 = ri - 0.15, h = 30);
    cylinder(r = R0(NSEC - 1), h = 3);
    translate([0, 0, 3]) cylinder(r1 = R0(NSEC - 1), r2 = bay_d/2, h = 5);
    translate([0, 0, 8]) cylinder(d = bay_d, h = bay_h);
    for (a = [0, 180]) rotate([0, 0, a]) translate([bay_d/2 - 1, -lug_w/2, 8 + lug_z]) cube([lug_depth + 1, lug_w, lug_h]);
}

// ============================================================
//  LEGS — 3 stages, collar + lip + click (no petals)
// ============================================================
LSTEP = leg_pw + 0.2 + 0.8;
function LEG_OD(i) = leg_od0 - i*2*LSTEP;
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
module leg_outer() {
    od = LEG_OD(0);
    leg_tube(od, leg_len, false, true, LEG_OD(1));
    difference() {
        hull() { translate([-od/2, -5.6, -0.01]) cube([od, 11.2, 0.02]); translate([-6, -5.6, -22]) cube([12, 11.2, 0.02]); }
        translate([0, 0, -11]) rotate([90, 0, 0]) cylinder(d = pin_d, h = 20, center = true, $fn = 24);
    }
}
module leg_mid(i = 1) leg_tube(LEG_OD(i), leg_len, true, true, LEG_OD(i + 1));   // stages 1 and 2
module leg_inner() { n = LEG_STAGES - 1; leg_tube(LEG_OD(n), leg_len, true, false, 0); translate([0, 0, leg_len - 0.01]) cylinder(d1 = LEG_OD(n), d2 = 40, h = 8); }
module leg_pin() { cylinder(d = pin_d - 0.3, h = 30, $fn = 24); cylinder(d = 9, h = 2.5, $fn = 24); translate([0, 0, 27]) cylinder(d1 = pin_d - 0.3, d2 = pin_d + 0.8, h = 1.5, $fn = 24); }

// BACKPACK HOOK RING — drops over the top of the base tube and sits on the
// hinge flange. Its skirt has slots for the leg hinges, so it can't spin into
// a leg. Three J-hooks sit between the legs; each takes a backpack strap or
// a carabiner (hole). Printed upside down (shown below in print orientation):
// the arms are tall solid plates, so there's no overhang anywhere.
HOOK_ARMS = [90, 210, 330];     // between the legs (legs are at 30 / 150 / 270)
module pack_ring() {
    R = R0(0); top_h = 18; skirt_h = 18; H = top_h + skirt_h;
    arm_len = 70; arm_t = 12; notch_w = 22; notch_d = 22;
    difference() {
        union() {
            cylinder(r = R + 16, h = H);
            for (a = HOOK_ARMS) rotate([0, 0, a]) translate([R + 10, -arm_t/2, 0]) cube([arm_len, arm_t, H + 6]);
        }
        translate([0, 0, -1]) cylinder(r = R + 0.4, h = top_h + 1.01);                 // rests on the flange top
        translate([0, 0, top_h]) cylinder(r = R + 10.5, h = skirt_h + 1);               // skirt goes round the flange
        for (a = [30, 150, 270]) rotate([0, 0, a]) translate([R + 4, -12, top_h]) cube([40, 24, skirt_h + 1]);   // leg-hinge slots
        for (a = HOOK_ARMS) rotate([0, 0, a]) {
            // strap notch (open toward the bed here = open upward when in use)
            translate([R + 10 + arm_len - 14 - notch_w, -arm_t, -1]) cube([notch_w, 2*arm_t, notch_d + 1]);
            translate([R + 10 + arm_len - 14 - notch_w/2, 0, notch_d]) rotate([90, 0, 0]) cylinder(d = notch_w, h = 2*arm_t, center = true);
            // carabiner hole
            translate([R + 10 + 18, 0, H/2 + 4]) rotate([90, 0, 0]) cylinder(d = 10, h = 2*arm_t, center = true);
        }
    }
}

// ============================================================
//  GROUND + HANGING PARTS (all printed, no ballast needed)
// ============================================================
STAKE_D   = 10;     // stake rod diameter (ASA)
STAKE_L   = 200;    // stake length — prints upright inside the 250 mm Z
STAKE_HEAD = 34;    // flat top so the stake doesn't pull through
FOOT_D    = 64;     // foot disc diameter (wider = more grip + stability)
FOOT_T    = 8;      // foot thickness
FOOT_RIDGE = 1.2;   // grip ridge height on the underside

// foot: socket fits over the end of the bottom leg stage; ridged underside;
// stake tab with a hole so the stake goes through the foot into the ground
module leg_foot() {
    od = LEG_OD(LEG_STAGES - 1);
    difference() {
        union() {
            cylinder(d = FOOT_D, h = FOOT_T);
            for (i = [0:7]) rotate([0, 0, i*45]) translate([FOOT_D/2 - 5, -2.5, -FOOT_RIDGE]) cube([8, 5, FOOT_RIDGE]);
            translate([FOOT_D/2 - 14, -9, 0]) cube([20, 18, FOOT_T]);            // stake tab
            cylinder(d = od + 10, h = 16);                                       // socket collar
        }
        translate([0, 0, 1.5]) cylinder(d = od + 0.4, h = 20);                 // leg slides in
        translate([FOOT_D/2 - 4, 0, -1]) cylinder(d = STAKE_D + 0.6, h = FOOT_T + 2, $fn = 32); // stake hole
    }
}

// tent stake: flat head on the bed, rod up, pointed top goes in the ground
module tent_stake() {
    cylinder(d = STAKE_HEAD, h = 5, $fn = 64);
    cylinder(d = STAKE_D, h = STAKE_L - 15, $fn = 32);
    translate([0, 0, STAKE_L - 15]) cylinder(d1 = STAKE_D, d2 = 2, h = 15, $fn = 32);
}

// S-hook: two arc halves meeting at a centre point (an S shape). Hang one end
// on the hook ring arm; the other end holds a carabiner or a bag strap.
// Print lying flat (as exported). Wire thickness 6 mm, 24 mm tall.
module arc2d(R, t, a0, a1, n = 48) {
    outer = [for (i = [0:n]) let(a = a0 + (a1 - a0)*i/n) [(R + t/2)*cos(a), (R + t/2)*sin(a)]];
    inner = [for (i = [n:-1:0]) let(a = a0 + (a1 - a0)*i/n) [(R - t/2)*cos(a), (R - t/2)*sin(a)]];
    polygon(concat(outer, inner));
}
module s_hook() {
    r = 12; t = 6; w = 6;
    rotate([90, 0, 0]) linear_extrude(w, center = true) {
        translate([0, r]) arc2d(r, t, -90, 180);     // upper hook: 270 degrees around its centre
        translate([0, -r]) arc2d(r, t, 90, -180);    // lower hook: 270 degrees the other way
    }
}

// ============================================================
module preview() for (k = [0:NSEC - 1]) translate([0, 0, k*EXT]) pole_tube(k);

if      (part == "tube")      difference() { pole_tube(tube); if (tube == 0) base_cap_cut(); }
else if (part == "top_cap")   translate([0, 0, 30]) top_cap();
else if (part == "base_cap")  base_cap();
else if (part == "leg_outer") translate([0, 0, leg_len]) mirror([0, 0, 1]) leg_outer();
else if (part == "leg_mid")   leg_mid(1);
else if (part == "leg_mid2")  leg_mid(2);
else if (part == "leg_inner") leg_inner();
else if (part == "leg_pin")   leg_pin();
else if (part == "pack_ring") pack_ring();
else if (part == "leg_foot")  leg_foot();
else if (part == "tent_stake") tent_stake();
else if (part == "s_hook")    s_hook();   // print as shown (upside down)
else                          preview();

echo(str("Pole: closed ", HS, " mm, open ", HS + (NSEC - 1)*EXT, " mm. Tie the stop cord with ", EXT, " mm between knots."));
