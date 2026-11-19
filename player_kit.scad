// Nusfjord Big Box insert: player kit (print 5) and guest tray (print 1).
// Both share one footprint and stack two high in the kit column of the box
// (see layout.scad): kit on kit, kit on kit, and the guest tray on the
// fifth kit.
//
// Player kit: the 68 mm personal supply disc is the lid. It sits flush in a
// shallow recess at the top. Under it, one pocket holds the 3 worker discs
// and one oval pocket holds the 5 share tiles. A finger wedge in one corner reaches
// under the disc's edge, so you can tip the disc up.
// Each pocket has a tilt relief: a wedge-shaped dip under one end of its
// floor. Press that end (marked by a dot on the ledge) and the stack pivots,
// lifting the far end out of the pocket so you can grab it.
//
// Guest tray: a scooped bowl for the 32 guest meeples, with a guest icon
// embossed on its floor, in the same filament.
//
// Nesting, as on the supply trays: every piece has a square foot under it
// that drops into a shallow square pocket in the top of the kit below. The
// upper piece rests on the lower rim with its 45 deg chamfer, and its foot
// hangs just above the lower kit's disc, holding the disc in place.
//
//   part = "kit" | "guest" | "stack"
//   ("stack" shows a kit under the guests)

use <icons/emboss.scad>

part = "kit";

/* [Size, from layout.scad] */
size      = 71.4;    // square footprint
stack_h   = 43.9;    // two pieces stacked must fit under the boards

/* [Walls] */
floor_t   = 1.2;
corner_r  = 3;       // outer vertical corners
rim       = 1.2;     // side wall around the nesting pocket

/* [Nesting] */
nest_clear = 0.25;   // gap between a foot and the pocket walls below it
foot_h    = 1.6;     // straight part of the foot
foot_in   = rim + nest_clear;
// the chamfer touches the rim below nest_clear above the foot
nest      = foot_h + nest_clear;   // how far a piece sinks into the one below
pocket_depth = foot_h + 0.3;       // the foot hangs 0.3 mm above the pocket floor
height    = (stack_h + nest) / 2;
top_z     = height - pocket_depth; // nesting pocket floor

/* [Player kit] */
disc_d    = 68;      // personal supply disc, used as the lid
disc_t    = 2.1;
disc_clear = 0.5;    // gap around the disc
lid_d     = disc_d + 2 * disc_clear;
lid_depth = disc_t + 0.2;          // the disc sits just below the pocket floor
ledge_z   = top_z - lid_depth;     // the disc rests here
// worker discs: about 25 mm across, sizes vary, 3 x 4 mm
worker_d     = 27;
worker_depth = 3 * 4 + 0.5;
// share tiles: oval 25 x 39 mm, 5 x 2.1 mm
share_size   = [26.5, 40.5];
share_depth  = 5 * 2.1 + 0.5;
pocket_gap   = 2;    // solid strip between the two pockets
// tilt relief: pivot one third along each pocket, dip at the pressed end
tilt_depth   = 3;
tilt_pivot   = 1 / 3;
dot_d        = 3;    // press marker on the ledge
dot_depth    = 0.4;
// finger wedge: a small rounded dip at the disc edge, in a corner on the
// worker disc side (the share pocket comes too close on the other side).
// It is half an ellipsoid centered on the disc edge.
wedge_angles  = [135];             // direction from the center
wedge_len     = 7;                 // half length, along the diagonal
wedge_w       = 6;                 // half width, across the diagonal
wedge_below   = 3;                 // depth below the disc ledge, at the disc edge

/* [Guest tray] */
guest_wall = 1.6;
scoop_r    = 10;
guest_icon_h    = 26;    // guest icon height
guest_icon_relief = 0.6;

$fn = 96;

// ---------- helpers ----------
module rounded_rect(s, r) {
    translate([r, r]) offset(r = r) square([s[0] - 2 * r, s[1] - 2 * r]);
}

// square body with rounded corners and the nesting foot underneath
module body() {
    hull() {
        // straight-sided foot
        translate([foot_in, foot_in, 0])
            linear_extrude(foot_h)
                rounded_rect([size - 2 * foot_in, size - 2 * foot_in],
                             corner_r - foot_in);
        // full outline from the top of the 45 deg chamfer up
        translate([0, 0, foot_h + foot_in])
            linear_extrude(height - foot_h - foot_in)
                rounded_rect([size, size], corner_r);
    }
}

// square pocket in the top, for the foot of the piece above
module nest_pocket() {
    translate([rim, rim, top_z])
        linear_extrude(pocket_depth + 1)
            rounded_rect([size - 2 * rim, size - 2 * rim], corner_r - rim);
}

// pocket centers, side by side across the kit, centered as a pair
pair_w   = worker_d + pocket_gap + share_size[0];
worker_x = -pair_w / 2 + worker_d / 2;
share_x  =  pair_w / 2 - share_size[0] / 2;

