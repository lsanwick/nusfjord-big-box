// Nusfjord Big Box insert: tile trays (print 2 forest trays, 1 of the others).
// Sizes come from layout.scad and MEASUREMENTS.md. These trays fill the full
// height under the medium boards, so they do not stack.
//
//   forest      up to 14 forest tiles (138 x 43 mm) on edge. Two identical
//               trays hold all 27 tiles, 14 and 13.
//   turn_bits   turn order tiles: tiles for 2 to 5 players on edge, standing
//               across the tray, one well per player count, a slot along the
//               far side for the 1-player "Solo Game" tile, and a small
//               scooped pocket between them for the first player ship and
//               the promo elder raft tiles, with a raised icon for each.
//               The walls between the wells carry cut labels "5P" to "2P".
//   ship        ship tiles on edge in two rows: 7 schooners in one row,
//               6 cutters and 6 sloops end to end in the other. Each slot
//               fits its tile length, so no stack slides.
//
// Tiles on edge come out through U-shaped dips in the walls, which let you
// pinch a stack by its faces.
//
//   part = "forest" | "turn_bits" | "ship" | "all"

use <icons/emboss.scad>

part = "all";

/* [Common] */
wall      = 1.2;
floor_t   = 1.2;
corner_r  = 3;
bottom_chamfer = 0.4;
fillet_r  = 4;       // where a U dip meets a top edge

/* [Forest tray] */
forest_tile  = [138, 43];          // length, height on edge
forest_count = 14;                 // tiles per tray, 27 in all
forest_stack = forest_count * 57 / 27;   // measured: 27 tiles = 57 mm
tiles_h      = 43.9;               // under the medium boards
forest_floor = 0.8;                // keeps the tray at 43.8 mm
forest       = [2 * wall + forest_stack + 2, 2 * wall + forest_tile[0] + 2,
                forest_floor + forest_tile[1]];
forest_dip   = [40, 21];           // width, depth from the top

/* [Turn order and bits tray] */
// fills the space beside the forest tray (layout.scad)
// one cell of the kit grid: as deep as a kit, 75.1 mm across, so the solo
// slot has 2 mm end walls
turn_bits    = [71.4, 75.1, tiles_h];
tile_t       = 2.1;                // per tile, in a stack
well_play    = 1.5;                // added to each stack
tile_clear   = 0.5;                // around a tile's outline
// wells, in order across the tray: 5, 4, 3 and 2 players
// [count, width, height, shape]; shape 0 = rectangle, 3 = triangle and
// 5 = pentagon, both stood point down so they lift straight out.
// The 3 player tiles stand point down, so you grip them by the wide edge.
turn_wells   = [[5, 42, 42, 5], [4, 42, 42, 0], [3, 40, 42, 3], [2, 40, 29, 0]];
turn_corner_r = 3;                 // rounded tile corners
// 3 player triangle corner radii, traced from a photo of the tile:
// [point, the two corners of the wide edge]. The first model rounded the
// corners inside a 40 x 42 mm sharp triangle, which made the outline too
// small, so the tiles sat high. Now the rounded outline itself is 40 x 42.
tri_r        = [4, 5.5];
// The first print was tight near the top of the 3 player well, so the top
// part flares out to this clearance on each side, from the height of the
// wide-edge corners up.
tri_top_clear = 1.0;
// 5 player pentagon, traced from a photo of the tile, point down: centers of
// the five corner circles and their radius. The corners are much rounder
// than the 3 mm of the first model. The outline is 42 x 41.8 mm.
pent_r       = 6.2;
pent_c       = [[0, 6.2], [14.8, 17.53], [9.49, 35.59]];   // point, shoulders, top corners
pent_widest  = 17.53;              // height of the shoulders
turn_dip     = [20, 21];
// 1-player "Solo Game" tile: 70 x 40 mm, stands on its long edge in a slot
// along the far side of the tray
solo_tile    = [70, 40];
solo_t       = tile_t + well_play;
solo_end_wall = 2;                 // walls at the ends of the slot
solo_outer   = 2;                  // outer wall beside the slot. In the test
                                   // print, a 1.2 mm wall with 0.8 mm end
                                   // walls came loose from the tray
solo_dip     = [24, 21];

