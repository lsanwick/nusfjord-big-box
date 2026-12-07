// lib/example.scad: a short tour of the library. Open it in OpenSCAD, or
// render it:
//   openscad -o example.png --render --viewall --autocenter lib/example.scad

include <all.scad>

$fn = 48;

// 1. A complete tray in one call: 2 x 2 scooped compartments, a nesting
//    foot and pocket, and a raised label on each floor.
scoop_tray([80, 100, 25], cols = [1, 1], rows = [2, 1], scoop_r = 8, nest = true) {
    raised(0.6) text("A", size = 10, halign = "center", valign = "center");
    raised(0.6) text("B", size = 10, halign = "center", valign = "center");
    raised(0.6) circle(d = 10);
    raised(0.6) square(10, center = true);
}

// 2. The same parts, built by hand: a box with a bottom bevel, two pockets
//    with different floors, a finger dip, and a label sunk into a floor.
translate([100, 0, 0])
    difference() {
        rbox([60, 100, 30], r = 3, chamfer = 0.4);
        // flat floor, round corners (radius 3 - wall keeps the wall even)
        translate([1.6, 1.6, 1.2]) pocket([27.6, 96.8, 30], r = 1.4);
        // rounded floor edges of 3 mm, corners of 5 mm
        translate([30.8, 1.6, 1.2]) pocket([27.6, 96.8, 30], r = 5, floor_r = 3);
        // a dip across both pockets, through both long walls
        finger_dip(center = 50, w = 30, depth = 18, top = 30, from = -1, to = 101,
                   along = "x");
        // a label sunk 0.4 mm into the floor of the first pocket
        translate([15.4, 18, 1.2]) rotate(90)
            engrave(0.4) text("NOTES", size = 6, halign = "center", valign = "center");
    }

// 3. A flat lid with a honeycomb pattern, a solid panel in the middle,
//    and snap ridge grooves in two edges.
translate([180, 0, 0]) {
    area = [60, 100];
    panel = [15, 30, 45, 70];
    difference() {
        linear_extrude(2) rrect(area, 2);
        hex_holes(honeycomb(area, hex_r = 2.5, web = 1.2, frame = 3, keep_out = [panel]),
                  hex_r = 2.5, h = 2);
        translate([30, 50, 2]) engrave(0.4) text("LID", size = 8, halign = "center", valign = "center");
        for (x = [-0.5, 60.5]) translate([x, 50, 1]) snap_ridge(len = 10, r = 0.9);
    }
}
