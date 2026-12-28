# 0.8 mm lace: Ender 3 V3 SE + SUNLU TPU 90A (use this set)

This set supersedes the 1.2 mm folders. Every tray prints on one plate.

| Tray | Contents | Time | Filament |
|---|---|---|---|
| 00 | Test swatch, print first | 29 min | 1.4 g |
| 01 | 2 belt pennants | 2 h 44 min | 11.3 g |
| 02 | 2 belt pennants | 2 h 44 min | 11.3 g |
| 03 | 2 belt pennants | 3 h 21 min | 13.9 g |
| 04 | 2 hat panels, hat trim, end star L | 3 h 58 min | 16.6 g |
| 05 | 3 hat panels | 4 h 25 min | 16.8 g |
| 06 | Top cup, hat panel, 2 flowstars | 4 h 02 min | 17.5 g |
| 07 | Top cup, 2 hat trims, end star R | 3 h 26 min | 14.4 g |
| 08 | Hat trim and 8 flowstars | 4 h 39 min | 28.4 g |

**Total:** about 30 h and 132 g. These are OrcaSlicer estimates.

## Rhinestones
- **Stones:** Honbay 6 × 10 mm rhombus flatback, crystal AB, non-hotfix.
- **Pockets:** 6.6 × 11 mm, about 0.5 mm deep with a 0.32 mm floor.
- **Count:** 272 in total: cups 2×26, pennants 6×7, flowstars 12×8, hat panels 6×11, hat trim 4×4. Buy 3 packs of 100.
- **Gluing:** E6000 Fabri-Fuse or Gem-Tac. Scuff the floor first and let it cure for 24 h.

## Settings
- **Layers:** 0.16 mm, so the 0.8 mm lace prints in 5 layers. The 1.5 mm stars print to about 1.44 mm.
- **Walls and fill:** 2 walls, 100% infill, Arachne thin walls on.
- **Speed:** max flow 2.5 mm³/s. First layer 12 mm/s with the fan off.
- **Cooling:** the fan runs at 70% or more from layer 2 to the end. Earlier versions left it off on the big trays.
- **Temperatures:** bed 50 °C, nozzle 225 °C (228 °C for the first layer).

## What each print does at the start
1. Heats the bed to 50 °C and waits.
2. Homes and auto-levels.
3. Heats the nozzle to 228 °C and waits.
4. Prints a purge line along the left edge, at X 0.6–1.1 and Y 20–200.

## Checks run on every file
- **On the bed:** pieces sit inside X 2.3–215.7 and Y 2.5–214.2 of the 220 mm bed. The purge line clears the nearest piece by about 0.8 mm.
- **Heating:** heats fully before any extrusion.
- **No pauses:** no M600 color-change pauses.
- **Flow:** never over 2.55 mm³/s.
- **No lace dropped:** sliced filament is within 1–7% of the model's volume on every tray.

**Main remaining risk:** each tray has 2,000–26,000 short retractions, at 0.4 mm and 20 mm/s. Tray 00 tests this.
- If the extruder clicks, the filament grinds, or the first layer goes thin, set retraction to 0 and re-slice.
- That will string a bit, but it won't jam.
