// lib/nest.scad: a nesting profile for pieces that stack on each other.
// Use with:  use <lib/nest.scad>   (or include <lib/all.scad>)
//
// Give every stacking piece nest_body() as its outer body, and cut
// nest_recess() into its top. Then any of them stacks on any other of the
// same footprint, and each piece sinks nest_sink() into the one below.
//
// Profile, seen in a cut through one side wall:
//
//   upper piece  |  full outline
//                 \   45 deg seat, the upper piece rests on this face
//   lower rim ____ \_______
//            flat  /\ 45 deg flare, the same slope, cut into the rim
//                 |  |  straight foot, nest_clear from the pocket wall
//                  \_|  small 45 deg bevel at the bottom of the foot
//
// The upper piece rests on a band of 45 deg slope all the way around, not
// on the sharp inner edge of the rim. The slope centers the piece, and it
// cannot rock on a small bump. The foot does not touch the pocket walls or
// the pocket floor. The bevel at the bottom of the foot takes up the flare
// of the first printed layers (elephant's foot), so the foot cannot catch.

nest_clear  = 0.25;  // gap between the straight foot and the pocket wall
nest_foot_h = 1.6;   // height of the foot, up to the start of the seat
nest_bevel  = 0.4;   // 45 deg bevel on the bottom edge of the foot
nest_band   = 0.7;   // width (and height) of the 45 deg seat on the rim
nest_fn     = 96;    // facets of the outline corners, the same in every piece,
                     // so the two 45 deg faces meet cleanly at the corners

use <shapes.scad>

// How far a piece sinks into the piece below. It is the same for every rim
// width, because the seat band stays the same width.
function nest_sink() = nest_foot_h + nest_clear + nest_band;

// gap between the straight foot and the pocket wall
function nest_gap() = nest_clear;

// the outline of the piece, moved in by i on every side
module nest_outline(size, corner_r, i) {
    rrect_in(size, corner_r, i, $fn = nest_fn);
}

// Outer body: foot, seat and full outline up to height h. Lower left
// corner at the origin.
//   rim  width of the rim on the piece below, from its outer face to its
//        pocket wall (the wall thickness, for a simple tray)
module nest_body(size, h, corner_r, rim) {
    fi = rim + nest_clear;
    assert(corner_r - fi - nest_bevel > 0.2, "corner_r is too small for the foot");
    // foot, with the bevel at the bottom
    hull() {
        linear_extrude(0.01) nest_outline(size, corner_r, fi + nest_bevel);
        translate([0, 0, nest_bevel])
            linear_extrude(nest_foot_h - nest_bevel) nest_outline(size, corner_r, fi);
    }
    // 45 deg seat from the top of the foot out to the full outline
    hull() {
        translate([0, 0, nest_foot_h - 0.01])
            linear_extrude(0.01) nest_outline(size, corner_r, fi);
        translate([0, 0, nest_foot_h + fi])
            linear_extrude(h - nest_foot_h - fi) nest_outline(size, corner_r, 0);
    }
}

// Cutter for the top of a piece of height h: a pocket of the given depth
// with its wall at rim, and the 45 deg flare that the seat above rests on.
// depth must be more than nest_sink(), so the foot above hangs free.
module nest_recess(size, h, corner_r, rim, depth) {
    lip = rim - nest_band;   // flat part of the rim, at the outer face
    assert(lip >= 0.4, "rim is too thin for the seat band");
    assert(depth > nest_sink(), "pocket is too shallow for the foot");
    translate([0, 0, h - depth])
        linear_extrude(depth + 1) nest_outline(size, corner_r, rim);
    hull() {
        translate([0, 0, h - nest_band])
            linear_extrude(0.01) nest_outline(size, corner_r, rim);
        translate([0, 0, h]) linear_extrude(1) nest_outline(size, corner_r, lip);
    }
}