/* [Ship tray] */
// tiles on edge, 41 mm tall; stacks at 2.11 mm per tile
ship_len     = [71, 53, 35];       // schooner, cutter, sloop
ship_stack   = [7, 6, 6] * 2.11;   // 14.8, 12.7, 12.7 mm
ship_end_play = 0.5;               // at each end of a slot
ship_play    = 1.5;                // added to each stack
ship_tile_h  = 41;
row_w        = [ship_stack[0] + ship_play, max(ship_stack[1], ship_stack[2]) + ship_play];
slot_l       = [for (l = ship_len) l + 2 * ship_end_play];
ship_w       = 3 * wall + row_w[0] + row_w[1];
ship         = [93.7, ship_w, floor_t + ship_tile_h];
ship_dip_w   = [24, 20];           // cutter dip, sloop dip

$fn = 64;

echo(str("Forest ", forest, "  turn order and bits ", turn_bits, "  ship ", ship));
echo(str("Ship row 2 uses ", sloop_x + slot_l[2] + wall, " of ", ship[0],
         " mm; schooner slot ", schoon_x, " to ", schoon_x + slot_l[0], " mm"));
echo(str("Cutter dip ", cutter_x + slot_l[1] / 2 - ship_dip_w[0] / 2, " to ",
         cutter_x + slot_l[1] / 2 + ship_dip_w[0] / 2, ", sloop dip ",
         sloop_x + slot_l[2] / 2 - ship_dip_w[1] / 2, " to ",
         sloop_x + slot_l[2] / 2 + ship_dip_w[1] / 2, " mm"));

// ---------- helpers ----------
module rounded_rect(s, r) {
    translate([r, r]) offset(r = r) square([s[0] - 2 * r, s[1] - 2 * r]);
}

// box with rounded vertical corners and a small chamfer at the bed
module block(s) {
    hull() {
        translate([bottom_chamfer, bottom_chamfer, 0])
            linear_extrude(0.01)
                rounded_rect([s[0] - 2 * bottom_chamfer, s[1] - 2 * bottom_chamfer],
                             corner_r - bottom_chamfer);
        translate([0, 0, bottom_chamfer])
            linear_extrude(s[2] - bottom_chamfer)
                rounded_rect([s[0], s[1]], corner_r);
    }
}

// U-shaped dip profile with rounded fillets where it meets the top edge.
// center: middle of the dip; w: width; depth: from the top; top: top height
module u_profile(center, w, depth, top) {
    offset(r = -fillet_r) offset(delta = fillet_r)
        union() {
            hull() {
                translate([center, top - depth + w / 2]) circle(d = w);
                translate([center - w / 2, top + 5]) square([w, 1]);
            }
            translate([-10, top]) square([1000, 20]);
        }
}

// dip in the XZ plane, cut across the whole Y extent
module u_dip(center_x, w, depth, top, len) {
    translate([0, len + 1, 0]) rotate([90, 0, 0])
        linear_extrude(len + 2) u_profile(center_x, w, depth, top);
}

// dip in the YZ plane, cut along X from x0 to x1
module u_dip_y(center_y, w, depth, top, x0, x1) {
    translate([x0, 0, 0]) rotate([90, 0, 90])
        linear_extrude(x1 - x0) u_profile(center_y, w, depth, top);
}

// ---------- trays ----------
module forest_tray() {
    difference() {
        block(forest);
        // the inside corners follow the outer rounding, so the wall stays
        // wall thick at the corners. Square inside corners left only
        // 0.45 mm there.
        translate([wall, wall, forest_floor])
            linear_extrude(forest[2])
                rounded_rect([forest[0] - 2 * wall, forest[1] - 2 * wall], corner_r - wall);
        // dip through both long walls, at the middle of the tray
        rotate(-90) translate([-forest[1], 0, 0])
            u_dip(forest[1] / 2, forest_dip[0], forest_dip[1], forest[2], forest[0]);
    }
}

// outline of a turn order tile, standing, in the YZ plane: centered on
// y = 0, bottom at z = 0. Triangle and pentagon stand point down.
module tile_outline(w, h, shape) {
    r = turn_corner_r;
    if (shape == 0)
        translate([-w / 2, 0]) offset(r = r) offset(delta = -r) square([w, h]);
    else if (shape == 3)
        hull() {
            translate([0, tri_r[0]]) circle(r = tri_r[0]);
            for (sx = [-1, 1])
                translate([sx * (w / 2 - tri_r[1]), h - tri_r[1]]) circle(r = tri_r[1]);
        }
    else
        // traced pentagon, point down (pent_c); w and h are not used
        hull()
            for (c = pent_c, sx = [-1, 1])
                translate([sx * c[0], c[1]]) circle(r = pent_r);
}

