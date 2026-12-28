#!/usr/bin/env bash
# Batch-export every printable part to ./stl/
# Usage:  bash export_all.sh            (needs `openscad` on your PATH)
#         OPENSCAD=/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD bash export_all.sh
set -u
OS="${OPENSCAD:-openscad}"
cd "$(dirname "$0")"
mkdir -p stl

run () {  # file out.stl -D args...
  local f="$1" out="stl/$2"; shift 2
  echo "-> $out"
  if ! "$OS" -o "$out" "$@" "$f" >/dev/null 2>&1 || [ ! -s "$out" ]; then
    rm -f "$out"; echo "   (empty, skipped)"
  fi
}

# --- Totem v4: 11 bead tubes (petals printed on), caps, 3-stage legs ---
for k in 0 1 2 3 4 5 6 7 8 9 10; do
  run kandi_totem.scad "pole_tube_$k.stl" -D 'part="tube"' -D "tube=$k"
done
for p in top_cap base_cap leg_outer leg_mid leg_mid2 leg_inner leg_pin pack_ring leg_foot tent_stake s_hook; do
  run kandi_totem.scad "$p.stl" -D "part=\"$p\""
done
echo "   (legs: print 3 of each stage + 3 pins; 3 feet; 6 tent stakes; 4 S-hooks)"

# --- Alleyquack v7 (ring stacks, print-in-place) ---
for p in body_top body_bottom head_top head_bottom bill_top bill_bottom tail tail_pins; do
  run alleyquack.scad "alleyquack_$p.stl" -D "part=\"$p\""
done
echo "Done."
