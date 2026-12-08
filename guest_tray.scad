// Nusfjord Big Box insert: guest tray (print 2).
// Each tray holds half of the 32 guest meeples, so one can go to each end of
// the table. In the box, the two trays nest in the strip along the far wall,
// beside the ship tray, under the medium boards.
//
// One long compartment with rounded floor edges, so the meeples scoop out
// from any side. A raised guest icon sits in the middle of the floor. A
// foot on the bottom drops into a shallow pocket at the top of the tray
// below, as on the player kits (scad-insert-lib/nest.scad).
//
//   part = "tray" | "stack"
//   ("stack" shows the two trays nested, to check fit)

use <icons/emboss.scad>
include <scad-insert-lib/all.scad>

part = "tray";

/* [Size, from assembly.scad] */
tray_x    = 35;      // across the tray, along the box
tray_y    = 121.3;   // along the tray, across the box
stack_h   = 43.9;    // two trays nested must fit under the boards

/* [Walls] */
wall      = 1.6;
floor_t   = 1.2;
corner_r  = 3;

/* [Nesting, see scad-insert-lib/nest.scad] */
nest      = nest_sink();
pocket_depth = nest + 0.3;     // the foot hangs 0.3 mm above the pocket floor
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

// one scooped bowl with the guest icon in the middle of the floor, and
// the nesting foot and pocket
module tray() {
    scoop_tray([tray_x, tray_y, tray_h], wall, floor_t, corner_r, scoop_r,
               nest = true, nest_depth = pocket_depth)
        emboss("guest", icon_h, "h", icon_relief);
}

// uniquely named part, for assembly.scad
module guest_tray_part() { tray(); }
function guest_dims() = [tray_x, tray_y, tray_h];   // for assembly.scad

if (part == "stack") {
    color("darkkhaki") tray();
    color("khaki") translate([0, 0, tray_h - nest]) tray();
}
else tray();