module kit() {
    c = size / 2;
    difference() {
        body();
        nest_pocket();
        // lid recess for the supply disc
        translate([c, c, ledge_z]) cylinder(d = lid_d, h = height);
        // worker disc pocket
        translate([c + worker_x, c, ledge_z - worker_depth])
            cylinder(d = worker_d, h = worker_depth + 1);
        // share pocket (oval)
        translate([c + share_x, c, ledge_z - share_depth])
            scale([share_size[0] / share_size[1], 1, 1])
                cylinder(d = share_size[1], h = share_depth + 1);
        // tilt reliefs: the worker pocket tips along X (pressed end toward
        // the outer edge), the share pocket tips along Y
        translate([c + worker_x, c, 0])
            tilt_relief(worker_d, worker_d, ledge_z - worker_depth, 0);
        translate([c + share_x, c, 0])
            tilt_relief(share_size[0], share_size[1], ledge_z - share_depth, 90);
        // press markers on the ledge, just past the pressed end of each pocket
        translate([c + worker_x - worker_d / 2 - 3, c, ledge_z - dot_depth])
            cylinder(d = dot_d, h = 1, $fn = 24);
        translate([c + share_x, c - share_size[1] / 2 - 3, ledge_z - dot_depth])
            cylinder(d = dot_d, h = 1, $fn = 24);
        // finger wedges at the disc edge
        for (a = wedge_angles)
            translate([c + lid_d / 2 * cos(a), c + lid_d / 2 * sin(a), top_z])
                rotate(a)
                    scale([wedge_len, wedge_w, lid_depth + wedge_below])
                        sphere(r = 1, $fn = 48);
    }
}

// Wedge under one end of a pocket floor. Pocket footprint is w x l (an
// ellipse), centered on the origin; rot = 0 tips along X, 90 along Y.
// The dip starts at the pivot line (depth 0) and deepens to tilt_depth at
// the pressed end, on the negative side.
module tilt_relief(w, l, floor_z, rot) {
    len = rot == 0 ? w : l;
    pivot = -len / 2 + len * tilt_pivot;
    intersection() {
        // pocket footprint, extended down
        translate([0, 0, floor_z - tilt_depth - 0.01])
            scale([w / l, 1, 1]) cylinder(d = l, h = tilt_depth + 0.02);
        // wedge, built along X and turned for the Y case
        rotate(rot == 0 ? 0 : 90)
            translate([0, l + w, 0]) rotate([90, 0, 0])
                linear_extrude(2 * (l + w))
                    polygon([[pivot, floor_z + 0.01], [-len / 2 - 1, floor_z + 0.01],
                             [-len / 2 - 1, floor_z - tilt_depth]]);
    }
}

module guest() {
    union() {
        guest_bowl();
        guest_icon();
    }
}

module guest_bowl() {
    w = size - 2 * guest_wall;
    difference() {
        body();
        translate([guest_wall, guest_wall, floor_t])
            hull() {
                for (x = [scoop_r, w - scoop_r], y = [scoop_r, w - scoop_r]) {
                    translate([x, y, scoop_r]) sphere(r = scoop_r, $fn = 48);
                    translate([x, y, height]) cylinder(r = scoop_r, h = 1, $fn = 48);
                }
            }
    }
}

// ---------- checks ----------
c = size / 2;
corner_dist = c * sqrt(2) - corner_r * (sqrt(2) - 1);   // center to the rounded corner
echo(str("Piece: ", size, " x ", size, " x ", height, " mm, nested stack ", 2 * height - nest, " mm"));
echo(str("Disc top to the foot above: ", (height - nest) - (ledge_z + disc_t), " mm"));
echo(str("Pocket walls: ", rim, " mm, foot clearance ", nest_clear, " mm"));
echo(str("Rim beside the lid recess: ", (size - lid_d) / 2, " mm"));
echo(str("Pockets side by side: ", pair_w, " mm wide"));
echo(str("Worker pocket farthest from center: ", abs(worker_x) + worker_d / 2,
         " mm, share pocket: ", sqrt(pow(share_x, 2) + 0) + share_size[0] / 2,
         " mm across, ", share_size[1] / 2, " mm along; lid radius ", lid_d / 2));
// thinnest wall between a wedge and the two nearby sides: sample the
// wedge outline at the top surface
function wedge_pt(a, t) = [lid_d / 2 * cos(a) + wedge_len * cos(t) * cos(a) - wedge_w * sin(t) * sin(a),
                           lid_d / 2 * sin(a) + wedge_len * cos(t) * sin(a) + wedge_w * sin(t) * cos(a)];
wedge_reach = max([for (a = wedge_angles, t = [0 : 5 : 355])
                   max(abs(wedge_pt(a, t)[0]), abs(wedge_pt(a, t)[1]))]);
echo(str("Thinnest wall beside a wedge: ", size / 2 - wedge_reach, " mm"));
echo(str("Wedge reaches under the disc by: ",
         wedge_len * sqrt(1 - pow(lid_depth / (lid_depth + wedge_below), 2)) - disc_clear,
         " mm, at the disc edge it is ", wedge_below, " mm below the ledge"));
echo(str("Floor under the worker pocket: ", ledge_z - worker_depth, " mm, under the shares: ",
         ledge_z - share_depth, " mm"));
echo(str("Floor left under the deepest dip: worker ", ledge_z - worker_depth - tilt_depth,
         " mm, shares ", ledge_z - share_depth - tilt_depth, " mm"));
echo(str("Far end rises: ", tilt_depth * (1 - tilt_pivot) / tilt_pivot, " mm when the near end drops ",
         tilt_depth, " mm"));

// raised guest icon on the bowl floor
module guest_icon() {
    translate([size / 2, size / 2, floor_t - 0.01])
        emboss("guest", guest_icon_h, "h", guest_icon_relief);
}
echo(str("Guest bowl floor, flat part: ", size - 2 * guest_wall - 2 * scoop_r, " mm square"));

// ---------- output ----------
// uniquely named parts, for assembly.scad
module kit_part()   { kit(); }
module guest_part() { guest(); }

if (part == "guest") guest();
else if (part == "stack") {
    color("goldenrod") kit();
    color("darkkhaki") translate([0, 0, height - nest]) guest();
}
else if (part == "kit") kit();
