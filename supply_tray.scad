// Nusfjord Big Box insert: supply tray (print 2).
// One tray goes to each end of the table. Each holds half of the fish,
// wood, coins and multiplication tiles. In the box, the two trays stack in
// the lip column, between the deck tray and the medium boards. Their side
// is the lip that holds the medium board stack in place.
//
// Each compartment has rounded floor edges, so pieces scoop out from any
// side. A chamfered foot on the bottom nests into the tray below, so the
// stack cannot slide. The dividers sit below the rim, so the foot clears
// them. To lift a tray, grip a divider.
//
// Four compartments: fish, wood, 5 coins and 1 coins. Each has a raised
// icon embossed in the flat middle of its floor. The icons are part of the
// tray and print in the same filament.
//
//   part = "tray" | "stack"
//   ("stack" shows two trays nested, to check fit)

use <icons/emboss.scad>

part = "tray";

/* [Size, from layout.scad] */
tray_x    = 48;      // across the tray
tray_y    = 216;     // along the tray, the compartments line up this way
stack_h   = 52.3;    // two trays stacked, level with the deck tray

/* [Walls] */
wall      = 1.6;
floor_t   = 1.2;
divider_t = 1.6;
corner_r  = 3;       // outer vertical corners

/* [Nesting foot] */
// The foot is a straight-sided step, inset by wall + clearance, that drops
// inside the tray below. Above it, a 45 deg chamfer widens to the full tray.
nest_clear = 0.25;   // gap between the foot and the walls of the tray below
foot_h    = 1.6;     // straight part of the foot
foot_in   = wall + nest_clear;
// the chamfer touches the rim of the tray below nest_clear above the foot
nest      = foot_h + nest_clear;             // how far a tray sinks in
tray_h    = (stack_h + nest) / 2;

/* [Compartments] */
// shares of the inside length: fish, wood, 5 coins, 1 coins. The fish and
// wood wells give up some length to the coins, because the test print showed
// them only part full. There are 25 ones and 10 fives, so the 1 coin well
// is the larger of the two.
shares    = [0.35, 0.29, 0.16, 0.20];
names     = ["Fish", "Wood", "5 coins", "1 coins"];
n_comp    = len(shares);
scoop_r   = 8;       // rounding of the floor edges and inside corners
divider_drop = nest + 0.3;   // dividers stop this far below the rim

$fn = 48;

// ---------- derived ----------
inner_x = tray_x - 2 * wall;
inner_y = tray_y - 2 * wall - (n_comp - 1) * divider_t;
comp_y  = [for (s = shares) inner_y * s];
// start of compartment k, along the tray
function comp_y0(k) = k == 0 ? wall : comp_y0(k - 1) + comp_y[k - 1] + divider_t;

echo(str("Tray: ", tray_x, " x ", tray_y, " x ", tray_h, " mm, stack ",
         2 * tray_h - nest, " mm"));

// ---------- helpers ----------
module rounded_rect(size, r) {
    translate([r, r]) offset(r = r) square([size[0] - 2 * r, size[1] - 2 * r]);
}

// compartment cavity: rounded floor edges and corners, open at the top
module scoop_cavity(size, r) {
    hull() {
        for (x = [r, size[0] - r], y = [r, size[1] - r]) {
            translate([x, y, r]) sphere(r = r);
            translate([x, y, size[2] - 0.01]) cylinder(r = r, h = 0.01 + 1);
        }
    }
}

// outer body with the chamfered nesting foot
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

module tray() {
    union() {
        tray_body();
        icons();
    }
}

module tray_body() {
    difference() {
        body();
        // compartments
        for (k = [0 : n_comp - 1])
            translate([wall, comp_y0(k), floor_t])
                scoop_cavity([inner_x, comp_y[k], tray_h], scoop_r);
        // lower the dividers below the rim, so the foot of the tray above
        // clears them
        translate([wall, wall, tray_h - divider_drop])
            cube([inner_x, tray_y - 2 * wall, divider_drop + 1]);
    }
}

// capacity check: volume of each compartment below the divider tops
for (k = [0 : n_comp - 1])
    echo(str(names[k], " compartment: ", inner_x, " x ", comp_y[k], " mm"));

/* [Icons] */
icon_h    = 0.6;     // relief height
fish_w    = 24;      // fish icon length, the same as the wood icon height
wood_h    = 24;      // wood icon height
coin_d    = [16, 16];  // the 5 and 1 coin icons. The 5 icon is smaller than
                       // the real coin, so it fits the flat floor of its well

// raised icons, standing on the compartment floors. The tray is narrow, so
// the fish lies along the tray.
module icons() {
    cx = tray_x / 2;
    function cy(k) = comp_y0(k) + comp_y[k] / 2;
    translate([0, 0, floor_t - 0.01]) {
        translate([cx, cy(0)]) rotate(90) emboss("fish", fish_w, "w", icon_h);
        translate([cx, cy(1)]) emboss("wood", wood_h, "h", icon_h);
        translate([cx, cy(2)]) emboss("coin_5", coin_d[0], "w", icon_h);
        translate([cx, cy(3)]) emboss("coin_1", coin_d[1], "w", icon_h);
    }
}

// the flat part of each floor, inside the rounded scoop edges
for (k = [0 : n_comp - 1])
    echo(str(names[k], " floor, flat part: ", inner_x - 2 * scoop_r, " x ",
             comp_y[k] - 2 * scoop_r, " mm"));

// ---------- output ----------
// uniquely named part, for assembly.scad
module supply_tray_part() { tray(); }
supply_tray_h    = tray_h;
supply_tray_nest = nest;

if (part == "stack") {
    color("lightsteelblue") tray();
    color("lightblue") translate([0, 0, tray_h - nest]) tray();
}
else tray();
