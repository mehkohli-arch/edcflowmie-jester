// ============================================================
//  KANDI TOTEM — MECHANISM TEST PIECES (one colour, quick print)
//  Prints short versions of the REAL parts, straight from kandi_totem.scad,
//  so a fix there is always what you test here.
//    tubes : tubes 9 + 10, 60 mm tall: slide, click, cord bar
//    bead  : the bottom of tube 10 with its letter bead: petals joined, fold, letter
//    legs  : all four stages, 55 mm long, collar and hinge pin
//    ground: one foot and a 40 mm stake
// ============================================================
test = "all";     // [all, tubes, bead, legs, ground]

include <kandi_totem.scad>

// these override the full-size values in the included files
part = "none";
HS = test == "bead" ? 150 : 60;      // tubes need more than COLP + TONGUE + 6.6 = 55.6
leg_len = 55;     // must clear the collar features at z ~ 47
STAKE_L = 40;
$fn = 64;

module tubes_row() { tube_shell(9); translate([60, 0, 0]) tube_shell(10); }
module bead_piece() { tube_shell(10); bead(tube_beads(10)[0]); }
module legs_row() {
    translate([0, 0, leg_len - 1.5]) mirror([0, 0, 1]) leg_outer();
    translate([50, 0, 0]) leg_mid(1);
    translate([95, 0, 0]) leg_mid(2);
    translate([135, 0, 0]) leg_inner();
    translate([0, 55, 0]) leg_lip();
    translate([60, 45, 0]) leg_pin();
}
module ground_row() { leg_foot(); translate([75, 0, 0]) tent_stake(); }

if (test == "all" || test == "tubes") tubes_row();
if (test == "bead") bead_piece();
if (test == "all" || test == "legs") translate([0, 60, 0]) legs_row();
if (test == "all" || test == "ground") translate([120, 0, 0]) ground_row();
