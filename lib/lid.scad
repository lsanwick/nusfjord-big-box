// lib/lid.scad: lid helpers. A honeycomb pattern, snap ridges, and turning
// a part over for printing.
// Use with:  use <lib/lid.scad>   (or include <lib/all.scad>)

// Centers of a honeycomb of holes, after the patterned lids of the
// Boardgame Insert Toolkit. Only whole holes are kept: each one lies inside
// the area less a solid frame, and stays at least one web away from every
// keep-out rectangle (for example a solid panel under a logo).
//   area      [w, h] of the region, lower left corner at the origin
//   hex_r     hole size: half the distance across the flats
//   web       width of the bars between holes
//   frame     solid border around the area
//   keep_out  list of rectangles [x0, y0, x1, y1] to keep solid
//   rows      "y": rows of holes run along y. "x": rows run along x.
// The grid is centered on the area, and the half-step shift of every other
// row is the same on both sides of the center.
function honeycomb(area, hex_r, web, frame = 0, keep_out = [], rows = "y") =
    let (p = 2 * hex_r + web,              // hole to hole
         R = hex_r / cos(30),               // center to a point
         // reach of one hole across and along its rows
         ex = rows == "y" ? R : hex_r,
         ey = rows == "y" ? hex_r : R,
         n_row = ceil(max(area) / p) + 1,
         n_col = ceil(max(area) / (p * sqrt(3) / 2)) + 1,
         ok = function (c)
             c[0] - ex >= frame && c[0] + ex <= area[0] - frame &&
             c[1] - ey >= frame && c[1] + ey <= area[1] - frame &&
             len([for (k = keep_out)
                     if (!(c[0] + ex <= k[0] - web || c[0] - ex >= k[2] + web ||
                           c[1] + ey <= k[1] - web || c[1] - ey >= k[3] + web)) 1]) == 0)
    [for (j = [-n_col : n_col], i = [-n_row : n_row])
        let (a = j * p * sqrt(3) / 2,              // across the rows
             b = (i + (abs(j) % 2) / 2) * p,        // along a row
             c = rows == "y" ? [area[0] / 2 + a, area[1] / 2 + b]
                             : [area[0] / 2 + b, area[1] / 2 + a])
        if (ok(c)) c];

// Hexagonal hole cutters at the given centers, through z = -1 to h + 1.
// Give the same hex_r and rows as honeycomb().
module hex_holes(centers, hex_r, h, rows = "y") {
    R = hex_r / cos(30);
    for (c = centers)
        translate([c[0], c[1], -1])
            rotate(rows == "y" ? 0 : 30) cylinder(r = R, h = h + 2, $fn = 6);
}

// Snap ridge: a short ridge with round ends, lying along y, centered on the
// origin. Put ridges on a wall so they stand out past the gap around a lid,
// and subtract a ridge with radius r + clearance from the lid edge as its
// groove. The wall bends out a little as the lid passes.
module snap_ridge(len, r, fn = 24) {
    hull()
        for (y = [-1, 1] * (len / 2 - r))
            translate([0, y, 0]) sphere(r = r, $fn = fn);
}

// Turn a part over for printing, so its top face (at z = h) lies on the
// plate. It turns about the x axis, so y runs the other way; y_len keeps
// the part on the same footprint. A turn, not a mirror, so text on the top
// face still reads correctly in use.
module flip_for_print(h, y_len) {
    translate([0, y_len, h]) rotate([180, 0, 0]) children();
}
