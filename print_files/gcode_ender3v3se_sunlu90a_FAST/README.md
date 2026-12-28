# FAST G-code: Ender 3 V3 SE + SUNLU TPU 90A

This is the same layout and detail as `gcode_ender3v3se_sunlu90a`, about 25% faster.

What changed from the slow version:
- **Max flow:** raised from 2 to 3.2 mm³/s. Walls print at about 28–32 mm/s.
- **Travel speed:** 200 mm/s.
- **Acceleration:** 2000 mm/s² (1500 on outer walls, 800 on the first layer).

| Tray | Fast | Slow |
|---|---|---|
| 00 swatch | 24 min | 30 min |
| 01 | 2 h 24 min | 3 h 08 min |
| 02 | 2 h 24 min | 3 h 08 min |
| 03 | 2 h 58 min | 3 h 51 min |
| 04 | 3 h 16 min | 4 h 13 min |
| 05 | 3 h 43 min | 4 h 44 min |
| 06 | 3 h 13 min | 4 h 14 min |
| 07 | 2 h 48 min | 3 h 40 min |
| 08 | 3 h 21 min | 4 h 42 min |

**Total:** about 24 h 30 min, compared with 32 h 20 min.

## Test first
Print `tray_00_TEST_SWATCH.gcode` from this folder first.

Signs that the speed is too high for the soft TPU:
- The extruder clicks.
- Lines come out thin or gappy.
- Filament buckles at the gears.

If you see any of these, go back to the slow folder.
