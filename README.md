# 3D Printer Comparison Block

A parameterized OpenSCAD fit-test coupon for comparing how different 3D
printers (and filaments) reproduce small holes. Print the same file on
each printer, check which holes fit, and use what you find as a
per-printer clearance parameter in your own models. Then you don't have to
change the geometry for each printer.

![Rendered plate](images/plate.png)

## What's on it

The **plate** has three rows of vertical holes, labelled top to bottom:

| Row | Purpose | Label means |
|-----|---------|-------------|
| **FIT** | Holes for the printed peg. Hole = `peg_d` + clearance. | Diametral clearance in mm (`-0.1` … `+0.5` by default) |
| **PIN** | Holes for 0.1" (2.54 mm) header pins, which are 0.64 mm square | Drawn hole diameter in mm (0.9 … 1.6) |
| **M2** | Holes for M2 machine or self-tapping screws | Drawn hole diameter in mm (1.6 … 2.6) |

The **peg** is a cylinder of nominal diameter `peg_d` (5 mm by default)
standing on a square tab, with a small chamfer on top so it starts into
the holes cleanly.

You can engrave a `label` (for example `CC2 PETG`) at the top of the plate
so coupons from different printers and materials can be told apart.

## Printing

- Print the plate flat and the peg upright, as they come out of the
  model. Both the holes and the peg are then sized in the XY plane, which
  is how most holes in functional parts are printed.
- Use the same layer height, wall count and filament on each printer,
  ideally your normal working profile. Turn off any slicer hole or
  XY compensation if you want the printer's raw behaviour. Leave it on if
  you want to test the profile you actually use.
- `bottom_chamfer` (0.3 mm by default) flares the first layers of each
  hole so elephant's foot doesn't tighten the hole entrance on the bed
  side. Set it to 0 if you'd rather see the raw first layer.
- At 90 × 46 × 4 mm with the defaults, it prints quickly and uses very
  little filament.

## Reading the results

- **FIT:** Try the peg in each hole. Note the smallest clearance that
  gives a press fit, a snug slip fit, and a free running fit. Those three
  numbers describe the printer and material for round parts.
- **PIN:** Push a real header strip through. Note the smallest hole that
  takes a pin without forcing it, and the one that holds the pin snugly
  for soldering.
- **M2:** Find the hole that a self-tapping M2 screw threads into firmly
  without splitting the plastic, and the smallest one an M2 machine screw
  passes through freely.

Write the label, date and numbers on the back of the coupon or in a
notes file. That gives you a reference set for each printer and material.

## Customizing

Everything is set in the Customizer: the starting value, step size and
hole count for each row; the peg diameter and length; plate thickness,
margins, text size and engraving depth. `part` selects `both`, `plate` or
`peg`. The plate grows or shrinks to fit the rows, and
the rendered size and hole diameters are echoed to the console.

Every numeric parameter has a range/step annotation, so the Customizer
keeps decimal values.

The engraved text uses Liberation Sans Bold. If that font isn't
installed, OpenSCAD substitutes another one and the labels will look a
little different.

## License

MIT; see [LICENSE](LICENSE).

---

Written by Claude (Anthropic) at the direction of Bob Drzyzgula.
