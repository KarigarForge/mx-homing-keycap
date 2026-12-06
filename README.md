# XDA homing keycap (F and J)

A 3D-printable XDA-style 1u keycap for MX-style switches, with a raised homing bar for the F and J keys. Made for a keyboard whose blank caps had no homing bumps, so touch typing works without looking down.

It's a parametric OpenSCAD model: every size is a setting in the Customizer.

## Files

| File | What it is |
| --- | --- |
| `xda_homing_keycap.scad` | The source. Open it in OpenSCAD. |
| `stl/xda-homing-keycap-bar.stl` | Homing bar version (print two, for F and J) |
| `stl/xda-homing-keycap-dot.stl` | Homing dot version |
| `stl/xda-keycap-plain.stl` | Plain cap, no bump |

## Sizes

Matched to a set of white PBT XDA caps:

- Base: 18 mm
- Top: 14.22 mm
- Height: 9.51 mm
- Scoop depth: 0.29 mm

If your caps differ, measure one with calipers and change `base_w`, `top_w`, `height` and `dish_depth` under **Match your other caps**.

## Printing

- Print upright, scoop facing up. No supports: the inside ceiling is sloped at 45° and the stem starts on the bed.
- Fine layer height (0.12 mm) and ironing on top surfaces give a smoother top.
- Add a 5 mm outer brim with a 0.1 mm gap if it lifts off the bed.
- PETG works.

## Fit

The stem socket follows Cherry's MX spec with 0.15 mm of extra room (`stem_slop`). If the cap is too tight on the switch, raise it a little. If it falls off, lower it.

## Licence

[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/). Print it, change it and share it, with credit to Karigar Forge. Don't sell it or prints of it.

## See it

- YouTube: [Karigar Forge](https://www.youtube.com/@KarigarForge)
