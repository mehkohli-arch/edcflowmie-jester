# Ready-to-print G-code: Ender 3 V3 SE + SUNLU TPU 90A

These were sliced in OrcaSlicer with the layout kept as designed, so each tray prints on one plate.

## Settings
- **Layers and fill:** 0.24 mm layers, 2 walls, 100% infill.
- **Temperatures:** nozzle 225 °C (228 °C first layer), bed 45–50 °C.
- **Retraction and fan:** retraction 0.4 mm, fan 60–100%.
- **Speed:** max flow 2 mm³/s, about 15–20 mm/s. No skirt, brim or supports.

| Tray | Contents | Time | Filament |
|---|---|---|---|
| 00 | Test swatch, print first | 30 min | 2 g |
| 01 | 2 belt pennants | 3 h 08 min | 16.5 g |
| 02 | 2 belt pennants | 3 h 08 min | 16.5 g |
| 03 | 2 belt pennants | 3 h 51 min | 20.3 g |
| 04 | 2 hat panels, hat trim, end star L | 4 h 13 min | 22.5 g |
| 05 | 3 hat panels | 4 h 44 min | 24.3 g |
| 06 | Top cup, hat panel, 2 flowstars | 4 h 14 min | 22.7 g |
| 07 | Top cup, 2 hat trims, end star R | 3 h 40 min | 19.5 g |
| 08 | Hat trim and 8 flowstars | 4 h 42 min | 30.4 g |

**Total:** about 32 h 20 min and 175 g.

## Printing from the SD card
1. Copy a `tray_XX.gcode` to the SD card and print it from the Ender's screen.
2. Use glue stick on the bed.

## Before the first print
The start G-code is minimal: home (G28), then auto-level (G29).
- It skips Creality's purge line.
- It doesn't set temperatures before homing, because the slicer adds those.

Watch the first layer of tray 00 before printing the rest. The time and filament figures are OrcaSlicer estimates.

The `*.json` files are the profiles used for slicing.
