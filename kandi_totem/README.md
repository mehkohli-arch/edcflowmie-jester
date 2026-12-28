# Kandi totem

A festival totem that telescopes: 11 nested tubes with petal beads spelling ALLEYQUACK, three folding legs, a bag-hook ring, and Alleyquack the duck twisted onto the top. Everything is 3D printed.

Open, the pole is 2.34 m and stands on legs that lift it 250 mm; with the duck the whole totem is about 9.3 ft. Closed, the pole is a 282 x 101 mm can plus the top cap.

## Files
| File | What it is |
|---|---|
| `kandi_design.py` | Sizes and bead shapes. Edit here, then run it: it tests the numbers and writes `kandi_beads_data.scad` |
| `kandi_totem.scad` | Every totem part |
| `duck_design.py` | The duck (v8): one smooth rounded body with two sliding parts. Writes `duck_*.stl` |
| `duck_test.py` | Checks the finished duck parts: one piece, on the bed, assembles, slides, clicks, stops, twists onto the pole |
| `alleyquack.scad` | The older ring-stack duck (v7), kept for reference |
| `totem_params.scad` | The twist-lock sizes shared by the pole and the duck |
| `kandi_test.scad` | Short test prints cut from the real parts. Print these first |
| `kandi_meshtest.py` | Renders the real parts and checks them: one piece, on the bed, nests, assembles, legs swing |
| `kandi_polytest.py` | Checks the petal outlines |
| `kandi_test_report.txt` | Results of all the checks |
| `export_all.sh` | Exports every STL to `stl/` (not committed) |

## Build
```
python3 kandi_design.py                       # numbers + bead data
pip install trimesh manifold3d numpy && python3 kandi_meshtest.py   # about 2 minutes
pip install scikit-image shapely                # for the duck
bash export_all.sh                            # DUCK_SCALE=0.9 for a smaller duck
python3 duck_test.py stl                      # add the scale if you changed it
```

## The duck (v8)
The v7 duck was a stack of rings, so its steps showed. This one is sculpted as a single rounded surface and cut in only two places that move:
- the **back and tail** slide down inside the body
- the **head and neck** are one piece and sink through the back

Popped up it is 226 mm tall, 247 mm long and 176 mm wide. Pushed down it is 170 mm, or 142 mm with the bill unclipped. The v7 duck packed flatter (258 to 98 mm at 11.5"): that is the price of the smooth shape.

**Print:** PETG, 10 parts. The belly and upper body need a 220 mm bed with the part turned 45°, with only 4 mm to spare, so no wide brim. Use tree supports inside the head, back and body. Print the bill halves flat side down.

**Assemble in this order:**
1. Push the head, without bill or eyes, up through the back from below until it clicks.
2. Push the back up into the upper body from below until it clicks.
3. Glue the belly on.
4. Glue the two bill halves together and clip them into the face. Glue on the eyes.

## What v5 fixes
| Fault in v4 | Fix |
|---|---|
| Every second petal on the round beads was 0.8 mm away from the tube, so it printed as a loose piece | A thin foot ring joins both petal layers to the tube, and still fits between the nested tubes |
| Letter and cube faces were flat sheets that started in mid-air beside the tube, with a 4 mm foot in a 1.55 mm gap, so the pole could not close | Faces now grow out of the tube and swell into a gently bowed face with soft corners |
| Letters were cut about 50 mm tall on a 42 mm face | 36 mm letters that stay on the face |
| The bars the stop cord ties to were cut in half and touched nothing | Crossed bars on the bed, joined to the wall |
| Leg stages could not be put together: the hinge blocked one end and the lip the other | The lip is a separate collar, `leg_lip`, glued on last |
| The bottom leg stage ended in a 40 mm flare, but the foot has an 11.6 mm socket | Straight end, glued into the foot |
| The feet were square to the legs, so they stood on their edges once the legs opened | The foot socket leans 48°, so the sole sits flat |
| Nothing held the legs open, and the hinge cut into the base | Reshaped hinge, plus a 259 mm cord strap per leg from the base cap |
| Legs were too thin to carry bags | 36 mm legs with a 2.4 mm wall |
| The S-hook was a "3" and stood on edge | A real S, printed flat |
| The hook ring was 237 mm wide | 211 mm, fits a 220 mm bed |
| `export_all.sh` reported failed parts as "empty, skipped" | Failures are listed and stop with an error |

## Before you rely on it
- **Nothing here has been printed yet.** Start with `kandi_test.scad`: `tubes`, `bead`, then `legs`.
- **Always fit the three leg straps, and stake the feet.** The hinge has no stop of its own, and a pole this tall tips easily in wind or a crowd.
- **Bags: about 7 kg in total**, estimated from bending in the legs at 15 MPa across the print layers, with the totem itself taken as 3.8 kg.
- **Duck size:** scale 1.05 is the biggest that fits a 220 mm bed. The duck weighs about 460 g if printed solid.
- **Lights:** the battery must fit under the first tube, 8 mm high, or go through the 34 mm bore of the top tube.
- **Expect some sway.** Each joint has 0.35 mm of play over a 34 mm collar, and there are ten of them.