// a well for one stack of standing tiles: the tile outline plus clearance,
// opened straight up, extruded across the stack thickness (along X)
module tile_well(w, h, shape, thick, bottom_z, top_z) {
    rotate([90, 0, 90]) linear_extrude(thick)
        translate([0, bottom_z])
            // the clearance stops at bottom_z, so the floor under the
            // lowest point of the tile stays solid
            intersection() {
                hull() {
                    offset(delta = tile_clear) tile_outline(w, h, shape);
                    // straight walls above the widest point, so tiles lift out
                    c = shape == 3 ? tri_top_clear : tile_clear;
                    z0 = shape == 5 ? pent_widest : shape == 3 ? h - 2 * tri_r[1] : h;
                    translate([-w / 2 - c, z0 - 0.01])
                        square([w + 2 * c, top_z - bottom_z]);
                }
                translate([-w, 0]) square([2 * w, top_z - bottom_z]);
            }
}

function well_t(k) = turn_wells[k][0] * tile_t + well_play;
function sum_t(k) = k <= 0 ? 0 : well_t(k - 1) + sum_t(k - 1);
// The 2 to 5 player wells stack along Y, so those tiles stand across the
// tray, perpendicular to the solo tile. The space left along Y goes evenly
// into the 5 walls before, between and after the wells.
well_len  = 42 + 2 * tile_clear;   // widest tile plus clearance, along X
tb_wall   = (turn_bits[1] - sum_t(len(turn_wells))) / (len(turn_wells) + 1);
function well_y(k) = tb_wall + sum_t(k) + k * tb_wall;
wells_x   = [wall, wall + well_len];         // the wells, along X
// solo tile slot along the far side, standing along Y
solo_x    = turn_bits[0] - solo_outer - solo_t;   // inner face of the solo slot
// small scooped pocket between the wells and the solo slot
pocket_x  = [wells_x[1] + wall, solo_x - wall];
pocket_depth = 20;
pocket_r  = 4;       // scoop radius. 4 mm, not 6, so the flat floor is
                     // 11.2 mm wide, enough for the icons
// raised icons on the pocket floor, for the pieces kept there: the first
// player ship and the promo elder raft tile. Each runs along the pocket (Y).
pocket_icons = [["ship", 18, "w", 90], ["raft", 20, "h", 0]];   // name, length along Y, which side of the icon that is, turn
icon_relief  = 0.6;
// well labels, cut into the top of the wall before each well (the wells
// are too narrow to label). Cut, not raised, because the boards lie on
// the top of the tray.
label_size  = 4.5;
label_depth = 0.6;
label_font  = "Liberation Sans:style=Bold";
// the left edge of each label lines up with the end of the wells.
// label_half_w is half the width of "5P" at this size, measured
label_half_w = 3.73;
label_x     = wells_x[0] + label_half_w;
// the right edge must stay on the flat top, short of the finger dip fillet
assert(label_x + label_half_w < wells_x[0] + well_len / 2 - turn_dip[0] / 2 - fillet_r,
       "well labels run into the finger dip");

module turn_bits_tray() {
    s = turn_bits;
    xc = wells_x[0] + well_len / 2;
    difference() {
        block(s);
        // turn order wells, tile tops level near the rim
        for (k = [0 : len(turn_wells) - 1]) {
            t = turn_wells[k];
            // Each tile rests with its lowest point on a solid floor at
            // least floor_t thick, so its top is 0.7 mm or more below the
            // rim. Short tiles get a raised floor.
            bottom = max(floor_t, s[2] - 0.2 - t[2] - tile_clear);
            translate([xc, well_y(k) + well_t(k), 0]) rotate(-90)
                tile_well(t[1], t[2], t[3], well_t(k), bottom, s[2] + 1);
        }
        // finger dip across the wells, along Y, through both end walls
        u_dip(xc, turn_dip[0], turn_dip[1], s[2], s[1]);
        // solo tile slot, full length, floor raised so the tile top sits
        // level with the others
        translate([solo_x, solo_end_wall, s[2] - 0.2 - solo_tile[1] - tile_clear])
            cube([solo_t, s[1] - 2 * solo_end_wall, s[2]]);
        // finger dip through the outer wall only, so the pocket wall beside
        // the slot stays whole
        u_dip_y(s[1] / 2, solo_dip[0], solo_dip[1], s[2], solo_x, s[0] + 1);
        // pocket
        pocket([pocket_x[0], wall], [pocket_x[1] - pocket_x[0], s[1] - 2 * wall], pocket_depth);
        // well labels: "5P" and so on, read with the well above the label
        for (k = [0 : len(turn_wells) - 1])
            translate([label_x, well_y(k) - tb_wall / 2, s[2] - label_depth])
                linear_extrude(label_depth + 1)
                    text(str(turn_wells[k][0], "P"), size = label_size, font = label_font,
                         halign = "center", valign = "center");
    }
    // pocket icons, spaced evenly along the flat floor
    n = len(pocket_icons);
    for (i = [0 : n - 1])
        translate([(pocket_x[0] + pocket_x[1]) / 2, s[1] * (i + 1) / (n + 1), s[2] - pocket_depth - 0.01])
            rotate(pocket_icons[i][3]) emboss(pocket_icons[i][0], pocket_icons[i][1], pocket_icons[i][2], icon_relief);
}

