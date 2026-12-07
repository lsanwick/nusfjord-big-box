// lib/tray.scad: a complete scooped tray in one call.
// Use with:  use <lib/tray.scad>   (or include <lib/all.scad>)
//
// A box with rounded corners, split into a grid of compartments. Each
// compartment is a scooped bowl, so pieces slide out from any side.
// Optional: the nesting foot and pocket of lib/nest.scad, so trays of the
// same footprint stack on each other, and one raised icon (or any other
// child) on the floor of each compartment.
//
//   scoop_tray([48, 216, 27], rows = [0.35, 0.29, 0.16, 0.20], nest = true) {
//       raised(0.6) fit(24) import("icons/fish.svg", center = true);
//       raised(0.6) fit(24, "h") import("icons/wood.svg", center = true);
//   }

use <shapes.scad>
use <cavity.scad>
use <nest.scad>

// The compartments, as [x0, y0, width, length], in the order x first, then
// y. cols and rows are the shares of the inside width (x) and length (y)
// that each compartment gets; they need not add up to 1.
function tray_cells(size, wall = 1.6, divider = 1.6, cols = [1], rows = [1]) =
    let (inner = [size[0] - 2 * wall, size[1] - 2 * wall],
         wx = [for (c = cols) c * (inner[0] - (len(cols) - 1) * divider) / _sum(cols)],
         wy = [for (r = rows) r * (inner[1] - (len(rows) - 1) * divider) / _sum(rows)])
    [for (j = [0 : len(rows) - 1], i = [0 : len(cols) - 1])
        [wall + _sum(wx, i) + i * divider, wall + _sum(wy, j) + j * divider, wx[i], wy[j]]];

// sum of the first n items of v (all of them by default)
function _sum(v, n = -1) = let (m = n < 0 ? len(v) : n)
    m <= 0 ? 0 : v[m - 1] + _sum(v, m - 1);

// The tray, lower left corner at the origin.
//   size          [x, y, height]
//   wall, floor_t outer wall and floor thickness
//   corner_r      outer corner radius
//   scoop_r       radius of the compartment corners and floor edges
//   cols, rows    compartment shares along x and y (see tray_cells)
//   divider       thickness of the walls between compartments
//   chamfer       45 deg bevel on the bottom edge (not used with nest)
//   divider_drop  how far the dividers stop below the rim
//   nest          true: nesting foot under the tray and nesting pocket in
//                 its top, so it stacks on a tray of the same footprint
//   rim           with nest: the rim width that the foot above clears.
//                 Default: wall
//   nest_depth    with nest: depth of the nesting pocket. It also lowers
//                 the dividers. Default: nest_sink() + 0.3
//   fn            facets of the scoops; 0 uses $fn
// Children: child k goes on the floor of compartment k (in tray_cells
// order), centered, standing on the floor. Fewer children than
// compartments is fine.
module scoop_tray(size, wall = 1.6, floor_t = 1.2, corner_r = 3, scoop_r = 8,
                  cols = [1], rows = [1], divider = 1.6, chamfer = 0.4,
                  divider_drop = 0, nest = false, rim = undef, nest_depth = undef,
                  fn = 0) {
    cells = tray_cells(size, wall, divider, cols, rows);
    rim_ = is_undef(rim) ? wall : rim;
    depth_ = is_undef(nest_depth) ? nest_sink() + 0.3 : nest_depth;
    difference() {
        if (nest) nest_body([size[0], size[1]], size[2], corner_r, rim_);
        else rbox(size, corner_r, chamfer);
        for (c = cells)
            translate([c[0], c[1], floor_t])
                scoop([c[2], c[3], size[2]], scoop_r, fn = fn);
        if (nest)
            nest_recess([size[0], size[1]], size[2], corner_r, rim_, depth_);
        if (divider_drop > 0)
            translate([wall, wall, size[2] - divider_drop])
                cube([size[0] - 2 * wall, size[1] - 2 * wall, divider_drop + 1]);
    }
    if ($children > 0)
        for (k = [0 : min(len(cells), $children) - 1])
            translate([cells[k][0] + cells[k][2] / 2, cells[k][1] + cells[k][3] / 2, floor_t - 0.01])
                children(k);
}
