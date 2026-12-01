// printer_fit_test.scad
// Printer hole/peg fit comparison coupon.
//
// Print the same settings on each printer (and in each filament) to find
// how much clearance that printer needs, then carry the result into your
// models as a parameter.
//
// Rows on the plate, top to bottom:
//   FIT  round holes for the printed peg: hole = peg_d + clearance,
//        labelled with the diametral clearance in mm
//   PIN  round holes for 0.1" header pins (0.64 mm square), labelled
//        with the drawn hole diameter in mm
//   M2   round holes for M2 screws, labelled with the drawn diameter
//
// Written by Claude (Anthropic) at the direction of Bob Drzyzgula.
// MIT License - see LICENSE.

/* [Part] */
// Which part(s) to render
part = "both"; // [both, plate, peg]
// Engraved on the plate so coupons from different printers can be told apart
label = "P1S PETG";

/* [Round fit test] */
// Nominal diameter of the printed peg (mm)
peg_d = 5.0; // [2:0.1:12]
// Smallest diametral clearance tested (mm; negative = interference)
fit_start = -0.1; // [-0.5:0.01:0.5]
// Clearance increment between holes (mm)
fit_step = 0.1; // [0.01:0.01:0.5]
// Number of fit holes
fit_count = 7; // [2:1:12]
// Peg length above its tab (mm)
peg_len = 10; // [4:0.5:30]

/* [Header pin holes] */
// Smallest header-pin hole diameter (mm)
pin_start = 0.9; // [0.5:0.05:2.5]
// Increment between pin holes (mm)
pin_step = 0.1; // [0.05:0.05:0.5]
// Number of pin holes
pin_count = 8; // [2:1:12]

/* [M2 screw holes] */
// Smallest M2 hole diameter (mm); ~1.6-1.8 for self-tapping, ~2.2-2.4 clearance
m2_start = 1.6; // [1.0:0.1:3.0]
// Increment between M2 holes (mm)
m2_step = 0.2; // [0.05:0.05:0.5]
// Number of M2 holes
m2_count = 6; // [2:1:12]

/* [Plate] */
// Plate thickness (mm)
plate_t = 4.0; // [2:0.2:10]
// Border around the hole field (mm)
margin = 4.0; // [2:0.5:10]
// Label text height (mm)
text_size = 3.0; // [2:0.5:6]
// Depth of engraved text (mm)
engrave = 0.6; // [0.2:0.1:1.5]
// Chamfer at the bottom of each hole to cancel elephant's foot (mm, 0 = none)
bottom_chamfer = 0.3; // [0:0.05:1]
// Gap between the plate and the peg when both are rendered (mm)
part_gap = 6; // [2:1:20]

/* [Hidden] */
$fn = 96;
font = "Liberation Sans:style=Bold";
eps = 0.01;

// ---------------------------------------------------------------- helpers

function r2(v) = round(v * 100) / 100;
function seq(start, step, n) = [for (i = [0 : n - 1]) r2(start + i * step)];
function fmt(v) = v == round(v) ? str(v, ".0") : str(v);   // 1 -> "1.0"
function signed(v) = v == 0 ? "0" : v > 0 ? str("+", fmt(v)) : fmt(v);

fit_c   = seq(fit_start, fit_step, fit_count);
fit_d   = [for (c = fit_c) peg_d + c];
fit_lbl = [for (c = fit_c) signed(c)];
pin_d   = seq(pin_start, pin_step, pin_count);
pin_lbl = [for (d = pin_d) fmt(d)];
m2_d    = seq(m2_start, m2_step, m2_count);
m2_lbl  = [for (d = m2_d) fmt(d)];

char_w  = text_size * 0.75;          // rough width of one bold character
tag_w   = 3 * char_w + 2;            // left column for FIT / PIN / M2
lbl_gap = 1.5;                       // hole edge to label

function maxlen(l) = max([for (s = l) len(s)]);
function pitch(ds, lbls) = max(max(ds) + 3, maxlen(lbls) * char_w + 1.5);
function row_h(ds) = max(ds) + lbl_gap + text_size + 3;
function row_w(ds, lbls) = len(ds) * pitch(ds, lbls);

rows = [
    ["FIT", fit_d, fit_lbl],
    ["PIN", pin_d, pin_lbl],
    ["M2",  m2_d,  m2_lbl],
];

title_h = text_size + 3;
field_w = max([for (r = rows) row_w(r[1], r[2])]);
plate_w = 2 * margin + tag_w + field_w;
plate_h = 2 * margin + title_h + row_h(fit_d) + row_h(pin_d) + row_h(m2_d);

// y of the top edge of row i (rows stack downward from below the title)
function row_top(i) = plate_h - margin - title_h
    - (i == 0 ? 0 : row_h(rows[0][1]))
    - (i <= 1 ? 0 : row_h(rows[1][1]));

// ---------------------------------------------------------------- modules

module engraved_text(s, pos, halign = "center", valign = "center") {
    translate([pos[0], pos[1], plate_t - engrave])
        linear_extrude(engrave + eps)
            text(s, size = text_size, font = font,
                 halign = halign, valign = valign);
}

module test_hole(d) {
    translate([0, 0, -eps]) cylinder(d = d, h = plate_t + 2 * eps);
    if (bottom_chamfer > 0)
        translate([0, 0, -eps])
            cylinder(d1 = d + 2 * bottom_chamfer, d2 = d,
                     h = bottom_chamfer + eps);
}

module test_row(i) {
    tag = rows[i][0]; ds = rows[i][1]; lbls = rows[i][2];
    p = pitch(ds, lbls);
    top = row_top(i);
    hole_y = top - max(ds) / 2 - 1;
    lbl_y  = hole_y - max(ds) / 2 - lbl_gap - text_size / 2;
    x0 = margin + tag_w;
    engraved_text(tag, [margin, hole_y], halign = "left");
    for (k = [0 : len(ds) - 1]) {
        x = x0 + (k + 0.5) * p;
        translate([x, hole_y, 0]) test_hole(ds[k]);
        engraved_text(lbls[k], [x, lbl_y]);
    }
}

module plate() {
    difference() {
        cube([plate_w, plate_h, plate_t]);
        engraved_text(label, [plate_w / 2, plate_h - margin - text_size / 2 - 0.5]);
        for (i = [0 : len(rows) - 1]) test_row(i);
    }
}

// Peg standing on a flat tab; the tab gives a grip and a flat to print on.
// The top edge is chamfered slightly so it starts into the holes cleanly.
module peg() {
    tab = peg_d + 8;
    tab_t = 2;
    top_ch = min(0.4, peg_d / 6);
    translate([-tab / 2, -tab / 2, 0]) cube([tab, tab, tab_t]);
    translate([0, 0, tab_t - eps]) {
        cylinder(d = peg_d, h = peg_len - top_ch + eps);
        translate([0, 0, peg_len - top_ch])
            cylinder(d1 = peg_d, d2 = peg_d - 2 * top_ch, h = top_ch);
    }
}

// ---------------------------------------------------------------- output

if (part == "plate" || part == "both")
    color("SteelBlue") plate();

if (part == "peg" || part == "both")
    color("Orange")
        translate(part == "both"
                  ? [plate_w + part_gap + (peg_d + 8) / 2, (peg_d + 8) / 2, 0]
                  : [0, 0, 0])
            peg();

echo(str("Plate ", r2(plate_w), " x ", r2(plate_h), " x ", plate_t, " mm"));
echo("FIT hole diameters:", fit_d);
echo("PIN hole diameters:", pin_d);
echo("M2 hole diameters:", m2_d);
