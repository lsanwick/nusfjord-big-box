// Nusfjord Big Box insert: layout study.
// Boards and fixed-size trays use sizes from MEASUREMENTS.md. The two
// supply trays and the guest tray take the space that is left over.
//
// X runs along the box length (307 mm), from the deck tray end.
// Y runs across the box width (217 mm).
//
//   view = "exploded" | "assembled" | "section" | "plan"
//   "plan" shows only the trays, from above.
//   "assembled" is a cutaway: the front and left box walls are removed and
//   the boards are see-through. "section" is a slice across the middle.

view    = "exploded";
explode = 45;      // gap between layers in the exploded view (mm)
labels  = true;

// ---------- box ----------
box = [307, 217, 69];

// ---------- stack heights (from MEASUREMENTS.md) ----------
board_t   = 2.1;                 // measured stack rate per board
rulebook_t = 2;
deck_h    = 52.3;                // tray height at the deck tray end, level
                                 // with the top of the medium boards
elder_l   = 291;                 // player elder board, a little longer than
                                 // the 289 mm player board
supply_h  = 43.9;                // tray height in the supply zone
deck_zone = 94;                  // length of the deck tray end

// ---------- helpers ----------
module tray(size, wall = 1.2, floor_t = 1.2) {
    difference() {
        cube(size);
        translate([wall, wall, floor_t])
            cube([size[0] - 2 * wall, size[1] - 2 * wall, size[2]]);
    }
}

module label(txt, pos, size = 6, rot = 0) {
    if (labels)
        color("black") translate(pos) rotate(rot)
            linear_extrude(0.6)
                text(txt, size = size, halign = "center", valign = "center",
                     font = "Liberation Sans:style=Bold");
}

// one layer of the exploded stack
module layer(i) {
    translate([0, 0, view == "exploded" ? i * explode : 0]) children();
}

// ---------- tray sizes (outer, mm), from MEASUREMENTS.md ----------
gap     = 0.5;                   // between trays, and to the box walls
wall    = 1.2;
deck_l  = 78;                    // deck tray length along the box
// The supply zone starts right after the deck tray. Its first 16 mm sit
// under the player boards only, so the boards clear those trays by 12.6 mm.
zone_x0 = deck_l + 2 * gap;      // supply zone, usable area
zone_y0 = gap;
zone_l  = box[0] - zone_x0 - gap;         // along the box length
zone_w  = box[1] - 2 * gap;               // across the box width

// forest tiles on edge: 138 x 43, 27 tiles = 57 mm stack
tiles_h = 52.3;                   // tiles column, level with the deck tray
forest  = [2 * wall + 59, 2 * wall + 140, tiles_h];      // raised floor
// turn order tiles on edge: about 42 x 42, 15 tiles = about 32 mm.
// Widened to the full column; the extra goes into thicker side walls.
turn    = [2 * wall + 59, 0, supply_h];      // length set below (turn_bits)
// ships on edge, 41 mm tall: 71, 53, 35 long; stacks 14.8, 12.7, 12.7
// two rows (tiles.scad): schooners; cutters and sloops end to end
ship_rows = [16.3, 14.2];
ship_w  = 3 * wall + ship_rows[0] + ship_rows[1];   // across the rows
// player kit: 68 mm supply disc, 5 shares, 3 worker discs; stacks 2 high
kit     = [2 * wall + 69, 2 * wall + 69, supply_h / 2];

// columns across the supply zone, along the box length
col_kit    = kit[0];
col_forest = forest[0];
col_supply = zone_l - col_kit - col_forest - 2 * gap;

// guest tray: same footprint and height as a player kit, on the single kit
guest   = kit;
// compartment shares by loose volume (MEASUREMENTS.md): fish, wood, coins
supply_split     = [0.41, 0.32, 0.27];
supply_split_cum = [0.41, 0.73];
// ship tray fills the supply column; the extra slot length lets you slide
// tiles out
ship    = [col_supply, ship_w, 1.2 + 41];
// two identical supply trays, stacked in the supply column
supply  = [col_supply, zone_w - ship[1] - gap, supply_h / 2];
// turn order and bits tray (tiles.scad): all turn order tiles, the
// first player ship, boat or raft tiles and other bits
turn_bits = [col_forest, zone_w - forest[1] - gap, tiles_h];

