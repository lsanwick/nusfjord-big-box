// Nusfjord Big Box insert: guest tray (print 2).
// Each tray holds half of the 32 guest meeples, so one can go to each end of
// the table. In the box, the two trays nest in the strip along the far wall,
// beside the ship tray, under the medium boards.
//
// One long compartment with rounded floor edges, so the meeples scoop out
// from any side. A raised guest icon sits in the middle of the floor. A
// chamfered foot on the bottom drops into a shallow pocket at the top of the
// tray below, as on the player kits.
//
//   part = "tray" | "stack"
//   ("stack" shows the two trays nested, to check fit)

use <icons/emboss.scad>

part = "tray";

/* [Size, from assembly.scad] */
tray_x    = 35;      // across the tray, along the box
tray_y    = 121.3;   // along the tray, across the box
stack_h   = 43.9;    // two trays nested must fit under the boards

/* [Walls] */
wall      = 1.6;
floor_t   = 1.2;
corner_r  = 3;

/* [Nesting foot, as on the supply trays] */
nest_clear = 0.25;
foot_h    = 1.6;
foot_in   = wall + nest_clear;
nest      = foot_h + nest_clear;
pocket_depth = foot_h + 0.3;   // the foot hangs 0.3 mm above the pocket floor
tray_h    = (stack_h + nest) / 2;

/* [Bowl] */
scoop_r   = 8;
icon_h    = 24;      // guest icon height, along the tray
icon_relief = 0.6;

$fn = 48;

inner = [tray_x - 2 * wall, tray_y - 2 * wall];
echo(str("Guest tray: ", tray_x, " x ", tray_y, " x ", tray_h, " mm, nested ",
         2 * tray_h - nest, " mm"));
echo(str("Bowl: ", inner[0], " x ", inner[1], " mm, flat floor ",
         inner[0] - 2 * scoop_r, " x ", inner[1] - 2 * scoop_r, " mm"));

module rounded_rect(size, r) {
    translate([r, r]) offset(r = r) square([size[0] - 2 * r, size[1] - 2 * r]);
}

module body() {
    // straight-sided foot. It is kept out of the hull: a hull would run one
    // slope from the bottom edge of the foot, and the piece would ride high
    // on the rim below instead of dropping into it.
    linear_extrude(foot_h) foot_outline();
    // 45 deg chamfer from the top of the foot to the full outline
    hull() {
        translate([0, 0, foot_h - 0.01]) linear_extrude(0.01) foot_outline();
        translate([0, 0, foot_h + foot_in])
            linear_extrude(tray_h - foot_h - foot_in)
                rounded_rect([tray_x, tray_y], corner_r);
    }
}

module foot_outline() {
    translate([foot_in, foot_in])
        rounded_rect([tray_x - 2 * foot_in, tray_y - 2 * foot_in], max(corner_r - foot_in, 0.5));
}

// pocket at the top for the foot of the tray above. The bowl has large
// corner curves, so without it the small foot corners land on the bowl wall.
module nest_pocket() {
    translate([wall, wall, tray_h - pocket_depth])
        linear_extrude(pocket_depth + 1)
            rounded_rect([tray_x - 2 * wall, tray_y - 2 * wall], corner_r - wall);
}

module tray() {
    difference() {
        body();
        nest_pocket();
        translate([wall, wall, floor_t])
            hull()
                for (x = [scoop_r, inner[0] - scoop_r], y = [scoop_r, inner[1] - scoop_r]) {
                    translate([x, y, scoop_r]) sphere(r = scoop_r);
                    translate([x, y, tray_h]) cylinder(r = scoop_r, h = 1);
                }
    }
    translate([tray_x / 2, tray_y / 2, floor_t - 0.01])
        emboss("guest", icon_h, "h", icon_relief);
}

// uniquely named part, for assembly.scad
module guest_tray_part() { tray(); }

if (part == "stack") {
    color("darkkhaki") tray();
    color("khaki") translate([0, 0, tray_h - nest]) tray();
}
else tray();
