// lib/shapes.scad: rounded outlines and boxes.
// Use with:  use <lib/shapes.scad>   (or include <lib/all.scad>)
//
// All outlines are hulls of circles, not offset(). offset() picks its facet
// count from the radius, so two outlines at different insets would not
// line up facet for facet. With circles, an outline moved in by i keeps the
// same corner centers, so a 45 deg face between two of them is a true cone.
// The facet count comes from $fn, as set by the caller.

// Rounded rectangle, lower left corner at the origin.
// r: one radius for every corner, or four radii in the order
//    [x0y0, x1y0, x0y1, x1y1]. A radius of 0 gives a sharp corner.
module rrect(size, r) {
    rr = is_list(r) ? r : [r, r, r, r];
    hull()
        for (k = [0 : 3]) {
            ix = k % 2;
            iy = floor(k / 2);
            rk = rr[k];
            if (rk > 0)
                translate([ix == 0 ? rk : size[0] - rk, iy == 0 ? rk : size[1] - rk])
                    circle(r = rk);
            else
                // a tiny square on the corner keeps the hull sharp there
                translate([ix * size[0] - 0.005, iy * size[1] - 0.005]) square(0.01);
        }
}

// The same rectangle moved in by i on every side. Each corner keeps its
// center, so its radius drops by i (to a sharp corner at most).
module rrect_in(size, r, i) {
    rr = is_list(r) ? r : [r, r, r, r];
    translate([i, i])
        rrect([size[0] - 2 * i, size[1] - 2 * i], [for (x = rr) max(x - i, 0)]);
}

// Box with rounded vertical corners, lower left corner at the origin.
// chamfer: 45 deg bevel on the bottom edge, which takes up the flare of
// the first printed layers (elephant's foot). 0 for none.
module rbox(size, r, chamfer = 0) {
    if (chamfer <= 0)
        linear_extrude(size[2]) rrect(size, r);
    else
        hull() {
            linear_extrude(0.01) rrect_in(size, r, chamfer);
            translate([0, 0, chamfer])
                linear_extrude(size[2] - chamfer) rrect(size, r);
        }
}
