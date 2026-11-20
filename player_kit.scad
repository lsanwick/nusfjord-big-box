// Nusfjord Big Box insert: player kit (print 5) and spare bits tray (print 1).
// Both share one footprint and stack two high in the kit grid of the box
// (see assembly.scad): kit on kit, kit on kit, and the spare bits tray on
// the fifth kit.
//
// Player kit: the 68 mm personal supply disc is the lid. It sits flush in a
// shallow recess at the top. Under it, one pocket holds the 3 worker discs
// and one oval pocket holds the 5 share tiles. A finger wedge in one corner reaches
// under the disc's edge, so you can tip the disc up.
// The pockets have flat floors. To empty them, lift off the disc and tip the
// kit over into your hand.
//
// Spare bits tray: a plain scooped bowl for the first player ship, the boat
// and raft tiles and other loose bits. The guests have their own trays
// (guest_tray.scad).
//
// Nesting, as on the supply trays: every piece has a square foot under it
// that drops into a shallow square pocket in the top of the kit below. The
// upper piece rests on the lower rim with its 45 deg chamfer, and its foot
// hangs just above the lower kit's disc, holding the disc in place.
//
//   part = "kit" | "bits" | "stack"
//   ("stack" shows a kit under the spare bits tray)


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
disc_clear = 0.4;    // gap around the disc. Not 0.5: that makes the recess
                     // touch the nesting pocket wall, which leaves
                     // non-manifold edges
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

// finger wedge: a small rounded dip at the disc edge, in a corner on the
// worker disc side (the share pocket comes too close on the other side).
// It is half an ellipsoid centered on the disc edge.
wedge_angles  = [135];             // direction from the center
wedge_len     = 7;                 // half length, along the diagonal
wedge_w       = 9;                 // half width, across the diagonal (was 6)
wedge_below   = 3;                 // depth below the disc ledge, at the disc edge
wedge_fillet  = 1.5;               // rounded edge where the wedge meets the top

/* [Guest tray] */
bowl_wall = 1.6;
scoop_r    = 10;

$fn = 96;

// ---------- helpers ----------
module rounded_rect(s, r) {
    translate([r, r]) offset(r = r) square([s[0] - 2 * r, s[1] - 2 * r]);
}

// square body with rounded corners and the nesting foot underneath
module body() {
    // straight-sided foot. It is kept out of the hull: a hull would run one
    // slope from the bottom edge of the foot, and the piece would ride high
    // on the rim below instead of dropping into it.
    linear_extrude(foot_h) foot_outline();
    // 45 deg chamfer from the top of the foot to the full outline
    hull() {
        translate([0, 0, foot_h - 0.01]) linear_extrude(0.01) foot_outline();
        translate([0, 0, foot_h + foot_in])
            linear_extrude(height - foot_h - foot_in)
                rounded_rect([size, size], corner_r);
    }
}

module foot_outline() {
    translate([foot_in, foot_in])
        rounded_rect([size - 2 * foot_in, size - 2 * foot_in], corner_r - foot_in);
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
        // finger wedges at the disc edge
        for (a = wedge_angles)
            translate([c + lid_d / 2 * cos(a), c + lid_d / 2 * sin(a), top_z])
                rotate(a) wedge();
    }
}

// finger wedge cutter: half an ellipsoid below z = 0, built from thin
// elliptical slices, with a rounded edge of radius wedge_fillet at the top
wedge_d = lid_depth + wedge_below;
function wedge_g(d) = d >= wedge_fillet ? 0
    : wedge_fillet - sqrt(pow(wedge_fillet, 2) - pow(wedge_fillet - d, 2));
function wedge_s(d) = sqrt(max(0, 1 - pow(d / wedge_d, 2)));
wedge_steps = [for (i = [0 : 12]) wedge_fillet * (1 - cos(90 * i / 12))]   // fine near the top
            ;
wedge_depths = concat(wedge_steps,
                      [for (i = [1 : 16]) wedge_fillet + (wedge_d - wedge_fillet) * sin(90 * i / 16)]);
module wedge_slice(d) {
    translate([0, 0, -d - 0.01])
        linear_extrude(0.02)
            scale([wedge_len * wedge_s(d) + wedge_g(d) + 0.01,
                   wedge_w * wedge_s(d) + wedge_g(d) + 0.01])
                circle(r = 1, $fn = 96);
}
module wedge() {
    for (i = [0 : len(wedge_depths) - 2])
        hull() { wedge_slice(wedge_depths[i]); wedge_slice(wedge_depths[i + 1]); }
    // reach above the top, so the cut is clean
    hull() { wedge_slice(0); translate([0, 0, 1]) wedge_slice(0); }
}

module bits() {
    w = size - 2 * bowl_wall;
    difference() {
        body();
        nest_pocket();   // so any piece can also nest on top of this tray
        translate([bowl_wall, bowl_wall, floor_t])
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
function wedge_pt(a, t) = [lid_d / 2 * cos(a) + (wedge_len + wedge_fillet) * cos(t) * cos(a) - (wedge_w + wedge_fillet) * sin(t) * sin(a),
                           lid_d / 2 * sin(a) + (wedge_len + wedge_fillet) * cos(t) * sin(a) + (wedge_w + wedge_fillet) * sin(t) * cos(a)];
wedge_reach = max([for (a = wedge_angles, t = [0 : 5 : 355])
                   max(abs(wedge_pt(a, t)[0]), abs(wedge_pt(a, t)[1]))]);
echo(str("Thinnest wall beside a wedge: ", size / 2 - wedge_reach, " mm"));
echo(str("Wedge reaches under the disc by: ",
         wedge_len * sqrt(1 - pow(lid_depth / (lid_depth + wedge_below), 2)) - disc_clear,
         " mm, at the disc edge it is ", wedge_below, " mm below the ledge"));
echo(str("Floor under the worker pocket: ", ledge_z - worker_depth, " mm, under the shares: ",
         ledge_z - share_depth, " mm"));
echo(str("Spare bits bowl floor, flat part: ", size - 2 * bowl_wall - 2 * scoop_r, " mm square"));

// ---------- output ----------
// uniquely named parts, for assembly.scad
module kit_part()   { kit(); }
module bits_part()  { bits(); }

if (part == "bits") bits();
else if (part == "stack") {
    color("goldenrod") kit();
    color("darkkhaki") translate([0, 0, height - nest]) bits();
}
else if (part == "kit") kit();
