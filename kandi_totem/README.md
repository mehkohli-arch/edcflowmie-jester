# Kandi totem

A festival totem that telescopes: 11 nested tubes with petal beads spelling ALLEYQUACK, three folding legs, a bag-hook ring, and Alleyquack the duck twisted onto the top. Everything is 3D printed.

Open, the pole is 2.34 m and stands on legs that lift it 250 mm; with the 16" duck the whole totem is about 9.7 ft. Closed, the pole is a 282 x 101 mm can plus the top cap.

## Files
| File | What it is |
|---|---|
| `kandi_design.py` | Sizes and bead shapes. Edit here, then run it: it tests the numbers and writes `kandi_beads_data.scad` |
| `kandi_totem.scad` | Every totem part |
| `alleyquack.scad` | The duck |
| `totem_params.scad` | The twist-lock sizes shared by the pole and the duck |
| `kandi_test.scad` | Short test prints cut from the real parts. Print these first |
| `kandi_meshtest.py` | Renders the real parts and checks them: one piece, on the bed, nests, assembles, legs swing |
| `kandi_polytest.py` | Checks the petal outlines |
| `kandi_test_report.txt` | Results of the three checks |
| `export_all.sh` | Exports every STL to `stl/` (not committed) |

## Build
```
python3 kandi_design.py                       # numbers + bead data
pip install trimesh manifold3d numpy && python3 kandi_meshtest.py   # about 2 minutes
bash export_all.sh                            # DUCK_IN=11.5 for a 220 mm bed
```

## What v5 fixes
| Fault in v4 | Fix |
|---|---|
| Every second petal on the round beads was 0.8 mm away from the tube, so it printed as a loose piece | A thin foot ring joins both petal layers to the tube, and still fits between the nested tubes |
| Letter and cube faces were flat sheets that started in mid-air beside the tube, with a 4 mm foot in a 1.55 mm gap, so the pole could not close | Faces now grow out of the tube and swell into a flat face with rounded corners |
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
- **The duck does not fit a 220 mm bed at 16".** Its body rings are 334 x 238 mm. At 11.5" they are 240 x 171 mm, which fits turned 45°.
- **Lights:** the battery must fit under the first tube, 8 mm high, or go through the 34 mm bore of the top tube.
- **Expect some sway.** Each joint has 0.35 mm of play over a 34 mm collar, and there are ten of them.