echo(str("Supply zone usable: ", zone_l, " x ", zone_w, " mm"));
echo(str("Kit ", kit, "  forest ", forest, "  turn ", turn, "  ship ", ship));
echo(str("Guest tray ", guest, "  supply tray ", supply, "  turn order and bits ", turn_bits));
echo(str("Supply tray inside: ", (supply[0] - 2 * wall) * (supply[1] - 2 * wall) * (supply[2] - 1.2) / 1000, " cm3"));
echo(str("Guest tray inside: ", (guest[0] - 2 * wall) * (guest[1] - 2 * wall) * (guest[2] - 1.2) / 1000, " cm3"));
for (k = [0 : 2])
    echo(str(["Fish", "Wood", "Coin"][k], " compartment: ",
             (supply[1] - 4 * wall) * supply_split[k], " mm long, ",
             (supply[0] - 2 * wall) * (supply[1] - 4 * wall) * supply_split[k] * (supply[2] - 1.2) / 1000, " cm3"));
echo(str("Kit column length used: ", 3 * kit[1] + 2 * gap, " of ", zone_w));
echo(str("Ship tray fits supply column: ", ship[0] <= col_supply));

// ---------- layer 0: trays ----------
module trays() {
    // deck end: full-width deck tray. The decks use 206 mm, centered, and
    // the rest becomes thicker end walls, about 5 mm each.
    end_wall = (zone_w - 206) / 2 + wall;
    color("burlywood") translate([gap, gap, 0])
        difference() {
            cube([deck_l, zone_w, deck_h]);
            translate([wall, end_wall, 1.2])
                cube([deck_l - 2 * wall, zone_w - 2 * end_wall, deck_h]);
        }
    label("Deck tray", [deck_l / 2, box[1] / 2, deck_h + 0.1], 7, 90);

    // column 1: player kits, stacks of 2, 2 and 1
    // columns: tiles next to the deck tray, then kits, then supply
    xk = zone_x0 + col_forest + gap;
    kit_colors = ["firebrick", "royalblue", "seagreen", "goldenrod", "mediumpurple"];
    for (i = [0 : 4]) {
        stack = floor(i / 2);
        level = i % 2;
        lift = level * (kit[2] + (view == "exploded" ? explode * 0.5 : 0));
        color(kit_colors[i])
            translate([xk, zone_y0 + stack * (kit[1] + gap), lift])
                tray(kit);
    }
    // guest tray on top of the single kit
    glift = kit[2] + (view == "exploded" ? explode * 0.5 : 0);
    color("darkkhaki")
        translate([xk, zone_y0 + 2 * (kit[1] + gap), glift]) tray(guest);
    for (stack = [0 : 2])
        label(stack < 2 ? "2 kits" : "Guests",
              [xk + kit[0] / 2, zone_y0 + stack * (kit[1] + gap) + kit[1] / 2,
               2 * kit[2] + (view == "exploded" ? explode * 0.5 : 0) + 0.1], 6);

    // tiles column, next to the deck tray
    x2 = zone_x0;
    color("darkolivegreen") translate([x2, zone_y0, 0]) tray(forest, floor_t = 0.8);
    label("Forests", [x2 + forest[0] / 2, zone_y0 + forest[1] / 2, forest[2] + 0.1], 7, 90);
    ty = zone_y0 + forest[1] + gap;
    color("cadetblue") translate([x2, ty, 0]) tray(turn_bits);
    label("Turn order, bits", [x2 + turn_bits[0] / 2, ty + turn_bits[1] / 2,
                               turn_bits[2] + 0.1], 5);

    // column 3: ship tray, then the two supply trays
    x3 = xk + col_kit + gap;
    color("slategray") translate([x3 + (col_supply - ship[0]) / 2, zone_y0, 0]) {
        difference() {
            cube(ship);
            // schooners, then cutters and sloops end to end
            translate([wall, wall, 1.2]) cube([72, ship_rows[0], ship[2]]);
            translate([wall, 2 * wall + ship_rows[0], 1.2]) cube([54, ship_rows[1], ship[2]]);
            translate([2 * wall + 54, 2 * wall + ship_rows[0], 1.2])
                cube([36, ship_rows[1], ship[2]]);
        }
    }
    label("Ships", [x3 + col_supply / 2, zone_y0 + ship[1] / 2, ship[2] + 0.1], 7);
    // two supply trays, stacked
    sy = zone_y0 + ship[1] + gap;
    for (j = [0 : 1]) {
        lift = j * (supply[2] + (view == "exploded" ? explode * 0.5 : 0));
        color(j == 0 ? "lightsteelblue" : "lightblue") translate([x3, sy, lift]) {
            tray(supply);
            // three compartments along the tray, sized by loose volume:
            // fish 41 %, wood 32 %, coins 27 %
            inner = supply[1] - 4 * wall;     // inside length minus 2 dividers
            for (k = [0 : 1]) {
                d = wall + inner * supply_split_cum[k] + k * wall;
                translate([0, d, 0]) cube([supply[0], wall, supply[2]]);
            }
        }
    }
    label("2 supply trays", [x3 + supply[0] / 2, sy + supply[1] / 2,
          2 * supply[2] + (view == "exploded" ? explode * 0.5 : 0) + 0.1], 6, 90);
}

