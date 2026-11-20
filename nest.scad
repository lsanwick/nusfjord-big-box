// Nusfjord Big Box insert: the shared nesting profile.
// Every piece that stacks on another piece (player kits, spare bits tray,
// guest trays, supply trays) uses these modules, so all of them fit the
// same way.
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

nest_clear = 0.25;   // gap between the straight foot and the pocket wall
nest_foot_h = 1.6;   // height of the foot, up to the start of the seat
nest_bevel = 0.4;    // 45 deg bevel on the bottom edge of the foot
nest_band  = 0.7;    // width (and height) of the 45 deg seat on the rim

// how far a piece sinks into the piece below. It is the same for every rim
// width, because the seat band stays the same width.
nest_sink = nest_foot_h + nest_clear + nest_band;

// A hull of four circles, not offset(): offset() picks its facet count
// from the radius, so the facets of two outlines would not line up, and
// the two 45 deg faces would not meet cleanly at the corners.
module nest_rect(size, r) {
    hull()
        for (x = [r, size[0] - r], y = [r, size[1] - r])
            translate([x, y]) circle(r = r, $fn = 96);
}

// the outline of the piece, moved in by i on every side. The corners stay
// on the same centers, so each 45 deg face is a true cone at the corners.
module nest_outline(size, corner_r, i) {
    translate([i, i])
        nest_rect([size[0] - 2 * i, size[1] - 2 * i], corner_r - i);
}

// outer body: foot, seat and full outline up to height h.
// rim is the width of the rim on the piece below, from the outer face to
// its pocket wall.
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

// cutter for the top of a piece of height h: a pocket of the given depth
// with its wall at rim, and the 45 deg flare that the seat above rests on.
module nest_recess(size, h, corner_r, rim, depth) {
    lip = rim - nest_band;   // flat part of the rim, at the outer face
    assert(lip >= 0.4, "rim is too thin for the seat band");
    assert(depth > nest_sink, "pocket is too shallow for the foot");
    translate([0, 0, h - depth])
        linear_extrude(depth + 1) nest_outline(size, corner_r, rim);
    hull() {
        translate([0, 0, h - nest_band])
            linear_extrude(0.01) nest_outline(size, corner_r, rim);
        translate([0, 0, h]) linear_extrude(1) nest_outline(size, corner_r, lip);
    }
}
