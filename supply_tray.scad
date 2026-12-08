// Nusfjord Big Box insert: supply tray (print 2).
// One tray goes to each end of the table. Each holds half of the fish,
// wood, coins and multiplication tiles. In the box, the two trays stack in
// the lip column, between the deck tray and the medium boards. Their side
// is the lip that holds the medium board stack in place.
//
// Each compartment has rounded floor edges, so pieces scoop out from any
// side. A foot on the bottom nests into the tray below, so the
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
include <scad-insert-lib/all.scad>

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

/* [Nesting, see scad-insert-lib/nest.scad] */
// A straight foot drops inside the tray below, and a 45 deg seat on the
// upper tray rests on a matching seat cut into the lower rim.
nest      = nest_sink();               // how far a tray sinks in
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



// The tray: four scooped compartments along y, nesting foot and pocket.
// The nesting pocket also lowers the dividers below the rim, so the foot of
// the tray above clears them. The fish lies along the tray, because the
// tray is narrow.
module tray() {
    scoop_tray([tray_x, tray_y, tray_h], wall, floor_t, corner_r, scoop_r,
               rows = shares, divider = divider_t, nest = true, nest_depth = divider_drop) {
        rotate(90) emboss("fish", fish_w, "w", icon_h);
        emboss("wood", wood_h, "h", icon_h);
        emboss("coin_5", coin_d[0], "w", icon_h);
        emboss("coin_1", coin_d[1], "w", icon_h);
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

// the flat part of each floor, inside the rounded scoop edges
for (k = [0 : n_comp - 1])
    echo(str(names[k], " floor, flat part: ", inner_x - 2 * scoop_r, " x ",
             comp_y[k] - 2 * scoop_r, " mm"));

// ---------- output ----------
// uniquely named part, for assembly.scad
module supply_tray_part() { tray(); }
function supply_dims() = [tray_x, tray_y, tray_h];   // for assembly.scad
supply_tray_h    = tray_h;
supply_tray_nest = nest;

if (part == "stack") {
    color("lightsteelblue") tray();
    color("lightblue") translate([0, 0, tray_h - nest]) tray();
}
else tray();