// scooped pocket, depth below the rim
module pocket(pos, size, depth) {
    r = min(pocket_r, size[0] / 2 - 0.1, size[1] / 2 - 0.1);
    translate([pos[0], pos[1], turn_bits[2] - depth])
        hull()
            for (x = [r, size[0] - r], y = [r, size[1] - r]) {
                translate([x, y, r]) sphere(r = r, $fn = 40);
                translate([x, y, depth]) cylinder(r = r, h = 1, $fn = 40);
            }
}

// slot positions along X
cutter_x  = wall;
sloop_x   = cutter_x + slot_l[1] + wall;
// schooners centered in their row, so both finger dips cross the stack
schoon_x  = (ship[0] - slot_l[0]) / 2;
// a slot from floor_t up, with the slot corner nearest c rounded on center c
module ship_slot(p, size, c) {
    r = corner_r - wall;
    corners = [for (x = [p[0], p[0] + size[0]], y = [p[1], p[1] + size[1]]) [x, y]];
    near = [for (q = corners) norm(q - c)];
    translate([0, 0, floor_t]) linear_extrude(ship[2])
        hull()
            for (k = [0 : 3])
                if (near[k] == min(near)) translate(c) circle(r = r);
                else translate(corners[k] - [0.005, 0.005]) square(0.01);
}

module ship_tray() {
    y2 = 2 * wall + row_w[0];          // second row
    difference() {
        block(ship);
        // row 1: schooners, centered; the ends of the row stay solid
        translate([schoon_x, wall, floor_t]) cube([slot_l[0], row_w[0], ship[2]]);
        // row 2: cutters, then sloops, end to end. The corner of each slot
        // at an outer corner of the tray is rounded on the same center as
        // the outside, so the wall stays about 1.2 mm thick there. Square
        // corners left only 0.44 mm.
        ship_slot([cutter_x, y2], [slot_l[1], row_w[1]], [corner_r, ship[1] - corner_r]);
        ship_slot([sloop_x, y2], [slot_l[2], row_w[1]], [ship[0] - corner_r, ship[1] - corner_r]);
        // finger dips across both rows, centered on the cutters and sloops
        u_dip(cutter_x + slot_l[1] / 2, ship_dip_w[0], 21, ship[2], ship[1]);
        u_dip(sloop_x + slot_l[2] / 2,  ship_dip_w[1], 21, ship[2], ship[1]);
    }
}

// ---------- output ----------
echo(str("Turn order: walls between wells ", tb_wall, " mm, wells ", wells_x,
         ", pocket ", pocket_x[1] - pocket_x[0], " x ", turn_bits[1] - 2 * wall,
         " mm, solo slot at x = ", solo_x));
echo(str("Solo slot: ", solo_t, " x ", turn_bits[1] - 2 * solo_end_wall,
         " mm for a ", solo_tile[0], " mm tile, play ",
         (turn_bits[1] - 2 * solo_end_wall - solo_tile[0]) / 2, " mm per end"));

if (part == "forest") forest_tray();
else if (part == "turn_bits") turn_bits_tray();
else if (part == "ship") ship_tray();
else {
    forest_tray();
    translate([forest[0] + 10, 0, 0]) turn_bits_tray();
    translate([forest[0] + 10, turn_bits[1] + 10, 0]) ship_tray();
}
