// Nusfjord Big Box insert: tile trays (print 2 forest trays, 1 of the others).
// Sizes come from layout.scad and MEASUREMENTS.md. These trays fill the full
// height under the medium boards, so they do not stack.
//
//   forest      up to 14 forest tiles (138 x 43 mm) on edge. Two identical
//               trays hold all 27 tiles, 14 and 13.
//   turn_bits   turn order tiles for 2 to 5 players on edge, one well per
//               player count, a lengthwise slot for the 1-player "Solo Game"
//               tile, and two scooped compartments for the first player
//               ship, boat or raft tiles and other bits
//   ship        ship tiles on edge in two rows: 7 schooners in one row,
//               6 cutters and 6 sloops end to end in the other. Each slot
//               fits its tile length, so no stack slides.
//
// Tiles on edge come out through U-shaped dips in the walls, which let you
// pinch a stack by its faces.
//
//   part = "forest" | "turn_bits" | "ship" | "all"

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
// one cell of the kit grid: as deep as a kit, 73.1 mm across for the solo
// tile slot
turn_bits    = [71.4, 73.1, tiles_h];
tile_t       = 2.1;                // per tile, in a stack
well_play    = 1.5;                // added to each stack
tile_clear   = 0.5;                // around a tile's outline
// wells, in order across the tray: 5, 4, 3 and 2 players
// [count, width, height, shape]; shape 0 = rectangle, 3 = triangle and
// 5 = pentagon, both stood point down so they lift straight out
turn_wells   = [[5, 42, 42, 5], [4, 42, 42, 0], [3, 40, 42, 3], [2, 40, 29, 0]];
turn_corner_r = 3;                 // rounded tile corners
turn_dip     = [20, 21];
// 1-player "Solo Game" tile: 70 x 40 mm, stands on its long edge in a slot
// along the far side of the tray
solo_tile    = [70, 40];
solo_t       = tile_t + well_play;
solo_end_wall = 0.8;               // end walls thinned to give the tile play
solo_dip     = [24, 21];
bits_depth   = 22;                 // bowl depth, on a raised floor
bits_r       = 6;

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
        translate([wall, wall, forest_floor])
            cube([forest[0] - 2 * wall, forest[1] - 2 * wall, forest[2]]);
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
        offset(r = r) offset(delta = -r)
            polygon([[0, 0], [w / 2, h], [-w / 2, h]]);
    else
        // regular pentagon, point down, scaled to w x h
        offset(r = r) offset(delta = -r)
            scale([w / (2 * 0.951), h / 1.809])
                translate([0, 1])
                    polygon([for (a = [-90, -18, 54, 126, 198]) [cos(a), sin(a)]]);
}

// a well for one stack of standing tiles: the tile outline plus clearance,
// opened straight up, extruded across the stack thickness (along X)
module tile_well(w, h, shape, thick, bottom_z, top_z) {
    rotate([90, 0, 90]) linear_extrude(thick)
        translate([0, bottom_z])
            hull() {
                offset(delta = tile_clear) tile_outline(w, h, shape);
                // straight walls above the widest point, so tiles lift out
                translate([-w / 2 - tile_clear, h * (shape == 5 ? 0.62 : 1) - 0.01])
                    square([w + 2 * tile_clear, top_z - bottom_z]);
            }
}

function well_t(k) = turn_wells[k][0] * tile_t + well_play;
function well_x(k) = k == 0 ? wall : well_x(k - 1) + well_t(k - 1) + wall;
wells_end = well_x(len(turn_wells) - 1) + well_t(len(turn_wells) - 1);
well_len  = 42 + 2 * tile_clear;   // widest tile plus clearance, along Y
wells_y   = [wall, wall + well_len];

module turn_bits_tray() {
    s = turn_bits;
    yc = wall + well_len / 2;
    difference() {
        block(s);
        // turn order wells, tile tops level near the rim
        for (k = [0 : len(turn_wells) - 1]) {
            t = turn_wells[k];
            top = s[2] - 0.2;                     // tile tops 0.2 below the rim
            bottom = top - t[2] - tile_clear;     // raised floor for short tiles
            translate([well_x(k), yc, 0])
                tile_well(t[1], t[2], t[3], well_t(k), bottom, s[2] + 1);
        }
        // finger dip across the wells, along X
        rotate(-90) translate([-(wells_end + wall), 0, 0])
            u_dip(yc, turn_dip[0], turn_dip[1], s[2], wells_end + wall + 1);
        // solo tile slot along the far side, full length, floor raised so
        // the tile top sits level with the others
        translate([solo_x, solo_end_wall, s[2] - 0.2 - solo_tile[1] - tile_clear])
            cube([solo_t, s[1] - 2 * solo_end_wall, s[2]]);
        // finger dip through the outer wall and the divider beside the slot
        u_dip_y(s[1] / 2, solo_dip[0], solo_dip[1], s[2], solo_x - wall - 0.5, s[0] + 1);
        // bits: one compartment beside the wells, one across the far end
        bits_bowl([wells_end + wall, wall], [solo_x - wall - wells_end - wall, well_len]);
        bits_bowl([wall, wells_y[1] + wall],
                  [solo_x - 2 * wall, s[1] - wells_y[1] - 2 * wall]);
    }
}

solo_x = turn_bits[0] - wall - solo_t;     // inner face of the solo slot

// scooped compartment on a raised floor, bits_depth deep
module bits_bowl(pos, size) {
    r = min(bits_r, size[0] / 2 - 0.1, size[1] / 2 - 0.1);
    translate([pos[0], pos[1], turn_bits[2] - bits_depth])
        hull()
            for (x = [r, size[0] - r], y = [r, size[1] - r]) {
                translate([x, y, r]) sphere(r = r, $fn = 40);
                translate([x, y, bits_depth]) cylinder(r = r, h = 1, $fn = 40);
            }
}

// slot positions along X
cutter_x  = wall;
sloop_x   = cutter_x + slot_l[1] + wall;
// schooners centered in their row, so both finger dips cross the stack
schoon_x  = (ship[0] - slot_l[0]) / 2;
module ship_tray() {
    y2 = 2 * wall + row_w[0];          // second row
    difference() {
        block(ship);
        // row 1: schooners, centered; the ends of the row stay solid
        translate([schoon_x, wall, floor_t]) cube([slot_l[0], row_w[0], ship[2]]);
        // row 2: cutters, then sloops, end to end
        translate([cutter_x, y2, floor_t]) cube([slot_l[1], row_w[1], ship[2]]);
        translate([sloop_x,  y2, floor_t]) cube([slot_l[2], row_w[1], ship[2]]);
        // finger dips across both rows, centered on the cutters and sloops
        u_dip(cutter_x + slot_l[1] / 2, ship_dip_w[0], 21, ship[2], ship[1]);
        u_dip(sloop_x + slot_l[2] / 2,  ship_dip_w[1], 21, ship[2], ship[1]);
    }
}

// ---------- output ----------
echo(str("Turn order wells end at x = ", wells_end, ", bits beside them: ",
         solo_x - wall - wells_end - wall, " x ", well_len, " mm, across the end: ",
         solo_x - 2 * wall, " x ", turn_bits[1] - wells_y[1] - 2 * wall, " mm"));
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
