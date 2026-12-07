// lib/relief.scad: raised, engraved and inlaid shapes, from text, SVG
// files or any 2D children.
// Use with:  use <lib/relief.scad>   (or include <lib/all.scad>)
//
// Each module takes its 2D shape as children, so you can pass text(),
// import("file.svg") or your own 2D shapes. Import SVG files from your own
// file: import() finds a relative path from the file that calls it.
//
//   raised(0.6) fit(18) import("icons/ship.svg", center = true);
//   engrave(0.6) text("5P", size = 4.5, halign = "center", valign = "center");

// Scale a 2D shape to a size, keeping its proportions.
//   axis  "w" sets the width (x), "h" sets the height (y)
module fit(size, axis = "w") {
    resize(axis == "w" ? [size, 0] : [0, size], auto = true) children();
}

// Thicken thin strokes, for example so a 0.4 mm nozzle prints every line
// of a text. fn: facet count of the rounding.
module bold(r, fn = 12) {
    offset(r = r, $fn = fn) children();
}

// Raised shape standing on z = 0, h tall. The top half steps in by `step`,
// so pieces slide over it when you scoop, instead of catching on a square
// edge. 0.6 mm is three 0.2 mm layers.
module raised(h = 0.6, step = 0.3) {
    linear_extrude(h / 2) children();
    translate([0, 0, h / 2 - 0.01])
        // offset(r) rounds the inset, so thin parts cannot pinch to a single
        // point (that leaves non-manifold edges)
        linear_extrude(h / 2 + 0.01) offset(r = -step) children();
}

// Cutter for a shape sunk `depth` into a surface at z = 0. It reaches
// `extra` above the surface, so the cut is clean.
module engrave(depth, extra = 1) {
    translate([0, 0, -depth]) linear_extrude(depth + extra) children();
}

// Fill for an engraved shape: the part that prints in a second filament,
// flush with the surface at z = 0. Subtract engrave(depth) from the part
// and export inlay(depth) as a second object.
module inlay(depth) {
    translate([0, 0, -depth]) linear_extrude(depth) children();
}