// ---------- boards ----------
// medium boards: A building (bottom, 210 mm edge across the box), action,
// elder, then B building beside the imitation tile, all inside the A outline
module medium_boards() {
    color("sienna", board_alpha) translate([box[0] - gap - 165, (box[1] - 210) / 2, supply_h])
        cube([165, 210, 4 * board_t]);
    label("Medium boards", [box[0] - gap - 82.5, box[1] / 2, supply_h + 4 * board_t + 0.1], 6);
}

// elder slab: elder boards 2, 2, 1, banquet board on the single
module elder_slab() {
    // the elder boards run along the box, as long as the player boards,
    // in three rows of 2, 2 and 1 across the box width
    z = deck_h;
    x0 = (box[0] - elder_l) / 2;
    y0 = (box[1] - 3 * 71) / 2;
    for (r = [0 : 2])
        color(r == 2 ? "peru" : "saddlebrown", board_alpha)
            translate([x0, y0 + r * 71, z])
                cube([elder_l, 71, r == 2 ? board_t : 2 * board_t]);
    // banquet board on the single row
    color("gold", board_alpha) translate([(box[0] - 289) / 2, y0 + 142 + 15.5, z + board_t])
        cube([289, 40, board_t]);
    label("Elder slab", [box[0] / 2, y0 + 71, z + 2 * board_t + 0.1], 6);
}

module player_boards() {
    color("steelblue", board_alpha) translate([(box[0] - 289) / 2, (box[1] - 197) / 2, deck_h + 2 * board_t])
        cube([289, 197, 5 * board_t]);
    label("5 player boards", [box[0] / 2, box[1] / 2, deck_h + 7 * board_t + 0.1], 8);
}

module rulebook() {
    z = deck_h + 7 * board_t;
    color("ivory", board_alpha) translate([1, 1, z]) cube([box[0] - 2, box[1] - 2, rulebook_t]);
    label("Rulebook", [box[0] / 2, box[1] / 2, z + rulebook_t + 0.1], 8);
}

// ---------- box outline ----------
// floor plus the back and right walls only, so the inside stays visible
module box_outline() {
    color("gray", 0.35) {
        translate([-2, -2, -2]) cube([box[0] + 4, box[1] + 4, 2]);
        translate([-2, box[1], 0]) cube([box[0] + 4, 2, box[2]]);
        translate([box[0], -2, 0]) cube([2, box[1] + 4, box[2]]);
    }
}

// boards are see-through in the cutaway
board_alpha = view == "assembled" ? 0.55 : 1;

// ---------- scene ----------
module scene() {
    layer(0) trays();
    layer(1) medium_boards();
    layer(2) elder_slab();
    layer(3) player_boards();
    layer(4) rulebook();
}

if (view == "section") {
    // slice across the middle of the box width, seen from the front
    intersection() {
        scene();
        translate([-5, box[1] / 2 - 30, -5]) cube([box[0] + 10, 1, box[2] + 20]);
    }
    color("gray") {
        translate([-2, box[1] / 2 - 30, -2]) cube([box[0] + 4, 1, 2]);
        translate([-2, box[1] / 2 - 30, 0]) cube([2, 1, box[2]]);
        translate([box[0], box[1] / 2 - 30, 0]) cube([2, 1, box[2]]);
    }
}
else if (view == "plan") {
    trays();
    color("gray", 0.5) translate([-2, -2, -1]) cube([box[0] + 4, box[1] + 4, 1]);
}
else {
    if (view == "assembled") box_outline();
    scene();
}
