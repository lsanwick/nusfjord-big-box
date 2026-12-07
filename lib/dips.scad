// lib/dips.scad: finger dips, to get a finger under a stack or a lid.
// Use with:  use <lib/dips.scad>   (or include <lib/all.scad>)

// U-shaped dip profile, in 2D, with rounded fillets where it meets the top
// edge. The 2D x axis runs across the dip and the 2D y axis is height.
//   center  middle of the dip, across
//   w       width of the U
//   depth   from the top edge down to the bottom of the U
//   top     height of the top edge
//   fillet  radius of the rounded edges at the top
module dip_profile(center, w, depth, top, fillet = 4) {
    offset(r = -fillet) offset(delta = fillet)
        union() {
            hull() {
                translate([center, top - depth + w / 2]) circle(d = w);
                translate([center - w / 2, top + 5]) square([w, 1]);
            }
            translate([-10, top]) square([1000, 20]);
        }
}

// Finger dip cutter: the U profile, cut straight through a tray.
//   along  "y": the U lies across x, and the cut runs along y from `from`
//          to `to`. "x": the U lies across y, and the cut runs along x.
// Note: the fillet curve can meet another face at one of its facet
// corners, which leaves non-manifold edges. If an STL check reports them,
// move that other face by a few hundredths of a mm.
module finger_dip(center, w, depth, top, from, to, fillet = 4, along = "y") {
    if (along == "y")
        translate([0, to, 0]) rotate([90, 0, 0])
            linear_extrude(to - from) dip_profile(center, w, depth, top, fillet);
    else
        translate([from, 0, 0]) rotate([90, 0, 90])
            linear_extrude(to - from) dip_profile(center, w, depth, top, fillet);
}

// Rounded dip at an edge, for example to tip a lid or a disc up: half an
// ellipsoid below z = 0, with a rounded edge where it meets the top.
// Built from thin elliptical slices, finer near the top.
//   half_len, half_w  half axes of the ellipse at the top, along x and y
//   depth             how deep it goes
//   fillet            radius of the rounded top edge
function _dip_g(d, fillet) = d >= fillet ? 0
    : fillet - sqrt(pow(fillet, 2) - pow(fillet - d, 2));
function _dip_s(d, depth) = sqrt(max(0, 1 - pow(d / depth, 2)));

module edge_dip(half_len, half_w, depth, fillet = 1.5, fn = 96) {
    depths = concat([for (i = [0 : 12]) fillet * (1 - cos(90 * i / 12))],
                    [for (i = [1 : 16]) fillet + (depth - fillet) * sin(90 * i / 16)]);
    module slice(d) {
        translate([0, 0, -d - 0.01])
            linear_extrude(0.02)
                scale([half_len * _dip_s(d, depth) + _dip_g(d, fillet) + 0.01,
                       half_w * _dip_s(d, depth) + _dip_g(d, fillet) + 0.01])
                    circle(r = 1, $fn = fn);
    }
    for (i = [0 : len(depths) - 2])
        hull() { slice(depths[i]); slice(depths[i + 1]); }
    // reach above the top, so the cut is clean
    hull() { slice(0); translate([0, 0, 1]) slice(0); }
}
