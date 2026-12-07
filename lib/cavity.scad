// lib/cavity.scad: cutters for pockets, slots and scooped bowls.
// Use with:  use <lib/cavity.scad>   (or include <lib/all.scad>)
//
// Each cutter has its lower left corner at the origin and its floor at
// z = 0, and reaches `extra` above size[2], so it cuts cleanly through the
// top of a tray. Place it with translate() and subtract it.

use <shapes.scad>

// Pocket with straight walls.
//   size     [x, y, depth]
//   r        corner radius, or four radii (see rrect)
//   floor_r  rounding where the walls meet the floor, so pieces scoop out
//            from any side. 0 gives a flat, sharp-edged floor. With
//            floor_r, r must be one radius, at least floor_r.
//   fn       facet count of the curves; 0 uses $fn
//
// To keep a wall the same thickness around an outer corner of radius R,
// give the pocket corner next to it the radius R - wall (on the same
// center). Square inside corners leave a thin spot there.
module pocket(size, r, floor_r = 0, extra = 1, fn = 0) {
    f = fn > 0 ? fn : $fn;
    if (floor_r <= 0)
        linear_extrude(size[2] + extra) rrect(size, r, $fn = f);
    else {
        assert(!is_list(r) && r >= floor_r, "a scooped pocket needs one corner radius, at least floor_r");
        hull()
            for (x = [r, size[0] - r], y = [r, size[1] - r])
                translate([x, y, 0]) {
                    // floor edge: a ball when the corner radius equals the
                    // floor radius, else a ring (a torus)
                    translate([0, 0, floor_r])
                        if (r - floor_r < 0.01) sphere(r = floor_r, $fn = f);
                        // the circle is clipped at the axis: when floor_r is
                        // more than half of r, it would cross it
                        else rotate_extrude($fn = f)
                            intersection() {
                                translate([r - floor_r, 0]) circle(r = floor_r, $fn = f);
                                translate([0, -floor_r]) square([r, 2 * floor_r]);
                            }
                    translate([0, 0, size[2] - 0.01])
                        cylinder(r = r, h = extra + 0.01, $fn = f);
                }
    }
}

// Scooped bowl: a pocket whose corners and floor edges share one radius.
module scoop(size, r, extra = 1, fn = 0) {
    pocket(size, r, floor_r = r, extra = extra, fn = fn);
}
